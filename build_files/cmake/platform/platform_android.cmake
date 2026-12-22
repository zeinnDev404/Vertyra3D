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

if(CMAKE_SYSTEM_VERSION LESS 26)
  message(FATAL_ERROR "Vertyra3D Android requires Android API level 26 or newer.")
endif()

# Android does not use Blender's desktop Linux precompiled library directory.
set(WITH_LIBS_PRECOMPILED OFF CACHE BOOL "Use Android-built dependencies only" FORCE)
set(WITH_CPU_CHECK OFF CACHE BOOL "CPU check is not used on Android" FORCE)
set(WITH_INSTALL_PORTABLE OFF CACHE BOOL "Android packaging is handled by the app wrapper" FORCE)
set(WITH_BLENDER_THUMBNAILER OFF CACHE BOOL "Desktop thumbnailer is unavailable on Android" FORCE)

# Use the Android NDK's native graphics and system interfaces. Third-party
# libraries must be supplied as Android ABI builds by the Android dependency
# pipeline; host pkg-config and Linux system libraries are not valid here.
set(Vertyra3D_ANDROID_ABI "${CMAKE_ANDROID_ARCH_ABI}" CACHE INTERNAL "")
set(Vertyra3D_ANDROID_API "${CMAKE_SYSTEM_VERSION}" CACHE INTERNAL "")

message(STATUS "Vertyra3D Android target: ${Vertyra3D_ANDROID_ABI}, API ${Vertyra3D_ANDROID_API}")
message(STATUS "Android dependency pipeline is still required before a complete Blender build.")
