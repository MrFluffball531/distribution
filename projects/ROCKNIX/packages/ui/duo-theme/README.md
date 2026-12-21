# Duo – dual-screen theme for the Retroid Pocket Duo (ELIZA)

Built from scratch: new art, new fonts, new bottom-screen app. Every illustration is original (generic hardware, no real product designs or logos).

| Screen | What runs | What it shows |
|---|---|---|
| Top | EmulationStation + `es-theme-duo` | Systems and tools only, one colour per system, slid with left/right |
| Bottom | `duo-shelf` | Games of the highlighted system, cover per row, same colours |

## Files

- `es-theme-duo/` – the ES theme (`theme.xml`, Inter fonts under OFL, `_art/` made by `tools/gen.py`)
- `duo-shelf/duo-shelf.py` – bottom screen (Python + SDL2 via ctypes, no extra modules)
- `duo-shelf/palette.json` – the colours both screens share (made by `tools/gen.py`)
- `tools/gen.py` – makes the per-system backgrounds, carousel logos, bottom-screen backdrops, icons and palette (needs Pillow on the build PC)
- `tools/art.py` – the illustrations: night sky with moon and hills, plus a picture per kind of system (cartridge, disc, handheld, dual-screen, arcade cabinet, home computer, pixel rabbit for fantasy consoles, gamepad for ports, gear for tools, star/clock/stack/play/photo for collections and media). Which system gets which picture: `KINDS` at the top
- `package.mk`, `system.d/duo-shelf.service`, `sources/060-duo-ui` – the build package (in the ELIZA tree at `projects/ROCKNIX/packages/ui/duo-theme`, listed in the ELIZA `options` ADDITIONAL_PACKAGES)
- `art.tar.gz` – all generated pictures, unpacked into the theme at build time; `tools/gen.py` rewrites it

## Bottom screen pictures

The shelf draws `_art/shelf/<system>.jpg` behind the list and `_art/icon/<system>.png` in the header (and big on the loading/empty screen). SDL2_image comes in with the package; if it were ever missing the shelf falls back to a plain gradient.

## Your own game art

All of this uses the box art and screenshots you scraped in EmulationStation:

- Bottom screen: the selected game's cover, big and faded, behind the list, and its screenshot in the header (both load once the selector rests for a moment).
- Top screen: duo-shelf builds a collage per system in the background (a wall of up to 30 of that system's covers under the system's own backdrop) and saves it to `/storage/.cache/duo-shelf/top/<system>.jpg`. The theme shows it instead of the plain backdrop. EmulationStation picks new collages up the next time it starts. Systems with fewer than 4 covers keep the plain backdrop. Collages are rebuilt when a system's games change, and the work pauses while a game runs. `DUO_COLLAGE=""` turns this off.

`package.mk` pulls in SDL2_image (2.8.2 in the tree, JPEG saving included) and SDL2_ttf, so all of it is on the image.

## Typing (search, Wi-Fi password, ...)

With `duo-ui-keyboard.patch` (emulationstation package, `patches/ELIZA`), any ES text box becomes a slim, wide bar along the top screen: title on the left, text on the right (Wi-Fi keys and passwords show as `*****` until you tap Show). The bottom screen swaps the game list for a keyboard:

- Tap keys, or d-pad + A. B backspace (hold to repeat), X space, Y shift (tap twice for caps lock), L1 letters/symbols, Start OK, Select cancel.
- ES writes `/run/duo-ui/keyboard` while a text box is open; duo-shelf sends keys back through the `/run/duo-ui/keys` FIFO. A USB keyboard still types straight into the bar.
- Without duo-shelf running, ES shows its normal on-screen keyboard.

## Bottom screen controls

- Touch: drag to scroll (with fling), tap a game to start it, ▲/▼ on the right edge page the list, tap or drag the rail between them to jump (the knob shows the letter)
- Pad: d-pad up/down moves the selector (hold to repeat), L1/R1 page, A starts, Select opens the game's options on the top screen (ADVANCED GAME OPTIONS = emulator/core for that game), right stick scrolls
- Touch: hold a game for its options (same menu)
- The options menu needs `duo-ui-game-options.patch` (emulationstation package, `patches/ELIZA`), which adds a `/duo/options` call to ES's web API. Emulator for a whole system: Start > GAME SETTINGS > PER SYSTEM ADVANCED CONFIGURATION

## Plumbing

- `sources/060-duo-ui` (autostart, before ES starts): ES hook scripts write `/run/duo-ui/system` on system-selected and create/remove `/run/duo-ui/game` on game-start/game-end; on first boot it also makes `es-theme-duo` the ES theme (once; a later choice in ES menus sticks)
- ES patches `duo-ui-no-gamelist.patch` and `duo-ui-input.patch` (in the emulationstation package, `patches/ELIZA`): while `/run/duo-ui/active` exists, the top screen only slides
- `duo-shelf.service` starts with ES (`essway.service`) and restarts if it exits

## Your own logos and characters

Put transparent PNGs in `custom/logo/<system>.png` (carousel logo) and `custom/hero/<system>.png` (picture on both screens), then run `python3 tools/gen.py`. Anything missing falls back to the generated name and picture. See `custom/README.txt`.

## Adding a system's colours

Edit `SYSTEMS` in `tools/gen.py` (ES system name → carousel label, top colour, bottom colour), run `python3 tools/gen.py`. Systems not listed still work: the carousel falls back to text and both screens use a colour from the name.

## Testing on a PC

    DUO_RUN=/tmp/duo SDL_VIDEODRIVER=offscreen SDL_RENDER_DRIVER=software \
      DUO_SHOT=/tmp/shelf.bmp python3 duo-shelf/duo-shelf.py

`DUO_SHOT` saves a screenshot after 4 s. The rest of the env vars are listed at the top of `duo-shelf.py`.
