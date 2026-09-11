# Twitch emotes

Meme emotes drawn at 28x28 so one drawing pixel is one screen pixel in chat. Static ones export as PNG, animated ones as GIF, each at 28, 56 and 112 px with a transparent background. No extension needed, these upload straight into Twitch's own emote slots. All original pixel drawings of the meme idea, no copied images and no real faces, which is what Twitch's emote rules require.

## Sets

Follower emotes (anyone who follows can use them, 5 slots):

| File | Suggested code | Drawing | Meme |
| --- | --- | --- | --- |
| `follower/hi` | arashHi | shiba head, tongue out, HI badge | Doge |
| `follower/gg` | arashGG | two fists bumping, sparks, GG badge | fist bump, GG |
| `follower/lul` | arashLUL | skull with teeth | 💀 "I'm dead" |
| `follower/pog` | arashPog | komodo head, jaw open | Komodo Hype, Twitch's PogChamp |
| `follower/f` | arashF | F keycap with a candle | Press F to pay respects |

Subscriber emotes (tier 1 slots):

| File | Suggested code | Drawing | Meme |
| --- | --- | --- | --- |
| `sub/stonks` | arashStonks | green arrow up and right, STONKS badge | Stonks |
| `sub/deal` | arashDeal | pixel sunglasses, DEAL WITH IT | Deal With It |
| `sub/clown` | arashClown | clown face, rainbow wig | 🤡 clown moment |
| `sub/copium` | arashCopium | green gas tank labelled COPIUM | Copium |
| `sub/vibe` | arashVibe | grey cat at a table, paws down | Bongo cat, vibing cat |
| `sub/rat` | arashRat | grey rat, half closed eyes, SUS badge | Skyblock rat, sus |

Animated (GIF, sub slots, Twitch caps them at 60 frames and 1 MB, all of these are under 10 KB):

| File | Suggested code | Drawing and motion | Meme |
| --- | --- | --- | --- |
| `sub/67-anim` | arash67 | two palms up go up and down against each other beside a 6 and a 7 | 67, the 67 kid |
| `sub/deal-anim` | arashDealWithIt | glasses drop onto the doge, DEAL WITH IT pops | Deal With It |
| `sub/vibe-anim` | arashBongo | cat head bobs, paws hit the table in turn | Bongo cat, catJAM |
| `sub/scuba-anim` | arashScuba | cat in a dive mask with a tank, one paw on the nose, other paw waves, knees open and close | Scuba cat, the scuba dance (h5wk, Oct 2025) |
| `sub/huh-anim` | arashHuh | cat with wide eyes, head tilts, HUH? blinks | HUH cat |
| `sub/spin-anim` | arashSpin | cat head turns front, right, back, left | spinning cat, oiia cat |
| `sub/ratjam-anim` | arashRatJam | rat headbangs with a note | ratJAM |
| `sub/icant-anim` | arashICANT | skull shakes, tears run | ICANT, skull crying laughing |
| `sub/banana-anim` | arashBanana | cat in a banana suit, sad eyes, tears grow | Banana cat |
| `sub/shark-anim` | arashTralalero | blue shark on three sneakered legs, walks | Tralalero Tralala, Italian brainrot |
| `sub/croc-anim` | arashBombardiro | crocodile headed plane bobs, drops a bomb | Bombardiro Crocodilo, Italian brainrot |
| `sub/sahur-anim` | arashSahur | wooden log with a face swings a bat | Tung Tung Tung Sahur, Italian brainrot |
| `sub/cappuccina-anim` | arashCappuccina | coffee cup with a face and a pink tutu twirls | Ballerina Cappuccina, Italian brainrot |
| `sub/aura-anim` | arashAura | cat in shades, +1000 then AURA float up, sparkles | aura farming, +1000 aura |
| `sub/sleep-anim` | arashSleep | cat with shut eyes, Z Z Z rise | Bedge, sleepy chat |
| `sub/sweat-anim` | arashSweat | scared cat, sweat drop falls | monkaS, nervous |
| `sub/clap-anim` | arashClap | two paws clap, sparks, CLAP | Clap, peepoClap |
| `sub/pray-anim` | arashPray | cat with paws together, sparkle blinks | Prayge |
| `sub/modcheck-anim` | arashModCheck | cat eyes dart left and right with a ? | modCheck |
| `sub/cooked-anim` | arashCooked | frying pan on fire, COOKED | cooked, "chat we are cooked" |
| `sub/potato-anim` | arashPotato | baked potato in ski goggles bobs, steam | Baked Potato With Ski Goggles (2026 AI meme) |
| `sub/sadge-anim` | arashSadge | cat with sad eyes, one tear falls | Sadge |

Files: `assets\emotes\<set>\<name>-28.png`, `-56.png`, `-112.png`, and `<name>-anim-28.gif`, `-56.gif`, `-112.gif`. Preview sheet at 4x on the light panel colour: `assets\emotes\preview.png`. Sources: `sources\emotes\<set>-<name>.aseprite`, animated ones end in `-anim`.

The older set drawn from the user's face is kept in `assets\emotes\face\` with `face-preview.png`, sources `sources\emotes\face-*.aseprite`, script `tools\emotes.lua` and `tools\emotes.ps1`.

## Upload to Twitch

1. Creator Dashboard, Viewer Rewards, Emotes.
2. Set the emote prefix once (letters only, for example `arash`). Twitch adds the code after it.
3. Subscriber emotes tab, Add emote, upload the 28, 56 and 112 files as the three sizes. Same on the follower tab. Animated emotes go in the animated section with the three GIFs. Uploading only the 112 lets Twitch shrink it, which blurs pixel art, so give it all three.
4. Codes must be unique across Twitch, so if `arashPog` is taken pick another word.

Twitch rules: PNG or GIF, under 1 MB each, exact sizes 28, 56, 112, square. Affiliate or Partner needed for any emote slots, animated slots too.

## Re-render

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\ryand\Desktop\pixelart\tools\memes.ps1
```

Runs `tools\memes.lua` in Aseprite, exports the three sizes (PNG or GIF), then Pillow builds `preview.png` and prints the frame count and byte size of every GIF. Look at the preview after every change. For motion, dump frames to a strip: Pillow, `Image.open(gif).seek(i)`.

## How the drawing works

Everything is in `tools\memes.lua`.

- `PAL` maps one letter to one hex colour. Add a letter there before using it.
- A drawing is a list of rows, one letter per pixel, `.` transparent. Rows shorter than 28 are padded on the right, so only the left edge has to be exact. A row wider than the canvas stops the script and prints it.
- An emote is a list of frames, a frame is a list of parts `{ grid, x, y }` drawn in order. `static(group, name, parts)` makes a one frame emote. Animated emotes set `anim = true` and `duration` in seconds per frame.
- Helpers: `badge3("TEXT")` white 3x5 letters with a 1 px outline, `badge5("GG")` the 5x7 font (only 6, 7 and G defined), `mirror(rows)`, `blank(w, h)`, `setCell`, `getCell`, `outline(rows)` adds an outline around anything painted. The stonks arrow is drawn by code with those.
- Drawings: `DOGE`, `SKULL`, `KOMODO`, `FKEY`, `FIST`, `STONKS`, `GLASSES`, `CLOWN`, `TANK`, `CAT_HEAD`, `CAT_SIDE`, `CAT_BACK`, `CAT_BODY`, `PAW`, `TABLE`, `RAT`, `HAND_UP`, `SHARK`, `CROCPLANE`, `LOG`, `CUP_B`, `POTATO`, `PAN`, `FLAME_A`, `FLAME_B`. Cat expressions are 15x3 overlays at (9, 6) relative to the head: `EYES_OPEN`, `EYES_WIDE`, `EYES_SCARED`, `EYES_SAD`, `EYES_LINE`, `EYES_LEFT`, `EYES_RIGHT`, plus `MOUTH_FLAT`, `MOUTH_FROWN`, `MOUTH_O`, `SHADES_S`. Reuse them in new frames, for example the deal animation is `DOGE` plus `GLASSES` at a falling `y`.
- `anim(group, name, seconds_per_frame, frames)` adds an animated emote. `badge3` knows A to Z, digits, space, + ? and !.
- `EMOTES` lists every emote. Add a line there, or a `do ... end` block for an animated one.
