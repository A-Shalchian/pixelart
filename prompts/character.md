# Pixel character

Pixel version of Arash, drawn from the portfolio photos: dark wavy hair worn down over the forehead with strands to the brows, mullet at the sides and back down to the neck, thick brows, warm skin, black tee, silver chain. Not based on the older 16 px game sprite.

## Files

- `assets\character\bust.png` 48x48 bust, transparent background, 1x.
- `assets\character\bust@8x.png` same at 8x for previews and avatars.
- `assets\character\bust-light@8x.png` bust on a light rounded 56x56 panel (`#e8e4dc`, edge `#cfc9be`), 8x.
- `assets\character\idle-front-sheet.png`, `idle-back-sheet.png`, `idle-left-sheet.png`, `idle-right-sheet.png` 80x32 horizontal sheets, four 20x32 frames each: rest, breathe up, breathe up, blink (no blink on back).
- `assets\character\idle-4dir-sheet.png` 80x128, the four sheets stacked, rows front, back, left, right. `idle-4dir-sheet@6x.png` same at 6x.
- `assets\character\idle-4dir.gif` 6x preview on a light background cycling the four directions, 8 fps, gallery only.
- `assets\character\walk-front-sheet.png`, `walk-back-sheet.png`, `walk-left-sheet.png`, `walk-right-sheet.png` 80x32 walk sheets, four 20x32 frames each: contact, pass, contact (other leg), pass. `walk-4dir-sheet.png` 80x128 stacked the same way, `walk-4dir-sheet@6x.png`, `walk-4dir.gif` preview.
- Big set, 32x48 frames, same layout and names with `-big`: `assets\character\idle-big-4dir-sheet.png` (128x192), `walk-big-4dir-sheet.png`, per direction sheets `idle-big-front-sheet.png` and so on, 6x previews, GIFs. Drawn from the bust, arms have a clear column between them and the torso. Candidate to replace the 20x32 set in the portfolio world once approved.
- `sources\arash-character-bust.aseprite`, `sources\arash-character-bust-light.aseprite`, `sources\arash-character-idle.aseprite` (16 frames, tags front, back, left, right), `sources\arash-character-walk.aseprite` (same layout, walk frames).

## Re-render

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\character.ps1
```

Runs `tools\character.lua` in Aseprite, exports the 16 idle frames to `work\character-frames\`, then Pillow assembles the sheets and the GIF. Takes a few seconds. Look at `assets\character\bust@8x.png` and `idle-4dir-sheet@6x.png` after each change.

## How the drawing works

Big sprite (`BIG_FRONT`, `BIG_BACK`, `BIG_RIGHT`, 32 cells per row, 48 rows, row 48 empty): rows 1 to 9 hair top, 10 fringe with skin gaps, 11 strand tips, 12 brows (`H3` each), 13 to 14 eyes (`e3`, then `e1 w1 S1`), 15 cheeks with ear shade, 16 nose (`S2`) and cheek light (`l1`), 18 to 19 mouth, 20 chin light, 21 jaw underside, 22 neck between the mullet tips (no gap), 23 to 25 collar, shoulders and chain, 26 to 38 torso columns 10 to 23 and arms columns 5 to 8 and 25 to 28 with column 9 and 24 empty, 39 to 44 legs, 45 to 46 shoes. `BIG_FRONT_BLINK` and `BIG_RIGHT_BLINK` replace rows 13 and 14. `BIG_TORSO_LAST` is 36. Walk overrides `BIG_WALK_FRONT_A/C` (rows 30 to 47) and `BIG_WALK_RIGHT_A/C` (rows 30 to 47). `exportAnim`, `idleSets` and `walkSets` at the bottom build both sizes from the same code.


Everything is in `tools\character.lua`:

- `PAL` maps one letter to one hex color. Change a value to recolor everything using that letter. Add a letter there before using it in a row. `PANEL_FILL` and `PANEL_EDGE` are the light panel colors.
- `BUST` is 48 rows of run-length text. `s6` means six skin pixels, `.10` means ten transparent pixels. Each row must add up to 48 or the script stops and prints the row number and the count it found.
- `FRONT`, `BACK` and `RIGHT` are the 20x32 idle sprites. `LEFT` is `RIGHT` mirrored by the script. `FRONT_BLINK` and `RIGHT_BLINK` replace row 8 on the blink frame. Frames 2 and 3 draw rows 1 to 22 one pixel higher and repeat the hem row so the shoulders rise without a gap.
- Walk: `WALK_FRONT_A` and `WALK_FRONT_C` override rows 19 to 32 of `FRONT` and `BACK`: the forward arm bends up with the hand out, the back arm hangs one pixel longer, the back shoe lifts two rows. `WALK_RIGHT_A` and `WALK_RIGHT_C` override rows 19 to 32 of `RIGHT`: the near arm swings two pixels forward or back, legs scissor, feet spread to columns 4 to 17. Left is the mirror. Pass frames are the raised idle pose.

Letters: `o` outline, `h` `H` `i` hair dark, mid, highlight, `s` `S` `l` skin base, shade, light, `e` eye, `w` eye highlight, `m` mouth, `t` `T` `u` tee base, shade, light, `c` chain, `p` pendant, `j` `J` pants and shade, `k` `K` shoe and shade.

Where things are in `BUST` (row numbers count from 1):
- rows 3 to 12 hair top and volume, rows 13 to 18 fringe over the forehead, small skin gaps and strands down to the brows
- row 18 eyebrows (one pixel row, six wide, the fringe strand tips touch them), row 19 only the single taper pixel at each outer brow tip, rows 21 and 22 eyes, rows 23 to 25 nose, rows 29 to 31 mouth
- rows 23 to 39 mullet: sides five wide at the cheeks, flaring to seven at the jaw, tapering behind the neck onto the shoulders
- rows 35 to 37 neck, rows 38 to 41 collar and shoulders, rows 42 to 48 chain and pendant

In the body sprites: rows 1 to 4 hair top, 5 hair, 6 fringe tips over the forehead, 7 brows (front: two pixels wide, `H`; side: one pixel), 8 eyes (front: `e` plus a `w` highlight each), 9 nose, 10 mouth, 10 to 12 mullet tips beside the neck, 13 to 22 torso and arms, 23 to 25 hands and belt line, 26 to 29 legs, 30 to 32 shoes.
- `BACK`: rows 8 to 10 mid tone layers at the sides, row 9 and 10 tufts flick out at ear level, row 11 the center tail narrows and row 12 shows neck skin either side of it, row 13 the tail ends on the collar.
- `RIGHT`: row 6 forehead under the fringe, 7 brow, 8 ear (`S`) and eye, 9 cheek light and nose tip at column 16, 10 lips at column 15, 11 chin front pulled back one pixel, 12 jaw with the shaded chin underside and the two pixel outline curve, 13 neck. The mullet tail is columns 4 to 6 on rows 10 to 13, behind the neck.

## Sizes for use

- Avatar or profile picture: `bust-light@8x.png` (448x448).
- Website hero or about section: `bust@8x.png` with `image-rendering: pixelated`, scale only by whole numbers.
- Game: `idle-4dir-sheet.png` and `walk-4dir-sheet.png`, frame 20x32, row per direction. CSS: `steps(4)` over 500 ms on one direction sheet, frame width 20.
- Portfolio `/world` (Phaser): both sheets copied to `portfolio\public\pixel\arash-idle.png` and `arash-walk.png`, loaded by `src\world\phaser\arashChar.ts`. Idle plays frames 0 1 2 2 1 0 0 3 at 4 fps, walk 0 to 3 at 10 fps. Key X in the game switches to the old 16x21 sprite. After a re-render, copy the two sheets again.
