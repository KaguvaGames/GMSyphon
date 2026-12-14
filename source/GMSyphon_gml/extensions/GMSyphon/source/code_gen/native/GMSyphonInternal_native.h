// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class SyphonError : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        Unsupported = -3,
        NoGraphics = -4,
        NotConnected = -5,
        NoFrame = -6,
        GraphicsFailed = -7,
        RegisterFailed = -8,
        BufferTooSmall = -9,
        RuntimeMissing = -10
    };

    enum class SyphonAlpha : std::int32_t
    {
        Keep = 0,
        Opaque = 1,
        Premultiply = 2,
        Unpremultiply = 3
    };

    enum class SyphonFormat : std::int32_t
    {
        Bgra8 = 0,
        Rgba8 = 1,
        Rgba16Float = 2,
        Other = 3
    };

    enum class SyphonReceiverEventKind : std::int32_t
    {
        Connected = 0,
        Disconnected = 1,
        Changed = 2,
        Failed = 3
    };

    enum class SyphonSenderEventKind : std::int32_t
    {
        Started = 0,
        ReceiversChanged = 1,
        Failed = 2
    };

    enum class SyphonSourceEventKind : std::int32_t
    {
        Added = 0,
        Removed = 1,
        Changed = 2
    };

}


namespace gm_structs
{
    struct SyphonSource;
    struct SyphonSourceEvent;
    struct SyphonReceiverEvent;
    struct SyphonSenderEvent;
    struct SyphonSourceList;

    struct SyphonSource
    {
        std::string id;
        std::string name;
        std::string app;
        std::int32_t width;
        std::int32_t height;
        std::int32_t format;
        bool is_own;
    };

    struct SyphonSourceEvent
    {
        std::int32_t kind;
        std::string id;
        std::string name;
        std::string app;
        std::int32_t width;
        std::int32_t height;
        bool is_own;
    };

    struct SyphonReceiverEvent
    {
        std::int32_t receiver;
        std::int32_t kind;
        std::string id;
        std::string name;
        std::string app;
        std::int32_t width;
        std::int32_t height;
        std::int32_t format;
        std::int32_t error;
        std::string message;
    };

    struct SyphonSenderEvent
    {
        std::int32_t sender;
        std::int32_t kind;
        std::string name;
        std::int32_t receivers;
        std::int32_t error;
        std::string message;
    };

    struct SyphonSourceList
    {
        std::int32_t error;
        std::int32_t count;
        std::vector<gm_structs::SyphonSource> sources;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::SyphonSource>(gm::byteio::IByteWriter& _buf, const gm_structs::SyphonSource& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.app);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.is_own);
    }

    template<>
    inline gm_structs::SyphonSource readValue<gm_structs::SyphonSource>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SyphonSource obj;
        obj.id = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.app = gm::wire::codec::readValue<std::string>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.format = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.is_own = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SyphonSourceEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::SyphonSourceEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.app);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.is_own);
    }

    template<>
    inline gm_structs::SyphonSourceEvent readValue<gm_structs::SyphonSourceEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SyphonSourceEvent obj;
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.id = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.app = gm::wire::codec::readValue<std::string>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.is_own = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SyphonReceiverEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::SyphonReceiverEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.receiver);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.id);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.app);
        gm::wire::codec::writeValue(_buf, obj.width);
        gm::wire::codec::writeValue(_buf, obj.height);
        gm::wire::codec::writeValue(_buf, obj.format);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::SyphonReceiverEvent readValue<gm_structs::SyphonReceiverEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SyphonReceiverEvent obj;
        obj.receiver = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.id = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.app = gm::wire::codec::readValue<std::string>(_buf);
        obj.width = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.height = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.format = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SyphonSenderEvent>(gm::byteio::IByteWriter& _buf, const gm_structs::SyphonSenderEvent& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.sender);
        gm::wire::codec::writeValue(_buf, obj.kind);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.receivers);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.message);
    }

    template<>
    inline gm_structs::SyphonSenderEvent readValue<gm_structs::SyphonSenderEvent>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SyphonSenderEvent obj;
        obj.sender = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.kind = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.receivers = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.message = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::SyphonSourceList>(gm::byteio::IByteWriter& _buf, const gm_structs::SyphonSourceList& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.count);
        gm::wire::codec::writeValue(_buf, obj.sources);
    }

    template<>
    inline gm_structs::SyphonSourceList readValue<gm_structs::SyphonSourceList>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::SyphonSourceList obj;
        obj.error = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.count = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.sources = gm::wire::codec::readVector<gm_structs::SyphonSource>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::SyphonSource>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::SyphonSourceEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::SyphonReceiverEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::SyphonSenderEvent>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::SyphonSourceList>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

}

std::string syphon_get_version();
bool syphon_is_supported();
std::int32_t syphon_last_error_code();
std::string syphon_last_error();
std::string syphon_get_graphics();
void syphon_shutdown();
gm_structs::SyphonSourceList syphon_get_sources();
std::int32_t syphon_set_on_sources(const std::optional<gm::wire::GMFunction>& callback);
std::int32_t syphon_sender_create(std::string_view name, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t syphon_sender_destroy(std::int32_t sender);
bool syphon_sender_exists(std::int32_t sender);
std::string syphon_sender_get_name(std::int32_t sender);
std::int32_t syphon_sender_set_alpha(std::int32_t sender, std::int32_t mode);
std::int32_t syphon_sender_set_format(std::int32_t sender, std::int32_t format);
std::int32_t syphon_sender_set_size(std::int32_t sender, std::int32_t width, std::int32_t height);
std::int32_t syphon_sender_set_frame_rate(std::int32_t sender, double fps);
std::int32_t syphon_sender_get_width(std::int32_t sender);
std::int32_t syphon_sender_get_height(std::int32_t sender);
std::int32_t syphon_sender_get_frame_count(std::int32_t sender);
double syphon_sender_get_fps(std::int32_t sender);
std::int32_t syphon_sender_get_receiver_count(std::int32_t sender);
std::int32_t syphon_receiver_create(std::string_view source, const std::optional<gm::wire::GMFunction>& callback);
std::int32_t syphon_receiver_destroy(std::int32_t receiver);
bool syphon_receiver_exists(std::int32_t receiver);
std::int32_t syphon_receiver_set_source(std::int32_t receiver, std::string_view source);
std::string syphon_receiver_get_source(std::int32_t receiver);
bool syphon_receiver_is_connected(std::int32_t receiver);
std::int32_t syphon_receiver_get_width(std::int32_t receiver);
std::int32_t syphon_receiver_get_height(std::int32_t receiver);
std::int32_t syphon_receiver_get_format(std::int32_t receiver);
bool syphon_receiver_is_new_frame(std::int32_t receiver);
std::int32_t syphon_receiver_get_frame_count(std::int32_t receiver);
double syphon_receiver_get_fps(std::int32_t receiver);
bool syphon_receiver_is_gpu(std::int32_t receiver);
std::int32_t __syphon_set_graphics(double device, double context);
std::int32_t __syphon_sender_begin(std::int32_t sender);
std::int32_t __syphon_sender_send_target(std::int32_t sender);
std::int32_t __syphon_sender_send_pixels(std::int32_t sender, gm::wire::GMBuffer buffer, std::int32_t width, std::int32_t height);
std::int32_t __syphon_receiver_poll(std::int32_t receiver);
std::int32_t __syphon_receiver_draw_target(std::int32_t receiver);
std::int32_t __syphon_receiver_read_pixels(std::int32_t receiver, gm::wire::GMBuffer buffer);
