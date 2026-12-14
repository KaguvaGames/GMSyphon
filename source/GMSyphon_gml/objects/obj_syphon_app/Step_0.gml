/// The autotest's page tour: each page for two seconds, a screenshot, then the next; quits after the last
if (!global.vs_tour) exit;
if (tour_i < 0 || room != tour_rooms[tour_i])
{
    if (tour_i < 0) { tour_i = 0; room_goto(tour_rooms[0]); }
    tour_frames = 0;
    exit;
}
tour_frames++;
if (tour_frames == 120) screen_save("gmsyphon_autotest_" + room_get_name(room) + ".png");
if (tour_frames > 125)
{
    tour_i++;
    tour_frames = 0;
    if (tour_i < array_length(tour_rooms)) { room_goto(tour_rooms[tour_i]); exit; }
    global.vs_tour = false;
    var _f = file_text_open_append("gmsyphon_autotest_log.txt");
    file_text_write_string(_f, "tour done");
    file_text_writeln(_f);
    file_text_close(_f);
    game_end();
}
