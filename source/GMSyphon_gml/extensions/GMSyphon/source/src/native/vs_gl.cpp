#include "vs_gl.h"

#include <cstring>
#include <map>

#ifndef GL_ALPHA_TEST
#define GL_ALPHA_TEST 0x0BC0
#endif
#ifndef GL_TEXTURE_RECTANGLE
#define GL_TEXTURE_RECTANGLE 0x84F5
#endif
#ifndef GL_TEXTURE_BINDING_RECTANGLE
#define GL_TEXTURE_BINDING_RECTANGLE 0x84F6
#endif

namespace vs::gl
{
namespace
{
const char* text(GLenum what)
{
    const auto* s = reinterpret_cast<const char*>(glGetString(what));
    return s ? s : "";
}

// Legacy contexts (macOS 2.1) speak GLSL 1.20 and have no vertex array objects
bool core_profile()
{
    const char* v = text(GL_VERSION);
    return v[0] >= '3' && v[0] <= '9';
}

const char* kVertex =
    "IN vec2 p; OUT vec2 uv; uniform vec4 m;\n"
    "void main() { uv = (p * 0.5 + 0.5) * m.xy + m.zw; gl_Position = vec4(p, 0.0, 1.0); }\n";
const char* kFragment =
    "uniform SAMPLER t; uniform int mode; IN vec2 uv;\n"
    "void main() {\n"
    "  vec4 c = SAMPLE(t, uv);\n"
    "  if (mode == 1) c.a = 1.0;\n"
    "  else if (mode == 2) c.rgb *= c.a;\n"
    "  else if (mode == 3) c.rgb = c.a > 0.0 ? c.rgb / c.a : vec3(0.0);\n"
    "  COLOR = c;\n"
    "}\n";

struct Program
{
    GLuint id = 0;
    GLint m = -1, t = -1, mode = -1;
    std::string error;
};

GLuint shader(GLenum kind, const std::string& src, std::string& error)
{
    const GLuint s = glCreateShader(kind);
    const char* p = src.c_str();
    glShaderSource(s, 1, &p, nullptr);
    glCompileShader(s);
    GLint ok = 0;
    glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
    if (ok) return s;
    char log[1024] = {};
    glGetShaderInfoLog(s, sizeof log - 1, nullptr, log);
    error = log;
    glDeleteShader(s);
    return 0;
}

Program build(bool core, bool rect)
{
    std::string v, f;
    if (core)
    {
        v = "#version 150\n#define IN in\n#define OUT out\n";
        f = std::string("#version 150\n#define IN in\nout vec4 colour;\n#define COLOR colour\n#define SAMPLE texture\n") +
            (rect ? "#define SAMPLER sampler2DRect\n" : "#define SAMPLER sampler2D\n");
    }
    else
    {
        v = "#version 120\n#define IN attribute\n#define OUT varying\n";
        f = std::string("#version 120\n") + (rect ? "#extension GL_ARB_texture_rectangle : enable\n" : "") +
            "#define IN varying\n#define COLOR gl_FragColor\n" +
            (rect ? "#define SAMPLER sampler2DRect\n#define SAMPLE texture2DRect\n" : "#define SAMPLER sampler2D\n#define SAMPLE texture2D\n");
    }
    Program p;
    const GLuint vs = shader(GL_VERTEX_SHADER, v + kVertex, p.error);
    const GLuint fs = vs ? shader(GL_FRAGMENT_SHADER, f + kFragment, p.error) : 0;
    if (vs && fs)
    {
        p.id = glCreateProgram();
        glAttachShader(p.id, vs);
        glAttachShader(p.id, fs);
        glBindAttribLocation(p.id, 0, "p");
        glLinkProgram(p.id);
        GLint ok = 0;
        glGetProgramiv(p.id, GL_LINK_STATUS, &ok);
        if (!ok)
        {
            char log[1024] = {};
            glGetProgramInfoLog(p.id, sizeof log - 1, nullptr, log);
            p.error = log;
            glDeleteProgram(p.id);
            p.id = 0;
        }
        else
        {
            p.m = glGetUniformLocation(p.id, "m");
            p.t = glGetUniformLocation(p.id, "t");
            p.mode = glGetUniformLocation(p.id, "mode");
        }
    }
    if (vs) glDeleteShader(vs);
    if (fs) glDeleteShader(fs);
    return p;
}

// One program per kind of context and texture, made when first used and kept for the game's life
const Program& program(bool core, bool rect)
{
    static std::map<int, Program> all;
    const int key = (core ? 2 : 0) | (rect ? 1 : 0);
    auto it = all.find(key);
    if (it == all.end()) it = all.emplace(key, build(core, rect)).first;
    return it->second;
}

struct Toggle
{
    GLenum what;
    GLboolean was;
    explicit Toggle(GLenum w) : what(w), was(glIsEnabled(w))
    {
        if (was) glDisable(w);
    }
    ~Toggle()
    {
        if (was) glEnable(what);
    }
    Toggle(const Toggle&) = delete;
    Toggle& operator=(const Toggle&) = delete;
};

GLuint bound(GLenum what)
{
    GLint v = 0;
    glGetIntegerv(what, &v);
    return static_cast<GLuint>(v);
}

GLenum binding_of(GLenum target) { return target == GL_TEXTURE_2D ? GL_TEXTURE_BINDING_2D : GL_TEXTURE_BINDING_RECTANGLE; }

// Pixel transfer settings for tightly packed client memory, put back at the end
struct PackState
{
    bool unpack;
    GLint align = 4, row = 0, buf = 0, skip_r = 0, skip_p = 0;
    explicit PackState(bool u, int row_px) : unpack(u)
    {
        glGetIntegerv(u ? GL_UNPACK_ALIGNMENT : GL_PACK_ALIGNMENT, &align);
        glGetIntegerv(u ? GL_UNPACK_ROW_LENGTH : GL_PACK_ROW_LENGTH, &row);
        glGetIntegerv(u ? GL_UNPACK_SKIP_ROWS : GL_PACK_SKIP_ROWS, &skip_r);
        glGetIntegerv(u ? GL_UNPACK_SKIP_PIXELS : GL_PACK_SKIP_PIXELS, &skip_p);
        glGetIntegerv(u ? GL_PIXEL_UNPACK_BUFFER_BINDING : GL_PIXEL_PACK_BUFFER_BINDING, &buf);
        if (buf) glBindBuffer(u ? GL_PIXEL_UNPACK_BUFFER : GL_PIXEL_PACK_BUFFER, 0);
        set(4, row_px, 0, 0);
    }
    ~PackState()
    {
        set(align, row, skip_r, skip_p);
        if (buf) glBindBuffer(unpack ? GL_PIXEL_UNPACK_BUFFER : GL_PIXEL_PACK_BUFFER, static_cast<GLuint>(buf));
    }
    PackState(const PackState&) = delete;
    PackState& operator=(const PackState&) = delete;
    void set(GLint a, GLint r, GLint sr, GLint sp) const
    {
        glPixelStorei(unpack ? GL_UNPACK_ALIGNMENT : GL_PACK_ALIGNMENT, a);
        glPixelStorei(unpack ? GL_UNPACK_ROW_LENGTH : GL_PACK_ROW_LENGTH, r);
        glPixelStorei(unpack ? GL_UNPACK_SKIP_ROWS : GL_PACK_SKIP_ROWS, sr);
        glPixelStorei(unpack ? GL_UNPACK_SKIP_PIXELS : GL_PACK_SKIP_PIXELS, sp);
    }
};
}  // namespace

bool legacy() { return !core_profile(); }

std::string card()
{
    std::string v = text(GL_VERSION);
    const size_t sp = v.find(' ');
    if (sp != std::string::npos) v.resize(sp);
    return "OpenGL " + v + ", " + text(GL_RENDERER);
}

Result target_texture(Tex& out)
{
    const GLuint fbo = bound(GL_DRAW_FRAMEBUFFER_BINDING);
    if (fbo == 0) return Result(Err::NoGraphics, "no surface is the render target");
    GLint type = 0, name = 0, level = 0;
    glGetFramebufferAttachmentParameteriv(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE, &type);
    if (type != GL_TEXTURE) return Result(Err::NoGraphics, "the render target is not a texture");
    glGetFramebufferAttachmentParameteriv(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME, &name);
    glGetFramebufferAttachmentParameteriv(GL_DRAW_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LEVEL, &level);
    const GLuint was = bound(GL_TEXTURE_BINDING_2D);
    glBindTexture(GL_TEXTURE_2D, static_cast<GLuint>(name));
    GLint w = 0, h = 0;
    glGetTexLevelParameteriv(GL_TEXTURE_2D, level, GL_TEXTURE_WIDTH, &w);
    glGetTexLevelParameteriv(GL_TEXTURE_2D, level, GL_TEXTURE_HEIGHT, &h);
    glBindTexture(GL_TEXTURE_2D, was);
    if (w <= 0 || h <= 0) return Result(Err::NoGraphics, "the render target has no size");
    out.id = static_cast<GLuint>(name);
    out.target = GL_TEXTURE_2D;
    out.w = w;
    out.h = h;
    return 0;
}

Result blit(const Tex& src, int dw, int dh, int alpha_mode, bool flip)
{
    const bool core = core_profile(), rect = src.target != GL_TEXTURE_2D;
    const Program& p = program(core, rect);
    if (!p.id) return Result(Err::GraphicsFailed, "the copy shader does not compile: " + p.error);

    GLint vp[4], unit = 0;
    GLboolean mask[4];
    glGetIntegerv(GL_VIEWPORT, vp);
    glGetBooleanv(GL_COLOR_WRITEMASK, mask);
    glGetIntegerv(GL_ACTIVE_TEXTURE, &unit);
    const GLuint prog = bound(GL_CURRENT_PROGRAM), buf = bound(GL_ARRAY_BUFFER_BINDING);
    glActiveTexture(GL_TEXTURE0);
    const GLuint tex = bound(binding_of(src.target));
    GLuint vao_was = 0, vao = 0;
    GLint at_on = 0, at_size = 4, at_type = GL_FLOAT, at_norm = 0, at_stride = 0, at_buf = 0;
    GLvoid* at_ptr = nullptr;
    if (core)
    {
        vao_was = bound(GL_VERTEX_ARRAY_BINDING);
        glGenVertexArrays(1, &vao);
        glBindVertexArray(vao);
    }
    else
    {
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_ENABLED, &at_on);
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_SIZE, &at_size);
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_TYPE, &at_type);
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_NORMALIZED, &at_norm);
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_STRIDE, &at_stride);
        glGetVertexAttribiv(0, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING, &at_buf);
        glGetVertexAttribPointerv(0, GL_VERTEX_ATTRIB_ARRAY_POINTER, &at_ptr);
    }
    {
        const Toggle blend(GL_BLEND), depth(GL_DEPTH_TEST), cull(GL_CULL_FACE), scissor(GL_SCISSOR_TEST), stencil(GL_STENCIL_TEST);
        GLboolean alpha_test = GL_FALSE;
        if (!core)
        {
            alpha_test = glIsEnabled(GL_ALPHA_TEST);
            if (alpha_test) glDisable(GL_ALPHA_TEST);
        }
        glBindTexture(src.target, src.id);
        GLint min_f = 0, mag_f = 0, wrap_s = 0, wrap_t = 0;
        glGetTexParameteriv(src.target, GL_TEXTURE_MIN_FILTER, &min_f);
        glGetTexParameteriv(src.target, GL_TEXTURE_MAG_FILTER, &mag_f);
        glGetTexParameteriv(src.target, GL_TEXTURE_WRAP_S, &wrap_s);
        glGetTexParameteriv(src.target, GL_TEXTURE_WRAP_T, &wrap_t);
        const GLint f = (src.w == dw && src.h == dh) ? GL_NEAREST : GL_LINEAR;
        glTexParameteri(src.target, GL_TEXTURE_MIN_FILTER, f);
        glTexParameteri(src.target, GL_TEXTURE_MAG_FILTER, f);
        glTexParameteri(src.target, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
        glTexParameteri(src.target, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);

        glViewport(0, 0, dw, dh);
        glColorMask(GL_TRUE, GL_TRUE, GL_TRUE, GL_TRUE);
        glUseProgram(p.id);
        glUniform1i(p.t, 0);
        glUniform1i(p.mode, alpha_mode);
        const float sx = rect ? static_cast<float>(src.w) : 1.0f, sy = rect ? static_cast<float>(src.h) : 1.0f;
        glUniform4f(p.m, sx, flip ? -sy : sy, 0.0f, flip ? sy : 0.0f);

        static const float tri[6] = {-1, -1, 3, -1, -1, 3};
        GLuint vb = 0;
        glGenBuffers(1, &vb);
        glBindBuffer(GL_ARRAY_BUFFER, vb);
        glBufferData(GL_ARRAY_BUFFER, sizeof tri, tri, GL_STREAM_DRAW);
        glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, nullptr);
        glEnableVertexAttribArray(0);
        glDrawArrays(GL_TRIANGLES, 0, 3);
        glDisableVertexAttribArray(0);
        glBindBuffer(GL_ARRAY_BUFFER, 0);
        glDeleteBuffers(1, &vb);

        glTexParameteri(src.target, GL_TEXTURE_MIN_FILTER, min_f);
        glTexParameteri(src.target, GL_TEXTURE_MAG_FILTER, mag_f);
        glTexParameteri(src.target, GL_TEXTURE_WRAP_S, wrap_s);
        glTexParameteri(src.target, GL_TEXTURE_WRAP_T, wrap_t);
        if (alpha_test) glEnable(GL_ALPHA_TEST);
    }
    if (core)
    {
        glBindVertexArray(vao_was);
        glDeleteVertexArrays(1, &vao);
    }
    else
    {
        glBindBuffer(GL_ARRAY_BUFFER, static_cast<GLuint>(at_buf));
        glVertexAttribPointer(0, at_size, static_cast<GLenum>(at_type), static_cast<GLboolean>(at_norm), at_stride, at_ptr);
        if (at_on) glEnableVertexAttribArray(0);
    }
    glBindBuffer(GL_ARRAY_BUFFER, buf);
    glBindTexture(src.target, tex);
    glActiveTexture(static_cast<GLenum>(unit));
    glUseProgram(prog);
    glColorMask(mask[0], mask[1], mask[2], mask[3]);
    glViewport(vp[0], vp[1], vp[2], vp[3]);
    return 0;
}

Result upload(Tex& tex, int w, int h, const void* pixels, GLenum format, int pitch)
{
    const GLuint was = bound(GL_TEXTURE_BINDING_2D);
    const bool make = tex.id == 0 || tex.w != w || tex.h != h;
    if (tex.id == 0) glGenTextures(1, &tex.id);
    tex.target = GL_TEXTURE_2D;
    glBindTexture(GL_TEXTURE_2D, tex.id);
    {
        const PackState pack(true, pitch / 4);
        if (make)
        {
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
            glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
            glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, format, GL_UNSIGNED_BYTE, pixels);
            tex.w = w;
            tex.h = h;
        }
        else glTexSubImage2D(GL_TEXTURE_2D, 0, 0, 0, w, h, format, GL_UNSIGNED_BYTE, pixels);
    }
    glBindTexture(GL_TEXTURE_2D, was);
    return 0;
}

void read_rgba(int w, int h, void* pixels)
{
    const PackState pack(false, 0);
    glReadPixels(0, 0, w, h, GL_RGBA, GL_UNSIGNED_BYTE, pixels);
}

Result Canvas::ensure(int w, int h)
{
    if (fbo_ && w == w_ && h == h_) return 0;
    reset();
    const GLuint tex_was = bound(GL_TEXTURE_BINDING_2D);
    const SavedTarget saved;
    glGenTextures(1, &tex_);
    glBindTexture(GL_TEXTURE_2D, tex_);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
    {
        const PackState pack(true, 0);
        glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, w, h, 0, GL_RGBA, GL_UNSIGNED_BYTE, nullptr);
    }
    glGenFramebuffers(1, &fbo_);
    glBindFramebuffer(GL_FRAMEBUFFER, fbo_);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, tex_, 0);
    const GLenum status = glCheckFramebufferStatus(GL_FRAMEBUFFER);
    glBindTexture(GL_TEXTURE_2D, tex_was);
    if (status != GL_FRAMEBUFFER_COMPLETE)
    {
        reset();
        return Result(Err::GraphicsFailed, "the framebuffer is incomplete (" + std::to_string(status) + ")");
    }
    w_ = w;
    h_ = h;
    return 0;
}

void Canvas::reset()
{
    if (fbo_) glDeleteFramebuffers(1, &fbo_);
    if (tex_) glDeleteTextures(1, &tex_);
    fbo_ = tex_ = 0;
    w_ = h_ = 0;
}

SavedTarget::SavedTarget()
{
    glGetIntegerv(GL_DRAW_FRAMEBUFFER_BINDING, &draw_);
    glGetIntegerv(GL_READ_FRAMEBUFFER_BINDING, &read_);
    glGetIntegerv(GL_VIEWPORT, vp_);
}

SavedTarget::~SavedTarget()
{
    glBindFramebuffer(GL_DRAW_FRAMEBUFFER, static_cast<GLuint>(draw_));
    glBindFramebuffer(GL_READ_FRAMEBUFFER, static_cast<GLuint>(read_));
    glViewport(vp_[0], vp_[1], vp_[2], vp_[3]);
}

void delete_texture(Tex& t)
{
    if (t.id) glDeleteTextures(1, &t.id);
    t = {};
}
}  // namespace vs::gl
