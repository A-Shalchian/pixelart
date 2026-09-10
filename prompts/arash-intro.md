# Arash intro generator

How to use: edit the settings block below, then tell Claude "make my intro" or "run the arash intro prompt".
Claude reads this file, builds the intro, checks it, and reports the MP4.

## Settings (edit per video)

DESIGN: street
THEME: night
ORIENT: landscape
TITLE: TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG
NOTES: none

- DESIGN:
  - `street` side view, whole scene scrolls right to left: apartments in two parallax rows, sidewalk, flat road at the bottom, street lamps, one car driving left to right. ARASH rises from behind the buildings.
  - `city` perspective road running away from the viewer, apartments across the middle, street lamps on both sides. ARASH rises from behind the buildings.
  - `moon` plain background, moon or sun top right, ARASH drops in from the top.
  - `blocks` voxel terrain for Minecraft videos: cubes with visible top faces in three receding rows, grass blocks with the dirt side fringe, textured dirt, stone, gravel, coal and iron, a sand edged pond, cube trees, torches at night, square sun and moon, flat blocky clouds. Scrolls right to left, ARASH rises from behind the terrain.
- THEME: `night` (dark sky, stars, moon, lit windows, lamps on), `day` (blue sky, sun, clouds, grey buildings, lamps off), `sunset` (purple to orange sky, sun sinking behind the buildings, lamps on), `sunrise` (blue to pink sky, sun rising behind the buildings, lamps on).
- ORIENT is `landscape` (1920x1080, normal YouTube video) or `portrait` (1080x1920, Shorts).
- TITLE is the sentence under the blue underline. Uppercase only, letters, digits and . , ! ? ' - : / & + # % ( ). Landscape fits about 49 characters on one line, portrait wraps to up to 3 lines of about 19 characters. Write `none` for no title.
- NOTES is free text for one-off changes ("no moon this time", "make the title red"). Claude applies them by editing the script for that run, then reverts unless told to keep them.

## Where files go

- TITLE `none`: a reusable base asset, saved as `assets\intros\arash-<design>-<theme>-<orient>.mp4` with its source in `sources\`. These are the only renders kept in the library.
- TITLE set: a per-video render, saved in `videos\<yyyy-mm-dd> <title as slug>\arash-<design>-<theme>-<orient>.mp4` with its `.aseprite` next to it. One folder per video.
- No GIFs. MP4 only: H.264, 30 fps, CRF 14, drop straight into Premiere. The PNG sequence stays in `work\frames\<name>\` (not tracked) if a lossless import is ever needed.

## What Claude does

1. Run from the repo root with the settings above. `-Title none` for no title, otherwise the title in quotes.

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design street -Theme night -Orient landscape -Title "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG"
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design city -Theme sunset -Orient portrait -Title none
```

2. Look at the five check frames in `work\check\<name>-f*.png` and fix anything broken (text overflow, overlap, wrong colors) before reporting.
3. Report the MP4 path, size and duration.

## Fixed design rules (change only when the user asks)

- Landscape canvas 320x180 exported x6 to 1920x1080. Portrait canvas 270x480 exported x4 to 1080x1920. Nearest neighbour scaling only, never blur.
- 30 fps source, 160 frames, last frame held 0.6 s, about 5.9 s total. Everything that scrolls moves a whole number of canvas pixels per frame (the 15 fps version felt laggy).
- ARASH: bold 7x9 glyphs, white with subtle grey gradient, 1 px dark outline, hard shadow offset 2 px (the user asked for a small shadow, do not enlarge).
- Blue underline (`#3aa8ff`) sweeps in left to right after the letters land.
- Title types in under the underline, one character per frame, white 5x7 pixel font with dark shadow, blinking blue cursor while typing.
- Night: moon top right with craters and soft glow, pops in after the underline. Day: sun top right with glow, static. Sunset and sunrise: big sun low behind the buildings, moving down or up during the intro.
- Leave the area under the title empty.
- Timeline: letters 0 to 1.8 s, underline 1.9 to 2.3 s, shine pass 2.0 to 2.9 s, moon 2.1 to 2.5 s, title typing from 2.4 s, hold at the end.
- `street`: near row, road dashes, lamps move 1 px per frame right to left, far row 1 px every 2 frames, clouds about 1 px every 4 frames. Lamps every 80 px. One car left to right at 3 px per frame, one pass every 4.8 s. Nothing else on the road.
- `city`: road scrolls toward the viewer at 0.05 road units per frame. Lamp pairs every 2 road units.
- `blocks`: 8 px cubes in landscape, 9 px in portrait, drawn in cabinet projection (4 row top face and 4 px right face, both skewed 1 px per row). Three depth rows: front moves 1 px per frame right to left, middle 1 px every 2 frames, back 1 px every 3 frames, each row 6 px higher and fogged 20 or 40 percent toward the sky haze. Front row: trees every 7 to 12 blocks with cube canopies, torches every 9 to 11 blocks (none in the day theme, flames flicker every 8 frames), one or two sand edged ponds with a water line that alternates every 15 frames. Sun and moon are squares in this design. Original blocky art only, no copied game textures.

## Files

- `tools\intro.lua` the generator, all designs and themes. Theme table near the top, layout table under it, timeline after that.
- `tools\build.ps1` renders sprite, PNG frames, MP4, check frames. Params: -Design, -Theme, -Orient, -Title, -Name, -Script, -Scale, -Fps.
- `tools\legacy\` older scripts (orange logo, first moon version, 15 fps street), still runnable but with old output paths.
- Aseprite: `C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe`
- ffmpeg is on PATH (winget Gyan.FFmpeg).
