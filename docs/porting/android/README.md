# Android Porting (Vertyra3D)

This document tracks the Android platform port of Blender's `main` branch.
The desktop backends remain intact; Android support is added as a separate
platform target.

## Current status

- [ ] Android toolchain and ABI configuration
- [ ] Android application entry point and lifecycle
- [ ] GHOST window/event integration
- [ ] GPU surface and context integration
- [ ] Touch, multi-touch, keyboard and text input
- [ ] Android document picker and storage access
- [ ] Dependency audit and Android-compatible builds
- [ ] APK packaging, signing and device validation

## Porting strategy

1. Keep Blender's existing platform backends unchanged.
2. Reuse the existing GHOST SDL3 backend only where SDL3's Android support
   satisfies Blender's window, input and GPU-context requirements.
3. Add Android-specific glue for Activity lifecycle, native surface ownership,
   content URIs and Android permissions.
4. Preserve Blender modules and expose unsupported platform capabilities
   explicitly rather than silently removing features.
5. Build and test incrementally on ARM64 Android devices.

## Important constraints

A successful CMake configure is not proof that Blender runs on Android.
Each dependency must be built for Android/ARM64, and the application must be
validated for startup, rendering, input, file open/save, suspend/resume and
memory pressure. Features depending on unavailable desktop services may need
Android-specific implementations.

No existing desktop platform backend should be removed as part of this port.
