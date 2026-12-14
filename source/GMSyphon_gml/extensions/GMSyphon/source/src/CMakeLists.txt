set(SRC_DIR ${CMAKE_CURRENT_LIST_DIR})

# =============================================================================
# Sources
#  - native/GMSyphon_native.cpp: the API (handles, checks, settings, callbacks)
#  - native/syphon_backend.mm: Syphon (third_party/Syphon), compiled in: no Syphon.framework is needed
#  - native/vs_gl.cpp: the one draw call that copies a picture, for any OpenGL context
# =============================================================================
set(TARGET_SRCS "${SRC_DIR}/native/GMSyphon_native.cpp")

if(NOT APPLE)
  message(FATAL_ERROR "GMSyphon is macOS only. On Windows use GMSpout.")
endif()
list(APPEND TARGET_SRCS "${SRC_DIR}/native/syphon_backend.mm" "${SRC_DIR}/native/vs_gl.cpp")
target_compile_definitions(${PROJECT_NAME} PRIVATE GL_SILENCE_DEPRECATION)
target_link_libraries(${PROJECT_NAME} PRIVATE "-framework Cocoa" "-framework OpenGL" "-framework IOSurface")

target_sources(${PROJECT_NAME} PRIVATE ${TARGET_SRCS})
target_include_directories(${PROJECT_NAME} PRIVATE "${SRC_DIR}" "${SRC_DIR}/native")
