# Henge Touch

Independent, experimental iPad input patch for [Henge 0.3](https://github.com/Leviidev/Henge/tree/3956a9fe0a641a77e75b10cb21a0ec8faac1fb69). Separate bundle `com.henge.touchlab`. No Apple operating system, ROM, provisioning profiles or device files are distributed here.

## Test 2

Start with **Settings → Touch → Try Gestures**. No guest, pairing or JIT is needed for practice. Tap the four targets, drag the paper plane and turn or pinch two fingers. This page displays what Henge recognized. Only a real guest can confirm input, mapping, latency and app support. Keep your original app and backups. Exporting and importing a Mac makes an independent copy that keeps its login password.

| On the Mac image | Action |
| --- | --- |
| Tap or double-tap | Click at the touch position, double-click Finder items |
| Swipe or flick | Pan or scroll, then tap to stop the glide |
| Hold until the ring, then drag | Move, resize or select. Drag a title bar to an edge for macOS tiling where available |
| Hold then lift in place, or tap with two fingers | Secondary click |
| Two fingers together, apart or turning | Guest trackpad scroll, magnify or rotate in compatible apps |
| Three-finger tap | Toggle the on-screen keyboard |
| Three fingers up or down | Mission Control or app windows |
| Three fingers left or right | Change spaces |
| Four-finger tap | Restore the toolbar. A slim handle is also available in full screen |
| Four-finger pinch or spread | Forward to the Mac trackpad for Apps or Desktop if enabled |
| Pencil | Hover on supported hardware, tap and drag directly. Mouse strokes, no pressure or tilt |
| Top center down or top right down | Spotlight or shortcut panel |
| Swipe inward from the bottom, top side or left | Move to that Mac edge for the Dock, menu or Stage Manager |
| Swipe inward from the right | Send a trackpad swipe for Notification Center |

The hand icon switches back to the original trackpad. The adjacent grid opens Mac shortcuts, including a **Drag immediately** mode for drawing and resizing without a hold. In that mode scroll with two fingers and use a two-finger tap for the context menu. Set one-finger speed, hold duration, inertia and edge handling in **Touch**. The separate lower trackpad in portrait and external display mode retain the original controls.

**iPad editing gestures** default to off. When enabled, a three-finger horizontal swipe changes to undo or redo. Pinch or spread three fingers to copy or paste using the guest clipboard. Avoid paste in a terminal unless you know the clipboard contents.

The new input path translates gestures to an absolute USB pointer, the guest's existing virtual trackpad and key chords. It does not provide a native Mac touch display, pressure sensitivity, automatic detection of title bars or text fields, or guaranteed parity with Apple hardware. iPadOS can intercept gestures, especially at physical edges. Try the shortcut panel or four fingers in the middle of the image. Shortcut results vary with keyboard layout and macOS settings.

## Testing

On a Mac with Xcode, check out the pinned revision of Henge alongside this repository. From this folder run `git -C ../Henge apply "$PWD/direct-touch.patch"` and `bash test.sh ../Henge`. The build workflow also packages an ad hoc IPA for local development signing and verifies the app and helper identifiers. Tests cover coordinates, letterboxing, zoom, menu, dragging, release on cancellation, wheel, flick decay, independent contact frames, keyboard shortcuts and gesture routing. No physical device or live guest is part of automated tests.

For hardware validation, start with the practice screen. In a backed-up guest check opposite corners, Finder double-click, scroll direction, Preview pinch and rotation, Mission Control, two spaces, interrupted drags and return to trackpad. Try both standard and Retina resolutions. No test requires sending account or pairing data to the project.

## Sources

The build uses upstream [dependency revisions](https://github.com/Leviidev/Henge/blob/0.3/ci/build-bitrise.sh). Code changes here are GPL-2.0-or-later. See also [upstream licensing and source notices](https://github.com/Leviidev/Henge/blob/0.3/docs/licensing.md).
