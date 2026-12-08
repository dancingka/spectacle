# Spectacle

Easily organize windows without using a mouse.

## About this fork

This is a fork of [eczarny/spectacle](https://github.com/eczarny/spectacle) rebuilt as a **native Apple Silicon (arm64) app**. Intel support is intentionally dropped. It builds against current Xcode SDKs with no external dependencies for the app target.

Changes relative to upstream:

- **arm64-only**, deployment target macOS 12.0 (the lowest accepted by current SDKs).
- **Sparkle removed.** The bundled updater is a 2019 x86-only build with no arm64 slice. Its Info.plist keys, updater object and "Check for Updates..." menu item were also removed.
- **Login item rebuilt on `SMAppService`** (macOS 13+) with the legacy `LSSharedFileList` path kept as a fallback. The upstream implementation no longer works on current macOS.
- **Accessibility prompt fixed.** Upstream only read the trust state and never registered the app with the system; this fork requests the standard macOS prompt and detects grants that arrive after launch.
- **Preferences rendering fixed** for layered rendering on current macOS: shortcut recorders are drawn from their bounds instead of the invalidation rect.
- **Reproducible command-line build** via `build-arm64.sh`, signing with a fixed identity so Accessibility grants survive rebuilds.

> The note below is from the upstream author and describes the original project, not this fork.

<details>
<summary>Upstream note</summary>

**The original project is not being actively maintained.** After almost a decade of on-and-off development the original author could no longer dedicate the time needed to be a responsible maintainer. Spectacle remains available for download but please use at your own risk. The source code will continue to be free and open to anyone, so feel free to make Spectacle your own.

_Spectacle users have recommended [Rectangle](https://github.com/rxhanson/Rectangle) as an open source alternative._

</details>

## System requirements

This fork requires an **Apple Silicon Mac running macOS 12.0 or later**. Intel Macs are not supported; use the [upstream project](https://github.com/eczarny/spectacle) for x86_64 builds. Older versions of Spectacle for legacy systems remain available as [0.8.6][1] (10.7) and [0.7][2] (10.6).

## Keyboard Shortcuts

Spectacle makes use of several [keyboard shortcuts][3] that trigger specific _window actions_. A window action is nothing more than a command that tells Spectacle how to change the size and/or position of a particular window.

A keyboard shortcut consists of one or more modifier keys paired with a character key. The common modifier keys Spectacle takes advantage of are:

| Symbol    | Key         |
|:---------:|:-----------:|
|  &#8984;  | Command Key |
|  &#8963;  | Control Key |
|  &#8997;  | Option Key  |
|  &#8679;  | Shift Key   |

The default keyboard shortcuts can be changed at any time. Use new key combinations to trigger window actions, or clear particular keyboard shortcuts to disable window actions entirely.

### Basic window actions

To move a window to the center of the screen use the &#8997;&#8984;C keyboard shortcut. Centered windows will __not__ have their size altered. Maximize a window using the &#8997;&#8984;F shortcut.

Windows can be moved to a number of predefined regions of the screen:

- _Move to the left half_ &#8212; &#8997;&#8984;&#8592;
- _Move to the right half_ &#8212; &#8997;&#8984;&#8594;
- _Move to the top half_ &#8212; &#8997;&#8984;&#8593;
- _Move to the bottom half_ &#8212; &#8997;&#8984;&#8595;
<br /><br />
- _Move to the upper left_ &#8212; &#8963;&#8984;&#8592;
- _Move to the lower left_ &#8212; &#8963;&#8679;&#8984;&#8592;
- _Move to the upper right_ &#8212; &#8963;&#8984;&#8594;
- _Move to the lower right_ &#8212; &#8963;&#8679;&#8984;&#8594;

Windows may also be resized between thirds using any of the shortcuts above. For example, to have a window resized between 1/3 and 2/3 of the left region of the screen simply activate the *left half* &#8997;&#8984;&#8592; keyboard shortcut more than once. Each time the shortcut is activated Spectacle will move the window between 1/3, 2/3, and back to 1/2 of the left side of the screen. This feature also applies to the upper left, lower left, upper right, and lower right shortcuts.

Spectacle can also move windows between horizontal and vertical thirds of the screen. The &#8963;&#8997;&#8594; keyboard shortcut will move a window to the next third of the screen, starting with the horizontal third region on the left of the screen. &#8963;&#8997;&#8592; will move a window to the previous third of the screen.

Resizing a window is just as easy. To make a window a bit larger use the &#8963;&#8997;&#8679;&#8594; keyboard shortcut; &#8963;&#8997;&#8679;&#8592; can be used to make a window smaller. Spectacle will always attempt to maintain contact between the edges of a window and the edges of the screen when resizing.

### Multiple displays

The &#8963;&#8997;&#8984;&#8594; keyboard shortcut will move a window to the next available display. &#8963;&#8997;&#8984;&#8592; can be used to move a window to the previous display.

### Window action history

Spectacle remembers where every window was prior to executing a window action. To undo a window action use the &#8997;&#8984;Z keyboard shortcut. Use the &#8997;&#8679;&#8984;Z shortcut to redo the window action once again.

## Common Issues

### Spectacle is requesting access to use accessibility features

Apple's [OS X Accessibility Protocol][4] makes Spectacle possible. This protocol allows assistive applications to _drive the user interface of another application running in OS X_. In order to do its job Spectacle must be granted access to use these accessibility features. Instructions to do so will be displayed if Spectacle determines it does not have sufficient privileges.

If Spectacle shows the permission dialog but no shortcut has any effect, the entry in
Privacy & Security > Accessibility probably belongs to a differently signed build. macOS
matches the grant against the code signature, so a stale entry keeps its checked state
while the running binary is still denied. Remove every Spectacle entry with the `-`
button, relaunch Spectacle, and enable the entry that appears after the system prompt.

A local build also invalidates the grant whenever the signing identity changes, which is
why `build-arm64.sh` signs with a fixed identity rather than ad-hoc.

### Spectacle does not resize a particular window as expected

OS X allows applications to place constraints on the size of its windows. This allows application developers to design their user interfaces without needing to worry about supporting every possible window dimension. In these cases Spectacle will not be able to resize those windows to fit into the exact dimensions intended by the shortcut used.

As an example suppose a display has a 2880x1800 resolution and a window is being resized to fit the left half of the display. If the window has specified a minimum allowable width of 1600 pixels Spectacle will not be able to resize the window to fit the expected 1440 pixels. The constraints placed on windows will always be respected despite leading to potentially unexpected results; in this example Spectacle will resize the window's width to 1600 pixels.

### Spectacle behaves strangely with Terminal windows

Terminal (and other terminal emulation applications like iTerm 2) place constraints on how windows are resized so entire rows and columns are always visible. This behavior works great since it guarantees no rows or columns are truncated. Unfortunately it does mean that Spectacle needs to do some extra work to make these windows fit.

To work around the limitations imposed on Terminal windows Spectacle will first try to resize a window to match the desired dimensions. If a window cannot be resized to fit Spectacle will immediately try to make the window a little smaller. This process is repeated until the window can be made to fit with its constraints still in place. The result is a window that is centered within the desired dimensions at the cost of a slightly jittery experience.

### Spectacle does not work with all applications

Most applications built with the Cocoa frameworks can be readily manipulated via the _OS X Accessibility Protocol_; allowing Spectacle to interact with nearly every window it encounters. Unfortunately this is not always the case. Spectacle will be unable to manipulate the windows of applications that build their user interfaces in unexpected ways.

## Building and running

Command line build (arm64, signed with the configured development identity):

    $ ./build-arm64.sh

Or open the project in Xcode and press &#8984;R:

    $ open Spectacle.xcodeproj

Sparkle was removed, so the app target has no external dependencies. Carthage is
only needed if you build the legacy `SpectacleSpecs` test target.

## Diagnostics

An optional diagnostics hook records Accessibility trust state, registered
shortcuts, a sample window action and a capture of each window. It is off by
default; enable it for one launch with:

    $ touch /tmp/spectacle-diag.enable
    $ open -a /Applications/Spectacle.app

Logs are written to `/tmp/spectacle-diag.log` and the preferences window capture
to `/tmp/spectacle-window.png`. Remove the marker file before a normal launch.

# License

Copyright (c) 2017 Eric Czarny.

Spectacle should be accompanied by a LICENSE file containing the license relevant to this distribution.

[1]: https://s3.amazonaws.com/spectacle/downloads/Spectacle+0.8.6.zip
[2]: https://s3.amazonaws.com/spectacle/downloads/Spectacle+0.7.zip
[3]: http://support.apple.com/kb/ht1343
[4]: https://developer.apple.com/library/mac/documentation/Accessibility/Conceptual/AccessibilityMacOSX/OSXAXmodel.html
