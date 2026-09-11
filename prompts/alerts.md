# Stream alerts

A browser page for OBS that pops a pixel panel at the top of the screen when someone follows, subs, gifts, raids or sends bits. The panel drops in with the same bounce as the intro letters, shows the bust on a light square, the event label in the event colour, the name typed in one letter per frame, a line of detail, then slides back up. Alerts queue, one at a time. Short square wave blip on show.

- `web\alerts\alert.html` the page. Canvas 320x180 scaled to the source, transparent background.
- `web\js\alert.js` runner. `web\css\alert.css` layout.

## Try it

Open `index.html`, Stream pack tab, Demo loop. Or directly:

```
web/alerts/alert.html?demo=1&bg=2a3a2a
```

`demo=1` cycles fake alerts of every type. `bg=` paints a background so you can see it in a normal tab. Leave `bg` out in OBS.

## Add to OBS

1. Sources, plus, Browser.
2. URL: `file:///C:/Users/ryand/Desktop/pixelart/web/alerts/alert.html` or the Pages URL `https://a-shalchian.github.io/pixelart/web/alerts/alert.html`.
3. Width 1920, height 1080. Tick "Control audio via OBS" if you want the blip in the stream mix, or add `?sound=0`.
4. Test with the Interact button, or add `?type=follow&name=Test` to the URL and refresh the source.

## Query params

- `type=follow|sub|gift|raid|bits` with `name=` and `text=` shows one alert on load.
- `demo=1` loops fake alerts.
- `hold=4` seconds on screen before it slides out.
- `y=16` panel top in canvas pixels (canvas is 320x180, so 16 is 96 px at 1080p).
- `sound=0` mute.
- `bust=` path to another PNG for the portrait, default `assets/character/bust.png`.
- `bg=hex` page background for previews.

## Firing real alerts

The page has no Twitch login of its own. It exposes one function:

```js
window.PixelAlert.show({ type: "sub", name: "Mossy", text: "TIER 1, 3 MONTHS" });
```

Ways to call it:

1. StreamElements or Streamlabs custom alert. Both accept custom HTML, CSS and JS in their alert box widget. Paste the canvas, the two script files inline, and call `PixelAlert.show` from their event hook (`onEventReceived` in StreamElements) with the event's type and name. The page does the drawing, their service does the Twitch side.
2. Streamer.bot or a small local script with Twitch EventSub. On each event, open the browser source URL with `?type=&name=&text=` and refresh it, or run `PixelAlert.show` through OBS's browser source scripting.
3. Twitch EventSub directly in the page. Needs a registered Twitch app client id, an OAuth token with `moderator:read:followers` and `channel:read:subscriptions`, and a WebSocket to `wss://eventsub.wss.twitch.tv/ws`. Around 80 lines of JavaScript, ask for it when you want that and I add a `web\js\twitch.js`.

## Colours

| Type | Label | Colour |
| --- | --- | --- |
| follow | NEW FOLLOWER | blue 3aa8ff, the underline blue |
| sub | NEW SUB | gold ffd36b |
| gift | GIFTED SUBS | green 5ce08a |
| raid | RAID | orange ff6a3a |
| bits | BITS | purple b48cff |

Panel fill 16162a, edge 3c3c58, outline 05050c, shadow 2 px. Light square e8e4dc with edge cfc9be, same as the character panel. Change any of it in `TYPES` and the constants at the top of `alert.js`.
