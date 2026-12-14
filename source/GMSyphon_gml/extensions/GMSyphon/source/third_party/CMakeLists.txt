cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party/Syphon: the official Syphon framework's sources, OpenGL part, unchanged (commit f4761677, 2026-09-21,
# simplified BSD licence, https://github.com/Syphon/Syphon-Framework). Compiled into our library: GameMaker does not package
# frameworks. GMSyphon_rename.h (ours) gives its classes other names, so another extension may bring its own Syphon.
# Left out: the Metal classes, and SyphonServer / SyphonClient / SyphonImage, the old names of the OpenGL classes.
# To update: copy the new files over them and change GMSYPHON_SYPHON_VERSION in syphon_backend.mm.
# =============================================================================
set(TP_DIR "${CMAKE_CURRENT_LIST_DIR}")
add_library(ext_third_party INTERFACE)
enable_language(C)
enable_language(OBJC)
set(SYPHON_DIR "${TP_DIR}/Syphon")  # its headers import <Syphon/...>
file(GLOB SYPHON_SRCS CONFIGURE_DEPENDS "${SYPHON_DIR}/*.m" "${SYPHON_DIR}/*.c")
if(NOT SYPHON_SRCS)
  message(FATAL_ERROR "[third_party] Syphon sources not found. Searched: ${SYPHON_DIR}/*.m")
endif()
add_library(tp_syphon OBJECT ${SYPHON_SRCS})
set_target_properties(tp_syphon PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden OBJC_VISIBILITY_PRESET hidden)
target_include_directories(tp_syphon PRIVATE "${SYPHON_DIR}" "${TP_DIR}")
target_compile_definitions(tp_syphon PRIVATE SYPHON_CORE_SHARE=1 GL_SILENCE_DEPRECATION)
target_compile_options(tp_syphon PRIVATE -w $<$<COMPILE_LANGUAGE:OBJC>:-fobjc-arc>
                       "SHELL:-include \"${TP_DIR}/GMSyphon_rename.h\"" "SHELL:-include \"${SYPHON_DIR}/Syphon_Prefix.pch\"")
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_syphon>)
target_include_directories(ext_third_party SYSTEM INTERFACE "${TP_DIR}" "${SYPHON_DIR}")
