/// GMSyphon demo: app controller (persistent, created once in the menu room)
if (instance_number(object_index) > 1) { instance_destroy(); exit; }
// Autotest: environment variable GMSYPHON_AUTOTEST=1, or the command-line flag -autotest (macOS: `open` passes no
// environment). Runs the test room, then visits every page for a screenshot and quits.
// GMSYPHON_REF=1 / -ref: the reference programs of tools/ref are running beside the game (other processes, no GameMaker).
global.vs_autotest = environment_get_variable("GMSYPHON_AUTOTEST") == "1";
global.vs_ref = environment_get_variable("GMSYPHON_REF") == "1";
for (var _i = 1; _i < parameter_count() + 1; _i++)
{
    if (parameter_string(_i) == "-autotest") global.vs_autotest = true;
    if (parameter_string(_i) == "-ref") global.vs_ref = true;
}
global.vs_tour = false;
tour_rooms = [rm_syphon_menu, rm_syphon_send, rm_syphon_receive];
tour_i = -1;
tour_frames = 0;

// Log GML errors instead of a dialog that would hang an autotest
exception_unhandled_handler(function(_e)
{
    var _text = is_struct(_e) && variable_struct_exists(_e, "longMessage") ? string(_e.longMessage) + "\n" + string(_e.stacktrace) : string(_e);
    var _f = file_text_open_append("gmsyphon_autotest_crash.txt");
    file_text_write_string(_f, _text);
    file_text_close(_f);
    show_debug_message("GMSYPHON CRASH: " + _text);
    return 0;
});

display_set_gui_size(1366, 768);
game_set_speed(60, gamespeed_fps);
show_debug_message("GMSyphon demo: " + (syphon_available() ? string(syphon_get_version()) : "not available here") + (global.vs_autotest ? " (autotest)" : ""));
if (global.vs_autotest) room_goto(rm_syphon_tests);
