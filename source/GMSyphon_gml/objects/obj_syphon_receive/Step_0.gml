/// Receive every frame; our own source keeps moving
t += delta_time / 1000000;
if (own > 0)
{
    if (!surface_exists(scene)) scene = surface_create(960, 540);
    surface_set_target(scene);
    vs_draw_scene(960, 540, t, false);
    surface_reset_target();
    syphon_sender_send_surface(own, scene);
}
if (receiver > 0) picture = syphon_receiver_receive_surface(receiver, picture);
// The autotest's screenshot should show a picture: fall back to our own source
if (global.vs_tour && receiver > 0 && !syphon_receiver_is_connected(receiver) && t > 0.8) syphon_receiver_set_source(receiver, "GMSyphon demo (own)");
