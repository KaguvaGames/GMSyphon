/// The receive page
if (vs_ui_header("Show another program", "Start a Syphon source in OBS, VDMX, Resolume... and pick it here")) { room_goto(rm_syphon_menu); exit; }
vs_ui_picture(24, 80, 896, 504, picture);
var _x = 944;
vs_ui_panel(_x, 80, 398, 504);
if (receiver > 0)
{
    var _on = syphon_receiver_is_connected(receiver);
    var _name = "waiting for a source", _id = syphon_receiver_get_source(receiver);
    if (_on) for (var _i = 0; _i < array_length(sources); _i++) if (sources[_i].id == _id) _name = sources[_i].name;
    vs_ui_text(_x + 16, 92, _name, _on ? VS_ACCENT : VS_DIM);
    if (_on) vs_ui_text(_x + 16, 118, string(syphon_receiver_get_width(receiver)) + " x " + string(syphon_receiver_get_height(receiver)) + " " +
                        vs_format_name(syphon_receiver_get_format(receiver)) + "   " + string_format(syphon_receiver_get_fps(receiver), 1, 1) + " fps");
    if (_on) vs_ui_text(_x + 16, 138, syphon_receiver_is_gpu(receiver) ? "shared on the GPU" : "through the CPU", VS_DIM);
}
vs_ui_text(_x + 16, 172, "Sources (" + string(array_length(sources)) + ")", VS_DIM);
for (var _i = 0; _i < min(7, array_length(sources)); _i++)
{
    var _s = sources[_i];
    var _label = (_s.name == "" ? "(no name)" : _s.name) + (_s.is_own ? "" : " - " + _s.app) + (_s.width > 0 ? "  " + string(_s.width) + "x" + string(_s.height) : "");
    if (vs_ui_button(_x + 16, 198 + _i * 50, 366, 42, _label, receiver > 0 && syphon_receiver_get_source(receiver) == _s.id)) syphon_receiver_set_source(receiver, _s.id);
}
vs_ui_log(24, 600, 1318, 150, lines);
