// GMSyphon: pictures in and out. Senders and receivers themselves are made with syphon_sender_create / syphon_receiver_create.
// These four are GML because they work on surfaces: they make the surface the render target and GMSyphon takes it from there.

/// @func syphon_sender_send_surface(sender, surface)
/// @desc Sends a surface as the sender's next frame. Call it once per frame, for example in Post Draw with
/// application_surface. Above the frame rate limit it does nothing and returns Ok.
/// @param {Real} _sender
/// @param {Id.Surface} _surface
/// @returns {Real} SyphonError
function syphon_sender_send_surface(_sender, _surface)
{
    if (!syphon_available()) return SyphonError.Unsupported;
    if (!surface_exists(_surface)) return SyphonError.InvalidArgument;
    var _due = __syphon_sender_begin(_sender);
    if (_due <= 0) return _due;
    __syphon_graphics();
    surface_set_target(_surface);
    var _r = __syphon_sender_send_target(_sender);
    surface_reset_target();
    return _r;
}

/// @func syphon_sender_send_buffer(sender, buffer, width, height)
/// @desc Sends pixels from a buffer: width * height * 4 bytes, R G B A, the top row first (what buffer_get_surface
/// gives for a surface_rgba8unorm surface). syphon_sender_send_surface is much faster for surfaces.
/// @param {Real} _sender
/// @param {Id.Buffer} _buffer
/// @param {Real} _width
/// @param {Real} _height
/// @returns {Real} SyphonError
function syphon_sender_send_buffer(_sender, _buffer, _width, _height)
{
    if (!syphon_available()) return SyphonError.Unsupported;
    if (!buffer_exists(_buffer)) return SyphonError.InvalidArgument;
    var _due = __syphon_sender_begin(_sender);
    if (_due <= 0) return _due;
    __syphon_graphics();
    return __syphon_sender_send_pixels(_sender, _buffer, _width, _height);
}

/// @func syphon_receiver_receive_surface(receiver, surface)
/// @desc Draws the source's newest picture into a surface and returns it. Makes the surface when it does not exist (start
/// with -1) and makes it again when the picture's size changes, so always keep what it returns:
///     surf = syphon_receiver_receive_surface(receiver, surf);
///     if (surface_exists(surf)) draw_surface(surf, 0, 0);
/// While there is no picture the surface stays as it is. syphon_receiver_is_new_frame tells if this call brought a new one.
/// @param {Real} _receiver
/// @param {Id.Surface} _surface
/// @returns {Id.Surface}
function syphon_receiver_receive_surface(_receiver, _surface)
{
    if (!syphon_available()) return _surface;
    __syphon_graphics();
    var _new = __syphon_receiver_poll(_receiver);
    if (_new < 0) return _surface;
    var _w = syphon_receiver_get_width(_receiver), _h = syphon_receiver_get_height(_receiver);
    if (_w <= 0 || _h <= 0) return _surface;
    var _hdr = syphon_receiver_get_format(_receiver) == SyphonFormat.Rgba16Float && surface_format_is_supported(surface_rgba16float);
    var _format = _hdr ? surface_rgba16float : surface_rgba8unorm;
    var _exists = surface_exists(_surface);
    if (_exists && (surface_get_width(_surface) != _w || surface_get_height(_surface) != _h || surface_get_format(_surface) != _format))
    {
        surface_free(_surface);
        _exists = false;
    }
    if (!_exists) _surface = surface_create(_w, _h, _format);
    else if (_new == 0) return _surface;
    surface_set_target(_surface);
    __syphon_receiver_draw_target(_receiver);
    surface_reset_target();
    return _surface;
}

/// @func syphon_receiver_receive_buffer(receiver, buffer)
/// @desc Writes the source's newest picture into a buffer: width * height * 4 bytes, R G B A, the top row first. Slow:
/// the game waits for the graphics card; use it for analysing a picture, not for showing it.
/// Ask syphon_receiver_get_width / _height for the size first (0 while there is no picture).
/// @param {Real} _receiver
/// @param {Id.Buffer} _buffer
/// @returns {Real} 1 when a new picture was written, 0 when there is no newer one (nothing written), or a SyphonError (< 0)
function syphon_receiver_receive_buffer(_receiver, _buffer)
{
    if (!syphon_available()) return SyphonError.Unsupported;
    if (!buffer_exists(_buffer)) return SyphonError.InvalidArgument;
    __syphon_graphics();
    var _new = __syphon_receiver_poll(_receiver);
    if (_new <= 0) return _new;
    var _r = __syphon_receiver_read_pixels(_receiver, _buffer);
    if (_r < 0) return _r;
    buffer_set_used_size(_buffer, syphon_receiver_get_width(_receiver) * syphon_receiver_get_height(_receiver) * 4);
    return 1;
}

/// @func syphon_available()
/// @desc true on the platforms GMSyphon exists on. Elsewhere its functions do nothing.
/// @returns {Bool}
function syphon_available()
{
    static _yes = (os_type == os_macosx && os_browser == browser_not_a_browser);
    return _yes;
}

/// @ignore Gives GMSyphon the game's graphics device, once
function __syphon_graphics()
{
    static _done = false;
    if (_done) return;
    _done = true;   // Syphon uses the runner's current OpenGL context
}
