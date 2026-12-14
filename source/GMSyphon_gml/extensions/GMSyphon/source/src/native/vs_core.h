// GMSyphon: what the API layer (GMSyphon_native.cpp) and the platform backend share. The backend implements namespace vs::plat and
// the SenderBackend / ReceiverBackend classes; the API layer owns handles, settings, rate limits and callbacks.
#pragma once

#include "native/GMSyphonInternal_native.h"

#include <cstdint>
#include <memory>
#include <string>
#include <vector>

#define GMSYPHON_EXT_VERSION "1.0.0"

namespace vs
{
using Err = gm_enums::SyphonError;
using Alpha = gm_enums::SyphonAlpha;
using Format = gm_enums::SyphonFormat;

// The result of a backend call: a code (or a positive value) and, for failures, a message
struct Result
{
    std::int32_t code = 0;
    std::string message;
    Result() = default;
    Result(std::int32_t c) : code(c) {}
    Result(Err e) : code(static_cast<std::int32_t>(e)) {}
    Result(Err e, std::string m) : code(static_cast<std::int32_t>(e)), message(std::move(m)) {}
    bool failed() const { return code < 0; }
};

struct Source
{
    std::string id, name, app;
    int width = 0, height = 0, format = 0;
    bool own = false;
    bool operator==(const Source& o) const
    {
        return id == o.id && name == o.name && app == o.app && width == o.width && height == o.height && format == o.format && own == o.own;
    }
};

struct SenderSettings
{
    std::string name;
    int alpha = 0, format = 0;
    int width = 0, height = 0;  // 0: the surface's size
    double fps = 0;             // 0: no limit
};

struct SenderInfo
{
    int width = 0, height = 0;
    int receivers = -1;
    bool on_program = false, on_preview = false;
};

// One sender. Every function runs on the game's thread, except info() (any thread).
class SenderBackend
{
public:
    virtual ~SenderBackend() = default;
    virtual Result send_target(const SenderSettings& s) = 0;
    virtual Result send_pixels(const SenderSettings& s, const std::uint8_t* rgba, int width, int height) = 0;
    virtual std::string name() = 0;  // the registered name, "" before the first frame
    virtual SenderInfo info() = 0;
};

struct Picture
{
    int width = 0, height = 0, format = 0;
    bool gpu = false;
};

// One receiver's link to one source. Every function runs on the game's thread.
class ReceiverBackend
{
public:
    virtual ~ReceiverBackend() = default;
    // 1: a new picture, 0: the same as before, < 0: an error. Fills `pic` when there is a picture.
    virtual Result poll(Picture& pic) = 0;
    virtual Result draw_target() = 0;
    virtual Result read_pixels(std::uint8_t* rgba) = 0;
};

struct ReceiverOptions
{
    bool cpu = false;
    int quality = 0;
};

namespace plat
{
bool supported();
std::string version();   // the library's name and version
std::string graphics();  // the graphics API and card, "" while unknown
Result set_graphics(double device, double context);

std::vector<Source> sources();  // now, any thread (macOS: main thread)
// Starts / stops telling the API layer about changes: calls core::sources_changed() from a thread or the main loop
void watch(bool on);
// The source for receivers created with "": the one the platform prefers that is not this game's. False: none.
bool default_source(const std::vector<Source>& list, Source& out);

std::unique_ptr<SenderBackend> make_sender(const SenderSettings& s, Result& r);
std::unique_ptr<ReceiverBackend> make_receiver(const Source& src, const ReceiverOptions& o, Result& r);
void shutdown();
}  // namespace plat

namespace core
{
// The backend calls this when the list of sources may have changed
void sources_changed(std::vector<Source> list);
// The backend calls this when a sender's receivers (or tally) may have changed
void senders_changed();
}  // namespace core
}  // namespace vs
