{
  "$GMExtension": "",
  "%Name": "GMSyphon",
  "androidactivityinject": null,
  "androidclassname": "GMSyphon",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMSyphon",
  "copyToTargets": -1,
  "description": "Live video to and from other programs on the same Mac (OBS, VDMX, Resolume) with Syphon",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 2,
      "filename": "GMSyphon.ext",
      "final": "syphon_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__syphon_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_is_supported",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_is_supported",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_is_supported",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__syphon_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_get_graphics",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__syphon_get_graphics",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_get_graphics",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_get_sources",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_get_sources",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__syphon_get_sources",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_set_on_sources",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_set_on_sources",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__syphon_set_on_sources",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_sender_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__syphon_sender_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_name",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {String}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_name",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_name",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_set_alpha",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} sender\n@param {Real} mode\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_set_alpha",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_set_alpha",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_set_format",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} sender\n@param {Real} format\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_set_format",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_set_format",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_set_size",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} sender\n@param {Real} width\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_set_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_set_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_set_frame_rate",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} sender\n@param {Real} fps\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_set_frame_rate",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_set_frame_rate",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_frame_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_frame_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_frame_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_fps",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_fps",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_fps",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_sender_get_receiver_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_sender_get_receiver_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_sender_get_receiver_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_receiver_create",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_create",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__syphon_receiver_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_exists",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_set_source",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} receiver\n@param {String} source\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_set_source",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_set_source",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_source",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {String}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_source",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_source",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_is_connected",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_is_connected",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_is_connected",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_width",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_width",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_width",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_height",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_height",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_height",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_format",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_format",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_format",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_is_new_frame",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_is_new_frame",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_is_new_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_frame_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_frame_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_frame_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_get_fps",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_get_fps",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_get_fps",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "syphon_receiver_is_gpu",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE__syphon_receiver_is_gpu",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "syphon_receiver_is_gpu",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_set_graphics",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} device\n@param {Real} context\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_set_graphics",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__syphon_set_graphics",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_sender_begin",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_sender_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__syphon_sender_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_sender_send_target",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} sender\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_sender_send_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__syphon_sender_send_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____syphon_sender_send_pixels",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_sender_send_pixels",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____syphon_sender_send_pixels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_receiver_poll",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_receiver_poll",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__syphon_receiver_poll",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__syphon_receiver_draw_target",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} receiver\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_receiver_draw_target",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__syphon_receiver_draw_target",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____syphon_receiver_read_pixels",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE____syphon_receiver_read_pixels",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____syphon_receiver_read_pixels",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSyphon_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSyphon_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSyphon_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMSyphon_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMSyphon_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMSyphon_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "libGMSyphon.dylib",
          "name": "libGMSyphon.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [],
  "license": "MIT",
  "maccompilerflags": "",
  "maclinkerflags": "",
  "macsourcedir": "",
  "name": "GMSyphon",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMSyphon",
    "path": "folders/GMSyphon.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": 2,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}