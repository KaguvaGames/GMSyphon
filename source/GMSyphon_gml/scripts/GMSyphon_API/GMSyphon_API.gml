// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum SyphonError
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
}

enum SyphonAlpha
{
    Keep = 0,
    Opaque = 1,
    Premultiply = 2,
    Unpremultiply = 3
}

enum SyphonFormat
{
    Bgra8 = 0,
    Rgba8 = 1,
    Rgba16Float = 2,
    Other = 3
}

enum SyphonReceiverEventKind
{
    Connected = 0,
    Disconnected = 1,
    Changed = 2,
    Failed = 3
}

enum SyphonSenderEventKind
{
    Started = 0,
    ReceiversChanged = 1,
    Failed = 2
}

enum SyphonSourceEventKind
{
    Added = 0,
    Removed = 1,
    Changed = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.SyphonSource}
 */
function SyphonSource() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 226284649;

    self.id = undefined;
    self.name = undefined;
    self.app = undefined;
    self.width = undefined;
    self.height = undefined;
    self.format = undefined;
    self.is_own = undefined;

}

/**
 * @returns {Struct.SyphonSourceEvent}
 */
function SyphonSourceEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 854715043;

    self.kind = undefined;
    self.id = undefined;
    self.name = undefined;
    self.app = undefined;
    self.width = undefined;
    self.height = undefined;
    self.is_own = undefined;

}

/**
 * @returns {Struct.SyphonReceiverEvent}
 */
function SyphonReceiverEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 300551027;

    self.receiver = undefined;
    self.kind = undefined;
    self.id = undefined;
    self.name = undefined;
    self.app = undefined;
    self.width = undefined;
    self.height = undefined;
    self.format = undefined;
    self.error = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.SyphonSenderEvent}
 */
function SyphonSenderEvent() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 734766831;

    self.sender = undefined;
    self.kind = undefined;
    self.name = undefined;
    self.receivers = undefined;
    self.error = undefined;
    self.message = undefined;

}

/**
 * @returns {Struct.SyphonSourceList}
 */
function SyphonSourceList() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 936148757;

    self.error = undefined;
    self.count = undefined;
    self.sources = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __SyphonSource_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SyphonSource} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SyphonSource_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: id, type: String
        if (!is_string(self.id)) show_error($"{_where} :: self.id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.id));
        buffer_write(_buffer, buffer_string, self.id);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: app, type: String
        if (!is_string(self.app)) show_error($"{_where} :: self.app expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.app));
        buffer_write(_buffer, buffer_string, self.app);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: format, type: Int32
        if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
        buffer_write(_buffer, buffer_s32, self.format);

        // field: is_own, type: Bool
        if (!is_bool(self.is_own)) show_error($"{_where} :: self.is_own expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_own);

    }
}

/**
 * @func __SyphonSource_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SyphonSource}
 * @ignore
 */
function __SyphonSource_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SyphonSource();
    with (_inst)
    {
        // field: id, type: String
        buffer_read(_buffer, buffer_u32);
        self.id = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: app, type: String
        buffer_read(_buffer, buffer_u32);
        self.app = buffer_read(_buffer, buffer_string);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: format, type: Int32
        self.format = buffer_read(_buffer, buffer_s32);

        // field: is_own, type: Bool
        self.is_own = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __SyphonSourceEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SyphonSourceEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SyphonSourceEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: id, type: String
        if (!is_string(self.id)) show_error($"{_where} :: self.id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.id));
        buffer_write(_buffer, buffer_string, self.id);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: app, type: String
        if (!is_string(self.app)) show_error($"{_where} :: self.app expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.app));
        buffer_write(_buffer, buffer_string, self.app);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: is_own, type: Bool
        if (!is_bool(self.is_own)) show_error($"{_where} :: self.is_own expected bool", true);
        buffer_write(_buffer, buffer_bool, self.is_own);

    }
}

/**
 * @func __SyphonSourceEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SyphonSourceEvent}
 * @ignore
 */
function __SyphonSourceEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SyphonSourceEvent();
    with (_inst)
    {
        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: id, type: String
        buffer_read(_buffer, buffer_u32);
        self.id = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: app, type: String
        buffer_read(_buffer, buffer_u32);
        self.app = buffer_read(_buffer, buffer_string);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: is_own, type: Bool
        self.is_own = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __SyphonReceiverEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SyphonReceiverEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SyphonReceiverEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: receiver, type: Int32
        if (!is_numeric(self.receiver)) show_error($"{_where} :: self.receiver expected number", true);
        buffer_write(_buffer, buffer_s32, self.receiver);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: id, type: String
        if (!is_string(self.id)) show_error($"{_where} :: self.id expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.id));
        buffer_write(_buffer, buffer_string, self.id);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: app, type: String
        if (!is_string(self.app)) show_error($"{_where} :: self.app expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.app));
        buffer_write(_buffer, buffer_string, self.app);

        // field: width, type: Int32
        if (!is_numeric(self.width)) show_error($"{_where} :: self.width expected number", true);
        buffer_write(_buffer, buffer_s32, self.width);

        // field: height, type: Int32
        if (!is_numeric(self.height)) show_error($"{_where} :: self.height expected number", true);
        buffer_write(_buffer, buffer_s32, self.height);

        // field: format, type: Int32
        if (!is_numeric(self.format)) show_error($"{_where} :: self.format expected number", true);
        buffer_write(_buffer, buffer_s32, self.format);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __SyphonReceiverEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SyphonReceiverEvent}
 * @ignore
 */
function __SyphonReceiverEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SyphonReceiverEvent();
    with (_inst)
    {
        // field: receiver, type: Int32
        self.receiver = buffer_read(_buffer, buffer_s32);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: id, type: String
        buffer_read(_buffer, buffer_u32);
        self.id = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: app, type: String
        buffer_read(_buffer, buffer_u32);
        self.app = buffer_read(_buffer, buffer_string);

        // field: width, type: Int32
        self.width = buffer_read(_buffer, buffer_s32);

        // field: height, type: Int32
        self.height = buffer_read(_buffer, buffer_s32);

        // field: format, type: Int32
        self.format = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __SyphonSenderEvent_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SyphonSenderEvent} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SyphonSenderEvent_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: sender, type: Int32
        if (!is_numeric(self.sender)) show_error($"{_where} :: self.sender expected number", true);
        buffer_write(_buffer, buffer_s32, self.sender);

        // field: kind, type: Int32
        if (!is_numeric(self.kind)) show_error($"{_where} :: self.kind expected number", true);
        buffer_write(_buffer, buffer_s32, self.kind);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.name));
        buffer_write(_buffer, buffer_string, self.name);

        // field: receivers, type: Int32
        if (!is_numeric(self.receivers)) show_error($"{_where} :: self.receivers expected number", true);
        buffer_write(_buffer, buffer_s32, self.receivers);

        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: message, type: String
        if (!is_string(self.message)) show_error($"{_where} :: self.message expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.message));
        buffer_write(_buffer, buffer_string, self.message);

    }
}

/**
 * @func __SyphonSenderEvent_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SyphonSenderEvent}
 * @ignore
 */
function __SyphonSenderEvent_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SyphonSenderEvent();
    with (_inst)
    {
        // field: sender, type: Int32
        self.sender = buffer_read(_buffer, buffer_s32);

        // field: kind, type: Int32
        self.kind = buffer_read(_buffer, buffer_s32);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: receivers, type: Int32
        self.receivers = buffer_read(_buffer, buffer_s32);

        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: message, type: String
        buffer_read(_buffer, buffer_u32);
        self.message = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __SyphonSourceList_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.SyphonSourceList} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __SyphonSourceList_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: error, type: Int32
        if (!is_numeric(self.error)) show_error($"{_where} :: self.error expected number", true);
        buffer_write(_buffer, buffer_s32, self.error);

        // field: count, type: Int32
        if (!is_numeric(self.count)) show_error($"{_where} :: self.count expected number", true);
        buffer_write(_buffer, buffer_s32, self.count);

        // field: sources, type: struct SyphonSource[]
        if (!is_array(self.sources)) show_error($"{_where} :: self.sources expected array", true);
        var __length__ = array_length(self.sources);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.sources[_i].__uid != 226284649) show_error($"{_where} :: self.sources[_i] expected SyphonSource", true);
            __SyphonSource_encode(self.sources[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __SyphonSourceList_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.SyphonSourceList}
 * @ignore
 */
function __SyphonSourceList_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new SyphonSourceList();
    with (_inst)
    {
        // field: error, type: Int32
        self.error = buffer_read(_buffer, buffer_s32);

        // field: count, type: Int32
        self.count = buffer_read(_buffer, buffer_s32);

        // field: sources, type: struct SyphonSource[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.sources = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.sources[_i] = __SyphonSource_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function syphon_get_version (no wrapper is required)


// Skipping function syphon_is_supported (no wrapper is required)


// Skipping function syphon_last_error_code (no wrapper is required)


// Skipping function syphon_last_error (no wrapper is required)


// Skipping function syphon_get_graphics (no wrapper is required)


// Skipping function syphon_shutdown (no wrapper is required)


/**
 * @returns {Struct.SyphonSourceList}
 */
function syphon_get_sources()
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __syphon_get_sources(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = __SyphonSourceList_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Function} _callback
 * @returns {Real}
 */
function syphon_set_on_sources(_callback)
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSyphon_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __syphon_set_on_sources(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {String} _name
 * @param {Function} _callback
 * @returns {Real}
 */
function syphon_sender_create(_name, _callback)
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSyphon_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __syphon_sender_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function syphon_sender_destroy (no wrapper is required)


// Skipping function syphon_sender_exists (no wrapper is required)


// Skipping function syphon_sender_get_name (no wrapper is required)


// Skipping function syphon_sender_set_alpha (no wrapper is required)


// Skipping function syphon_sender_set_format (no wrapper is required)


// Skipping function syphon_sender_set_size (no wrapper is required)


// Skipping function syphon_sender_set_frame_rate (no wrapper is required)


// Skipping function syphon_sender_get_width (no wrapper is required)


// Skipping function syphon_sender_get_height (no wrapper is required)


// Skipping function syphon_sender_get_frame_count (no wrapper is required)


// Skipping function syphon_sender_get_fps (no wrapper is required)


// Skipping function syphon_sender_get_receiver_count (no wrapper is required)


/**
 * @param {String} _source
 * @param {Function} _callback
 * @returns {Real}
 */
function syphon_receiver_create(_source, _callback)
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMSyphon_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __syphon_receiver_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function syphon_receiver_destroy (no wrapper is required)


// Skipping function syphon_receiver_exists (no wrapper is required)


// Skipping function syphon_receiver_set_source (no wrapper is required)


// Skipping function syphon_receiver_get_source (no wrapper is required)


// Skipping function syphon_receiver_is_connected (no wrapper is required)


// Skipping function syphon_receiver_get_width (no wrapper is required)


// Skipping function syphon_receiver_get_height (no wrapper is required)


// Skipping function syphon_receiver_get_format (no wrapper is required)


// Skipping function syphon_receiver_is_new_frame (no wrapper is required)


// Skipping function syphon_receiver_get_frame_count (no wrapper is required)


// Skipping function syphon_receiver_get_fps (no wrapper is required)


// Skipping function syphon_receiver_is_gpu (no wrapper is required)


// Skipping function __syphon_set_graphics (no wrapper is required)


// Skipping function __syphon_sender_begin (no wrapper is required)


// Skipping function __syphon_sender_send_target (no wrapper is required)


/**
 * @param {Real} _sender
 * @param {Id.Buffer} _buffer
 * @param {Real} _width
 * @param {Real} _height
 * @returns {Real}
 */
function __syphon_sender_send_pixels(_sender, _buffer, _width, _height)
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _sender, type: Int32
    if (!is_numeric(_sender)) show_error($"{_GMFUNCTION_} :: _sender expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _sender);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMSyphon_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    var __return_value__ = ____syphon_sender_send_pixels(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __syphon_receiver_poll (no wrapper is required)


// Skipping function __syphon_receiver_draw_target (no wrapper is required)


/**
 * @param {Real} _receiver
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __syphon_receiver_read_pixels(_receiver, _buffer)
{
    var __available__ = __GMSyphon_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _receiver, type: Int32
    if (!is_numeric(_receiver)) show_error($"{_GMFUNCTION_} :: _receiver expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _receiver);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMSyphon_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____syphon_receiver_read_pixels(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMSyphon_get_decoders()
{
    static __decoders__ = [
        __SyphonSource_decode,
        __SyphonSourceEvent_decode,
        __SyphonReceiverEvent_decode,
        __SyphonSenderEvent_decode,
        __SyphonSourceList_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMSyphon_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMSyphon_invocation_handler, __GMSyphon_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMSyphon_is_available()
{
    static __available__ = extension_exists("GMSyphon");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export SyphonError, SyphonAlpha, SyphonFormat, SyphonReceiverEventKind, SyphonSenderEventKind, SyphonSourceEventKind, SyphonSource, SyphonSourceEvent, SyphonReceiverEvent, SyphonSenderEvent, SyphonSourceList, syphon_get_sources, syphon_set_on_sources, syphon_sender_create, syphon_receiver_create, __syphon_sender_send_pixels, __syphon_receiver_read_pixels
