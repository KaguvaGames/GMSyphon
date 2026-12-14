// GMSyphon demo: a tiny immediate-mode UI, the animated scene it sends, a test pattern, and names for the enums.

#macro VS_BG        make_colour_rgb(24, 27, 33)
#macro VS_PANEL     make_colour_rgb(36, 40, 49)
#macro VS_BUTTON    make_colour_rgb(52, 58, 72)
#macro VS_HOVER     make_colour_rgb(72, 96, 140)
#macro VS_ON        make_colour_rgb(60, 120, 90)
#macro VS_TEXT      make_colour_rgb(226, 230, 238)
#macro VS_DIM       make_colour_rgb(140, 148, 162)
#macro VS_OK        make_colour_rgb(110, 210, 140)
#macro VS_BAD       make_colour_rgb(240, 110, 100)
#macro VS_ACCENT    make_colour_rgb(250, 200, 90)

/// @desc Draws a button; true on the frame it is clicked (call from Draw GUI). _on draws it highlighted.
function vs_ui_button(_x, _y, _w, _h, _label, _on = false)
{
    var _hover = point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
    draw_set_colour(_hover ? VS_HOVER : (_on ? VS_ON : VS_BUTTON));
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 8, 8, false);
    draw_set_colour(VS_TEXT);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_x + _w / 2, _y + _h / 2, _label);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    return _hover && mouse_check_button_pressed(mb_left);
}

function vs_ui_panel(_x, _y, _w, _h)
{
    draw_set_colour(VS_PANEL);
    draw_roundrect_ext(_x, _y, _x + _w, _y + _h, 10, 10, false);
}

function vs_ui_text(_x, _y, _text, _colour = VS_TEXT)
{
    draw_set_colour(_colour);
    draw_text(_x, _y, _text);
}

/// @desc The page's background, title and Back button; true when Back (or Escape) was pressed
function vs_ui_header(_title, _hint)
{
    draw_set_colour(VS_BG);
    draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
    vs_ui_text(24, 20, _title, VS_ACCENT);
    vs_ui_text(24, 42, _hint, VS_DIM);
    return vs_ui_button(display_get_gui_width() - 124, 16, 100, 32, "Back") || keyboard_check_pressed(vk_escape);
}

/// @desc The last lines of an array of strings in a panel
function vs_ui_log(_x, _y, _w, _h, _lines)
{
    vs_ui_panel(_x, _y, _w, _h);
    var _n = array_length(_lines);
    var _first = max(0, _n - floor((_h - 16) / 20));
    for (var _i = _first; _i < _n; _i++) vs_ui_text(_x + 10, _y + 8 + (_i - _first) * 20, _lines[_i], VS_DIM);
}

function vs_log_push(_lines, _text)
{
    array_push(_lines, _text);
    if (array_length(_lines) > 200) array_delete(_lines, 0, 1);
    show_debug_message("GMSyphon demo: " + _text);
}

/// @desc Draws a surface inside a rectangle, keeping its shape, over a checkerboard that shows see-through parts
function vs_ui_picture(_x, _y, _w, _h, _surface)
{
    draw_set_colour(c_black);
    draw_rectangle(_x, _y, _x + _w - 1, _y + _h - 1, false);
    if (!surface_exists(_surface)) return;
    var _sw = surface_get_width(_surface), _sh = surface_get_height(_surface);
    var _s = min(_w / _sw, _h / _sh);
    var _px = _x + (_w - _sw * _s) / 2, _py = _y + (_h - _sh * _s) / 2;
    draw_set_colour(make_colour_rgb(70, 70, 78));
    for (var _cy = 0; _cy < _sh * _s; _cy += 16)
        for (var _cx = ((_cy div 16) mod 2) * 16; _cx < _sw * _s; _cx += 32)
            draw_rectangle(_px + _cx, _py + _cy, min(_px + _cx + 15, _px + _sw * _s - 1), min(_py + _cy + 15, _py + _sh * _s - 1), false);
    draw_surface_ext(_surface, _px, _py, _s, _s, 0, c_white, 1);
}

/// @desc The animated scene the demo sends, drawn into the current target (_w x _h). _clear: see-through background.
function vs_draw_scene(_w, _h, _t, _clear)
{
    draw_clear_alpha(make_colour_rgb(18, 20, 40), _clear ? 0 : 1);
    var _r = min(_w, _h);
    // colour and alpha blend separately, so see-through pictures keep the right alpha
    gpu_set_blendmode_ext_sepalpha(bm_src_alpha, bm_inv_src_alpha, bm_one, bm_inv_src_alpha);
    draw_set_circle_precision(48);
    for (var _i = 0; _i < 14; _i++)
    {
        var _a = _t * 40 + _i * 360 / 14;
        var _d = _r * (0.30 + 0.08 * sin(_t * 2 + _i));
        draw_set_colour(make_colour_hsv((_i * 18 + _t * 20) mod 256, 190, 255));
        draw_circle(_w / 2 + lengthdir_x(_d, _a), _h / 2 + lengthdir_y(_d, _a), _r * 0.06, false);
    }
    draw_set_colour(c_white);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text_transformed(_w / 2, _h / 2, "GMSyphon", _r / 160, _r / 160, 4 * sin(_t * 2));
    draw_text_transformed(_w / 2, _h * 0.9, "frame time " + string_format(_t, 1, 2) + " s", _r / 480, _r / 480, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_circle_precision(24);
    gpu_set_blendmode(bm_normal);
}

/// @desc The test picture: four quarters with exact colours and alphas, so a flip or swapped channels show
///   top left 250,10,20 a255 - top right 30,240,40 a200 - bottom left 50,60,230 a128 - bottom right 200,180,160 a64
function vs_draw_pattern(_w, _h)
{
    draw_clear_alpha(c_black, 0);
    gpu_set_blendenable(false);
    var _q = vs_pattern();
    for (var _i = 0; _i < 4; _i++)
    {
        var _c = _q[_i];
        draw_set_colour(make_colour_rgb(_c[0], _c[1], _c[2]));
        draw_set_alpha(_c[3] / 255);
        var _x = (_i mod 2) * _w / 2, _y = (_i div 2) * _h / 2;
        draw_rectangle(_x, _y, _x + _w / 2 - 1, _y + _h / 2 - 1, false);
    }
    draw_set_alpha(1);
    gpu_set_blendenable(true);
}

function vs_pattern() { return [[250, 10, 20, 255], [30, 240, 40, 200], [50, 60, 230, 128], [200, 180, 160, 64]]; }

/// @desc The four quarter-centre pixels of a surface, as [r, g, b, a] each
function vs_read_quarters(_surface)
{
    var _w = surface_get_width(_surface), _h = surface_get_height(_surface);
    var _out = [];
    for (var _i = 0; _i < 4; _i++)
    {
        var _p = surface_getpixel_ext(_surface, _w * (0.25 + 0.5 * (_i mod 2)), _h * (0.25 + 0.5 * (_i div 2)));
        // surface_getpixel_ext: 0xAABBGGRR
        array_push(_out, [_p & 255, (_p >> 8) & 255, (_p >> 16) & 255, (_p >> 24) & 255]);
    }
    return _out;
}

/// @desc The biggest difference between two lists of [r, g, b, a]
function vs_quarters_diff(_a, _b)
{
    var _d = 0;
    for (var _i = 0; _i < 4; _i++)
        for (var _c = 0; _c < 4; _c++) _d = max(_d, abs(_a[_i][_c] - _b[_i][_c]));
    return _d;
}

function vs_error_name(_e)
{
    if (is_undefined(_e)) return "undefined";
    if (_e >= 0) return "Ok";
    static _names = ["Ok", "InvalidHandle", "InvalidArgument", "Unsupported", "NoGraphics", "NotConnected", "NoFrame",
                     "GraphicsFailed", "RegisterFailed", "BufferTooSmall", "RuntimeMissing"];
    return -_e < array_length(_names) ? _names[-_e] : "Error " + string(_e);
}

function vs_receiver_event_text(_e)
{
    static _k = ["Connected", "Disconnected", "Changed", "Failed"];
    return _k[_e.kind] + "  \"" + _e.name + "\"" + (_e.app == "" ? "" : " of " + _e.app) + "  " + string(_e.width) + "x" + string(_e.height) +
           (_e.error < 0 ? "  " + vs_error_name(_e.error) + ": " + _e.message : "");
}

function vs_sender_event_text(_e)
{
    static _k = ["Started", "ReceiversChanged", "Failed", "Tally"];
    return _k[_e.kind] + "  \"" + _e.name + "\"  receivers " + string(_e.receivers) +
           (_e.error < 0 ? "  " + vs_error_name(_e.error) + ": " + _e.message : "");
}

function vs_format_name(_f)
{
    static _k = ["Bgra8", "Rgba8", "Rgba16Float", "Other"];
    return (_f >= 0 && _f < 4) ? _k[_f] : string(_f);
}
