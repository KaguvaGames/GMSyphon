if (receiver > 0) syphon_receiver_destroy(receiver);
if (own > 0) syphon_sender_destroy(own);
syphon_set_on_sources(undefined);
if (surface_exists(picture)) surface_free(picture);
if (surface_exists(scene)) surface_free(scene);
