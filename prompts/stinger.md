# Stinger transition

A 1.2 second scene transition for OBS and Premiere. Dark pixel blocks sweep in from the left, the ARASH logo pops in over them with the blue underline, then the blocks sweep out to the right. Rendered with alpha so it lays over whatever is on screen.

## Settings

```
THEME:  night        (night | day)
```

Say "make my stinger" and I run the build with those values.

## Files

- `assets\stinger\arash-stinger-night.webm` VP9 with alpha, 1920x1080, 30 fps, 36 frames. This is the OBS file.
- `assets\stinger\arash-stinger-night.mov` ProRes 4444 with alpha, same frames. This is the Premiere file.
- `assets\stinger\arash-stinger-night-demo.mp4` preview over two intro clips, for the gallery only.
- `sources\arash-stinger-night.aseprite` 320x180, layers blocks and logo, tags in, hold, out.

## Timing

| Phase | Frames | Time |
| --- | --- | --- |
| in, blocks slide in | 1 to 14 | 0 to 467 ms |
| hold, logo up | 15 to 22 | 467 to 733 ms |
| out, blocks slide out | 23 to 36 | 733 to 1200 ms |

Transition point is frame 15, 467 ms. The screen is fully covered from frame 14 through frame 25, so the cut has room either side.

## OBS

1. Scene Transitions panel, plus, Stinger.
2. Video file: the `.webm`.
3. Transition point type: Time, transition point 467 ms.
4. Leave audio monitoring off, the file has no sound.

Also set it per scene if you only want it on some switches: right click a scene, Transition Override.

## Premiere

1. Import the `.mov`. Premiere reads the alpha from ProRes 4444.
2. Put it on a track above the cut, so that the clip starts 14 frames (at 30 fps) before the cut. At 60 fps timelines that is 28 frames.
3. Nothing else to do. If the blocks look blurred, check the sequence is 1920x1080 and Scale to Frame Size is off.

## Build

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\ryand\Desktop\pixelart\tools\stinger.ps1 -Theme night
```

Runs `tools\stinger.lua` in Aseprite, exports the frames at 6x with alpha, then ffmpeg writes the WebM, the MOV and the demo. Check frames land in `work\check\arash-stinger-<theme>-f*.png` at 2x, frames 4, 9, 14, 18, 26, 31.

## Changing it

Everything is in `tools\stinger.lua`.

- `IN_F`, `HOLD_F`, `OUT_F` frame counts per phase. `SLIDE` is how many frames one tile takes to slide.
- `TILE` block size in canvas pixels, 10 gives a 32 by 18 grid.
- `THEMES` tile colours per theme. Night uses the near building colours of the street scene.
- `tileDelay` spreads the start of each tile across the phase by column, with a one pixel jitter from `hash`, so the edge is ragged instead of a straight line.
- Logo uses the same 7x9 ARASH glyphs, scale 5, white with the 1 px outline, 2 px shadow and blue underline as the intro. It scales up from the centre over 3 frames and back down in the first 3 out frames, so it is gone before the tiles under it start moving.
