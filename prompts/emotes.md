# Twitch emotes

Eleven emotes of the pixel character, drawn at 28x28 so one drawing pixel is one screen pixel in chat. Exported at 28, 56 and 112 px, transparent background, PNG. No extension needed, these upload straight into Twitch's own emote slots.

## Sets

Follower emotes (anyone who follows can use them, up to 5 slots):

| File | Suggested code | Face |
| --- | --- | --- |
| `follower/hi` | arashHi | smile, waving hand |
| `follower/gg` | arashGG | happy eyes, grin, GG badge |
| `follower/lul` | arashLUL | laughing, tears |
| `follower/pog` | arashPog | wide eyes, open mouth |
| `follower/f` | arashF | sad brows, frown, tear, F badge |

Subscriber emotes (tier 1 slots, more open up with sub points):

| File | Suggested code | Face |
| --- | --- | --- |
| `sub/love` | arashLove | heart eyes |
| `sub/rage` | arashRage | angry brows, gritted teeth, anger mark |
| `sub/cry` | arashCry | closed sad eyes, tear streams |
| `sub/sip` | arashSip | half closed eyes, cup |
| `sub/cool` | arashCool | sunglasses, smirk |
| `sub/king` | arashKing | crown |

Files: `assets\emotes\<set>\<name>-28.png`, `-56.png`, `-112.png`. Preview sheet at 4x on the light panel colour: `assets\emotes\preview.png`. Sources: `sources\emotes\<set>-<name>.aseprite`.

## Upload to Twitch

1. Creator Dashboard, Viewer Rewards, Emotes.
2. Set the emote prefix once (letters only, for example `arash`). Twitch adds the code after it.
3. Subscriber emotes tab, Add emote, upload the 28, 56 and 112 files as the three sizes. Do the same for follower emotes on that tab. Uploading only the 112 lets Twitch shrink it, which blurs pixel art, so give it all three.
4. Codes must be unique across Twitch, so if `arashPog` is taken pick another word.

Twitch rules: PNG, under 1 MB each, exact sizes 28, 56, 112, square. Affiliate or Partner needed for any emote slots.

## Re-render

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\ryand\Desktop\pixelart\tools\emotes.ps1
```

Runs `tools\emotes.lua` in Aseprite, exports the three sizes, then Pillow builds `preview.png`. Look at the preview after every change.

## How the drawing works

Everything is in `tools\emotes.lua`.

- `PAL` is the character palette plus emote colours (tears `b`, hearts `q`, gold `y` `Y`, glasses `g` `G`, cup `v` `V`, anger `r` `R`, open mouth `M`).
- `BASE` is the 28 row head, one letter per pixel, rows of exactly 28 characters. Rows 0 to 7 hair, 8 to 10 fringe, 12 brows, 14 and 15 eyes, 16 and 17 nose, 19 and 20 mouth, 21 to 24 jaw with the mullet, 25 to 27 collar and tee.
- Expression rows are the 20 cells between the outline columns, wrapped by `face()`. Named sets: `EYES_HAPPY`, `EYES_SAD`, `BROWS_SAD`, `BROWS_ANGRY`, `MOUTH_SMILE`, `MOUTH_GRIN`, `MOUTH_OPEN`, `MOUTH_LAUGH`, `MOUTH_FROWN`, `MOUTH_WOBBLE`, `MOUTH_TEETH`, `MOUTH_SMIRK`. `merge()` combines them.
- Overlays (`HAND`, `CUP`, `STEAM`, `GLASSES`, `CROWN`, `ANGER`) are small grids drawn on top at `x, y`. `badge("GG", x, y)` draws white 5x7 letters with a 1 px outline.
- `EMOTES` lists each emote: group, name, replaced rows, overlays. Add a line there for a new one.

A wrong row length stops the script and prints the row and the count it found.
