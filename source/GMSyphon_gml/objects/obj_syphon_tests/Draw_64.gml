/// Autotest page
if (vs_ui_header("Autotest", started ? "" : "Click or press Enter to start")) { room_goto(rm_syphon_menu); exit; }
vs_ui_text(24, 64, "pass " + string(passes) + "   fail " + string(fails) + "   skip " + string(skips) + (finished ? "   done" : ""), fails == 0 ? VS_OK : VS_BAD);
var _n = array_length(lines);
var _first = max(0, _n - 30);
for (var _i = _first; _i < _n; _i++)
{
    var _l = lines[_i];
    vs_ui_text(24, 92 + (_i - _first) * 22, _l, string_pos("FAIL", _l) == 1 ? VS_BAD : (string_pos("PASS", _l) == 1 ? VS_TEXT : VS_DIM));
}
