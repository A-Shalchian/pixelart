// Street scene for the stream screens: a JavaScript port of the "street" design in tools/intro.lua.
// Draws into a 320x180 canvas. Everything moves a whole pixel per 30 fps frame, so it never judders.
(function () {
  const W = 320;
  const H = 180;

  const THEMES = {
    night: {
      sky: ["05050c", "0a0a1c", "1c1a36"], stars: 1.0, starTop: 0.65,
      celestial: "moon", clouds: false,
      farB: "0e0e1e", nearCols: ["16162a", "1b1b31", "131324"], roofLight: 0.12,
      winFar: "5c5240", winLit: "ffd36b", winWarm: "fff0b8", litNear: 55, litFar: 40, blink: true, glass: false,
      lampsOn: true,
      sidewalk: "1a1a30", sidewalkEdge: "272740", curb: "2c2c44", curbTop: "3c3c58",
      road: "1e1e30", roadLine: "1a1a2b", edge: "c9cad8", dash: "e8d38a",
      pole: "3c3c54", poleLit: "6a6a84", head: "4a4a60", headLit: "fff3c4",
      shadow: "232238", outline: "121126", titleShadow: "05050c",
      star: ["34324f", "8d8ab0"],
    },
    day: {
      sky: ["3f8fe0", "7fbdf0", "cfe8fb"], stars: 0, starTop: 0,
      celestial: "sun", clouds: true, cloud: ["ffffff", "dbe9f6"],
      farB: "8ea6c8", nearCols: ["5b6b8a", "6b7a9a", "4f5d7c"], roofLight: 0.22,
      winFar: "7f94b5", winLit: "d7e6f5", winWarm: "ffffff", winDark: "2f3a52", litNear: 12, litFar: 100, blink: false, glass: true,
      lampsOn: false,
      sidewalk: "9a9aa8", sidewalkEdge: "b6b6c2", curb: "7c7c8c", curbTop: "a2a2b0",
      road: "5e5e6c", roadLine: "565664", edge: "ececf2", dash: "f2d264",
      pole: "3a3f52", poleLit: "6c7288", head: "44495c", headLit: "5a6072",
      shadow: "22304a", outline: "121a2e", titleShadow: "0d1830",
      star: ["34324f", "8d8ab0"],
      sun: ["fff6b0", "ffe066"],
    },
    sunset: {
      sky: ["2a1a4e", "c24a3a", "ffb35a"], stars: 0.25, starTop: 0.35,
      celestial: "sun", clouds: true, cloud: ["ffd0b0", "c8788c"],
      farB: "2a1838", nearCols: ["1e1230", "251838", "1a1028"], roofLight: 0.15,
      winFar: "6a4a4a", winLit: "ffc069", winWarm: "ffe0a0", litNear: 35, litFar: 25, blink: true, glass: false,
      lampsOn: true,
      sidewalk: "2a1f3a", sidewalkEdge: "3a2d4c", curb: "3a2c4a", curbTop: "4c3c5e",
      road: "261c34", roadLine: "221830", edge: "d8c8c8", dash: "e8c878",
      pole: "3a2c48", poleLit: "6a5a78", head: "48384c", headLit: "fff3c4",
      shadow: "3a1a2e", outline: "1a0e22", titleShadow: "1a0a18",
      star: ["4a3a5a", "b8a0c0"],
      sun: ["fff0a0", "ff9a3a"],
    },
    sunrise: {
      sky: ["1a2a5e", "e07a8c", "ffd27a"], stars: 0.2, starTop: 0.35,
      celestial: "sun", clouds: true, cloud: ["ffc8d8", "d890a8"],
      farB: "26304a", nearCols: ["1e2840", "263050", "1a2238"], roofLight: 0.15,
      winFar: "5a5a6a", winLit: "ffd08a", winWarm: "ffe8b0", litNear: 25, litFar: 15, blink: true, glass: false,
      lampsOn: true,
      sidewalk: "2c3048", sidewalkEdge: "3c4058", curb: "3a3e56", curbTop: "4c5068",
      road: "262a3e", roadLine: "22263a", edge: "d0d4e0", dash: "e8d38a",
      pole: "343a52", poleLit: "646a84", head: "424858", headLit: "fff3c4",
      shadow: "1e2a44", outline: "121a2e", titleShadow: "0a1020",
      star: ["3a4260", "b0b8d0"],
      sun: ["fff4b0", "ffb050"],
    },
  };

  const LAYOUT = {
    sidewalkY: 134, curbY: 141, roadY: 143, dashY: 160, carY: 165, poleH: 36, strip: 640, lampGap: 80,
    farB: [14, 30, 28, 46], nearB: [16, 34, 16, 44],
    moon: { cx: 292, cy: 24, r: 13 },
    logo: { scale: 5, gap: 5, y0: 8 },
  };
  const SKY_H = LAYOUT.sidewalkY;
  const CAR_W = 26;
  const CAR_H = 11;
  const CAR_SPEED = 3;
  const CAR_PERIOD = 144;

  // helpers -----------------------------------------------------------------
  function hexToRgb(h) {
    return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
  }
  function css(h) { return "#" + h; }
  function rgba(rgb, a) { return "rgba(" + rgb[0] + "," + rgb[1] + "," + rgb[2] + "," + (a / 255) + ")"; }
  function mixHex(h1, h2, t) {
    const a = hexToRgb(h1), b = hexToRgb(h2);
    const r = Math.round(a[0] * (1 - t) + b[0] * t);
    const g = Math.round(a[1] * (1 - t) + b[1] * t);
    const bl = Math.round(a[2] * (1 - t) + b[2] * t);
    return "rgb(" + r + "," + g + "," + bl + ")";
  }
  function mixRgbHex(h, target, t) { return mixHex(h, target, t); }
  function clamp(v, lo, hi) { return v < lo ? lo : v > hi ? hi : v; }
  function rect(ctx, x, y, w, h, color) {
    ctx.fillStyle = color;
    ctx.fillRect(x, y, w, h);
  }
  function hash(a, b, c) { return (a * 7919 + b * 104729 + c * 1299709 + 17) % 1000; }
  // Same LCG as the Lua script. BigInt keeps the multiply exact.
  function makeRng(seed) {
    let s = BigInt(seed);
    return function (n) {
      s = (s * 1103515245n + 12345n) % 2147483648n;
      return Number(s % BigInt(n));
    };
  }
  function mod(a, n) { return ((a % n) + n) % n; }

  // static layout (theme independent) --------------------------------------------
  function genRow(rnd, spec, far) {
    const [minW, maxW, minH, maxH] = spec;
    const gapMax = far ? 3 : 2;
    const list = [];
    let x = 0;
    let id = 0;
    while (x < LAYOUT.strip - 8) {
      let w = minW + rnd(maxW - minW + 1);
      const h = minH + rnd(maxH - minH + 1);
      if (x + w > LAYOUT.strip) w = LAYOUT.strip - x;
      id += 1;
      const b = { x, w, h, id, far, colIdx: far ? 0 : rnd(3), ws: far ? 1 : 2, step: far ? 3 : 4, ant: far ? false : rnd(4) === 0 };
      list.push(b);
      x += w + rnd(gapMax + 1);
    }
    return list;
  }
  const rng = makeRng(4242);
  const farRow = genRow(rng, LAYOUT.farB, true);
  const nearRow = genRow(rng, LAYOUT.nearB, false);
  const cloudSeeds = [];
  for (let i = 0; i < 4; i++) {
    const w = 18 + rng(16);
    cloudSeeds.push({ x: rng(W), y: 6 + rng(60), w, h: 5 + rng(3), v: 0.2 + rng(3) * 0.1 });
  }

  const CAR = [
    "........BBBBBBBBBB........",
    ".......BWWWBBWWWWB........",
    "......BWWWWBBWWWWWB.......",
    ".....BBBBBBBBBBBBBBB......",
    "BBBBBBBBBBBBBBBBBBBBBBBB..",
    "RBBBBBBBBBBBBBBBBBBBBBBBBL",
    "DDDDDDDDDDDDDDDDDDDDDDDDDD",
    "...TTT..............TTT...",
    "..TTHTT............TTHTT..",
    "..TTHTT............TTHTT..",
    "...TTT..............TTT...",
  ];
  const CRATERS = [[-0.36, -0.36, 0.3], [0.36, 0.32, 0.22], [-0.22, 0.5, 0.15], [0.4, -0.45, 0.11]];
  const BANDS = [[0.12, "ffffff"], [0.45, "f3f4f9"], [0.75, "e0e3ec"], [1.01, "c8ccda"]];

  function makeCanvas(w, h) {
    const c = document.createElement("canvas");
    c.width = w;
    c.height = h;
    return c;
  }

  // theme dependent caches --------------------------------------------------------
  function buildTheme(name) {
    const TH = THEMES[name] || THEMES.night;
    const t = { name, TH };

    const sky = makeCanvas(W, H);
    const sc = sky.getContext("2d");
    const band = 4;
    const hazeFrom = SKY_H * 0.55;
    for (let y = 0; y < H; y++) {
      const yq = Math.floor(y / band) * band;
      let c = mixHex(TH.sky[0], TH.sky[1], clamp(yq / SKY_H, 0, 1));
      const hz = clamp((yq - hazeFrom) / (SKY_H - hazeFrom), 0, 1);
      const [r, g, b] = c.match(/\d+/g).map(Number);
      const hzc = hexToRgb(TH.sky[2]);
      const k = hz * hz;
      c = "rgb(" + Math.round(r * (1 - k) + hzc[0] * k) + "," + Math.round(g * (1 - k) + hzc[1] * k) + "," + Math.round(b * (1 - k) + hzc[2] * k) + ")";
      rect(sc, 0, y, W, 1, c);
    }
    t.sky = sky;

    const srng = makeRng(777);
    const want = Math.round(24 * TH.stars);
    const maxY = Math.max(1, Math.floor(SKY_H * TH.starTop));
    t.stars = [];
    let tries = 0;
    const m = LAYOUT.moon;
    while (t.stars.length < want && tries < 800) {
      tries++;
      const sx = srng(W), sy = srng(maxY);
      const dx = sx - m.cx, dy = sy - m.cy;
      if (dx * dx + dy * dy >= (m.r + 10) * (m.r + 10)) t.stars.push({ x: sx, y: sy, p: srng(48) });
    }
    t.starDim = css(TH.star[0]);
    t.starLit = css(TH.star[1]);
    t.starHalf = mixHex(TH.star[0], TH.star[1], 0.5);

    t.nearCols = TH.nearCols.map(css);
    t.nearRoof = TH.nearCols.map(function (h) { return mixHex(h, "ffffff", TH.roofLight); });
    t.farB = css(TH.farB);
    t.winFar = css(TH.winFar);
    t.winLit = css(TH.winLit);
    t.winWarm = css(TH.winWarm);
    t.winDark = TH.winDark ? css(TH.winDark) : null;
    t.pole = css(TH.pole);
    t.poleLit = css(TH.poleLit);
    t.head = css(TH.head);
    t.headLit = css(TH.headLit);
    t.sidewalk = css(TH.sidewalk);
    t.sidewalkEdge = css(TH.sidewalkEdge);
    t.curb = css(TH.curb);
    t.curbTop = css(TH.curbTop);
    t.road = css(TH.road);
    t.roadLine = css(TH.roadLine);
    t.edge = css(TH.edge);
    t.dash = css(TH.dash);
    t.cloud = TH.clouds ? [css(TH.cloud[0]), css(TH.cloud[1])] : null;

    const carCols = { B: "#d84c3a", D: "#8f2e24", W: "#8fc8f2", T: "#101018", H: "#6a6a80", L: "#fff4c8", R: "#ff3b3b" };
    if (!TH.lampsOn) { carCols.L = "#c8c8d0"; carCols.R = "#a83030"; }
    const car = makeCanvas(CAR_W, CAR_H);
    const cc = car.getContext("2d");
    for (let r = 0; r < CAR_H; r++) {
      for (let c = 0; c < CAR_W; c++) {
        const ch = CAR[r][c];
        if (ch !== ".") rect(cc, c, r, 1, 1, carCols[ch]);
      }
    }
    t.car = car;

    if (TH.celestial === "moon") t.moon = buildMoon(m.r); else t.sun = buildSun(TH.sun, 16);
    t.logo = buildLogo(TH);
    return t;
  }

  function buildMoon(r) {
    const size = 2 * (r + 7) + 1;
    const c = makeCanvas(size, size);
    const ctx = c.getContext("2d");
    const cx = r + 7, cy = r + 7;
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const dx = x - cx, dy = y - cy;
        const d2 = dx * dx + dy * dy;
        let col = null;
        if (d2 <= r * r) {
          col = "#ebe8f5";
          if (d2 > (r - 2) * (r - 2) && dx + dy > r * 0.3) col = "#d3d0e4";
          for (const cr of CRATERS) {
            const ex = x - (cx + cr[0] * r), ey = y - (cy + cr[1] * r);
            const rr = cr[2] * r;
            if (ex * ex + ey * ey <= rr * rr) col = "#c6c2da";
          }
        } else if (d2 <= (r + 3) * (r + 3)) {
          col = "#15142a";
        } else if (d2 <= (r + 6) * (r + 6)) {
          col = "#0e0d1c";
        }
        if (col) rect(ctx, x, y, 1, 1, col);
      }
    }
    return { canvas: c, off: r + 7 };
  }

  function buildSun(cols, r) {
    const pad = 10;
    const size = 2 * (r + pad) + 1;
    const c = makeCanvas(size, size);
    const ctx = c.getContext("2d");
    const cx = r + pad, cy = r + pad;
    const core = css(cols[0]);
    const edge = hexToRgb(cols[1]);
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const dx = x - cx, dy = y - cy;
        const d2 = dx * dx + dy * dy;
        let col = null;
        if (d2 <= r * r) col = d2 > (r - 2) * (r - 2) ? css(cols[1]) : core;
        else if (d2 <= (r + 4) * (r + 4)) col = rgba(edge, 80);
        else if (d2 <= (r + 10) * (r + 10)) col = rgba(edge, 35);
        if (col) rect(ctx, x, y, 1, 1, col);
      }
    }
    return { canvas: c, off: r + pad, r };
  }

  // One canvas per ARASH letter: fill bands, bevel, 1 px outline, 2 px shadow, same rules as the Lua script.
  function buildLogo(TH) {
    const G = window.PixelFont.GLYPHS;
    const s = LAYOUT.logo.scale;
    const LW = 7 * s, LH = 9 * s;
    const letters = [];
    for (const ch of "ARASH") {
      const g = G[ch];
      const mask = [];
      for (let y = 0; y < LH; y++) {
        mask.push([]);
        for (let x = 0; x < LW; x++) mask[y].push(g[Math.floor(y / s)][Math.floor(x / s)] === "#");
      }
      const inMask = (x, y) => y >= 0 && y < LH && x >= 0 && x < LW && mask[y][x];
      const isEdge = (x, y) => {
        for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (inMask(x + dx, y + dy)) return true;
        return false;
      };
      const c = makeCanvas(LW + 4, LH + 4);
      const ctx = c.getContext("2d");
      const shadow = css(TH.shadow), outline = css(TH.outline);
      for (let y = -1; y <= LH; y++) for (let x = -1; x <= LW; x++) if (inMask(x, y) || isEdge(x, y)) rect(ctx, x + 1 + 2, y + 1 + 2, 1, 1, shadow);
      for (let y = -1; y <= LH; y++) for (let x = -1; x <= LW; x++) {
        if (inMask(x, y)) {
          const t = y / LH;
          let col = BANDS[BANDS.length - 1][1];
          for (const b of BANDS) if (t < b[0]) { col = b[1]; break; }
          let fill;
          if (!inMask(x, y - 1)) fill = "#ffffff";
          else if (!inMask(x, y + 1)) fill = mixHex(col, "000000", 0.3);
          else if (!inMask(x + 1, y)) fill = mixHex(col, "000000", 0.12);
          else fill = css(col);
          rect(ctx, x + 1, y + 1, 1, 1, fill);
        } else if (isEdge(x, y)) {
          rect(ctx, x + 1, y + 1, 1, 1, outline);
        }
      }
      letters.push(c);
    }
    const totalW = 5 * LW + 4 * LAYOUT.logo.gap;
    return { letters, LW, LH, totalW, x0: Math.floor((W - totalW) / 2), y0: LAYOUT.logo.y0 };
  }

  // rise-in timeline, same numbers as intro.lua at 30 fps
  function motionSeq(startOff) {
    const fr = [1, 0.81, 0.63, 0.47, 0.33, 0.21, 0.12, 0.06, 0.02, 0];
    const base = fr.map(v => startOff * v);
    const over = startOff > 0 ? -1 : 1;
    for (const v of [6, 9, 6, 2, 0]) base.push(over * v);
    const seq = [];
    for (let i = 0; i < base.length; i++) {
      const a = base[i], b = base[Math.min(i + 1, base.length - 1)];
      for (let k = 0; k < 2; k++) seq.push(Math.round(a + (b - a) * (k / 2)));
    }
    return seq;
  }
  const RISE = motionSeq(SKY_H + 2 - LAYOUT.logo.y0);
  const STAGGER = 6;
  const LAND = 1 + 4 * STAGGER + RISE.length - 1;
  const UL_S = LAND + 4, UL_E = LAND + 16;
  function letterDy(i, f) {
    const k = f - (1 + i * STAGGER);
    if (k < 0) return RISE[0];
    if (k >= RISE.length) return 0;
    return RISE[k];
  }

  // drawing -----------------------------------------------------------------------
  function drawStars(ctx, t, f) {
    for (const s of t.stars) {
      const b = (f + s.p) % 48;
      let col = t.starDim;
      if (b < 2) col = t.starLit; else if (b < 4 || b >= 46) col = t.starHalf;
      rect(ctx, s.x, s.y, 1, 1, col);
    }
  }

  function drawClouds(ctx, t, f) {
    if (!t.cloud) return;
    for (const c of cloudSeeds) {
      const span = W + c.w;
      const cx = mod(Math.round(c.x - f * c.v) + c.w, span) - c.w;
      rect(ctx, cx, c.y + c.h - 2, c.w, 2, t.cloud[1]);
      rect(ctx, cx + 1, c.y + 2, c.w - 2, c.h - 4, t.cloud[0]);
      rect(ctx, cx, c.y + 3, c.w, c.h - 5, t.cloud[0]);
      rect(ctx, cx + Math.floor(c.w * 0.25), c.y, Math.floor(c.w * 0.3), 3, t.cloud[0]);
      rect(ctx, cx + Math.floor(c.w * 0.6), c.y + 1, Math.floor(c.w * 0.25), 2, t.cloud[0]);
    }
  }

  // sunU: 0 at sunrise, 1 at sunset. The sun climbs from behind the right buildings to the top right corner and back.
  function drawCelestial(ctx, t, sunU) {
    if (t.moon) {
      ctx.drawImage(t.moon.canvas, LAYOUT.moon.cx - t.moon.off, LAYOUT.moon.cy - t.moon.off);
      return;
    }
    const u = clamp(sunU == null ? 0.5 : sunU, 0, 1);
    const k = Math.sin(Math.PI * u);
    const cx = Math.round(250 + 42 * k);
    const lowY = SKY_H - 10;
    const cy = Math.round(lowY - (lowY - 26) * k);
    ctx.drawImage(t.sun.canvas, cx - t.sun.off, cy - t.sun.off);
  }

  function windowColor(t, b, hsh, f) {
    const TH = t.TH;
    let lit = b.far ? (hsh % 100) < TH.litFar : (hsh % 100) < TH.litNear;
    if (TH.blink && hsh % 9 === 0) lit = ((f + hsh) % 120) < 60;
    if (TH.glass) {
      if (b.far) return t.winFar;
      return lit ? t.winLit : t.winDark;
    }
    if (!lit) return null;
    if (b.far) return t.winFar;
    if (hsh % 5 === 0) return t.winWarm;
    return t.winLit;
  }

  function drawBuilding(ctx, t, b, sx, f) {
    const top = SKY_H - b.h;
    rect(ctx, sx, top, b.w, b.h, b.far ? t.farB : t.nearCols[b.colIdx]);
    if (!b.far) {
      rect(ctx, sx, top, b.w, 1, t.nearRoof[b.colIdx]);
      if (b.ant) {
        const ax = sx + Math.floor(b.w / 2);
        const ah = 3 + hash(b.id, 1, 2) % 4;
        rect(ctx, ax, top - ah, 1, ah, t.poleLit);
        if ((f + hash(b.id, 3, 4)) % 60 < 30) rect(ctx, ax, top - ah - 1, 1, 1, "#ff4040");
      }
    }
    let wy = top + (b.far ? 2 : 3);
    while (wy + b.ws <= SKY_H - 2) {
      let wx = sx + 2;
      let col = 0;
      while (wx + b.ws <= sx + b.w - 2) {
        const c = windowColor(t, b, hash(b.id, col, wy - top), f);
        if (c) rect(ctx, wx, wy, b.ws, b.ws, c);
        wx += b.step;
        col += 1;
      }
      wy += b.step + 1;
    }
  }

  function drawRow(ctx, t, list, offset, f) {
    for (const b of list) {
      for (let k = -1; k <= 1; k++) {
        const sx = b.x - offset + k * LAYOUT.strip;
        if (sx + b.w > 0 && sx < W) drawBuilding(ctx, t, b, sx, f);
      }
    }
  }

  function drawGround(ctx, t, offset) {
    const L = LAYOUT;
    rect(ctx, 0, L.sidewalkY, W, L.curbY - L.sidewalkY, t.sidewalk);
    rect(ctx, 0, L.sidewalkY, W, 1, t.sidewalkEdge);
    rect(ctx, 0, L.curbY, W, L.roadY - L.curbY, t.curb);
    rect(ctx, 0, L.curbY, W, 1, t.curbTop);
    rect(ctx, 0, L.roadY, W, H - L.roadY, t.road);
    for (let y = L.roadY + 6; y < H; y += 6) rect(ctx, 0, y, W, 1, t.roadLine);
    rect(ctx, 0, L.roadY, W, 1, t.edge);
    const first = -(offset % 20) - 20;
    for (let x = first; x <= W + 20; x += 20) rect(ctx, x, L.dashY, 10, 2, t.dash);
  }

  function drawLampPole(ctx, t, sx) {
    const base = LAYOUT.curbY - 1;
    const top = base - LAYOUT.poleH;
    rect(ctx, sx, top, 2, LAYOUT.poleH, t.pole);
    rect(ctx, sx, top, 1, LAYOUT.poleH, t.poleLit);
    rect(ctx, sx - 1, base - 1, 4, 2, t.pole);
    let ex = sx + 1, ey = top;
    for (let i = 1; i <= 9; i++) {
      const rise = Math.round(Math.sqrt(i / 9) * 4);
      ex = sx + 1 + i;
      ey = top - rise;
      rect(ctx, ex, ey, 1, 2, t.pole);
    }
    rect(ctx, ex, ey, 1, 1, t.poleLit);
    const hx = ex - 4;
    rect(ctx, hx, ey + 2, 6, 2, t.head);
    rect(ctx, hx, ey + 4, 6, 1, t.headLit);
    return [hx + 3, ey + 5];
  }

  function drawLampLight(ctx, lcx, ly) {
    const coneH = (H - 6) - ly;
    for (let yy = 0; yy <= coneH; yy++) {
      const tt = yy / coneH;
      const hw = Math.round(3 + 19 * tt);
      const a = Math.round(58 - 44 * tt);
      const hwIn = Math.floor(hw * 0.45);
      const hwMid = Math.floor(hw * 0.75);
      const y = ly + yy;
      rect(ctx, lcx - hwIn, y, 2 * hwIn + 1, 1, "rgba(255,236,190," + (a / 255) + ")");
      if (hwMid > hwIn) {
        const c = "rgba(255,236,190," + (Math.round(a * 0.7) / 255) + ")";
        rect(ctx, lcx - hwMid, y, hwMid - hwIn, 1, c);
        rect(ctx, lcx + hwIn + 1, y, hwMid - hwIn, 1, c);
      }
      if (hw > hwMid) {
        const c = "rgba(255,236,190," + (Math.round(a * 0.35) / 255) + ")";
        rect(ctx, lcx - hw, y, hw - hwMid, 1, c);
        rect(ctx, lcx + hwMid + 1, y, hw - hwMid, 1, c);
      }
    }
    for (let yy = -3; yy <= 3; yy++) {
      const half = Math.floor(Math.sqrt(9 - yy * yy));
      rect(ctx, lcx - half, ly - 1 + yy, 2 * half + 1, 1, "rgba(255,245,210,0.33)");
    }
  }

  function drawLamps(ctx, t, offset) {
    const first = -(offset % LAYOUT.lampGap) - LAYOUT.lampGap;
    const heads = [];
    for (let x = first; x <= W + LAYOUT.lampGap; x += LAYOUT.lampGap) heads.push(drawLampPole(ctx, t, x + 20));
    if (t.TH.lampsOn) for (const h of heads) drawLampLight(ctx, h[0], h[1]);
  }

  function carX(f) { return -CAR_W - 4 + (f % CAR_PERIOD) * CAR_SPEED; }

  function drawCarBody(ctx, t, f) {
    const cx = carX(f);
    if (cx > W || cx + CAR_W < 0) return;
    ctx.drawImage(t.car, cx, LAYOUT.carY);
  }

  function drawCarLights(ctx, t, f) {
    if (!t.TH.lampsOn) return;
    const cx = carX(f);
    if (cx > W || cx + CAR_W < 0) return;
    const hy = LAYOUT.carY + 5;
    for (let i = 1; i <= 16; i++) {
      const hw = Math.round(1 + i * 0.35);
      const a = Math.round(75 - i * 4);
      rect(ctx, cx + CAR_W + i - 1, hy - hw, 1, 2 * hw + 1, "rgba(255,240,180," + (a / 255) + ")");
    }
    rect(ctx, cx - 3, hy - 1, 3, 3, "rgba(255,60,60,0.24)");
  }

  function drawLogo(ctx, t, f) {
    const L = t.logo;
    for (let i = 0; i < 5; i++) {
      const x = L.x0 + i * (L.LW + LAYOUT.logo.gap);
      const y = L.y0 + letterDy(i, f);
      ctx.drawImage(L.letters[i], x - 1, y - 1);
    }
  }

  function drawUnderline(ctx, t, f) {
    if (f < UL_S) return;
    const L = t.logo;
    let tt = Math.min(1, (f - UL_S) / (UL_E - UL_S));
    tt = 1 - (1 - tt) * (1 - tt);
    const w = Math.round(L.totalW * tt);
    const y = L.y0 + L.LH + 9;
    rect(ctx, L.x0, y, w, 3, "#3aa8ff");
    rect(ctx, L.x0, y + 3, w, 1, "#1e6fd9");
    if (w > 0 && w < L.totalW) rect(ctx, L.x0 + w, y - 1, 1, 6, "#ffffff");
  }

  // public ------------------------------------------------------------------------
  function create(canvas) {
    const ctx = canvas.getContext("2d");
    ctx.imageSmoothingEnabled = false;
    let theme = buildTheme("night");
    return {
      W, H, SKY_H, LAND, UL_E,
      setTheme(name) {
        if (theme.name !== name) theme = buildTheme(name);
      },
      themeName() { return theme.name; },
      theme() { return theme.TH; },
      logoBottom() { return theme.logo.y0 + theme.logo.LH + 13; },
      // f: frame number since load. sunU: 0 at sunrise, 1 at sunset, null at night.
      draw(f, sunU, logoFrame) {
        const offNear = f % LAYOUT.strip;
        const offFar = Math.floor(f / 2) % LAYOUT.strip;
        ctx.drawImage(theme.sky, 0, 0);
        drawClouds(ctx, theme, f);
        drawStars(ctx, theme, f);
        drawCelestial(ctx, theme, sunU);
        drawLogo(ctx, theme, logoFrame);
        drawUnderline(ctx, theme, logoFrame);
        drawRow(ctx, theme, farRow, offFar, f);
        drawRow(ctx, theme, nearRow, offNear, f);
        drawGround(ctx, theme, offNear);
        drawCarBody(ctx, theme, f);
        drawLamps(ctx, theme, offNear);
        drawCarLights(ctx, theme, f);
      },
      ctx,
    };
  }

  window.PixelScene = { THEMES, LAYOUT, create };
})();
