# Pixel character

Pixel version of Arash, drawn from the portfolio photos (dark wavy hair with a parted fringe, thick brows, warm skin, black tee, silver chain). Not based on the older 16 px game sprite.

## Files

- `assets\character\bust.png` 48x48 bust, transparent background, 1x.
- `assets\character\bust@8x.png` same at 8x for previews and avatars.
- `assets\character\bust-panel@8x.png` bust on a dark rounded 56x56 panel, 8x.
- `assets\character\idle-sheet.png` 80x32 horizontal spritesheet, four 20x32 frames: rest, breathe up, breathe up, blink.
- `assets\character\idle-sheet@6x.png` same at 6x.
- `assets\character\idle.gif` 6x preview at 8 fps, only for the gallery.
- `sources\arash-character-bust.aseprite`, `sources\arash-character-bust-panel.aseprite`, `sources\arash-character-idle.aseprite` editable sources (the idle one has an `idle` tag).

## Re-render

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\character.ps1
```

Runs `tools\character.lua` in Aseprite, then exports every file above. Takes a few seconds. Look at `assets\character\bust@8x.png` after each change.

## How the drawing works

Everything is in `tools\character.lua`:

- `PAL` maps one letter to one hex color. Change a value to recolor everything using that letter. Add a letter there before using it in a row.
- `BUST` is 48 rows of run-length text. `s6` means six skin pixels, `.10` means ten transparent pixels. Each row must add up to 48 or the script stops with the row number and the count it found.
- `BODY` is the same for the 20x32 idle sprite. `BLINK` replaces row 8 (index 7) on the blink frame. Frames 2 and 3 draw rows 1 to 22 one pixel higher and repeat the hem row so the shoulders rise without a gap.
- `fillRoundRect` draws the panel behind the bust in the panel sprite.

Letters: `o` outline, `h` `H` `i` hair dark, mid, highlight, `s` `S` `l` skin base, shade, light, `e` eye, `w` eye highlight, `m` mouth, `t` `T` `u` tee base, shade, light, `c` chain, `p` pendant, `j` `J` pants and shade, `k` `K` shoe and shade.

Where things are in `BUST` (row numbers count from 1):
- rows 3 to 12 hair top and volume, rows 13 to 17 fringe with the forehead gap in the middle
- rows 18 and 19 eyebrows, rows 21 and 22 eyes, rows 23 to 25 nose, rows 29 to 31 mouth
- rows 35 to 37 neck, rows 38 to 41 collar and shoulders, rows 42 to 48 chain and pendant

## Sizes for use

- Avatar or profile picture: `bust-panel@8x.png` (448x448).
- Website hero or about section: `bust@8x.png` with `image-rendering: pixelated`, scale only by whole numbers.
- Game or CSS animation: `idle-sheet.png` with `steps(4)` over 500 ms, frame width 20.
