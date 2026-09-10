// Stream screen runner: scene + ARASH logo + label + clock + countdown.
// Query params: label, sub, clock (12, 24, off), until (HH:MM), prefix, tz, lat, lon, theme (night, day, sunset, sunrise), logo (0 hides).
(function () {
  const q = new URLSearchParams(location.search);
  const body = document.body;
  const cfg = {
    label: (q.get("label") || body.dataset.label || "").toUpperCase(),
    prefix: (q.get("prefix") || body.dataset.prefix || "").toUpperCase(),
    sub: (q.get("sub") || "").toUpperCase(),
    clock: (q.get("clock") || "12").toLowerCase(),
    until: q.get("until"),
    tz: q.get("tz") || "",
    loc: (q.get("lat") && q.get("lon")) ? { lat: parseFloat(q.get("lat")), lon: parseFloat(q.get("lon")) } : null,
    theme: q.get("theme"),
    logo: q.get("logo") !== "0",
  };

  const canvas = document.getElementById("scene");
  const scene = window.PixelScene.create(canvas);
  const ctx = scene.ctx;
  const PF = window.PixelFont;
  const W = scene.W;

  let cycle = window.DayCycle.compute(new Date(), cfg.tz, cfg.loc);
  function applyCycle() {
    cycle = window.DayCycle.compute(new Date(), cfg.tz, cfg.loc);
    scene.setTheme(cfg.theme || cycle.theme);
  }
  applyCycle();
  setInterval(applyCycle, 60000);

  function clockText(p) {
    const mm = String(p.mi).padStart(2, "0");
    if (cfg.clock === "24") return String(p.h).padStart(2, "0") + ":" + mm;
    const h12 = p.h % 12 === 0 ? 12 : p.h % 12;
    return h12 + ":" + mm + " " + (p.h < 12 ? "AM" : "PM");
  }

  function untilMinutes() {
    if (!cfg.until) return null;
    const m = cfg.until.match(/^(\d{1,2}):(\d{2})$/);
    if (!m) return null;
    return (+m[1]) * 60 + (+m[2]);
  }
  const untilMin = untilMinutes();

  function countdownText(p) {
    if (untilMin == null) return null;
    const nowSec = p.h * 3600 + p.mi * 60 + p.s;
    let remaining = untilMin * 60 - nowSec;
    if (remaining <= 0 || remaining > 12 * 3600) return null;
    const h = Math.floor(remaining / 3600), mi = Math.floor((remaining % 3600) / 60), s = remaining % 60;
    const t = h > 0 ? h + ":" + String(mi).padStart(2, "0") + ":" + String(s).padStart(2, "0") : String(mi).padStart(2, "0") + ":" + String(s).padStart(2, "0");
    return (cfg.prefix ? cfg.prefix + " " : "") + t;
  }

  function drawOverlay(f) {
    const TH = scene.theme();
    const shadow = "#" + TH.titleShadow;
    if (f < scene.UL_E) return;
    const p = window.DayCycle.parts(new Date(), cfg.tz);
    const cd = countdownText(p);
    const label = cd || cfg.label;
    let y = scene.logoBottom() + 8;
    if (!cfg.logo) y = 40;
    if (label) {
      // biggest scale that still fits with a margin, long countdowns drop to scale 2
      let s = 3;
      while (s > 1 && PF.textWidth(label) * s > W - 16) s -= 1;
      PF.drawTextCentered(ctx, label, W / 2, y, s, "#f2f4fa", { outline: shadow, shadow });
      y += 7 * s + 7;
    }
    if (cfg.clock !== "off") {
      const text = clockText(p);
      const hide = new Set();
      if (p.s % 2 === 1) hide.add(text.indexOf(":"));
      PF.drawTextCentered(ctx, text, W / 2, y, 2, "#dfe6ff", { outline: shadow, hide });
      y += 7 * 2 + 5;
    }
    if (cfg.sub) PF.drawTextCentered(ctx, cfg.sub, W / 2, y, 1, "#c8ccdc", { shadow });
  }

  // fixed 30 fps step so movement is one canvas pixel per frame no matter the monitor refresh rate
  const STEP = 1000 / 30;
  let acc = 0;
  let last = performance.now();
  let f = 0;
  let logoFrame = 0;
  // a forced theme gets a matching sun position instead of the real one, so ?theme=sunset shows a low sun at noon
  const FORCED_SUN = { sunrise: 0.03, sunset: 0.97, day: 0.5, night: null };
  function render() {
    const sunU = cfg.theme && cfg.theme in FORCED_SUN ? FORCED_SUN[cfg.theme] : cycle.sunU;
    scene.draw(f, sunU, cfg.logo ? logoFrame : -1000);
    drawOverlay(logoFrame);
  }
  function loop(now) {
    acc += now - last;
    last = now;
    if (acc > STEP * 8) acc = STEP * 8;
    while (acc >= STEP) {
      acc -= STEP;
      f += 1;
      logoFrame += 1;
    }
    render();
    requestAnimationFrame(loop);
  }
  requestAnimationFrame(loop);

  window.PixelScreen = {
    cfg, scene,
    cycleInfo: () => cycle,
    frame: () => f,
    // debug helper: jump ahead n frames and redraw, useful when the tab is hidden and requestAnimationFrame is paused
    advance(n) { f += n; logoFrame += n; render(); return f; },
  };
})();
