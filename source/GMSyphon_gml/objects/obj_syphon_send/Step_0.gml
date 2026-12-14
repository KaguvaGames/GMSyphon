/// Draw the scene into a surface and send it. A game would send application_surface in Post Draw the same way.
t += delta_time / 1000000;
if (!surface_exists(scene)) scene = surface_create(1280, 720);
surface_set_target(scene);
vs_draw_scene(1280, 720, t, see_through);
surface_reset_target();
if (sender > 0) syphon_sender_send_surface(sender, scene);
