# pixelart

Asset library and prompt manager for 2D pixel art. Every asset is generated from a script, so a new variant is a parameter change, not a redraw.

![Street intro, night theme](docs/sample-street-night.gif)

![Street intro, sunset theme](docs/sample-street-sunset.gif)

The samples are 640x360 GIF previews. The real renders are 1920x1080 or 1080x1920 MP4 at 30 fps.

## Web

- Gallery: open `index.html` or https://a-shalchian.github.io/pixelart/ to preview every render without opening the folder.
- Stream screens for OBS Browser Source, 1920x1080: `web/screens/starting-soon.html`, `brb.html`, `offline.html`. Live clock, optional countdown, theme picked from the real sunrise and sunset at your location. Setup and query params in `prompts/stream-screens.md`.

## Layout

- `assets/` finished base files ready to use. `assets/intros/` holds the intro videos without a title, one MP4 per design, theme and orientation. Designs: street, city, blocks, moon.
- `videos/` one folder per video, named `<yyyy-mm-dd> <title>`, holding the intro rendered with that video's title.
- `sources/` editable `.aseprite` files for the base assets.
- `prompts/` one markdown file per asset family. Each file has a settings block to edit and the steps Claude follows to rebuild it.
- `tools/` generators. `intro.lua` is the Aseprite batch script, `build.ps1` renders a script to sprite, PNG frames, MP4 and check frames. `tools/legacy/` keeps older scripts.
- `work/` frames and check images, ignored by git.

## Requirements

- Aseprite 1.3.17 (the path is set at the top of `tools/build.ps1`).
- ffmpeg on PATH.
- PowerShell.

## Render an asset

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design street -Theme night -Orient landscape -Title none
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design street -Theme sunset -Orient landscape -Title "MY VIDEO TITLE"
```

Parameters: `-Design` (street, city, moon), `-Theme` (night, day, sunset, sunrise), `-Orient` (landscape 1920x1080, portrait 1080x1920), `-Title` (`none` for the base asset, otherwise the text under ARASH), `-Name` (output file base, default `arash-<design>-<theme>-<orient>`), `-Scale`, `-Fps` (default 30), `-Script` (which Lua generator to run).

Output: H.264 MP4, 30 fps, CRF 14, plus the `.aseprite` source. With `-Title none` they go to `assets/intros/` and `sources/`; with a title they go to `videos/<date> <title>/`. Frames and check images land in `work/`.

## Prompts

`prompts/arash-intro.md` is the first prompt. Edit its settings block, then tell Claude "make my intro". Add one file per new asset family in the same shape: settings, steps, fixed design rules.
