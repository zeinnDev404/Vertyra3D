# SPDX-FileCopyrightText: 2026 Vertyra3D Contributors
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Android must use the NDK toolchain. Never inherit desktop Linux libraries.
if(NOT CMAKE_SYSTEM_NAME STREQUAL "Android")
  message(FATAL_ERROR "platform_android.cmake requires the Android NDK toolchain.")
endif()

if(NOT CMAKE_ANDROID_NDK AND NOT ANDROID_NDK)
  message(FATAL_ERROR "Android NDK path is not set. Configure with the Android NDK CMake toolchain file.")
endif()

if(NOT CMAKE_ANDROID_ARCH_ABI)
  message(FATAL_ERROR "CMAKE_ANDROID_ARCH_ABI is not set. Vertyra3D currently targets arm64-v8a.")
endif()

if(NOT CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
  message(FATAL_ERROR
    "Vertyra3D's initial Android target is arm64-v8a; got '${CMAKE_ANDROID_ARCH_ABI}'."
  )
endif()

# NDK CMake toolchains may expose the API as an integer (26) or as
# a platform string (android-26). Normalize it before comparing.
set(_vertyra3d_android_api "")
if(DEFINED ANDROID_PLATFORM_LEVEL AND NOT "${ANDROID_PLATFORM_LEVEL}" STREQUAL "")
  set(_vertyra3d_android_api "${ANDROID_PLATFORM_LEVEL}")
elseif(DEFINED CMAKE_ANDROID_API AND NOT "${CMAKE_ANDROID_API}" STREQUAL "")
  set(_vertyra3d_android_api "${CMAKE_ANDROID_API}")
elseif(DEFINED CMAKE_SYSTEM_VERSION AND
       "${CMAKE_SYSTEM_VERSION}" MATCHES "([0-9]+)$")
  set(_vertyra3d_android_api "${CMAKE_MATCH_1}")
endif()

if(NOT _vertyra3d_android_api MATCHES "^[0-9]+$" OR
   _vertyra3d_android_api LESS 26)
  message(FATAL_ERROR
    "Vertyra3D Android requires API level 26 or newer; "
    "detected CMAKE_SYSTEM_VERSION='${CMAKE_SYSTEM_VERSION}', "
    "ANDROID_PLATFORM_LEVEL='${ANDROID_PLATFORM_LEVEL}', "
    "CMAKE_ANDROID_API='${CMAKE_ANDROID_API}'."
  )
endif()

# Keep desktop-only backends and libraries out of the initial Android configure.
# Re-enable them individually once Android-native dependency builds exist.
set(WITH_TBB OFF CACHE BOOL "TBB Android dependency is not configured yet" FORCE)
set(WITH_GHOST_X11 OFF CACHE BOOL "X11 is unavailable on Android" FORCE)
set(WITH_GHOST_WAYLAND OFF CACHE BOOL "Wayland is unavailable on Android" FORCE)
set(WITH_GHOST_DBUS OFF CACHE BOOL "Desktop DBus is unavailable on Android" FORCE)
set(WITH_INPUT_NDOF OFF CACHE BOOL "3D mouse input is unavailable on Android" FORCE)

# Android does not use Blender's desktop Linux precompiled library directory.
set(WITH_LIBS_PRECOMPILED OFF CACHE BOOL "Use Android-built dependencies only" FORCE)
set(WITH_CPU_CHECK OFF CACHE BOOL "CPU check is not used on Android" FORCE)
set(WITH_INSTALL_PORTABLE OFF CACHE BOOL "Android packaging is handled by the app wrapper" FORCE)
set(WITH_BLENDER_THUMBNAILER OFF CACHE BOOL "Desktop thumbnailer is unavailable on Android" FORCE)

# Use the Android NDK's native graphics and system interfaces. Third-party
# libraries must be supplied as Android ABI builds by the Android dependency
# pipeline; host pkg-config and Linux system libraries are not valid here.
set(Vertyra3D_ANDROID_ABI "${CMAKE_ANDROID_ARCH_ABI}" CACHE INTERNAL "")
set(Vertyra3D_ANDROID_API "${_vertyra3d_android_api}" CACHE INTERNAL "")
unset(_vertyra3d_android_api)

message(STATUS "Vertyra3D Android target: ${Vertyra3D_ANDROID_ABI}, API ${Vertyra3D_ANDROID_API}")
message(STATUS "Android dependency pipeline is still required before a complete Blender build.")
