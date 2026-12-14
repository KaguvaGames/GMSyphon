// GMSyphon API layer: handles, argument checks, settings, frame-rate limits, statistics and callbacks.
// The platform work is behind vs::plat and the backend classes (vs_core.h).
#include "GMSyphon_native.h"
#include "vs_core.h"

#include <chrono>
#include <cmath>
#include <map>
#include <mutex>
#include <optional>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;
using namespace vs;

namespace
{
using Clock = std::chrono::steady_clock;

// Frames per second over the last second or so
class Meter
{
public:
    void tick()
    {
        const auto now = Clock::now();
        if (count_ == 0 || now - start_ > std::chrono::seconds(4))
        {
            start_ = now;
            count_ = 1;
            last_ = now;
            return;
        }
        ++count_;
        last_ = now;
        const double s = std::chrono::duration<double>(now - start_).count();
        if (s >= 0.5)
        {
            fps_ = (count_ - 1) / s;
            start_ = now;
            count_ = 1;
        }
    }
    double fps() const
    {
        if (count_ == 0 || Clock::now() - last_ > std::chrono::seconds(2)) return 0;
        return fps_;
    }

private:
    Clock::time_point start_, last_;
    int count_ = 0;
    double fps_ = 0;
};

struct Sender
{
    int id = 0;
    SenderSettings cfg;
    GMFunction cb;
    std::unique_ptr<SenderBackend> be;
    SenderInfo info;
    bool started = false, failed = false;
    int frames = 0;
    Meter meter;
    Clock::time_point next_due{};
};

struct Receiver
{
    int id = 0;
    std::string want;
    GMFunction cb;
    ReceiverOptions opt;
    bool connected = false;
    Source src;       // while connected; kept after a disconnect to find the same source again
    bool had = false; // src was connected once
    std::unique_ptr<ReceiverBackend> be;
    Picture pic;
    bool is_new = false, failed = false;
    int frames = 0;
    Meter meter;
};

struct State
{
    std::recursive_mutex m;
    std::map<int, Sender> senders;
    std::map<int, Receiver> receivers;
    int next_id = 1;
    std::vector<Source> list;       // the last list the callbacks know
    GMFunction on_sources;
    bool watching = false;
};

// Never destroyed: a backend thread may still use it while the process ends
State& st()
{
    static State* s = new State;
    return *s;
}
using Lock = std::lock_guard<std::recursive_mutex>;

std::mutex g_err_m;
std::int32_t g_err_code = 0;
std::string g_err_msg;

const char* err_text(std::int32_t e)
{
    switch (static_cast<SyphonError>(e))
    {
        case SyphonError::Ok: return "";
        case SyphonError::InvalidHandle: return "no such sender or receiver";
        case SyphonError::InvalidArgument: return "invalid argument";
        case SyphonError::Unsupported: return "not supported here";
        case SyphonError::NoGraphics: return "the game's graphics device is not available";
        case SyphonError::NotConnected: return "the source is not there";
        case SyphonError::NoFrame: return "no picture has arrived yet";
        case SyphonError::GraphicsFailed: return "a graphics call failed";
        case SyphonError::RegisterFailed: return "the sender could not be announced";
        case SyphonError::BufferTooSmall: return "the buffer is too small for the picture";
        case SyphonError::RuntimeMissing: return "the runtime library is not installed";
    }
    return "error";
}

void clear_error()
{
    std::lock_guard<std::mutex> lk(g_err_m);
    g_err_code = 0;
    g_err_msg.clear();
}

std::int32_t set(const Result& r)
{
    std::lock_guard<std::mutex> lk(g_err_m);
    g_err_code = r.code < 0 ? r.code : 0;
    g_err_msg = r.code < 0 ? (r.message.empty() ? err_text(r.code) : r.message) : std::string();
    return r.code;
}
std::int32_t fail(Err e, const std::string& m = "") { return set(Result(e, m)); }

Sender* find_sender(int id)
{
    auto it = st().senders.find(id);
    if (it != st().senders.end()) return &it->second;
    fail(Err::InvalidHandle, "no sender " + std::to_string(id));
    return nullptr;
}

Receiver* find_receiver(int id)
{
    auto it = st().receivers.find(id);
    if (it != st().receivers.end()) return &it->second;
    fail(Err::InvalidHandle, "no receiver " + std::to_string(id));
    return nullptr;
}

// GMFunction::call only queues the event for the game's thread, so it is safe under the lock
void emit(const Sender& s, SyphonSenderEventKind kind, const Result& r = {})
{
    if (!s.cb) return;
    SyphonSenderEvent ev{};
    ev.sender = s.id;
    ev.kind = static_cast<std::int32_t>(kind);
    ev.name = s.be && !s.be->name().empty() ? s.be->name() : s.cfg.name;
    ev.receivers = s.info.receivers;
    ev.error = r.code < 0 ? r.code : 0;
    ev.message = r.code < 0 ? (r.message.empty() ? err_text(r.code) : r.message) : "";
    s.cb.call(ev);
}

void emit(const Receiver& r, SyphonReceiverEventKind kind, const Result& res = {})
{
    if (!r.cb) return;
    SyphonReceiverEvent ev{};
    ev.receiver = r.id;
    ev.kind = static_cast<std::int32_t>(kind);
    ev.id = r.src.id;
    ev.name = r.src.name;
    ev.app = r.src.app;
    ev.width = r.pic.width ? r.pic.width : r.src.width;
    ev.height = r.pic.height ? r.pic.height : r.src.height;
    ev.format = r.pic.width ? r.pic.format : r.src.format;
    ev.error = res.code < 0 ? res.code : 0;
    ev.message = res.code < 0 ? (res.message.empty() ? err_text(res.code) : res.message) : "";
    r.cb.call(ev);
}

void emit(const Source& s, SyphonSourceEventKind kind)
{
    if (!st().on_sources) return;
    SyphonSourceEvent ev{};
    ev.kind = static_cast<std::int32_t>(kind);
    ev.id = s.id;
    ev.name = s.name;
    ev.app = s.app;
    ev.width = s.width;
    ev.height = s.height;
    ev.is_own = s.own;
    st().on_sources.call(ev);
}

const Source* by_id(const std::vector<Source>& list, const std::string& id)
{
    for (const auto& s : list)
        if (s.id == id) return &s;
    return nullptr;
}

// The source a receiver wants: by id, then by name, then the same sender again after its program restarted
bool resolve(const Receiver& r, const std::vector<Source>& list, Source& out)
{
    if (r.connected)
        if (const Source* s = by_id(list, r.src.id)) { out = *s; return true; }
    if (r.want.empty()) return plat::default_source(list, out);
    if (const Source* s = by_id(list, r.want)) { out = *s; return true; }
    for (const auto& s : list)
        if (s.name == r.want) { out = s; return true; }
    if (r.had)
        for (const auto& s : list)
            if (s.name == r.src.name && s.app == r.src.app) { out = s; return true; }
    return false;
}

void drop_link(Receiver& r)
{
    r.be.reset();
    r.pic = {};
    r.failed = false;
    r.is_new = false;
}

void update_receiver(Receiver& r, const std::vector<Source>& list)
{
    Source found;
    const bool there = resolve(r, list, found);
    if (r.connected && (!there || found.id != r.src.id))
    {
        r.connected = false;
        emit(r, SyphonReceiverEventKind::Disconnected);
        drop_link(r);
    }
    if (!there) return;
    if (!r.connected)
    {
        r.connected = r.had = true;
        r.src = found;
        drop_link(r);
        emit(r, SyphonReceiverEventKind::Connected);
    }
    else if (found.width != r.src.width || found.height != r.src.height || found.format != r.src.format)
    {
        r.src = found;
        r.failed = false;
        // the size of the picture itself wins; poll() reports that one
        if (r.pic.width == 0) emit(r, SyphonReceiverEventKind::Changed);
    }
    else r.src = found;
}

// Backends watch only while something needs it
void update_watch()
{
    State& s = st();
    const bool need = s.on_sources || !s.receivers.empty();
    if (need == s.watching) return;
    s.watching = need;
    if (!need) s.list.clear();
    plat::watch(need);
}

std::string str(std::string_view v) { return std::string(v); }
bool fits(int v) { return v >= 0 && v <= 16384; }

SyphonSource to_gml(const Source& s)
{
    SyphonSource o{};
    o.id = s.id;
    o.name = s.name;
    o.app = s.app;
    o.width = s.width;
    o.height = s.height;
    o.format = s.format;
    o.is_own = s.own;
    return o;
}
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// Called by the backend
// ---------------------------------------------------------------------------------------------------------------------

void vs::core::sources_changed(std::vector<Source> list)
{
    Lock lk(st().m);
    State& s = st();
    if (!s.watching) return;
    if (s.on_sources)
    {
        for (const auto& old : s.list)
            if (!by_id(list, old.id)) emit(old, SyphonSourceEventKind::Removed);
        for (const auto& now : list)
        {
            const Source* old = by_id(s.list, now.id);
            if (!old) emit(now, SyphonSourceEventKind::Added);
            else if (!(*old == now)) emit(now, SyphonSourceEventKind::Changed);
        }
    }
    s.list = list;
    for (auto& [id, r] : s.receivers) update_receiver(r, s.list);
}

void vs::core::senders_changed()
{
    Lock lk(st().m);
    for (auto& [id, s] : st().senders)
    {
        if (!s.be || !s.started) continue;
        const SenderInfo now = s.be->info();
        const bool count = now.receivers != s.info.receivers;
        s.info = now;
        if (count) emit(s, SyphonSenderEventKind::ReceiversChanged);
    }
}

// ---------------------------------------------------------------------------------------------------------------------
// Library
// ---------------------------------------------------------------------------------------------------------------------

std::string syphon_get_version()
{
    clear_error();
    return std::string("GMSyphon ") + GMSYPHON_EXT_VERSION + " (" + plat::version() + ")";
}

bool syphon_is_supported()
{
    clear_error();
    return plat::supported();
}

std::int32_t syphon_last_error_code()
{
    std::lock_guard<std::mutex> lk(g_err_m);
    return g_err_code;
}

std::string syphon_last_error()
{
    std::lock_guard<std::mutex> lk(g_err_m);
    return g_err_msg;
}

std::string syphon_get_graphics()
{
    clear_error();
    return plat::graphics();
}

void syphon_shutdown()
{
    clear_error();
    {
        Lock lk(st().m);
        st().senders.clear();
        st().receivers.clear();
        st().on_sources = nullptr;
        st().list.clear();
        st().watching = false;
    }
    // outside the lock: the watcher thread may be waiting for it
    plat::watch(false);
    plat::shutdown();
}

// ---------------------------------------------------------------------------------------------------------------------
// Sources
// ---------------------------------------------------------------------------------------------------------------------

SyphonSourceList syphon_get_sources()
{
    clear_error();
    SyphonSourceList out{};
    if (!plat::supported())
    {
        out.error = fail(Err::Unsupported);
        return out;
    }
    for (const auto& s : plat::sources()) out.sources.push_back(to_gml(s));
    out.count = static_cast<std::int32_t>(out.sources.size());
    return out;
}

std::int32_t syphon_set_on_sources(const std::optional<GMFunction>& callback)
{
    clear_error();
    Lock lk(st().m);
    st().on_sources = callback ? *callback : GMFunction();
    st().list.clear();  // a new listener hears about everything that is there
    update_watch();
    if (st().on_sources) core::sources_changed(plat::sources());
    return 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// Senders
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t syphon_sender_create(std::string_view name, const std::optional<GMFunction>& callback)
{
    clear_error();
    if (name.empty()) return fail(Err::InvalidArgument, "syphon_sender_create: the name is empty");
    if (name.size() > 240) return fail(Err::InvalidArgument, "syphon_sender_create: the name is longer than 240 bytes");
    if (!plat::supported())
        return fail(Err::Unsupported);
    Lock lk(st().m);
    const int id = st().next_id++;
    Sender& s = st().senders[id];
    s.id = id;
    s.cfg.name = str(name);
    if (callback) s.cb = *callback;
    return id;
}

std::int32_t syphon_sender_destroy(std::int32_t sender)
{
    clear_error();
    std::unique_ptr<SenderBackend> be;
    {
        Lock lk(st().m);
        Sender* s = find_sender(sender);
        if (!s) return syphon_last_error_code();
        be = std::move(s->be);
        st().senders.erase(sender);
    }
    return 0;
}

bool syphon_sender_exists(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    return st().senders.count(sender) != 0;
}

std::string syphon_sender_get_name(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return "";
    const std::string n = s->be ? s->be->name() : "";
    return n.empty() ? s->cfg.name : n;
}

std::int32_t syphon_sender_set_alpha(std::int32_t sender, std::int32_t mode)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (mode < 0 || mode > 3) return fail(Err::InvalidArgument, "syphon_sender_set_alpha: unknown mode " + std::to_string(mode));
    s->cfg.alpha = mode;
    return 0;
}

std::int32_t syphon_sender_set_format(std::int32_t sender, std::int32_t format)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (format < 0 || format > 2) return fail(Err::InvalidArgument, "syphon_sender_set_format: unknown format " + std::to_string(format));
    if (format != 0) return fail(Err::Unsupported, "Syphon pictures are always Bgra8");
    s->cfg.format = format;
    return 0;
}

std::int32_t syphon_sender_set_size(std::int32_t sender, std::int32_t width, std::int32_t height)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (!fits(width) || !fits(height) || (width == 0) != (height == 0))
        return fail(Err::InvalidArgument, "syphon_sender_set_size: both 0, or both 1 to 16384");
    s->cfg.width = width;
    s->cfg.height = height;
    return 0;
}

std::int32_t syphon_sender_set_frame_rate(std::int32_t sender, double fps)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (!std::isfinite(fps) || fps < 0 || fps > 1000) return fail(Err::InvalidArgument, "syphon_sender_set_frame_rate: 0 to 1000");
    s->cfg.fps = fps;
    s->next_due = {};
    return 0;
}

std::int32_t syphon_sender_get_width(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    return s ? s->info.width : 0;
}

std::int32_t syphon_sender_get_height(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    return s ? s->info.height : 0;
}

std::int32_t syphon_sender_get_frame_count(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    return s ? s->frames : 0;
}

double syphon_sender_get_fps(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    return s ? s->meter.fps() : 0;
}

std::int32_t syphon_sender_get_receiver_count(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return 0;
    return s->be ? s->be->info().receivers : 0;
}

std::int32_t __syphon_sender_begin(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (s->cfg.fps <= 0) return 1;
    const auto now = Clock::now();
    const auto step = std::chrono::duration_cast<Clock::duration>(std::chrono::duration<double>(1.0 / s->cfg.fps));
    if (s->next_due == Clock::time_point{} || now > s->next_due + 2 * step) s->next_due = now;
    // a quarter of a step early is on time: the game's frames do not land exactly on the sender's beat
    if (now + step / 4 < s->next_due) return 0;
    s->next_due += step;
    return 1;
}

namespace
{
// After a send: events, statistics, last error
std::int32_t sent(Sender& s, const Result& r)
{
    if (r.failed())
    {
        if (!s.failed) emit(s, SyphonSenderEventKind::Failed, r);
        s.failed = true;
        return set(r);
    }
    s.failed = false;
    ++s.frames;
    s.meter.tick();
    const SenderInfo now = s.be->info();
    s.info.width = now.width;
    s.info.height = now.height;
    if (!s.started)
    {
        s.started = true;
        s.info.receivers = now.receivers;
        emit(s, SyphonSenderEventKind::Started);
    }
    return 0;
}

Result open_sender(Sender& s)
{
    if (s.be) return 0;
    Result r;
    s.be = plat::make_sender(s.cfg, r);
    if (!s.be && !r.failed()) r = Err::RegisterFailed;
    return r;
}
}  // namespace

std::int32_t __syphon_sender_send_target(std::int32_t sender)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    Result r = open_sender(*s);
    if (!r.failed()) r = s->be->send_target(s->cfg);
    return sent(*s, r);
}

std::int32_t __syphon_sender_send_pixels(std::int32_t sender, GMBuffer buffer, std::int32_t width, std::int32_t height)
{
    clear_error();
    Lock lk(st().m);
    Sender* s = find_sender(sender);
    if (!s) return syphon_last_error_code();
    if (width < 1 || height < 1 || !fits(width) || !fits(height))
        return fail(Err::InvalidArgument, "syphon_sender_send_buffer: width and height go from 1 to 16384");
    if (!buffer.data() || buffer.length() < static_cast<std::uint64_t>(width) * static_cast<std::uint64_t>(height) * 4)
        return fail(Err::BufferTooSmall);
    Result r = open_sender(*s);
    if (!r.failed()) r = s->be->send_pixels(s->cfg, reinterpret_cast<const std::uint8_t*>(buffer.data()), width, height);
    return sent(*s, r);
}

// ---------------------------------------------------------------------------------------------------------------------
// Receivers
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t syphon_receiver_create(std::string_view source, const std::optional<GMFunction>& callback)
{
    clear_error();
    if (!plat::supported())
        return fail(Err::Unsupported);
    const auto list = plat::sources();
    Lock lk(st().m);
    const int id = st().next_id++;
    Receiver& r = st().receivers[id];
    r.id = id;
    r.want = str(source);
    if (callback) r.cb = *callback;
    update_watch();
    update_receiver(r, list);
    return id;
}

std::int32_t syphon_receiver_destroy(std::int32_t receiver)
{
    clear_error();
    std::unique_ptr<ReceiverBackend> be;
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r) return syphon_last_error_code();
    be = std::move(r->be);
    st().receivers.erase(receiver);
    update_watch();
    return 0;
}

bool syphon_receiver_exists(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    return st().receivers.count(receiver) != 0;
}

std::int32_t syphon_receiver_set_source(std::int32_t receiver, std::string_view source)
{
    clear_error();
    const auto list = plat::sources();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r) return syphon_last_error_code();
    const std::string want = str(source);
    if (want == r->want) return 0;
    r->want = want;
    if (r->connected && (want.empty() || (r->src.id != want && r->src.name != want)))
    {
        r->connected = false;
        emit(*r, SyphonReceiverEventKind::Disconnected);
        drop_link(*r);
    }
    r->had = false;
    update_receiver(*r, list);
    return 0;
}

std::string syphon_receiver_get_source(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r && r->connected ? r->src.id : "";
}

bool syphon_receiver_is_connected(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r && r->connected;
}

std::int32_t syphon_receiver_get_width(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r || !r->connected) return 0;
    return r->pic.width ? r->pic.width : r->src.width;
}

std::int32_t syphon_receiver_get_height(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r || !r->connected) return 0;
    return r->pic.height ? r->pic.height : r->src.height;
}

std::int32_t syphon_receiver_get_format(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r || !r->connected) return 0;
    return r->pic.width ? r->pic.format : r->src.format;
}

bool syphon_receiver_is_new_frame(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r && r->is_new;
}

std::int32_t syphon_receiver_get_frame_count(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r ? r->frames : 0;
}

double syphon_receiver_get_fps(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r ? r->meter.fps() : 0;
}

bool syphon_receiver_is_gpu(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    return r && r->pic.width > 0 && r->pic.gpu;
}

std::int32_t __syphon_set_graphics(double device, double context)
{
    clear_error();
    return set(plat::set_graphics(device, context));
}

std::int32_t __syphon_receiver_poll(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r) return syphon_last_error_code();
    r->is_new = false;
    if (!r->connected) return fail(Err::NotConnected);
    const bool fresh = !r->be;
    Result res;
    if (!r->be)
    {
        r->be = plat::make_receiver(r->src, r->opt, res);
        if (!r->be && !res.failed()) res = Err::GraphicsFailed;
    }
    Picture pic = r->pic;
    if (!res.failed()) res = r->be->poll(pic);
    if (res.failed())
    {
        const bool waiting = res.code == static_cast<int>(Err::NoFrame) || res.code == static_cast<int>(Err::NotConnected);
        if (!waiting && !r->failed)
        {
            r->failed = true;
            emit(*r, SyphonReceiverEventKind::Failed, res);
        }
        return set(res);
    }
    r->failed = false;
    if (pic.width != r->pic.width || pic.height != r->pic.height || pic.format != r->pic.format)
    {
        // the first picture after Connected is only news when the event could not tell its size
        const bool known = r->pic.width == 0 && pic.width == r->src.width && pic.height == r->src.height && pic.format == r->src.format;
        r->pic = pic;
        if (!known) emit(*r, SyphonReceiverEventKind::Changed);
    }
    r->pic = pic;
    if (res.code == 0 && fresh) res.code = 1;
    if (res.code == 1)
    {
        r->is_new = true;
        ++r->frames;
        r->meter.tick();
    }
    return res.code;
}

std::int32_t __syphon_receiver_draw_target(std::int32_t receiver)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r) return syphon_last_error_code();
    if (!r->be || r->pic.width == 0) return fail(Err::NoFrame);
    const Result res = r->be->draw_target();
    if (res.failed() && !r->failed)
    {
        r->failed = true;
        emit(*r, SyphonReceiverEventKind::Failed, res);
    }
    return set(res);
}

std::int32_t __syphon_receiver_read_pixels(std::int32_t receiver, GMBuffer buffer)
{
    clear_error();
    Lock lk(st().m);
    Receiver* r = find_receiver(receiver);
    if (!r) return syphon_last_error_code();
    if (!r->be || r->pic.width == 0) return fail(Err::NoFrame);
    const std::uint64_t need = static_cast<std::uint64_t>(r->pic.width) * static_cast<std::uint64_t>(r->pic.height) * 4;
    if (!buffer.data() || buffer.length() < need)
        return fail(Err::BufferTooSmall, "syphon_receiver_receive_buffer: the picture needs " + std::to_string(need) + " bytes");
    return set(r->be->read_pixels(reinterpret_cast<std::uint8_t*>(buffer.data())));
}
