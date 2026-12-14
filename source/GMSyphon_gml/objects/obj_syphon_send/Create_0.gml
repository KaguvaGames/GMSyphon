/// GMSyphon demo: sends an animated scene
lines = [];
t = 0;
scene = -1;
see_through = false;
alpha_mode = SyphonAlpha.Keep;
limit = 0;
half = false;
sender = syphon_sender_create("GMSyphon demo", function(_e) { vs_log_push(lines, vs_sender_event_text(_e)); });
if (sender < 0) vs_log_push(lines, "syphon_sender_create: " + vs_error_name(sender) + " " + syphon_last_error());
