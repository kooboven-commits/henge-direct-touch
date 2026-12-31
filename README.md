# Henge Touch

Independent, experimental direct-touch input patch for [Henge 0.3](https://github.com/Leviidev/Henge/tree/3956a9fe0a641a77e75b10cb21a0ec8faac1fb69). This project is not affiliated with upstream. No Apple operating system, ROM, personal provisioning profile or device files are distributed here.

The build uses the upstream Xcode workflow and the matching [release dependency revisions](https://github.com/Leviidev/Henge/blob/0.3/ci/build-bitrise.sh). The first run prepares dependencies only. Code changes here are GPL-2.0-or-later. See also [upstream licensing and source notices](https://github.com/Leviidev/Henge/blob/0.3/docs/licensing.md).

## Controls

The experimental build has its own identifier, `com.henge.touchlab`. Keep a separate backup of every guest. Direct Touch starts enabled on iPad. Tap to click, swipe to scroll, hold then drag, or tap with two fingers for a context menu. Pencil movement initiates a drag. The toolbar hand or arrow toggles the trackpad. Tap with four fingers to bring the toolbar back. External display sessions continue using the original trackpad.

## Testing

On a Mac with Xcode, check out the pinned revision of Henge alongside this repository. From this folder run `git -C ../Henge apply "$PWD/direct-touch.patch"` and `bash test.sh ../Henge`. The build workflow also tests and packages an ad hoc IPA. The USB and Swift tests do not exercise a live guest. Before relying on a device, verify targets near opposite corners, scroll direction, drag release after interruptions, the four-finger reveal and switching back to the trackpad. Try both standard and Retina resolutions.
