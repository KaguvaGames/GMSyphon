/// GMSyphon demo: shows another program's picture. "Own" sources are this game's: the page makes one to have something to show.
lines = [];
picture = -1;
sources = [];
t = 0;
scene = -1;
own = syphon_sender_create("GMSyphon demo (own)", undefined);
receiver = syphon_receiver_create("", function(_e) { vs_log_push(lines, vs_receiver_event_text(_e)); });   // "": the first that is not ours
if (receiver < 0) vs_log_push(lines, "syphon_receiver_create: " + vs_error_name(receiver) + " " + syphon_last_error());
// Any change in the list: read it again
syphon_set_on_sources(function(_e) { refresh(); });
refresh = function()
{
    var _l = syphon_get_sources();
    sources = is_struct(_l) ? _l.sources : [];
};
refresh();
shown = "";
