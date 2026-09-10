# Portfolio pixel art plan

Proposal. Row 1 (hero bust) is built as of 2026-09-10: `portfolio\public\pixelust.png` (copy of `assets\characterust.png`), shown at 3x by `src\components\PixelBust.tsx` beside the photo stack, breathe only, no blink frame yet. The rest is not built. Tell Claude which rows to build and it renders them with the pixelart pipeline and hands over files plus the integration snippet.

## The site

Repo `C:\Users\ryand\Desktop\portfolio` (GitHub A-Shalchian/pfolio), live at shalchian.dev on Vercel. The other candidate, `Desktop\vy\my-portfolio`, is someone else's Next.js repo, ignored.
Vite 8, React 19, TypeScript, Framer Motion, dnd-kit, Phaser 4. Plain CSS files per component, Virgil hand-drawn font, light and dark theme through CSS variables, accent purple `#863bff`.
A macOS style desktop: splash typewriter, hero (draggable photo plus bio), desktop folders, dock, windows (projects, work, education, contact, blog, browser, github, about, achievements, settings, trash), plus two full page routes: `/world` (Phaser pixel town with Kenney tiles, interiors, minimap) and `/sprite` (sprite lab for the custom character).

## What is already pixel art

- The dock icons (`public/icons/letter_*.png`, trash, more): 512x512 PNGs drawn on a 32 px grid, white rounded tile with a dark glyph, rendered with `image-rendering: pixelated`.
- The custom character in `src/world/sprite.ts`: 16x21 px, 13 palette entries, hand placed rows as strings, 3 directions, 4 outfits (casual, professional, gym, comfy), 4 walk styles, 3 frame walk cycle. This is the self portrait. Head is 11 rows: dark hair with two tufts, skin, 2 px eyes, eyebrows, a chain necklace on the casual torso. `SpriteLab.tsx` holds 15 head variants (fringe, curly, curtains, stubble, shades...) and 6 emotes, so the face is still being iterated.
- The Phaser town itself, built from the Kenney urban tileset (432x288 sheet, 16 px tiles).

So the site does not need pixel art introduced, it needs the pixel layer finished and made consistent: the desktop side (splash, hero, favicon, 404, cards) uses none of it, and the character is 16 px tall which is too small to read as a portrait anywhere except inside the game.

## Proposed pieces, ranked by impact

| # | Where | What | Size (px) | Format | Effort | Generator or hand |
|---|---|---|---|---|---|---|
| 1 | Hero, replaces or sits behind the photo stack | Pixel avatar of Arash, front bust, idle animation (blink every 3 to 5 s, slow breathing, occasional look to the side) | 64x64 base, shown at 192 or 256 | Spritesheet PNG + CSS steps | 2 sessions | Hand placed pixels in a Lua table, exported by build.ps1 |
| 2 | Hero and desktop background, `Background.tsx` option "city" | The street scene from the intro (buildings, lamps, road, car) as a looping wide strip behind the desktop, very low contrast so windows stay readable. Night in dark theme, day in light theme | 320x64 strip, scaled 4x, tiles horizontally | Spritesheet (8 frames of window blink) + CSS background-position steps, or a 6 s WebM loop | 1 session | Generator, reuse intro.lua street code with a `strip` mode |
| 3 | `public/favicon.svg`, apple touch icon, manifest icons | Pixel "A" tile matching the dock icons, plus the avatar face at 16x16 and 32x32 for the tab | 16, 32, 180, 512 | PNG set + ICO | half a session | Generator for the letter tile, hand for the 16x16 face |
| 4 | Splash screen | Replace the plain typewriter with the ARASH letter drop from the intro on the site's paper background, then the fly to corner. Keep it under 1.5 s | 320x180 base, x4 | WebM with alpha (VP9) plus PNG poster, or Lottie style spritesheet | 1 session | Generator, intro.lua letters layer only, transparent |
| 5 | 404 page (none exists, Vercel shows its own) | The avatar standing on the street scene at night holding a "404" sign, lamp flickering, link home | 320x180 base, x4 | Spritesheet + CSS steps | 1 session | Generator for scene, hand for the sign pose |
| 6 | Project cards in `ProjectsPanel.tsx` | 64x40 pixel thumbnail per project (a tiny mock of the app: a storefront for GBC Market, a vault door for API Key Vault, a flame streak for StreakCode, a terminal for Arash Terminal...), hover plays a 4 frame wiggle | 64x40, shown 2x | One spritesheet for all projects, CSS steps on hover | 2 sessions for 15 projects | Hand drawn icons, generator only for the sheet packing |
| 7 | About window and Work window | Small scene headers: the desk from the Phaser house interior as a 96x32 banner, the gym rack for skills | 96x32, x3 | PNG | half a session | Generator, from the existing interior tiles |
| 8 | Skills tags in `AboutPanel.tsx` | 12x12 pixel icons for the 18 skills instead of text only (React atom, TS box, Node hexagon...) | 12x12, x2 | Single spritesheet, CSS background-position | 1 session | Hand drawn, 18 icons |
| 9 | Loading state for the Phaser world and for the GitHub panel fetch | Avatar walking in place, 3 frames, already exists as the walk cycle | 16x21 x4 | Spritesheet + CSS steps | 20 minutes | Already in sprite.ts, just export the frames |
| 10 | Section dividers and window chrome | 1 px dotted pixel rule between window sections, pixel corner brackets on focused window | CSS only, 4x4 tile | PNG tile as border-image | 20 minutes | Hand, trivial |
| 11 | Footer or dock hint | The car from the intro driving across the bottom edge once a minute | 26x11, x3 | Spritesheet + CSS keyframes | 30 minutes | Already drawn in intro.lua |
| 12 | Achievements panel | 16x16 pixel badges replacing the emoji (15 achievements, 4 rare with a gold rim) | 16x16, x2 | Spritesheet | 1 session | Hand drawn |
| 13 | OG image | 1200x630 pixel banner: ARASH letters, street scene, avatar. The tag in index.html points at `/og-image.png` which does not exist | 1200x630 | PNG | 30 minutes once 1 and 2 exist | Generator |

Rows 1, 2, 3, 13 change how the site reads at first glance. Rows 6 and 8 are the biggest amount of hand drawing. Rows 9, 10, 11 are nearly free.

## Avatar plan

Reference: a photo (the hero `public/img1.jpg` 538x575 works, one more front facing photo in good light would help), plus the current 16 px head (`ARASH_HEAD` in sprite.ts) so the new one stays recognisably the same character. Things the small sprite already encodes: dark hair with two raised tufts at the top, thick eyebrows, chain necklace, dark tee. Keep those.

Sizes:
- 64x64 bust (head and shoulders) for hero, about window, OG image. Shown at 3x or 4x with `image-rendering: pixelated`.
- 32x32 head only for window title bars, comments, GitHub panel.
- 16x16 head for favicon and tab. Drawn separately, not downscaled.
- The existing 16x21 full body stays for the Phaser world. Later, a 32x42 full body idle (blink, breathing, weight shift) if the world zoom allows it.

Style options, pick one:
- A. Front facing bust, flat shading, 3 tones per material, dark outline. Matches the dock icons. Recommended.
- B. Three quarter view bust with the chain and hoodie, more detail, reads as a portrait, harder to keep consistent with the 16 px sprite.
- C. Full body idle on a transparent background, waving on hover. Fun, but small on screen.

Build: rows of characters in a Lua table like the ARASH glyphs, palette keyed by letter, one table per frame (idle, blink, glance left, glance right). `build.ps1 -Script tools\avatar.lua` exports the sheet and a scaled preview to `work\check` so we iterate by looking at it. First pass is Claude drawing from the photo, then the user marks what is off (hair, jaw, eyes) and it gets corrected pixel by pixel. Expect 3 or 4 rounds.

## Integration notes

- Spritesheet in, CSS out:

```css
.avatar {
  width: 64px;
  height: 64px;
  background: url(/pixel/avatar.png) 0 0 no-repeat;
  background-size: auto 100%;
  image-rendering: pixelated;
  transform: scale(3);
  transform-origin: top left;
  animation: avatar-idle 4s steps(8) infinite;
}
@keyframes avatar-idle { to { background-position: -512px 0; } }
```

  `steps(n)` with n = frame count, sheet width = frame width x n. Scale with `transform` or an integer `width` so pixels stay square; never scale by a fraction. Keep `image-rendering: pixelated` on every pixel image, the dock already uses a `.pixelated` class, reuse it.
- For anything with more than about 16 frames (splash, background loop) use a VP9 WebM with alpha (`ffmpeg -c:v libvpx-vp9 -pix_fmt yuva420p`) with a PNG poster for Safari, which does not do alpha WebM. Safari gets the static poster.
- A tiny React component, `<PixelSprite sheet frames fps scale />`, sets those CSS values from props so every piece uses the same code path.
- File size targets: sheets under 60 KB, WebM loops under 400 KB, favicon set under 20 KB. Pixel PNGs compress well because of flat colors, run them through `oxipng` or `pngquant` anyway.
- Dark and light theme: render two palettes from the same Lua table (the theme system in intro.lua already does this), name them `*-light.png` and `*-dark.png`, swap with the existing `[data-theme="dark"]` selector.
- Files go in `portfolio/public/pixel/`. Sources stay in the pixelart repo under `sources/portfolio/`, prompts under `prompts/`.

## Problems noticed while reading

- `index.html` and the JSON-LD point to `https://shalchian.dev/og-image.png`, but `public/` has no `og-image.png`. Link previews on X, LinkedIn, Discord show nothing. Row 13 fixes it.
- `apple-touch-icon` points at an SVG. iOS ignores SVG there and shows a screenshot instead. Needs a 180x180 PNG.
- No 404 route. `vercel.json` only rewrites `/world` and `/sprite`, so any other path gets the Vercel default 404 page.
- `README.md` is still the Vite template.
- Tech icons in `ProjectsPanel.tsx` load from jsdelivr and simpleicons at runtime. Two third party hosts for 20 tiny SVGs, and the cards flicker while they load. Row 8 removes the dependency.
- `public/img3.jpg` (155 KB) and `img4.jpg` (100 KB) are shipped but only `img1.jpg` is used by `PhotoStack.tsx`. Check `FolderContent.tsx` before deleting.
- `content.ts` in the Phaser world still has placeholder lines ("edit content.ts with real details", "Paceify" project that is not in the projects list).
- `siteConfig.projects` says the portfolio repo is `A-Shalchian/Portfolio`, git remote says `pfolio`.
- Hero desc text is hardcoded in `App.tsx` while the bio lives in `config/portfolio.ts`. Two places to edit.
