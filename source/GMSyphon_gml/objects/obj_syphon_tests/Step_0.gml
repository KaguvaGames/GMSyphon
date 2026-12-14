/// One step per frame; a step can wait some frames (delay) or for a condition (wait)
if (!started)
{
    if (!global.vs_autotest && !keyboard_check_pressed(vk_enter) && !mouse_check_button_pressed(mb_left)) exit;
    started = true;
    log("start " + date_datetime_string(date_current_datetime()));
    exit;
}
if (finished) exit;
if (is_method(tick)) tick();
if (is_method(wait_cond))
{
    var _ok = wait_cond();
    if (!_ok && current_time < wait_until) exit;
    var _then = wait_then;
    wait_cond = undefined;
    wait_then = undefined;
    _then(_ok);
    exit;
}
if (delay > 0) { delay--; exit; }
if (step_i < array_length(steps))
{
    var _s = steps[step_i];
    step_i++;
    _s();
    exit;
}

finished = true;
log("RESULT pass=" + string(passes) + " fail=" + string(fails) + " skip=" + string(skips));
log("done RESULT=" + (fails == 0 ? "PASS" : "FAIL (" + string(fails) + " failed)"));
var _f = file_text_open_write("gmsyphon_autotest_log.txt");
for (var _i = 0; _i < array_length(lines); _i++) { file_text_write_string(_f, lines[_i]); file_text_writeln(_f); }
file_text_close(_f);
if (global.vs_autotest) global.vs_tour = true;
