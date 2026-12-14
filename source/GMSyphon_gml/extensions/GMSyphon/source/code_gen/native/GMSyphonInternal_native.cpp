// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMSyphonInternal_native.h"
#include "GMSyphonInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMSyphon_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMSyphon_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__syphon_get_version()
{
    static std::string __result;
    __result = syphon_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__syphon_is_supported()
{
    auto&& __result = syphon_is_supported();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_last_error_code()
{
    auto&& __result = syphon_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__syphon_last_error()
{
    static std::string __result;
    __result = syphon_last_error();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__syphon_get_graphics()
{
    static std::string __result;
    __result = syphon_get_graphics();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__syphon_shutdown()
{
    syphon_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__syphon_get_sources(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = syphon_get_sources();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct SyphonSourceList
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__syphon_set_on_sources(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = syphon_set_on_sources(callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = syphon_sender_create(name, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_destroy(double sender)
{
    auto&& __result = syphon_sender_destroy(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_exists(double sender)
{
    auto&& __result = syphon_sender_exists(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__syphon_sender_get_name(double sender)
{
    static std::string __result;
    __result = syphon_sender_get_name(static_cast<std::int32_t>(sender));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__syphon_sender_set_alpha(double sender, double mode)
{
    auto&& __result = syphon_sender_set_alpha(static_cast<std::int32_t>(sender), static_cast<std::int32_t>(mode));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_set_format(double sender, double format)
{
    auto&& __result = syphon_sender_set_format(static_cast<std::int32_t>(sender), static_cast<std::int32_t>(format));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_set_size(double sender, double width, double height)
{
    auto&& __result = syphon_sender_set_size(static_cast<std::int32_t>(sender), static_cast<std::int32_t>(width), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_set_frame_rate(double sender, double fps)
{
    auto&& __result = syphon_sender_set_frame_rate(static_cast<std::int32_t>(sender), static_cast<double>(fps));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_get_width(double sender)
{
    auto&& __result = syphon_sender_get_width(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_get_height(double sender)
{
    auto&& __result = syphon_sender_get_height(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_get_frame_count(double sender)
{
    auto&& __result = syphon_sender_get_frame_count(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_get_fps(double sender)
{
    auto&& __result = syphon_sender_get_fps(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_sender_get_receiver_count(double sender)
{
    auto&& __result = syphon_sender_get_receiver_count(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = syphon_receiver_create(source, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_destroy(double receiver)
{
    auto&& __result = syphon_receiver_destroy(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_exists(double receiver)
{
    auto&& __result = syphon_receiver_exists(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_set_source(double receiver, char* source)
{
    auto&& __result = syphon_receiver_set_source(static_cast<std::int32_t>(receiver), source);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__syphon_receiver_get_source(double receiver)
{
    static std::string __result;
    __result = syphon_receiver_get_source(static_cast<std::int32_t>(receiver));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_is_connected(double receiver)
{
    auto&& __result = syphon_receiver_is_connected(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_get_width(double receiver)
{
    auto&& __result = syphon_receiver_get_width(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_get_height(double receiver)
{
    auto&& __result = syphon_receiver_get_height(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_get_format(double receiver)
{
    auto&& __result = syphon_receiver_get_format(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_is_new_frame(double receiver)
{
    auto&& __result = syphon_receiver_is_new_frame(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_get_frame_count(double receiver)
{
    auto&& __result = syphon_receiver_get_frame_count(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_get_fps(double receiver)
{
    auto&& __result = syphon_receiver_get_fps(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__syphon_receiver_is_gpu(double receiver)
{
    auto&& __result = syphon_receiver_is_gpu(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_set_graphics(double device, double context)
{
    auto&& __result = __syphon_set_graphics(static_cast<double>(device), static_cast<double>(context));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_sender_begin(double sender)
{
    auto&& __result = __syphon_sender_begin(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_sender_send_target(double sender)
{
    auto&& __result = __syphon_sender_send_target(static_cast<std::int32_t>(sender));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_sender_send_pixels(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: sender, type: Int32
    std::int32_t sender = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = __syphon_sender_send_pixels(sender, buffer, width, height);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_receiver_poll(double receiver)
{
    auto&& __result = __syphon_receiver_poll(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_receiver_draw_target(double receiver)
{
    auto&& __result = __syphon_receiver_draw_target(static_cast<std::int32_t>(receiver));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____syphon_receiver_read_pixels(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: receiver, type: Int32
    std::int32_t receiver = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __syphon_receiver_read_pixels(receiver, buffer);
    return static_cast<double>(__result);
}

