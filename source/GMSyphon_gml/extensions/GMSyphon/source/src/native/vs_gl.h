// GMSyphon: OpenGL helpers: finding the surface GameMaker draws to, and drawing one texture over the bound framebuffer without
// disturbing GameMaker's state. Works in legacy (2.1) and core (3.2+) contexts. Every function needs a current context.
#pragma once

#include "vs_core.h"

#ifdef __APPLE__
#include <OpenGL/gl3.h>
#else
#define GL_GLEXT_PROTOTYPES
#include <GL/gl.h>
#include <GL/glext.h>
#endif

namespace vs::gl
{
// A texture: GL_TEXTURE_2D or GL_TEXTURE_RECTANGLE
struct Tex
{
    GLuint id = 0;
    GLenum target = GL_TEXTURE_2D;
    int w = 0, h = 0;
};

// "OpenGL 4.1, Apple M4"
std::string card();

// GameMaker's contexts are OpenGL 2.1 ("legacy"); core profiles (3.2 and up) need other GLSL and vertex array objects
bool legacy();

// The texture of the surface GameMaker is drawing to
Result target_texture(Tex& out);
// Draws `src` over the whole bound framebuffer (dw x dh). flip: upside down.
Result blit(const Tex& src, int dw, int dh, int alpha_mode, bool flip);
// Fills `tex` (made when needed) with w * h * 4 tightly packed bytes. format: GL_RGBA or GL_BGRA
Result upload(Tex& tex, int w, int h, const void* pixels, GLenum format, int pitch = 0);
// Reads the bound framebuffer, row 0 first
void read_rgba(int w, int h, void* pixels);

// An RGBA8 texture with a framebuffer
class Canvas
{
public:
    Canvas() = default;
    Canvas(const Canvas&) = delete;
    Canvas& operator=(const Canvas&) = delete;
    ~Canvas() { reset(); }
    Result ensure(int w, int h);  // keeps the current framebuffer binding
    GLuint fbo() const { return fbo_; }
    Tex texture() const { return Tex{tex_, GL_TEXTURE_2D, w_, h_}; }
    void reset();
    void forget() { fbo_ = tex_ = 0; w_ = h_ = 0; }  // the context it was made in is gone

private:
    GLuint fbo_ = 0, tex_ = 0;
    int w_ = 0, h_ = 0;
};

// Remembers the bound framebuffer and the viewport, and puts them back
class SavedTarget
{
public:
    SavedTarget();
    ~SavedTarget();
    SavedTarget(const SavedTarget&) = delete;
    SavedTarget& operator=(const SavedTarget&) = delete;

private:
    GLint draw_ = 0, read_ = 0, vp_[4] = {};
};

void delete_texture(Tex& t);
}  // namespace vs::gl
