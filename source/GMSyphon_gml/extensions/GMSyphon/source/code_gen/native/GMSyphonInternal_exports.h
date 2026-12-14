// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSyphon_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSyphon_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__syphon_get_version();
GMEXPORT double __EXT_NATIVE__syphon_is_supported();
GMEXPORT double __EXT_NATIVE__syphon_last_error_code();
GMEXPORT char* __EXT_NATIVE__syphon_last_error();
GMEXPORT char* __EXT_NATIVE__syphon_get_graphics();
GMEXPORT double __EXT_NATIVE__syphon_shutdown();
GMEXPORT double __EXT_NATIVE__syphon_get_sources(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__syphon_set_on_sources(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__syphon_sender_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__syphon_sender_destroy(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_exists(double sender);
GMEXPORT char* __EXT_NATIVE__syphon_sender_get_name(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_set_alpha(double sender, double mode);
GMEXPORT double __EXT_NATIVE__syphon_sender_set_format(double sender, double format);
GMEXPORT double __EXT_NATIVE__syphon_sender_set_size(double sender, double width, double height);
GMEXPORT double __EXT_NATIVE__syphon_sender_set_frame_rate(double sender, double fps);
GMEXPORT double __EXT_NATIVE__syphon_sender_get_width(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_get_height(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_get_frame_count(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_get_fps(double sender);
GMEXPORT double __EXT_NATIVE__syphon_sender_get_receiver_count(double sender);
GMEXPORT double __EXT_NATIVE__syphon_receiver_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__syphon_receiver_destroy(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_exists(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_set_source(double receiver, char* source);
GMEXPORT char* __EXT_NATIVE__syphon_receiver_get_source(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_is_connected(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_get_width(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_get_height(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_get_format(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_is_new_frame(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_get_frame_count(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_get_fps(double receiver);
GMEXPORT double __EXT_NATIVE__syphon_receiver_is_gpu(double receiver);
GMEXPORT double __EXT_NATIVE____syphon_set_graphics(double device, double context);
GMEXPORT double __EXT_NATIVE____syphon_sender_begin(double sender);
GMEXPORT double __EXT_NATIVE____syphon_sender_send_target(double sender);
GMEXPORT double __EXT_NATIVE____syphon_sender_send_pixels(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE____syphon_receiver_poll(double receiver);
GMEXPORT double __EXT_NATIVE____syphon_receiver_draw_target(double receiver);
GMEXPORT double __EXT_NATIVE____syphon_receiver_read_pixels(char* __arg_buffer, double __arg_buffer_length);

