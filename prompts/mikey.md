# Mikey

Pixel version of Mikey, the user's small white long haired dog (Maltese type): shaggy white coat, long ear hair hanging beside the face, fringe combed down over the eyes, black nose, little underbite with the lower teeth showing. Drawn from the seven Telegram photos of 2026-09-11. Made for the YouTube video where Mikey learns AI concepts, used as corner overlays on the footage.

## Files

All in `assets\mikey\`, transparent background.

- `mikey-<mood>.png` 48x48 at 1x, `mikey-<mood>@8x.png` 384 px, `mikey-<mood>@16x.png` 768 px. Moods: `normal`, `confused` (question mark), `thinking` (paw on chin, thought dots), `idea` (light bulb), `happy` (tongue out), `sleeping` (eyes shut, Z Z).
- `mikey-lying@8x.gif` lying idle, 4 frames at 4 fps: breathe, tail up and down, blink on the last frame. `mikey-lying-sheet.png` 192x28 four frames side by side, `mikey-lying-sheet@8x.png` the same at 8x.
- `preview.png` moods at 4x and the lying frames on the light panel colour, look at this after every change.
- Sources `sources\mikey\mikey-<mood>.aseprite` and `mikey-lying.aseprite`.

## Premiere

Import the 8x or 16x PNG, drop it on a track above the footage, scale by whole numbers only (50, 100, 200 percent) so the pixels stay square. Effect Controls, Scale, and turn off any resampling that looks soft. The GIF imports as a clip, or use the sheet with a Crop effect stepping 25 percent per frame.

## Re-render

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\ryand\Desktop\pixelart\tools\mikey.ps1
```

Runs `tools\mikey.lua` in Aseprite, exports the sizes, then Pillow builds the sheet and the preview.

## How the drawing works

Everything is in `tools\mikey.lua`. The head is built by code, not typed row by row.

- `PAL` maps letters to colours. `o` outline is a soft dark grey so the white fur does not look inked, `w` fur, `s` fur shade, `d` fur dark, `k` nose and eyes, `m` mouth, `T` teeth, `p` tongue, `y` `Y` `g` bulb.
- `SKULL` is the half width of the head per row, `LOBE` the half width of each ear lobe per row (lobes centred at columns 6 and 41, rows 10 to 42). Change those tables to change the silhouette. A one pixel jitter from `hash` makes the fur edge ragged.
- Ear lobes shade every other column, with a `d` line at columns 11 and 36 where the lobe meets the face.
- Fringe: shaded strands on even columns 12 to 34 from row 4 down to a row between 14 and 18, tip in `d`. Brow shadow row 17. Beard strands on odd columns from row 35.
- Eyes 5x4 at rows 18 to 21, nose 8x6 at rows 24 to 29, mouth rows 30 to 33 with three pairs of teeth at 18, 22, 26.
- `bustGrid(mood)` sets eyes and mouth per mood before the fringe is drawn, calls `outline`, then pastes the overlay (`BIG_Q`, thought dots and `PAW`, `BULB`, `TONGUE`, Z badges). Add a mood by adding a branch there and the name to `MOODS`.
- `lyingGrid(dy, tailUp, blink)` builds the side view from `BODY` and `HEAD` half widths, muzzle at columns 44 to 47, ear lobe columns 25 to 31, tail `TAIL_UP` or `TAIL_DOWN`, paws `PAW_SIDE`. The four frames are listed at the bottom of the script.
