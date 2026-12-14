// A reference Syphon program for the autotest: another process that uses only the stock Syphon classes, the way OBS or a
// VJ program does. It proves GMSyphon talks to real Syphon programs and not only to itself.
//   syphon_ref send <name> <w> <h> <seconds>   sends the test pattern of the demo (vs_draw_pattern)
//   syphon_ref recv <name> <seconds>           receives and prints the four quarter-centre pixels
#import <Cocoa/Cocoa.h>
#import <OpenGL/gl.h>
#import <OpenGL/glext.h>
#import "SyphonOpenGLServer.h"
#import "SyphonOpenGLClient.h"
#import "SyphonOpenGLImage.h"
#import "SyphonServerDirectory.h"

// top left, top right, bottom left, bottom right: r, g, b, a
static const unsigned char kPattern[4][4] = {{250, 10, 20, 255}, {30, 240, 40, 200}, {50, 60, 230, 128}, {200, 180, 160, 64}};

static void spin(double seconds) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:seconds]]; }

static CGLContextObj make_context(void)
{
    CGLPixelFormatAttribute want[] = {kCGLPFAAccelerated, kCGLPFAColorSize, 24, kCGLPFAAlphaSize, 8, 0};
    CGLPixelFormatObj format = NULL;
    GLint count = 0;
    CGLContextObj context = NULL;
    CGLChoosePixelFormat(want, &format, &count);
    if (format) CGLCreateContext(format, NULL, &context);
    CGLSetCurrentContext(context);
    printf("context: %s\n", context ? (const char*)glGetString(GL_VERSION) : "none");
    return context;
}

static int run_send(NSString* name, int w, int h, double seconds, CGLContextObj context)
{
    unsigned char* px = malloc((size_t)w * h * 4);
    for (int y = 0; y < h; ++y)
        for (int x = 0; x < w; ++x)
            // OpenGL's first row is the bottom of the picture
            memcpy(px + ((size_t)y * w + x) * 4, kPattern[(x >= w / 2 ? 1 : 0) + (y < h / 2 ? 2 : 0)], 4);
    GLuint tex = 0;
    glGenTextures(1, &tex);
    glBindTexture(GL_TEXTURE_2D, tex);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, px);
    glBindTexture(GL_TEXTURE_2D, 0);
    free(px);
    SyphonOpenGLServer* server = [[SyphonOpenGLServer alloc] initWithName:name context:context options:nil];
    printf("sending \"%s\" %dx%d\n", name.UTF8String, w, h);
    fflush(stdout);
    NSDate* end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    int frames = 0;
    BOOL seen = NO;
    while (end.timeIntervalSinceNow > 0)
    {
        [server publishFrameTexture:tex textureTarget:GL_TEXTURE_2D imageRegion:NSMakeRect(0, 0, w, h) textureDimensions:NSMakeSize(w, h) flipped:NO];
        glFlush();
        ++frames;
        if (!seen && server.hasClients) { seen = YES; printf("a client is connected\n"); fflush(stdout); }
        spin(0.016);
    }
    printf("sent %d frames\n", frames);
    [server stop];
    return 0;
}

static int run_recv(NSString* name, double seconds, CGLContextObj context)
{
    NSDate* end = [NSDate dateWithTimeIntervalSinceNow:seconds];
    SyphonOpenGLClient* client = nil;
    GLuint fbo = 0;
    glGenFramebuffersEXT(1, &fbo);
    int frames = 0, good = 0;
    while (end.timeIntervalSinceNow > 0)
    {
        spin(0.008);
        if (!client)
        {
            NSDictionary* d = [[SyphonServerDirectory sharedDirectory] serversMatchingName:name appName:nil].firstObject;
            if (!d) continue;
            client = [[SyphonOpenGLClient alloc] initWithServerDescription:d context:context options:nil newFrameHandler:^(SyphonOpenGLClient* c) {}];
            printf("connected to \"%s\" of %s\n", name.UTF8String, [d[SyphonServerDescriptionAppNameKey] UTF8String]);
            fflush(stdout);
        }
        if (!client.isValid) break;
        if (!client.hasNewFrame) continue;
        @autoreleasepool
        {
            SyphonOpenGLImage* image = [client newFrameImage];
            if (!image) continue;
            const int w = image.textureSize.width, h = image.textureSize.height;
            glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, fbo);
            glFramebufferTexture2DEXT(GL_FRAMEBUFFER_EXT, GL_COLOR_ATTACHMENT0_EXT, GL_TEXTURE_RECTANGLE_ARB, image.textureName, 0);
            ++frames;
            int worst = 0;
            NSMutableString* got = [NSMutableString string];
            for (int i = 0; i < 4; ++i)
            {
                unsigned char p[4] = {0};
                const int x = w * (1 + 2 * (i % 2)) / 4, top = h * (1 + 2 * (i / 2)) / 4;
                glReadPixels(x, h - 1 - top, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, p);
                for (int k = 0; k < 4; ++k) worst = MAX(worst, abs(p[k] - kPattern[i][k]));
                [got appendFormat:@"[%d %d %d %d] ", p[0], p[1], p[2], p[3]];
            }
            if (worst <= 1) ++good;
            if (frames == 5 || frames == 60) { printf("frame %d: %dx%d %sworst %d\n", frames, w, h, got.UTF8String, worst); fflush(stdout); }
        }
    }
    printf("%s: %d frames, %d with the right pixels\n", good > 30 && good >= frames - 2 ? "PASS" : "FAIL", frames, good);
    [client stop];
    return 0;
}

int main(int argc, char** argv)
{
    @autoreleasepool
    {
        NSString* mode = argc > 1 ? @(argv[1]) : @"";
        if ([mode isEqualToString:@"send"] && argc >= 6) return run_send(@(argv[2]), atoi(argv[3]), atoi(argv[4]), atof(argv[5]), make_context());
        if ([mode isEqualToString:@"recv"] && argc >= 4) return run_recv(@(argv[2]), atof(argv[3]), make_context());
        printf("syphon_ref send <name> <w> <h> <seconds> | recv <name> <seconds>\n");
        return 1;
    }
}
