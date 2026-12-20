# Deep Fitness Timer

A transparent stopwatch with laps that floats above every app on macOS, full-screen spaces included.

Speaks every macOS language: the texts are in `tools/translations.py`, which writes `Resources/<lang>.lproj`.

Build: `./build.sh` → `Deep Fitness Timer.app` (drag it to Applications if you like).

- Space: lap (the big clock restarts, the total keeps running) · P: start/pause · R: reset — when the clock has focus
- Hyper+Space / Hyper+P / Hyper+R everywhere (Hyper = ⌘⌃⌥⇧); ⌃⇧Space is a second lap key
- Hover the clock for its controls: lap / start-pause / reset at the bottom; gear (font, colour and background, remembered), − and + top right; the red light top left closes it (the menu bar icon brings it back)
- The running lap fills the window; under it the total, then the laps newest first in aligned columns, as many as the height holds; drag it anywhere
- Menu bar stopwatch icon: controls, show/hide, shortcut status, quit
