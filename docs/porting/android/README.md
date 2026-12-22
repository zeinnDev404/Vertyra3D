# Android Porting (Vertyra3D)

This document tracks the Android platform port of Blender's `main` branch.
Desktop backends must remain available and unchanged unless a shared,
cross-platform fix is required.

## Verified source findings

- `intern/ghost/CMakeLists.txt` selects `GHOST_SystemSDL.cc` and
  `GHOST_WindowSDL.cc` when `WITH_GHOST_SDL` is enabled.
- The inspected SDL backend handles mouse motion, mouse buttons, wheel input,
  keyboard events, window events and quit events.
- Android-only first-finger translation has since been added to
  `GHOST_SystemSDL::processEvent()` for `SDL_EVENT_FINGER_DOWN`,
  `SDL_EVENT_FINGER_MOTION` and `SDL_EVENT_FINGER_UP`. It exposes one finger
  as the existing GHOST mouse pointer; secondary fingers are ignored. This
  source change has not yet been compiled or device-tested.
- `GHOST_ISystem.hh` documents SDL3 as an existing GHOST backend.
- The inspected build files do not provide a dedicated Android platform
  configuration.
- The generic Unix platform configuration targets Linux/Unix libraries.
  Linux ARM64 precompiled libraries are not an Android NDK sysroot and must
  not be treated as Android libraries.

These findings are source inspection only. They do not demonstrate a working
Android build or runtime.

## Implementation plan

### 1. Android toolchain and build configuration

- Add an Android-specific CMake platform configuration selected by
  `CMAKE_SYSTEM_NAME=Android`.
- Require the Android NDK toolchain and target `arm64-v8a` first.
- Do not use Blender's Linux ARM64 precompiled libraries for Android.
- Audit each required third-party dependency and build it for the Android ABI.
- Keep desktop platform selection and dependency discovery unchanged.

### 2. SDL3 and GHOST integration

- Confirm the exact SDL3 revision and Android support used by this checkout.
- Integrate SDL's Android application entry/lifecycle with Blender startup.
- Verify native-window creation, surface recreation, pause/resume and shutdown.
- Add explicit touch-event translation in GHOST only after defining pointer
  identity, coordinate conversion, multi-touch behavior and duplicate
  mouse-event handling.
- Verify hardware keyboard, Unicode text input, back navigation and Android
  system IME behavior.
- Implement a Vertyra3D-owned floating virtual keyboard, separate from the
  Android system IME. It must have a persistent show/hide toggle, draggable
  window, resize controls, and a complete Blender-oriented key layout.
- Route virtual-key presses through the same GHOST/Blender key-event path as
  physical keyboard input, including press/release pairs and modifier state.
- Keep text-entry fields compatible with Android IME/Unicode input; the
  floating shortcut keyboard must not replace normal text composition.

### 3. Rendering and storage

- Validate the GPU backend against Android Vulkan/OpenGL ES support.
- Handle surface loss and recreation without retaining invalid GPU resources.
- Use Android document/content URI access for user-selected files; do not
  assume desktop filesystem paths or unrestricted shared-storage access.

### 4. Validation

A CMake configure alone is not a successful port. Validate incrementally:

1. Android ARM64 dependency build.
2. Native application startup and clean shutdown.
3. Window/surface creation and rendering.
4. Touch, multi-touch, hardware keyboard and soft keyboard.
5. Suspend/resume and surface recreation.
6. Open, save and export through Android document access.
7. Memory pressure, long sessions and APK installation on a real device.

## Current status

- [x] Inspect existing GHOST SDL3 backend and platform selection.
- [x] Identify missing explicit SDL finger-event handling in inspected GHOST code.
- [x] Identify that generic Unix/Linux ARM64 configuration is not Android ABI support.
- [ ] Android CMake toolchain/platform integration
- [ ] SDL3 Android lifecycle integration
- [ ] Compile and validate initial single-finger GHOST translation
- [ ] GHOST multi-touch and gesture implementation
- [ ] Floating virtual keyboard UI (show/hide, drag, resize, full key layout)
- [ ] Virtual-key event injection and modifier/shortcut validation
- [ ] Android IME and Unicode text-input integration
- [ ] Android GPU surface/context validation
- [ ] Android storage/document integration
- [ ] ARM64 APK build, install and device testing

## Constraints

Preserve Blender modules and desktop backends. Do not claim Android
compatibility until the app builds, installs and passes runtime validation.
Features that depend on unavailable desktop services need explicit Android
implementations or clearly reported limitations; they must not be silently
removed.


## First CMake platform-isolation change

The root platform dispatcher now checks `ANDROID` before the generic
`UNIX AND NOT APPLE` branch. Until a real Android platform configuration
exists, Android configuration stops with an explicit diagnostic instead of
falling through to `platform_unix.cmake`.

This is an intentional guard, not Android build support. It prevents desktop
Linux precompiled libraries and dependency discovery from being mistaken for
Android NDK-compatible inputs.

Next implementation work:
1. Add an Android-specific platform CMake file and wire it into the dispatcher.
2. Define an Android dependency strategy for every required third-party library;
   do not reuse `lib/linux_arm64`.
3. Configure and validate SDL3 Android integration and GHOST lifecycle/input.
4. Add Android packaging and runtime validation.


## SDL/GHOST inspection

Further inspection confirms that the current SDL GHOST backend is not, by itself,
an Android-ready application backend:

- `GHOST_SystemSDL` initializes SDL video directly in its constructor and calls
  `SDL_Quit()` in its destructor. Android pause/resume and surface lifecycle
  handling have not been integrated here.
- The event loop polls SDL events and the inspected `processEvent()` switch
  handles window, quit, mouse, and keyboard events; it has no explicit
  `SDL_EVENT_FINGER_DOWN`, `SDL_EVENT_FINGER_MOTION`, or
  `SDL_EVENT_FINGER_UP` handling.
- GHOST's existing mouse event path is not a complete multi-touch model.
  Mapping every finger to a mouse click would lose pointer identity and gesture
  information, so it is deliberately not added as a shortcut.

The SDL GHOST backend remains a candidate foundation, but Android support needs
explicit lifecycle handling and a designed touch-to-GHOST input model before
it can be enabled for the Android target.


## Floating virtual keyboard requirements

The requested mobile keyboard is an in-app floating panel, not merely a call
to Android's system keyboard. Its required interaction contract is:

- A dedicated keyboard toggle remains available in the mobile interface.
  Tapping it opens the panel; tapping it again closes the panel.
- The panel can be dragged by its title/handle without triggering key presses.
- Resize controls (and, where practical, a pinch gesture) change the panel
  size while enforcing usable minimum and maximum dimensions.
- The layout includes a QWERTY alphanumeric section, number row, punctuation,
  Shift, Ctrl, Alt, OS/Meta, Tab, Esc, Enter, Backspace, Space, arrow keys,
  navigation keys, function keys and a numeric keypad.
- Modifier keys support held/toggled state so combinations such as Ctrl+Z,
  Shift+A and Blender shortcuts can be entered reliably.
- Keys must generate balanced key-down/key-up events. Hiding the panel or
  losing focus must release any held modifiers to prevent stuck keys.
- The panel position and scale should be retained during the current app
  session, with persistence across launches considered after the Android
  window/layout settings are established.
- Text composition (including non-ASCII input) remains the responsibility of
  the Android IME/text-input path; shortcut keys and text entry must coexist.

This is a UI and input-system feature, not implemented by the current
single-finger touch translation. No floating keyboard is present yet.
