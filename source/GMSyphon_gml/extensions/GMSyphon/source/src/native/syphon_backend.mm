// GMSyphon backend: the official Syphon sources (third_party/Syphon), with the picture copied by vs_gl and by Syphon's own
// renderer. Everything here runs on the game's thread, which is the main thread on macOS.
//
// Orientation: row 0 of a GameMaker surface is the top of the picture; Syphon's textures have the bottom row first. Both
// ways are flipped, so other programs see the picture upright.
#include "vs_gl.h"

#import <Cocoa/Cocoa.h>

#import "GMSyphon_rename.h"

#import "SyphonOpenGLClient.h"
#import "SyphonOpenGLImage.h"
#import "SyphonOpenGLServer.h"
#import "SyphonServerDirectory.h"

#define GMSYPHON_SYPHON_VERSION "f4761677 (2026-09-21)"

// Tells when a server's clients come or go. Syphon changes hasClients on its own queue.
@interface GMSyphonClientWatch : NSObject
@end
@implementation GMSyphonClientWatch
- (void)observeValueForKeyPath:(NSString*)path ofObject:(id)object change:(NSDictionary*)change context:(void*)context
{
    dispatch_async(dispatch_get_main_queue(), ^{ vs::core::senders_changed(); });
}
@end

namespace vs
{
namespace
{
std::string str(NSString* s)
{
    const char* c = s ? s.UTF8String : nullptr;
    return c ? c : "";
}
NSString* ns(const std::string& s)
{
    NSString* r = [NSString stringWithUTF8String:s.c_str()];
    return r ? r : @"";
}

NSMutableSet<NSString*>* own_ids()
{
    static NSMutableSet<NSString*>* s = [NSMutableSet set];
    return s;
}

GMSyphonClientWatch* client_watch()
{
    static GMSyphonClientWatch* w = [[GMSyphonClientWatch alloc] init];
    return w;
}

NSString* text_of(NSDictionary* d, NSString* key)
{
    id v = d[key];
    return [v isKindOfClass:[NSString class]] ? v : @"";
}

std::vector<Source> list_sources()
{
    std::vector<Source> out;
    for (NSDictionary* d in [SyphonServerDirectory sharedDirectory].servers)
    {
        NSString* uuid = text_of(d, SyphonServerDescriptionUUIDKey);
        if (uuid.length == 0) continue;
        Source s;
        s.id = str(uuid);
        s.name = str(text_of(d, SyphonServerDescriptionNameKey));
        s.app = str(text_of(d, SyphonServerDescriptionAppNameKey));
        s.format = static_cast<int>(Format::Bgra8);
        s.own = [own_ids() containsObject:uuid];
        out.push_back(std::move(s));
    }
    return out;
}

NSMutableArray* g_observers = nil;

// The context GameMaker draws with
CGLContextObj context() { return CGLGetCurrentContext(); }

// -------------------------------------------------------------------------------------------------------------------
// Sender
// -------------------------------------------------------------------------------------------------------------------
class SyphonSender final : public SenderBackend
{
public:
    ~SyphonSender() override
    {
        stop();
        if (context()) gl::delete_texture(up_);
    }

    Result send_target(const SenderSettings& s) override
    {
        if (!context()) return Err::NoGraphics;
        gl::Tex src;
        const Result r = gl::target_texture(src);
        return r.failed() ? r : send(s, src);
    }

    Result send_pixels(const SenderSettings& s, const std::uint8_t* rgba, int width, int height) override
    {
        if (!context()) return Err::NoGraphics;
        const Result r = gl::upload(up_, width, height, rgba, GL_RGBA);
        return r.failed() ? r : send(s, up_);
    }

    std::string name() override { return server_ ? str(server_.name) : ""; }

    SenderInfo info() override
    {
        SenderInfo i;
        i.width = w_;
        i.height = h_;
        i.receivers = server_ && server_.hasClients ? 1 : 0;  // Syphon only tells whether there are any
        return i;
    }

private:
    Result send(const SenderSettings& s, const gl::Tex& picture)
    {
        @autoreleasepool
        {
            if (server_ && ctx_ != context()) stop();
            if (!server_)
            {
                server_ = [[SyphonOpenGLServer alloc] initWithName:ns(s.name) context:context() options:nil];
                if (!server_) return Result(Err::RegisterFailed, "Syphon could not start the server \"" + s.name + "\"");
                ctx_ = CGLRetainContext(context());
                id uuid = server_.serverDescription[SyphonServerDescriptionUUIDKey];
                uuid_ = [uuid isKindOfClass:[NSString class]] ? uuid : @"";
                [own_ids() addObject:uuid_];
                [server_ addObserver:client_watch() forKeyPath:@"hasClients" options:0 context:nullptr];
            }
            const int w = s.width > 0 ? s.width : picture.w, h = s.width > 0 ? s.height : picture.h;
            const gl::SavedTarget saved;
            if (gl::legacy())
            {
                // GameMaker's kind of context: Syphon gives a framebuffer on the IOSurface, one draw call fills it
                if (![server_ bindToDrawFrameOfSize:NSMakeSize(w, h)]) return Result(Err::GraphicsFailed, "Syphon has no surface to draw to");
                const Result r = gl::blit(picture, w, h, s.alpha, true);
                [server_ unbindAndPublish];
                if (r.failed()) return r;
            }
            else
            {
                // A core profile: Syphon draws in a context of its own, which only shares finished textures
                Result r = canvas_.ensure(w, h);
                if (r.failed()) return r;
                glBindFramebuffer(GL_FRAMEBUFFER, canvas_.fbo());
                r = gl::blit(picture, w, h, s.alpha, true);
                if (r.failed()) return r;
                glFlush();
                [server_ publishFrameTexture:canvas_.texture().id
                               textureTarget:GL_TEXTURE_2D
                                 imageRegion:NSMakeRect(0, 0, w, h)
                           textureDimensions:NSMakeSize(w, h)
                                     flipped:NO];
            }
            glFlush();  // other programs see the IOSurface after this
            w_ = w;
            h_ = h;
            return 0;
        }
    }

    void stop()
    {
        if (server_)
        {
            @autoreleasepool
            {
                [server_ removeObserver:client_watch() forKeyPath:@"hasClients"];
                [server_ stop];
                server_ = nil;
                [own_ids() removeObject:uuid_];
            }
        }
        if (ctx_)
        {
            if (ctx_ != context()) canvas_.forget();
            CGLReleaseContext(ctx_);
        }
        ctx_ = nullptr;
    }

    SyphonOpenGLServer* server_ = nil;
    NSString* uuid_ = @"";
    CGLContextObj ctx_ = nullptr;
    gl::Canvas canvas_;
    gl::Tex up_;
    int w_ = 0, h_ = 0;
};

// -------------------------------------------------------------------------------------------------------------------
// Receiver
// -------------------------------------------------------------------------------------------------------------------
class SyphonReceiver final : public ReceiverBackend
{
public:
    explicit SyphonReceiver(const Source& src) : id_(ns(src.id)) {}
    ~SyphonReceiver() override { stop(); }

    Result poll(Picture& pic) override
    {
        if (!context()) return Err::NoGraphics;
        @autoreleasepool
        {
            if (client_ && ctx_ != context()) stop();
            if (!client_)
            {
                NSDictionary* description = nil;
                for (NSDictionary* d in [SyphonServerDirectory sharedDirectory].servers)
                    if ([text_of(d, SyphonServerDescriptionUUIDKey) isEqualToString:id_]) description = d;
                if (!description) return Err::NotConnected;
                // Without a handler Syphon does not send us news of frames
                client_ = [[SyphonOpenGLClient alloc] initWithServerDescription:description
                                                                        context:context()
                                                                        options:nil
                                                                newFrameHandler:^(SyphonOpenGLClient*) {}];
                if (!client_) return Result(Err::Unsupported, "this Syphon server is not supported");
                ctx_ = CGLRetainContext(context());
            }
            if (!client_.isValid) return Err::NotConnected;
            const bool fresh = client_.hasNewFrame;
            if (fresh || !image_) image_ = [client_ newFrameImage];
            if (!image_) return 0;  // the server has not published yet
            const NSSize size = image_.textureSize;
            if (size.width < 1 || size.height < 1) return 0;
            pic.width = static_cast<int>(size.width);
            pic.height = static_cast<int>(size.height);
            pic.format = static_cast<int>(Format::Bgra8);
            pic.gpu = true;
            const bool first = !had_;
            had_ = true;
            return fresh || first ? 1 : 0;
        }
    }

    Result draw_target() override
    {
        if (!image_ || !context()) return Err::NoFrame;
        gl::Tex t = texture();
        return gl::blit(t, t.w, t.h, 0, true);
    }

    Result read_pixels(std::uint8_t* rgba) override
    {
        if (!image_ || !context()) return Err::NoFrame;
        gl::Tex t = texture();
        const gl::SavedTarget saved;
        Result r = canvas_.ensure(t.w, t.h);
        if (r.failed()) return r;
        glBindFramebuffer(GL_FRAMEBUFFER, canvas_.fbo());
        r = gl::blit(t, t.w, t.h, 0, true);
        if (!r.failed()) gl::read_rgba(t.w, t.h, rgba);
        return r;
    }

private:
    gl::Tex texture() const
    {
        gl::Tex t;
        t.id = image_.textureName;
        t.target = GL_TEXTURE_RECTANGLE;
        t.w = static_cast<int>(image_.textureSize.width);
        t.h = static_cast<int>(image_.textureSize.height);
        return t;
    }

    void stop()
    {
        @autoreleasepool
        {
            image_ = nil;
            [client_ stop];
            client_ = nil;
        }
        if (ctx_)
        {
            if (ctx_ != context()) canvas_.forget();
            CGLReleaseContext(ctx_);
        }
        ctx_ = nullptr;
        had_ = false;
    }

    NSString* id_;
    SyphonOpenGLClient* client_ = nil;
    SyphonOpenGLImage* image_ = nil;
    CGLContextObj ctx_ = nullptr;
    gl::Canvas canvas_;
    bool had_ = false;
};
}  // namespace

// ---------------------------------------------------------------------------------------------------------------------
// vs::plat
// ---------------------------------------------------------------------------------------------------------------------
namespace plat
{
bool supported() { return true; }
std::string version() { return "Syphon " GMSYPHON_SYPHON_VERSION ", OpenGL"; }
std::string graphics() { return context() ? gl::card() : ""; }
Result set_graphics(double, double) { return 0; }  // the current OpenGL context is all that is needed

std::vector<Source> sources()
{
    @autoreleasepool { return list_sources(); }
}

void watch(bool on)
{
    if (on == (g_observers != nil)) return;
    NSNotificationCenter* center = [NSNotificationCenter defaultCenter];
    if (!on)
    {
        for (id o in g_observers) [center removeObserver:o];
        g_observers = nil;
        return;
    }
    g_observers = [NSMutableArray array];
    for (NSString* n in @[ SyphonServerAnnounceNotification, SyphonServerUpdateNotification, SyphonServerRetireNotification ])
        [g_observers addObject:[center addObserverForName:n
                                                   object:[SyphonServerDirectory sharedDirectory]
                                                    queue:[NSOperationQueue mainQueue]
                                               usingBlock:^(NSNotification*) { core::sources_changed(sources()); }]];
    // the servers that were there before
    dispatch_async(dispatch_get_main_queue(), ^{ core::sources_changed(sources()); });
}

bool default_source(const std::vector<Source>& list, Source& out)
{
    for (const auto& s : list)
        if (!s.own)
        {
            out = s;
            return true;
        }
    return false;
}

std::unique_ptr<SenderBackend> make_sender(const SenderSettings&, Result&) { return std::make_unique<SyphonSender>(); }
std::unique_ptr<ReceiverBackend> make_receiver(const Source& src, const ReceiverOptions&, Result&) { return std::make_unique<SyphonReceiver>(src); }
void shutdown() { watch(false); }
}  // namespace plat
}  // namespace vs
