# Deep Fitness Timer

A transparent stopwatch with laps that floats above every app on macOS, full-screen spaces included.

Speaks every macOS language: the texts are in `tools/translations.py`, which writes `Resources/<lang>.lproj`.

Build: `./build.sh` → `Deep Fitness Timer.app` (drag it to Applications if you like), or open
`DeepFitnessTimer.xcodeproj` in Xcode (sandboxed, the App Store build; see APPSTORE.md).
The icon is drawn by `swift tools/make-icon.swift`.

- Space: lap (the big clock restarts, the total keeps running) · P: start/pause · R: reset — when the clock has focus
- A global lap shortcut, ⌃⇧Space at first; change it in the gear menu → Record a new shortcut…;
  the same modifiers with P and R pause and reset
- Hover the clock for its controls: lap / start-pause / reset at the bottom; gear (font, colour and background, remembered), − and + top right; the red light top left closes it (the menu bar icon brings it back)
- The running lap fills the window; under it the total, then the laps newest first in aligned columns, as many as the height holds; drag it anywhere
- Starts red, in Cascadia Code (bundled), on an 85 % see-through background, 345×227 pt
- Gear → Show on all desktops (on at first): off keeps the clock on the desktop where you put it
- Menu bar stopwatch icon: controls, show/hide, shortcut status, quit

## License

Apache License 2.0 – see [LICENSE](LICENSE) and [NOTICE](NOTICE). Copyright 2026 Lasse Lindgård.
