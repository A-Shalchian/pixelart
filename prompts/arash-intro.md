# Arash intro generator

How to use: edit the settings block below, then tell Claude "make my intro" or "run the arash intro prompt".
Claude reads this file, builds the intro, checks it, and reports the output files.

## Settings (edit per video)

DESIGN: street
ORIENT: landscape
TITLE: TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG
NAME: arash-intro-street-landscape
NOTES: none

- DESIGN:
  - `street` side view, whole scene scrolls right to left: apartments in two parallax rows, sidewalk, flat road at the bottom, street lamps, one car driving left to right. ARASH rises from behind the buildings. Landscape only.
  - `city` perspective road running away from the viewer, apartments across the middle, street lamps on both sides. ARASH rises from behind the buildings. Landscape and portrait.
  - `moon` plain dark background, moon top right, ARASH drops in from the top. Landscape and portrait.
- ORIENT is `landscape` (1920x1080, normal YouTube video) or `portrait` (1080x1920, Shorts).
- TITLE is the sentence under the blue underline. Uppercase only, letters, digits and . , ! ? ' - : / & + # % ( ). Landscape fits about 49 characters on one line, portrait wraps to up to 3 lines of about 19 characters. Write `none` for no title (a clean version to reuse). On the command line pass `-Title none`, an empty string gets dropped by `powershell -File`.
- NAME is the output filename base. Use something per video, for example `intro-dungeon-fail`, so old renders are not overwritten.
- NOTES is free text for one-off changes ("no moon this time", "make the title red"). Claude applies them by editing the script for that run, then reverts unless told to keep them.

## What Claude does

1. Run from the repo root, with the settings above. `city` and `moon` use `tools\intro.lua` (the default), `street` uses `tools\street.lua`:

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Script .\tools\street.lua -Design street -Orient landscape -Title "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG" -Name arash-intro-street-landscape
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design city -Orient portrait -Title none -Name arash-intro-city-portrait-notext
```

2. Look at the five check frames in `work\check\<NAME>-f*.png` and fix anything broken (text overflow, overlap, wrong colors) before reporting.
3. Report these files to the user:
   - `assets\intros\<NAME>.mp4` 1920x1080 (landscape) or 1080x1920 (portrait), 30 fps, about 6 seconds. Main deliverable for Premiere.
   - `assets\intros\<NAME>.gif` same size.
   - `sources\<NAME>.aseprite` editable source.
   - `work\frames\<NAME>\f1.png` to `f80.png` PNG sequence at 15 fps, for image sequence import (not tracked by git).

## Fixed design rules (change only when the user asks)

- Landscape canvas 320x180 exported x6 to 1920x1080. Portrait canvas 270x480 exported x4 to 1080x1920. Nearest neighbour scaling only, never blur.
- ARASH: bold 7x9 glyphs, white with subtle grey gradient, 1 px dark outline, hard shadow offset 2 px (the user asked for a small shadow, do not enlarge).
- Blue underline (`#3aa8ff`) sweeps in left to right after the letters land.
- Title types in under the underline, 2 characters per frame, white 5x7 pixel font with black shadow, blinking blue cursor while typing.
- Moon top right with craters and soft glow, pops in after the underline. The user likes it, keep it.
- Leave the area under the title empty.
- Timeline: letters 0 to 1.8 s, underline 1.9 to 2.3 s, shine pass 2.0 to 2.9 s, moon 2.1 to 2.5 s, title typing from 2.4 s, hold at the end.
- 15 fps source, 80 frames, last frame held 0.6 s.
- `street`: scene scrolls right to left, near row 1.5 canvas px per frame, far row half that. Street lamps every 80 canvas px: pole with foot, curved arm over the road, lamp head, soft light cone onto the road. One car left to right about every 3 s. Nothing else on the road.
- `city`: road scrolls toward the viewer at 0.1 road units per frame (the user said the first version was too fast). Street lamps in pairs every 2 road units.

## Files

- `tools\intro.lua` city and moon designs. Layout block near the top, colors under it, timeline after that.
- `tools\street.lua` street design, same parameters and timeline.
- `tools\build.ps1` renders sprite, PNG frames, MP4, GIF, check frames. Params: -Design, -Orient, -Title, -Name, -Script, -Scale (default 6 for landscape, 4 for portrait).
- `tools\legacy\` older landscape scripts (orange logo, first moon version), still runnable but with old output paths.
- Aseprite: `C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe`
- ffmpeg is on PATH (winget Gyan.FFmpeg).
