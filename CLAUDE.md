# pixelart, project instructions for Claude

Read this first in every session. It is the master prompt for the repo. Per asset family, the detailed prompt is in `prompts\`.

## What this repo is

Asset library and prompt manager for the user's 2D pixel art: YouTube intro videos, OBS stream screens, a pixel character of the user, and future pieces. Everything is generated from scripts, so a new variant is a parameter change. Owner: Arash (GitHub A-Shalchian). Public repo, GitHub Pages serves the repo root at https://a-shalchian.github.io/pixelart/.

## How the user works with it

- Intro for a video: the user edits the settings block in `prompts\arash-intro.md` (DESIGN, THEME, ORIENT, TITLE, NOTES) and says "make my intro". Run `tools\build.ps1` with those values, look at the check frames, report the MP4 path.
- Stream screens: `prompts\stream-screens.md`. Web pages, no render step. Changes go in `web\`.
- Character: `prompts\character.md`. Pixel rows in `tools\character.lua`, render with `tools\character.ps1`, results in `assets\character\` and the Character tab of `index.html`. Fix likeness by editing rows, then re-render and look at the 8x PNG.
- Stinger: `prompts\stinger.md`. `tools\stinger.ps1 -Theme night|day` renders `tools\stinger.lua`, writes WebM and MOV with alpha plus a demo MP4 to `assets\stinger\`. Check frames in `work\check\`.
- Alerts: `prompts\alerts.md`. Browser page `web\alerts\alert.html`, runner `web\js\alert.js`. Demo with `?demo=1&bg=2a3a2a`.
- Emotes: `prompts\emotes.md`. Meme emotes in `tools\memes.lua`, render with `tools\memes.ps1`, PNG and GIF in `assets\emotes\follower\` and `assets\emotes\sub\`, look at `assets\emotes\preview.png`. Original drawings of meme ideas only, no copied images, no real faces (Twitch rejects both). Propose new ones with the meme source before drawing, the user approves first. The old face set lives in `assets\emotes\face\` (`tools\emotes.lua`, `emotes.ps1`).
- Mikey (the user's dog): `prompts\mikey.md`. Code-built head in `tools\mikey.lua`, render with `tools\mikey.ps1`, PNGs at 1x, 8x, 16x plus lying GIF in `assets\mikey\`, look at `assets\mikey\preview.png`. Photos were in `Downloads\Telegram Desktop\photo_*_2026-09-11_*.jpg`.
- Portfolio ideas: `prompts\portfolio-pixel-art.md` is a proposal for the user's site (repo `Desktop\portfolio`, shalchian.dev). Do not touch that repo unless asked.
- After any change: run `tools\manifest.ps1` (build.ps1 does it), commit, push to `origin main`. The user allowed pushing. Pages rebuilds in about a minute.

## Rules the user set (do not change without asking)

- Library keeps only renders without a title, MP4 only, no GIFs (the two GIFs in `docs\` are README previews, keep those). Titled renders go to `videos\<date> <title slug>\`.
- 30 fps native with whole-pixel movement. The user found 15 fps doubled to 30 laggy.
- ARASH letters: white, 1 px outline, 2 px shadow. The user asked for a small shadow.
- Moon top right is liked. Blue underline is liked. Area under the title stays empty.
- Street design scrolls right to left, one car, nothing else on the road unless asked.
- Blocks design must read as a voxel world, not a flat platformer. Original art only, no copied game textures.
- Character: drawn from the user's photos in `Desktop\portfolio\public\img1..4.jpg`, never from the old 16 px sprite in the portfolio. Hair on the forehead, mullet, thin eyebrows. Show it on light backgrounds.
- Writing: no em dashes anywhere, plain sentences, no AI style filler. Commit messages plain, no co-author trailer, no mention of AI.
- Ask before deleting anything outside `work\`. Never run a wildcard delete after a `cd` you have not verified.

## Tools and paths

- Aseprite 1.3.17 batch mode: `C:\Users\ryand\Downloads\Software\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.v1.3.17\Aseprite.exe`. Launch it with `Start-Process -Wait` and redirected output, it detaches from the console. Aseprite does not need to be open.
- ffmpeg on PATH (winget Gyan.FFmpeg). Python 3.10 with Pillow for sheets and GIFs.
- `tools\build.ps1 -Design street|city|blocks|moon -Theme night|day|sunset|sunrise -Orient landscape|portrait -Title none|"TEXT"`. Pass `-Title none`, an empty string is dropped by `powershell -File`.
- Check frames land in `work\check\<name>-f*.png`, look at them with the Read tool before reporting. `work\` is gitignored.
- To test the web pages in Chrome, serve the repo with `python -m http.server` (the extension refuses file:// URLs), then stop the server and close the tab.

## Layout

```
assets/intros/     base intro MP4s, arash-<design>-<theme>-<orient>.mp4
assets/character/  bust and idle sprites
assets/stinger/    stinger webm (OBS), mov (Premiere), demo mp4
assets/mikey/      pixel Mikey, six moods and lying idle
assets/emotes/     twitch emotes, follower/ and sub/ (memes, png + anim gif), face/ (old set), three sizes each, preview.png
sources/           .aseprite files
videos/            per video renders with titles
prompts/           one prompt file per asset family
tools/             intro.lua, character.lua, build.ps1, character.ps1, manifest.ps1, legacy/
web/               stream screens and gallery scripts, manifest.js
docs/              README preview GIFs
index.html         gallery, tabs Intros / Stream screens / Character / Stream pack
```

## Session notes

- Start sessions inside this folder so the diff panel works. Sessions started in `C:\Users\ryand` do not show up in `--resume` here.
- The user streams Hypixel Skyblock and makes YouTube videos and Shorts. Landscape 1920x1080 is the main format.
