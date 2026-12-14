/// Menu
draw_set_colour(VS_BG);
draw_rectangle(0, 0, display_get_gui_width(), display_get_gui_height(), false);
vs_ui_text(60, 50, "GMSyphon demo", VS_ACCENT);
vs_ui_text(60, 76, version, VS_DIM);
if (vs_ui_button(60, 150, 360, 60, "Send the game's picture")) room_goto(rm_syphon_send);
vs_ui_text(450, 170, "An animated scene as a Syphon source: look at it in OBS, VDMX, Resolume...", VS_DIM);
if (vs_ui_button(60, 230, 360, 60, "Show another program")) room_goto(rm_syphon_receive);
vs_ui_text(450, 250, "Pick a source from the list and see it live in the game", VS_DIM);
if (vs_ui_button(60, 310, 360, 60, "Autotest")) room_goto(rm_syphon_tests);
vs_ui_text(450, 330, "Sends to itself and checks every function", VS_DIM);
