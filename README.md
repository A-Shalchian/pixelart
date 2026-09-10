# pixelart

Asset library and prompt manager for 2D pixel art. Every asset is generated from a script, so a new variant is a parameter change, not a redraw.

## Layout

- `assets/` finished files ready to use. `assets/intros/` holds video intros as MP4 and GIF.
- `sources/` editable `.aseprite` files, one per rendered asset.
- `prompts/` one markdown file per asset family. Each file has a settings block to edit and the steps Claude follows to rebuild it.
- `tools/` generators. `intro.lua` and `street.lua` are Aseprite batch scripts. `build.ps1` renders a script to sprite, PNG frames, MP4, GIF and check frames. `tools/legacy/` keeps older scripts.
- `work/` frames and check images, ignored by git.

## Requirements

- Aseprite 1.3.17 (the path is set at the top of `tools/build.ps1`).
- ffmpeg on PATH.
- PowerShell.

## Render an asset

```powershell
cd C:\Users\ryand\Desktop\pixelart
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Design city -Orient landscape -Title "MY VIDEO TITLE" -Name my-intro
powershell -ExecutionPolicy Bypass -File .\tools\build.ps1 -Script .\tools\street.lua -Design street -Orient landscape -Title none -Name my-street-intro
```

Parameters: `-Design` (street, city, moon), `-Orient` (landscape 1920x1080, portrait 1080x1920), `-Title` (`none` for no title; an empty string is dropped by `powershell -File`), `-Name` (output file base), `-Scale` (override the export scale), `-Script` (which Lua generator to run).

Outputs: `assets/intros/<name>.mp4`, `assets/intros/<name>.gif`, `sources/<name>.aseprite`, `work/frames/<name>/f1.png` to `f80.png`, `work/check/<name>-f*.png`.

## Prompts

`prompts/arash-intro.md` is the first prompt. Edit its settings block, then tell Claude "make my intro". Add one file per new asset family in the same shape: settings, steps, fixed design rules.
