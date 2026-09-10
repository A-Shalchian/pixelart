# Stream screens

Three browser pages for OBS that show the street scene from the intro, live, with the ARASH logo, a big label, a clock and an optional countdown. The scene picks night, day, sunset or sunrise from the real time.

- `web\screens\starting-soon.html` label STARTING SOON, countdown prefix STARTING IN
- `web\screens\brb.html` label BE RIGHT BACK, countdown prefix BACK IN
- `web\screens\offline.html` label STREAM OFFLINE, countdown prefix NEXT STREAM IN

The gallery `index.html` at the repo root links all three with theme buttons and lists every MP4 in the library.

## Add to OBS

1. Sources, plus, Browser.
2. URL: the local file, for example `file:///C:/Users/ryand/Desktop/pixelart/web/screens/starting-soon.html`, or the GitHub Pages URL `https://a-shalchian.github.io/pixelart/web/screens/starting-soon.html` once Pages is on.
3. Width 1920, height 1080. Leave FPS at 30 or set 60, the scene steps at 30 fps either way.
4. Add query params to the URL as needed, see below.
5. Local file is safest for streaming (no network). Refresh the source after editing the files.

## Query params

Append `?a=b&c=d` to the URL.

- `theme=night|day|sunset|sunrise` force a theme, otherwise it follows the time of day.
- `tz=America/Toronto` force a timezone for the clock and the day cycle. Default is the PC's own zone, which is what OBS uses.
- `lat=35.68&lon=139.69` location for sunrise and sunset (west is negative). Default is Toronto. Pair it with `tz=` when the location is in another zone, for example `?tz=Asia/Tokyo&lat=35.68&lon=139.69`.
- `clock=12|24|off` clock style, default 12 hour.
- `until=21:30` countdown to that wall clock time today. Shows the prefix plus MM:SS (or H:MM:SS) and switches to the label when it reaches zero. Ignored if the time already passed.
- `label=TEXT` replace the big label. `prefix=TEXT` replace the countdown prefix.
- `sub=TEXT` small line under the clock, for example `sub=BACK TOMORROW 7PM`.
- `logo=0` hide the ARASH logo.

Text is uppercase pixel font, letters, digits and . , ! ? ' - : / & + # % ( ).

## Day cycle

`web\js\daycycle.js` computes sunrise and sunset for a location with the NOAA solar formula, then:

- 45 min before sunrise to 30 min after: sunrise theme
- 30 min before sunset to 45 min after: sunset theme
- between: day, sun moves along an arc from behind the buildings up to the top right and back down
- otherwise: night with the moon

It re-checks every minute, so a stream that runs through sunset changes theme on its own.

Change location: `lat=` and `lon=` in the URL, or edit `LOCATION` at the top of `daycycle.js` for the default (Toronto 43.65, -79.38). Fixed hours instead of the real sun: set `FIXED` in the same file. Timezone: the browser's local zone, override per URL with `tz=`. In OBS on your own PC that is already your zone. A viewer opening the Pages URL sees their own local time and zone, but the default sun times stay Toronto unless they pass `lat=` and `lon=`.

On stream the page is baked into the video on your PC, so every viewer sees your clock. A countdown is the one thing that reads the same for everyone.

## Gallery manifest

`index.html` reads `web\manifest.js`. Regenerate it after adding renders:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\ryand\Desktop\pixelart\tools\manifest.ps1
```

It scans `assets\intros\*.mp4` and `videos\*\*.mp4` and writes both `web\manifest.json` and `web\manifest.js` (the .js one is what the page loads, so it also works when opened as a local file).

## Files

- `web\js\pixelfont.js` 5x7 text font and the 7x9 ARASH glyphs.
- `web\js\scene.js` the street scene, themes table copied from `tools\intro.lua`. Keep the two in sync when colors change.
- `web\js\daycycle.js` sunrise, sunset, theme choice, timezone handling.
- `web\js\screen.js` page runner: params, clock, countdown, 30 fps loop.
- `web\css\screen.css` full viewport canvas, pixelated scaling.
