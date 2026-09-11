// Stream alert runner for OBS: a pixel panel drops in from the top with the bust, the event label, the name and a line of detail,
// holds, then slides back out. Alerts queue. Draws into a 320x180 canvas with a transparent background.
// Query params: demo=1 (loop fake alerts), type=follow|sub|gift|raid|bits with name= and text= (show one on load), sound=0 (mute),
// hold=4 (seconds on screen), y=16 (panel top in canvas pixels).
// From code: window.PixelAlert.show({ type: "sub", name: "Name", text: "TIER 1" }).
(function () {
  const q = new URLSearchParams(location.search);
  const cfg = {
    demo: q.get("demo") === "1",
    sound: q.get("sound") !== "0",
    hold: parseFloat(q.get("hold") || "4"),
    y: parseInt(q.get("y") || "16", 10),
  };

  const TYPES = {
    follow: { label: "NEW FOLLOWER", color: "#3aa8ff", dark: "#1e6fd9", text: "WELCOME TO THE STREET" },
    sub: { label: "NEW SUB", color: "#ffd36b", dark: "#c9962a", text: "TIER 1" },
    gift: { label: "GIFTED SUBS", color: "#5ce08a", dark: "#2f9a5a", text: "5 GIFTS" },
    raid: { label: "RAID", color: "#ff6a3a", dark: "#c23d1c", text: "120 VIEWERS" },
    bits: { label: "BITS", color: "#b48cff", dark: "#7a4fd6", text: "500 BITS" },
  };

  // bg=<hex> paints the page behind the alert for previews in a normal browser tab, OBS leaves it transparent
  if (q.get("bg")) document.body.style.background = "#" + q.get("bg").replace(/[^0-9a-f]/gi, "");

  const W = 320, H = 180;
  const canvas = document.getElementById("alert");
  canvas.width = W;
  canvas.height = H;
  const ctx = canvas.getContext("2d");
  ctx.imageSmoothingEnabled = false;
  const PF = window.PixelFont;

  const bust = new Image();
  bust.src = q.get("bust") || "../../assets/character/bust.png";

  const PANEL = { w: 224, h: 68 };
  const PANEL_X = Math.floor((W - PANEL.w) / 2);
  const FILL = "#16162a", EDGE = "#3c3c58", OUTLINE = "#05050c", LIGHT = "#e8e4dc", LIGHT_EDGE = "#cfc9be";
  const SHADOW = "#05050c";

  // same drop and bounce as the intro letters at 30 fps: ease in from above, overshoot 6 and 9 px, settle
  function motionSeq(startOff) {
    const fr = [1, 0.81, 0.63, 0.47, 0.33, 0.21, 0.12, 0.06, 0.02, 0];
    const base = fr.map(function (v) { return startOff * v; });
    const over = startOff > 0 ? -1 : 1;
    [6, 9, 6, 2, 0].forEach(function (v) { base.push(over * v); });
    const seq = [];
    for (let i = 0; i < base.length; i++) {
      const a = base[i], b = base[Math.min(i + 1, base.length - 1)];
      for (let k = 0; k < 2; k++) seq.push(Math.round(a + (b - a) * (k / 2)));
    }
    return seq;
  }
  const IN_SEQ = motionSeq(-(cfg.y + PANEL.h + 6));
  const OUT_FRAMES = 10;
  const HOLD_FRAMES = Math.round(cfg.hold * 30);

  function rect(x, y, w, h, c) { ctx.fillStyle = c; ctx.fillRect(x, y, w, h); }
  function roundRect(x, y, w, h, r, c) {
    ctx.fillStyle = c;
    ctx.fillRect(x + r, y, w - 2 * r, h);
    ctx.fillRect(x, y + r, w, h - 2 * r);
    ctx.fillRect(x + 1, y + 1, w - 2, h - 2);
  }

  function beep(type) {
    if (!cfg.sound) return;
    try {
      const ac = beep.ac || (beep.ac = new (window.AudioContext || window.webkitAudioContext)());
      const notes = type === "sub" || type === "gift" ? [523, 659, 784] : type === "raid" ? [392, 523] : [659, 880];
      notes.forEach(function (f, i) {
        const o = ac.createOscillator(), g = ac.createGain();
        o.type = "square";
        o.frequency.value = f;
        g.gain.value = 0.05;
        o.connect(g).connect(ac.destination);
        const t = ac.currentTime + i * 0.09;
        o.start(t);
        o.stop(t + 0.08);
      });
    } catch (e) { }
  }

  const queue = [];
  let current = null;

  function show(a) {
    const t = TYPES[a.type] || TYPES.follow;
    queue.push({
      type: a.type in TYPES ? a.type : "follow",
      name: String(a.name || "SOMEONE").toUpperCase().slice(0, 16),
      text: String(a.text != null ? a.text : t.text).toUpperCase().slice(0, 28),
      label: String(a.label || t.label).toUpperCase(),
    });
  }

  function start(a) {
    current = { a: a, f: 0 };
    beep(a.type);
  }

  function panelY(f) {
    if (f < IN_SEQ.length) return cfg.y + IN_SEQ[f];
    const k = f - IN_SEQ.length - HOLD_FRAMES;
    if (k < 0) return cfg.y;
    const t = k / OUT_FRAMES;
    return Math.round(cfg.y - (cfg.y + PANEL.h + 6) * t * t);
  }

  function draw() {
    ctx.clearRect(0, 0, W, H);
    if (!current) return;
    const a = current.a, t = TYPES[a.type], f = current.f;
    const x = PANEL_X, y = panelY(f);
    roundRect(x + 2, y + 2, PANEL.w, PANEL.h, 2, SHADOW);
    roundRect(x, y, PANEL.w, PANEL.h, 2, OUTLINE);
    roundRect(x + 1, y + 1, PANEL.w - 2, PANEL.h - 2, 2, EDGE);
    rect(x + 2, y + 2, PANEL.w - 4, PANEL.h - 4, FILL);
    rect(x + 2, y + PANEL.h - 5, PANEL.w - 4, 3, t.color);
    rect(x + 2, y + PANEL.h - 3, PANEL.w - 4, 1, t.dark);
    const bx = x + 6, by = y + 6;
    roundRect(bx, by, 56, 56, 2, LIGHT_EDGE);
    rect(bx + 1, by + 1, 54, 54, LIGHT);
    if (bust.complete && bust.naturalWidth) ctx.drawImage(bust, bx + 4, by + 5);
    const tx = x + 70;
    const settled = Math.max(0, f - IN_SEQ.length);
    PF.drawText(ctx, a.label, tx, y + 9, 1, t.color, { shadow: SHADOW });
    // the name types in one letter per frame once the panel has landed, like the intro title
    const shown = a.name.slice(0, settled);
    PF.drawText(ctx, shown, tx, y + 21, 2, "#f2f4fa", { outline: OUTLINE, shadow: SHADOW });
    if (settled > a.name.length + 4) PF.drawText(ctx, a.text, tx, y + 42, 1, "#c8ccdc", { shadow: SHADOW });
  }

  const STEP = 1000 / 30;
  let acc = 0, last = performance.now();
  function loop(now) {
    acc += now - last;
    last = now;
    if (acc > STEP * 8) acc = STEP * 8;
    while (acc >= STEP) {
      acc -= STEP;
      if (current) {
        current.f += 1;
        if (current.f > IN_SEQ.length + HOLD_FRAMES + OUT_FRAMES) current = null;
      } else if (queue.length) {
        start(queue.shift());
      }
    }
    draw();
    requestAnimationFrame(loop);
  }
  requestAnimationFrame(loop);

  if (q.get("type")) show({ type: q.get("type"), name: q.get("name") || "SOMEONE", text: q.get("text") });

  if (cfg.demo) {
    const demo = [
      { type: "follow", name: "PixelPete" },
      { type: "sub", name: "Mossy", text: "TIER 1, 3 MONTHS" },
      { type: "raid", name: "Kaito", text: "84 VIEWERS" },
      { type: "bits", name: "Dune", text: "250 BITS" },
      { type: "gift", name: "Sky", text: "5 GIFTS" },
    ];
    let i = 0;
    show(demo[0]);
    setInterval(function () { i = (i + 1) % demo.length; show(demo[i]); }, (cfg.hold + 2) * 1000);
  }

  window.PixelAlert = { show: show, cfg: cfg, types: TYPES, queued: function () { return queue.length; } };
})();
