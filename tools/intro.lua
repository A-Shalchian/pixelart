-- Aseprite batch script: ARASH pixel-art video intro.
-- Params (all optional):
--   --script-param design=city|moon
--   --script-param orient=portrait|landscape   (portrait 270x480 -> x4 = 1080x1920, landscape 320x180 -> x6 = 1920x1080)
--   --script-param title="..."                 ("none" = no title)
--   --script-param name=...
--   --script-param out=<folder for the .aseprite>
-- Run through tools/build.ps1, see prompts/arash-intro.md.

local P = app.params or {}
local DESIGN = string.lower(P.design or "city")
local ORIENT = string.lower(P.orient or "portrait")
local TITLE = string.upper(P.title or "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG")
if TITLE == "NONE" then TITLE = "" end
local NAME = P.name or ("arash-intro-" .. DESIGN .. "-" .. ORIENT)
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local W, H
if ORIENT == "landscape" then W, H = 320, 180 else W, H = 270, 480 end
local FRAMES = 80
local FRAME_SEC = 1 / 15

local pc = app.pixelColor
local function rgba(r, g, b, a) return pc.rgba(r, g, b, a or 255) end
local function hex(h, a)
  return rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a or 255)
end
local function mix(c1, c2, t)
  local r = pc.rgbaR(c1) * (1 - t) + pc.rgbaR(c2) * t
  local g = pc.rgbaG(c1) * (1 - t) + pc.rgbaG(c2) * t
  local b = pc.rgbaB(c1) * (1 - t) + pc.rgbaB(c2) * t
  return rgba(math.floor(r + 0.5), math.floor(g + 0.5), math.floor(b + 0.5), 255)
end
local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi end return v end
local function round(v) return math.floor(v + 0.5) end
local function fillRect(img, x, y, w, h, c)
  local x1, y1 = clamp(x, 0, W), clamp(y, 0, H)
  local x2, y2 = clamp(x + w, 0, W), clamp(y + h, 0, H)
  for yy = y1, y2 - 1 do
    for xx = x1, x2 - 1 do img:drawPixel(xx, yy, c) end
  end
end
local function put(img, x, y, c)
  if x >= 0 and x < W and y >= 0 and y < H then img:drawPixel(x, y, c) end
end

local WHITE = rgba(255, 255, 255)
local BLACK = rgba(0, 0, 0)

-- layout per design and orientation -------------------------------------------
local D, R
if DESIGN == "moon" then
  if ORIENT == "landscape" then
    D = { scale = 6, gap = 6, y0 = 36, moon = { cx = 296, cy = 24, r = 13 }, titleScale = 1, mode = "drop" }
  else
    D = { scale = 6, gap = 6, y0 = 150, moon = { cx = 222, cy = 62, r = 20 }, titleScale = 2, mode = "drop" }
  end
else
  if ORIENT == "landscape" then
    D = { scale = 5, gap = 5, y0 = 10, moon = { cx = 292, cy = 24, r = 13 }, titleScale = 1, mode = "rise" }
    R = { skyH = 130, hwFar = 5, hwNear = 140, lat = 150, poleH = 44, arm = 12, head = 6, cone = 42, dashW = 3,
          sidewalk = 8, farH = { 18, 40 }, nearH = { 12, 32 }, bw = { 12, 30 }, winNear = { 2, 4 }, winFar = { 1, 3 },
          maxD = 9 }
  else
    D = { scale = 5, gap = 5, y0 = 95, moon = { cx = 222, cy = 50, r = 16 }, titleScale = 2, mode = "rise" }
    R = { skyH = 330, hwFar = 6, hwNear = 114, lat = 118, poleH = 115, arm = 13, head = 7, cone = 38, dashW = 4,
          sidewalk = 15, farH = { 70, 120 }, nearH = { 35, 83 }, bw = { 18, 42 }, winNear = { 3, 5 }, winFar = { 2, 4 },
          maxD = 14 }
  end
end
local SCALE, GAP, y0 = D.scale, D.gap, D.y0
local MOON = D.moon
local LW, LH = 7 * SCALE, 9 * SCALE
local totalW = 5 * LW + 4 * GAP
local x0 = math.floor((W - totalW) / 2)
local SHADOW_OFF = 2
local UL_Y = y0 + LH + 9
local TITLE_Y = UL_Y + 10 + 3 * D.titleScale
local SKY_H = H
if R then SKY_H = R.skyH end
local CX = math.floor(W / 2)
local SPEED = 0.1        -- road units per frame, one unit = one dash spacing
local POLE_GAP = 2.0     -- road units between street lights

-- colors ----------------------------------------------------------------------
local BG_FLAT = hex("07070e")
local bands = {
  { 0.12, hex("ffffff") },
  { 0.45, hex("f3f4f9") },
  { 0.75, hex("e0e3ec") },
  { 1.01, hex("c8ccda") },
}
local OUTLINE = hex("121126")
local SHADOW = hex("232238")
local BLUE, BLUE_DARK = hex("3aa8ff"), hex("1e6fd9")
local STAR_DIM, STAR_LIT = hex("34324f"), hex("8d8ab0")
local TITLE_COL, TITLE_SHADOW = hex("eef0f8"), hex("05050c")
local MOON_FILL, MOON_SHADE, MOON_CRATER = hex("ebe8f5"), hex("d3d0e4"), hex("c6c2da")
local MOON_GLOW1, MOON_GLOW2 = hex("15142a"), hex("0e0d1c")
local SKY_TOP, SKY_MID, SKY_HAZE = hex("05050c"), hex("0a0a1c"), hex("1c1a36")
local GROUND, SIDEWALK, ROAD_FAR, ROAD_NEAR, EDGE, DASH, CURB = hex("0b0b16"), hex("15152a"), hex("181828"), hex("222236"), hex("c9cad8"), hex("e8d38a"), hex("22223a")
local POLE, POLE_LIT, HEAD, HEAD_LIT = hex("2e2e40"), hex("4a4a60"), hex("3a3a4c"), hex("fff3c4")
local WIN_LIT, WIN_WARM, WIN_FAR = hex("ffd36b"), hex("fff0b8"), hex("5c5240")
local craters = { { -0.36, -0.36, 0.3 }, { 0.36, 0.32, 0.22 }, { -0.22, 0.5, 0.15 }, { 0.4, -0.45, 0.11 } }

-- timeline --------------------------------------------------------------------
local function motionSeq(startOff)
  local fr = { 1, 0.81, 0.63, 0.47, 0.33, 0.21, 0.12, 0.06, 0.02, 0 }
  local seq = {}
  for i, v in ipairs(fr) do seq[i] = round(startOff * v) end
  local over = 1
  if startOff > 0 then over = -1 end
  for _, v in ipairs({ 6, 9, 6, 2, 0 }) do seq[#seq + 1] = over * v end
  return seq
end
local startOff
if D.mode == "drop" then startOff = -(y0 + LH + 6) else startOff = (SKY_H + 2) - y0 end
local seq = motionSeq(startOff)
local STAGGER = 3
local LAND = 1 + 4 * STAGGER + #seq - 1
local UL_S, UL_E = LAND + 2, LAND + 8
local SH_S, SH_E = LAND + 4, LAND + 17
local MO_S, MO_E = LAND + 6, LAND + 11
local TY_S, TY_RATE = LAND + 10, 2

local function letterDy(i, f)
  local start = 1 + (i - 1) * STAGGER
  local k = f - start + 1
  if k < 1 then return seq[1] end
  if k > #seq then return 0 end
  return seq[k]
end

local function moonRadius(f)
  if f < MO_S then return 0 end
  if f >= MO_E then return MOON.r end
  local t = (f - MO_S) / (MO_E - MO_S)
  t = 1 - (1 - t) * (1 - t)
  return round(MOON.r * t)
end

-- rng -------------------------------------------------------------------------
local seed = 4242
local function rnd(n)
  seed = (seed * 1103515245 + 12345) % 2147483648
  return seed % n
end
local function hash(a, b, c)
  return (a * 7919 + b * 104729 + c * 1299709 + 17) % 1000
end

-- 5x7 pixel font, uppercase only -----------------------------------------------
local FONT = {
  A = { ".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" },
  B = { "####.", "#...#", "#...#", "####.", "#...#", "#...#", "####." },
  C = { ".####", "#....", "#....", "#....", "#....", "#....", ".####" },
  D = { "####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####." },
  E = { "#####", "#....", "#....", "####.", "#....", "#....", "#####" },
  F = { "#####", "#....", "#....", "####.", "#....", "#....", "#...." },
  G = { ".####", "#....", "#....", "#.###", "#...#", "#...#", ".####" },
  H = { "#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#" },
  I = { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "#####" },
  J = { "..###", "...#.", "...#.", "...#.", "...#.", "#..#.", ".##.." },
  K = { "#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#" },
  L = { "#....", "#....", "#....", "#....", "#....", "#....", "#####" },
  M = { "#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#" },
  N = { "#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#" },
  O = { ".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." },
  P = { "####.", "#...#", "#...#", "####.", "#....", "#....", "#...." },
  Q = { ".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#" },
  R = { "####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#" },
  S = { ".####", "#....", "#....", ".###.", "....#", "....#", "####." },
  T = { "#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.." },
  U = { "#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###." },
  V = { "#...#", "#...#", "#...#", "#...#", "#...#", ".#.#.", "..#.." },
  W = { "#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#" },
  X = { "#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#" },
  Y = { "#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.." },
  Z = { "#####", "....#", "...#.", "..#..", ".#...", "#....", "#####" },
  ["0"] = { ".###.", "#...#", "#..##", "#.#.#", "##..#", "#...#", ".###." },
  ["1"] = { "..#..", ".##..", "..#..", "..#..", "..#..", "..#..", ".###." },
  ["2"] = { ".###.", "#...#", "....#", "...#.", "..#..", ".#...", "#####" },
  ["3"] = { "#####", "...#.", "..#..", "...#.", "....#", "#...#", ".###." },
  ["4"] = { "...#.", "..##.", ".#.#.", "#..#.", "#####", "...#.", "...#." },
  ["5"] = { "#####", "#....", "####.", "....#", "....#", "#...#", ".###." },
  ["6"] = { "..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###." },
  ["7"] = { "#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..." },
  ["8"] = { ".###.", "#...#", "#...#", ".###.", "#...#", "#...#", ".###." },
  ["9"] = { ".###.", "#...#", "#...#", ".####", "....#", "...#.", ".##.." },
  [" "] = { "...", "...", "...", "...", "...", "...", "..." },
  ["."] = { "..", "..", "..", "..", "..", "##", "##" },
  [","] = { "..", "..", "..", "..", ".#", ".#", "#." },
  ["!"] = { "#", "#", "#", "#", "#", ".", "#" },
  ["?"] = { ".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.." },
  ["'"] = { "#", "#", ".", ".", ".", ".", "." },
  ["-"] = { "...", "...", "...", "###", "...", "...", "..." },
  [":"] = { ".", ".", "#", ".", ".", "#", "." },
  ["/"] = { "....#", "....#", "...#.", "..#..", ".#...", "#....", "#...." },
  ["&"] = { ".##..", "#..#.", "#..#.", ".##..", "#.#.#", "#..#.", ".##.#" },
  ["+"] = { ".....", "..#..", "..#..", "#####", "..#..", "..#..", "....." },
  ["#"] = { ".#.#.", ".#.#.", "#####", ".#.#.", "#####", ".#.#.", ".#.#." },
  ["%"] = { "##..#", "##.#.", "...#.", "..#..", ".#...", ".#.##", "#..##" },
  ["("] = { "..#", ".#.", "#..", "#..", "#..", ".#.", "..#" },
  [")"] = { "#..", ".#.", "..#", "..#", "..#", ".#.", "#.." },
}
local function glyph(ch) return FONT[ch] or FONT["?"] end
local function lineWidth(line)
  local w = 0
  for i = 1, #line do
    w = w + #glyph(line:sub(i, i))[1]
    if i < #line then w = w + 1 end
  end
  return w
end
local function wrapText(str, maxW)
  local lines, cur = {}, ""
  for word in str:gmatch("%S+") do
    local try = cur
    if try ~= "" then try = try .. " " end
    try = try .. word
    if cur ~= "" and lineWidth(try) > maxW then
      lines[#lines + 1] = cur
      cur = word
    else
      cur = try
    end
  end
  if cur ~= "" then lines[#lines + 1] = cur end
  return lines
end
local TITLE_SCALE = D.titleScale
local titleLines = wrapText(TITLE, math.floor((W - 24) / TITLE_SCALE))
local titleChars = 0
for _, l in ipairs(titleLines) do titleChars = titleChars + #l end
local TY_DONE = TY_S + math.ceil(titleChars / TY_RATE)

local function drawGlyph(img, g, x, y, s, c)
  for r = 1, #g do
    local row = g[r]
    for col = 1, #row do
      if row:sub(col, col) == "#" then fillRect(img, x + (col - 1) * s, y + (r - 1) * s, s, s, c) end
    end
  end
end

local function drawTitle(img, f)
  if f < TY_S then return end
  local revealed = (f - TY_S + 1) * TY_RATE
  local s = TITLE_SCALE
  local lineH = 9 * s
  local idx = 0
  local cx, cy = nil, nil
  for li, line in ipairs(titleLines) do
    local x = math.floor((W - lineWidth(line) * s) / 2)
    local y = TITLE_Y + (li - 1) * lineH
    for ci = 1, #line do
      idx = idx + 1
      if idx > revealed then break end
      local g = glyph(line:sub(ci, ci))
      drawGlyph(img, g, x + s, y + s, s, TITLE_SHADOW)
      drawGlyph(img, g, x, y, s, TITLE_COL)
      x = x + (#g[1] + 1) * s
      cx, cy = x, y
    end
    if idx > revealed then break end
  end
  if cx and f < TY_DONE + 8 and (f % 6) < 3 then
    fillRect(img, cx, cy, 5 * s, 7 * s, BLUE)
  end
end

-- stars and sky ---------------------------------------------------------------
local stars = {}
do
  local function nearMoon(x, y)
    local dx, dy = x - MOON.cx, y - MOON.cy
    return dx * dx + dy * dy < (MOON.r + 10) * (MOON.r + 10)
  end
  local function inText(x, y)
    return y > y0 - 6 and y < TITLE_Y + 3 * 9 * TITLE_SCALE and x > x0 - 8 and x < x0 + totalW + 8
  end
  local maxY = H
  if R then maxY = math.floor(SKY_H * 0.65) end
  local want = 30
  if ORIENT == "landscape" then want = 24 end
  local tries = 0
  while #stars < want and tries < 800 do
    tries = tries + 1
    local sx, sy = rnd(W), rnd(maxY)
    if not nearMoon(sx, sy) and (R or not inText(sx, sy)) then
      stars[#stars + 1] = { x = sx, y = sy, p = rnd(24) }
    end
  end
end

local function drawStars(img, f)
  for _, s in ipairs(stars) do
    local b = (f + s.p) % 24
    local col = STAR_DIM
    if b == 0 then col = STAR_LIT elseif b == 1 or b == 23 then col = mix(STAR_DIM, STAR_LIT, 0.5) end
    img:drawPixel(s.x, s.y, col)
  end
end

local function buildBg()
  local img = Image(W, H, ColorMode.RGB)
  if not R then
    fillRect(img, 0, 0, W, H, BG_FLAT)
    return img
  end
  local band = math.max(4, math.floor(H / 40))
  local hazeFrom = SKY_H * 0.65
  for y = 0, H - 1 do
    local yq = math.floor(y / band) * band
    local c = mix(SKY_TOP, SKY_MID, clamp(yq / SKY_H, 0, 1))
    local hz = clamp((yq - hazeFrom) / (SKY_H - hazeFrom), 0, 1)
    c = mix(c, SKY_HAZE, hz * hz)
    for x = 0, W - 1 do img:drawPixel(x, y, c) end
  end
  return img
end

-- moon ------------------------------------------------------------------------
local function drawMoon(img, r)
  if r <= 0 then return end
  local cx, cy = MOON.cx, MOON.cy
  local full = (r == MOON.r)
  for y = cy - r - 7, cy + r + 7 do
    for x = cx - r - 7, cx + r + 7 do
      local dx, dy = x - cx, y - cy
      local d2 = dx * dx + dy * dy
      local col = nil
      if d2 <= r * r then
        col = MOON_FILL
        if d2 > (r - 2) * (r - 2) and (dx + dy) > r * 0.3 then col = MOON_SHADE end
        if full then
          for _, c in ipairs(craters) do
            local ex, ey = x - (cx + c[1] * r), y - (cy + c[2] * r)
            local cr = c[3] * r
            if ex * ex + ey * ey <= cr * cr then col = MOON_CRATER end
          end
        end
      elseif d2 <= (r + 3) * (r + 3) then
        col = MOON_GLOW1
      elseif d2 <= (r + 6) * (r + 6) then
        col = MOON_GLOW2
      end
      if col then put(img, x, y, col) end
    end
  end
end

-- letters ---------------------------------------------------------------------
local glyphs = {
  A = { "..###..", ".#####.", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##" },
  R = { "######.", "#######", "##...##", "##...##", "######.", "######.", "##..##.", "##...##", "##...##" },
  S = { ".######", "#######", "##.....", "##.....", "######.", ".######", ".....##", "#######", "######." },
  H = { "##...##", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##", "##...##" },
}
local text = "ARASH"

local function buildMask(f)
  local mask = { rows = {}, minY = H, maxY = -1 }
  for i = 1, #text do
    local g = glyphs[text:sub(i, i)]
    local lx = x0 + (i - 1) * (LW + GAP)
    local ly = y0 + letterDy(i, f)
    if ly < mask.minY then mask.minY = ly end
    if ly + LH > mask.maxY then mask.maxY = ly + LH end
    for gy = 1, 9 do
      local row = g[gy]
      for gx = 1, 7 do
        if row:sub(gx, gx) == "#" then
          for sy = 0, SCALE - 1 do
            local yy = ly + (gy - 1) * SCALE + sy
            if yy >= 0 and yy < H then
              local r = mask.rows[yy]
              if not r then r = {}; mask.rows[yy] = r end
              for sx = 0, SCALE - 1 do r[lx + (gx - 1) * SCALE + sx] = true end
            end
          end
        end
      end
    end
  end
  return mask
end

local function inMask(mask, x, y)
  local r = mask.rows[y]
  return r ~= nil and r[x] == true
end

local function isEdge(mask, x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if inMask(mask, x + dx, y + dy) then return true end
    end
  end
  return false
end

local function letterTop(f, x)
  for i = 1, #text do
    local lx = x0 + (i - 1) * (LW + GAP)
    if x >= lx - 2 and x < lx + LW + 2 then return y0 + letterDy(i, f) end
  end
  return y0
end

local function bandColor(t)
  for _, b in ipairs(bands) do if t < b[1] then return b[2] end end
  return bands[#bands][2]
end

local function maskRange(mask)
  local ya, yb = clamp(mask.minY - 2, 0, H - 1), clamp(mask.maxY + 2, 0, H - 1)
  local xa, xb = clamp(x0 - 2, 0, W - 1), clamp(x0 + totalW + 2, 0, W - 1)
  return xa, xb, ya, yb
end

local function drawShadow(img, mask)
  local xa, xb, ya, yb = maskRange(mask)
  for y = ya, yb do
    for x = xa, xb do
      if inMask(mask, x, y) or isEdge(mask, x, y) then put(img, x + SHADOW_OFF, y + SHADOW_OFF, SHADOW) end
    end
  end
end

local function drawLetters(img, mask, f)
  local xa, xb, ya, yb = maskRange(mask)
  for y = ya, yb do
    for x = xa, xb do
      if inMask(mask, x, y) then
        local top = letterTop(f, x)
        local t = (y - top) / LH
        local c = bandColor(t)
        if not inMask(mask, x, y - 1) then c = WHITE
        elseif not inMask(mask, x, y + 1) then c = mix(c, BLACK, 0.3)
        elseif not inMask(mask, x + 1, y) then c = mix(c, BLACK, 0.12)
        end
        img:drawPixel(x, y, c)
      elseif isEdge(mask, x, y) then
        img:drawPixel(x, y, OUTLINE)
      end
    end
  end
end

local function drawShine(img, mask, f)
  if f < SH_S or f > SH_E then return end
  local t = (f - SH_S) / (SH_E - SH_S)
  local smin = x0 + y0 - 16
  local smax = x0 + totalW + y0 + LH + 4
  local d = smin + t * (smax - smin)
  local xa, xb, ya, yb = maskRange(mask)
  for y = ya, yb do
    for x = xa, xb do
      if inMask(mask, x, y) then
        local s = x + y - d
        if s >= 0 and s < 8 then
          local a = 70
          if s >= 1 and s < 7 then a = 150 end
          img:drawPixel(x, y, rgba(190, 225, 255, a))
        end
      end
    end
  end
end

local function drawUnderline(img, f)
  if f < UL_S then return end
  local t = math.min(1, (f - UL_S) / (UL_E - UL_S))
  t = 1 - (1 - t) * (1 - t)
  local w = round(totalW * t)
  for x = x0, x0 + w - 1 do
    for yy = 0, 3 do
      local c = BLUE
      if yy == 3 then c = BLUE_DARK end
      put(img, x, UL_Y + yy, c)
    end
  end
  if w > 0 and w < totalW then
    for yy = -1, 4 do put(img, x0 + w, UL_Y + yy, WHITE) end
  end
end

-- city ------------------------------------------------------------------------
local cityFar, cityNear = {}, {}
if R then
  local x = -6
  while x < W + 6 do
    local w = R.bw[1] + rnd(R.bw[2] - R.bw[1])
    local h = R.farH[1] + rnd(R.farH[2] - R.farH[1])
    cityFar[#cityFar + 1] = { x = x, w = w, h = h, c = hex("0e0e1e"), ws = R.winFar[1], step = R.winFar[2], far = true }
    x = x + w + rnd(4)
  end
  x = -4
  local cols = { hex("16162a"), hex("1b1b31"), hex("131324") }
  while x < W + 4 do
    local w = R.bw[1] + 2 + rnd(R.bw[2] - R.bw[1])
    local h = R.nearH[1] + rnd(R.nearH[2] - R.nearH[1])
    cityNear[#cityNear + 1] = { x = x, w = w, h = h, c = cols[rnd(3) + 1], ws = R.winNear[1], step = R.winNear[2], far = false, ant = (rnd(4) == 0) }
    x = x + w + 1 + rnd(3)
  end
end

local function drawBuildings(img, list, f)
  for _, b in ipairs(list) do
    local top = SKY_H - b.h
    fillRect(img, b.x, top, b.w, b.h, b.c)
    if not b.far then
      fillRect(img, b.x, top, b.w, 1, mix(b.c, WHITE, 0.12))
      if b.ant then
        local ax = b.x + math.floor(b.w / 2)
        local ah = 3 + hash(b.x, 1, 2) % 4
        if ORIENT == "portrait" then ah = ah + 2 end
        fillRect(img, ax, top - ah, 1, ah, POLE_LIT)
        if (f + hash(b.x, 3, 4)) % 30 < 15 then put(img, ax, top - ah - 1, hex("ff4040")) end
      end
    end
    local wy = top + 2
    if not b.far then wy = top + 3 end
    while wy + b.ws <= SKY_H - 2 do
      local wx = b.x + 2
      while wx + b.ws <= b.x + b.w - 2 do
        local hsh = hash(b.x, wx, wy)
        local lit
        if b.far then lit = (hsh % 100) < 40 else lit = (hsh % 100) < 55 end
        if (hsh % 9) == 0 then lit = ((f + hsh) % 60) < 30 end
        if lit then
          local c = WIN_LIT
          if b.far then c = WIN_FAR elseif (hsh % 5) == 0 then c = WIN_WARM end
          fillRect(img, wx, wy, b.ws, b.ws, c)
        end
        wx = wx + b.step
      end
      wy = wy + b.step + 1
    end
  end
end

local function yAt(d) return SKY_H + (H - SKY_H) / d end
local function halfWidthAt(y)
  local t = (y - SKY_H) / (H - SKY_H)
  return R.hwFar + (R.hwNear - R.hwFar) * t, t
end

local function drawGround(img)
  for y = SKY_H, H - 1 do
    local hw, t = halfWidthAt(y)
    local ew = 0.5 + 1.5 * t
    local sw = 3 + R.sidewalk * t
    local xl, xr = CX - hw, CX + hw
    local road = mix(ROAD_FAR, ROAD_NEAR, t)
    for x = 0, W - 1 do
      local c = GROUND
      if x >= xl and x <= xr then c = road
      elseif x >= xl - sw and x <= xr + sw then c = SIDEWALK end
      if math.abs(x - xl) <= ew or math.abs(x - xr) <= ew then c = EDGE end
      img:drawPixel(x, y, c)
    end
  end
  fillRect(img, 0, SKY_H, W, 2, CURB)
end

local function drawDashes(img, f)
  local phase = (f * SPEED) % 1
  for k = 1, R.maxD do
    local d = k - phase
    if d >= 0.75 then
      local yn = math.min(H - 1, math.floor(yAt(d)))
      local yf = math.floor(yAt(d + 0.45))
      local wd = math.max(1, round(R.dashW / d))
      fillRect(img, CX - math.floor(wd / 2), yf, wd, yn - yf + 1, DASH)
    end
  end
end

-- street light: pole with foot, curved arm over the road, lamp head, light cone onto the road
local function drawLamp(img, lights, d, side)
  local s = 1 / d
  local yb = math.floor(yAt(d))
  local xo = round(R.lat * s)
  local ph = round(R.poleH * s)
  local arm = round(R.arm * s)
  local headW = math.max(2, round(R.head * s))
  local pw = 1
  if s > 0.62 then pw = 3 elseif s > 0.3 then pw = 2 end
  local px = CX + side * xo
  if side > 0 then px = px - pw + 1 end
  local top = yb - ph

  fillRect(img, px, top, pw, math.min(yb, H - 1) - top + 1, POLE)
  fillRect(img, px, top, 1, math.min(yb, H - 1) - top + 1, POLE_LIT)
  fillRect(img, px - 1, yb - 1, pw + 2, 2, POLE)

  local dir = -side
  local ax, ay = px, top
  if side > 0 then ax = px + pw - 1 end
  local ex, ey = ax, ay
  for i = 1, arm do
    local rise = round(math.sqrt(i / arm) * arm * 0.45)
    ex, ey = ax + dir * i, top - rise
    fillRect(img, ex, ey, 1, pw, POLE)
    if i == arm then put(img, ex, ey, POLE_LIT) end
  end

  local headH = math.max(1, round(2 * s))
  local hx = ex
  if dir < 0 then hx = ex - headW + 1 end
  fillRect(img, hx, ey + pw, headW, headH, HEAD)
  fillRect(img, hx, ey + pw + headH, headW, 1, HEAD_LIT)

  local lcx = hx + math.floor(headW / 2)
  local ly = ey + pw + headH + 1
  local coneW = round(R.cone * s)
  local coneH = yb - ly
  if coneH > 0 then
    for yy = 0, coneH do
      local t = yy / coneH
      local hw = round(headW / 2 + (coneW - headW / 2) * t)
      local a = round(62 - 40 * t)
      for xx = -hw, hw do
        local aa = a
        local frac = math.abs(xx) / math.max(1, hw)
        if frac > 0.75 then aa = round(a * 0.35) elseif frac > 0.45 then aa = round(a * 0.7) end
        put(lights, lcx + xx, ly + yy, rgba(255, 236, 190, aa))
      end
    end
  end
  local rx, ry = math.max(4, round(coneW * 1.2)), math.max(1, round(R.cone * 0.22 * s))
  for yy = -ry, ry do
    for xx = -rx, rx do
      local q = (xx * xx) / (rx * rx) + (yy * yy) / (ry * ry)
      if q <= 1 then
        local a = 30
        if q < 0.4 then a = 48 end
        put(lights, lcx + xx, yb + yy, rgba(255, 230, 180, a))
      end
    end
  end
  local gr = math.max(2, round(4 * s))
  for yy = -gr, gr do
    for xx = -gr, gr do
      if xx * xx + yy * yy <= gr * gr then put(lights, lcx + xx, ey + pw + headH + yy, rgba(255, 245, 210, 85)) end
    end
  end
end

local function drawLamps(img, lights, f)
  local phase = (f * SPEED / POLE_GAP) % 1
  for k = 7, 1, -1 do
    local d = (k - phase) * POLE_GAP + 0.6
    if d >= 0.7 and d <= R.maxD then
      drawLamp(img, lights, d, -1)
      drawLamp(img, lights, d, 1)
    end
  end
end

-- build sprite ----------------------------------------------------------------
local sprite = Sprite(W, H, ColorMode.RGB)
local bgLayer = sprite.layers[1]; bgLayer.name = "bg"
local moonLayer = sprite:newLayer(); moonLayer.name = "moon"
local shadowLayer = sprite:newLayer(); shadowLayer.name = "shadow"
local lettersLayer = sprite:newLayer(); lettersLayer.name = "letters"
local shineLayer = sprite:newLayer(); shineLayer.name = "shine"
local ulLayer = sprite:newLayer(); ulLayer.name = "underline"
local titleLayer = sprite:newLayer(); titleLayer.name = "title"
local cityLayer, lightsLayer
if R then
  cityLayer = sprite:newLayer(); cityLayer.name = "city"
  lightsLayer = sprite:newLayer(); lightsLayer.name = "lights"
end

for _ = 2, FRAMES do sprite:newEmptyFrame() end
for i = 1, FRAMES do sprite.frames[i].duration = FRAME_SEC end
sprite.frames[FRAMES].duration = 0.6

local function setCel(layer, fr, img)
  local cel = layer:cel(fr)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(layer, fr, img, Point(0, 0))
end

local bgBase = buildBg()

for f = 1, FRAMES do
  local mask = buildMask(f)
  local bg = bgBase:clone(); drawStars(bg, f)
  local moon = Image(W, H, ColorMode.RGB); drawMoon(moon, moonRadius(f))
  local sh = Image(W, H, ColorMode.RGB); drawShadow(sh, mask)
  local lt = Image(W, H, ColorMode.RGB); drawLetters(lt, mask, f)
  local sn = Image(W, H, ColorMode.RGB); drawShine(sn, mask, f)
  local ul = Image(W, H, ColorMode.RGB); drawUnderline(ul, f)
  local ti = Image(W, H, ColorMode.RGB); drawTitle(ti, f)
  setCel(bgLayer, f, bg)
  setCel(moonLayer, f, moon)
  setCel(shadowLayer, f, sh)
  setCel(lettersLayer, f, lt)
  setCel(shineLayer, f, sn)
  setCel(ulLayer, f, ul)
  setCel(titleLayer, f, ti)
  if cityLayer then
    local city = Image(W, H, ColorMode.RGB)
    local lights = Image(W, H, ColorMode.RGB)
    drawBuildings(city, cityFar, f)
    drawBuildings(city, cityNear, f)
    drawGround(city)
    drawDashes(city, f)
    drawLamps(city, lights, f)
    setCel(cityLayer, f, city)
    setCel(lightsLayer, f, lights)
  end
end

local t1 = sprite:newTag(1, LAND); t1.name = "letters"
local t2 = sprite:newTag(LAND + 1, TY_DONE); t2.name = "underline+title"
local t3 = sprite:newTag(TY_DONE + 1, FRAMES); t3.name = "hold"

sprite:saveAs(OUT .. NAME .. ".aseprite")
print("done: design=" .. DESIGN .. " orient=" .. ORIENT .. " canvas=" .. W .. "x" .. H .. " title lines=" .. #titleLines .. " title y=" .. TITLE_Y .. " typing done frame=" .. TY_DONE)
