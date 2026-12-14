/// The send page
if (vs_ui_header("Send the game's picture", "Open OBS, VDMX, Resolume... and pick the Syphon source \"GMSyphon demo\"")) { room_goto(rm_syphon_menu); exit; }
vs_ui_picture(24, 80, 896, 504, scene);
var _x = 944;
vs_ui_panel(_x, 80, 398, 504);
vs_ui_text(_x + 16, 92, sender > 0 ? "\"" + syphon_sender_get_name(sender) + "\"" : "no sender", VS_ACCENT);
if (sender > 0)
{
    vs_ui_text(_x + 16, 120, string(syphon_sender_get_width(sender)) + " x " + string(syphon_sender_get_height(sender)) + "   " +
               string_format(syphon_sender_get_fps(sender), 1, 1) + " frames per second");
    var _n = syphon_sender_get_receiver_count(sender);
    vs_ui_text(_x + 16, 144, string(syphon_sender_get_frame_count(sender)) + " frames   watching: " + (_n < 0 ? "unknown" : string(_n)));
    vs_ui_text(_x + 16, 168, syphon_get_graphics(), VS_DIM);
    if (vs_ui_button(_x + 16, 210, 366, 44, "See-through background: " + (see_through ? "on" : "off"), see_through)) see_through = !see_through;
    var _alpha = ["Keep", "Opaque", "Premultiply", "Unpremultiply"];
    if (vs_ui_button(_x + 16, 264, 366, 44, "Alpha: " + _alpha[alpha_mode]))
    {
        alpha_mode = (alpha_mode + 1) mod 4;
        syphon_sender_set_alpha(sender, alpha_mode);
    }
    if (vs_ui_button(_x + 16, 318, 366, 44, "Frame rate: " + (limit == 0 ? "every frame" : "at most " + string(limit))))
    {
        limit = limit == 0 ? 30 : (limit == 30 ? 10 : 0);
        syphon_sender_set_frame_rate(sender, limit);
    }
    if (vs_ui_button(_x + 16, 372, 366, 44, half ? "Size: 640 x 360" : "Size: as drawn", half))
    {
        half = !half;
        if (half) syphon_sender_set_size(sender, 640, 360); else syphon_sender_set_size(sender, 0, 0);
    }
}
vs_ui_log(24, 600, 1318, 150, lines);
