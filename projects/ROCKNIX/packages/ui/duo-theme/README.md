# Duo drawer – bottom-screen game drawer for the Retroid Pocket Duo (ELIZA)

EmulationStation runs on the top screen with **any theme** and only slides between systems (and opens the Start menu). `duo-shelf` fills the bottom screen with the games of the highlighted system, in that system's colours.

## Files

- `duo-shelf/duo-shelf.py` – the drawer (Python + SDL2 via ctypes), installed as `/usr/bin/duo-shelf`
- `duo-shelf/palette.json`, `duo-shelf/fonts/` – colours and the Inter fonts (OFL), in `/usr/share/duo-shelf`
- `art.tar.gz` – backdrops and icons per system, unpacked to `/usr/share/duo-shelf/art` at build time
- `tools/gen.py`, `tools/art.py` – make the pictures and colours (needs Pillow on the build PC); `custom/hero/<system>.png` replaces a system's picture
- `sources/060-duo-ui` – autostart: ES hook scripts (system-selected, game-start/end); also removes leftovers of the old top-screen theme
- `system.d/duo-shelf.service` – starts with ES, restarts if it exits
- The package is pulled in by `emulationstation/package.mk` on ELIZA

## Follows the active theme

With `DUO_LOOK=theme` (the default) the drawer asks ES (`/duo/theme/<system>`, from `duo-ui-game-options.patch`) what the active theme uses for the highlighted system and takes:

- the system's artwork (a big picture, e.g. Art Book Next's) as its backdrop, darkened
- the system's logo for its header (SVGs rendered sharp)
- the system's background colour as accent (selected row, rail, keyboard keys)
- the theme's menu fonts

Whatever a theme doesn't offer stays the drawer's own (backdrops, icons, colours and Inter from `/usr/share/duo-shelf`). `DUO_LOOK=own` always uses the drawer's own look.

## Using it

- Touch: drag to scroll, tap to start, hold a game for its options (emulator, core) on the top screen, ▲/▼ on the slim right rail page the list, tap or drag the rail to jump
- Pad: d-pad up/down select, L1/R1 page, A start, Select game options, right stick scroll
- Typing: ES shows a slim text bar on top, the drawer turns into a keyboard (B backspace, X space, Y shift, L1 symbols, Start OK, Select cancel)
- Start menu open on top → the drawer pauses; ES screensaver → the drawer goes dark (backlight off); a game runs → the drawer hides

## ES patches it relies on (emulationstation `patches/ELIZA`)

`duo-ui-input.patch`, `duo-ui-no-gamelist.patch`, `duo-ui-keyboard.patch`, `duo-ui-game-options.patch`
