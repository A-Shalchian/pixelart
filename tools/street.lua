-- Aseprite batch script: ARASH pixel-art video intro, "street" design.
-- Side view of a night street. The whole scene scrolls right to left, one car drives left to right.
-- Landscape only: canvas 320x180, exported x6 to 1920x1080 by tools/build.ps1.
-- Params (all optional, same set as intro.lua):
--   --script-param design=street   --script-param orient=landscape
--   --script-param title="..."     ("none" = no title)
--   --script-param name=...        --script-param out=<folder for the .aseprite>

local P = app.params or {}
local DESIGN = "street"
local ORIENT = "landscape"
local TITLE = string.upper(P.title or "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG")
if TITLE == "NONE" then TITLE = "" end
local NAME = P.name or ("arash-intro-" .. DESIGN .. "-" .. ORIENT)
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local W, H = 320, 180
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

-- layout ----------------------------------------------------------------------
local SCALE, GAP, y0 = 5, 5, 10
local MOON = { cx = 292, cy = 24, r = 13 }
local TITLE_SCALE = 1
local LW, LH = 7 * SCALE, 9 * SCALE
local totalW = 5 * LW + 4 * GAP
local x0 = math.floor((W - totalW) / 2)
local SHADOW_OFF = 2
local UL_Y = y0 + LH + 9
local TITLE_Y = UL_Y + 10 + 3 * TITLE_SCALE

local SIDEWALK_Y = 134          -- building base and sidewalk top
local CURB_Y = 141
local ROAD_Y = 143
local DASH_Y = 160
local SPEED = 1.5               -- canvas px per frame for the near row, road, lamps
local FAR_SPEED = 0.75
local STRIP = 640               -- world strip width for the repeating building rows
local LAMP_GAP = 80
local CAR_SPEED = 6             -- screen px per frame, left to right
local CAR_PERIOD = 72           -- frames between two passes
local CAR_W, CAR_H = 26, 11
local CAR_Y = 165

-- colors ----------------------------------------------------------------------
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
local SIDEWALK, SIDEWALK_EDGE, CURB, CURB_TOP = hex("1a1a30"), hex("272740"), hex("2c2c44"), hex("3c3c58")
local ROAD, ROAD_LINE, EDGE, DASH = hex("1e1e30"), hex("1a1a2b"), hex("c9cad8"), hex("e8d38a")
local POLE, POLE_LIT, HEAD, HEAD_LIT = hex("3c3c54"), hex("6a6a84"), hex("4a4a60"), hex("fff3c4")
local WIN_LIT, WIN_WARM, WIN_FAR = hex("ffd36b"), hex("fff0b8"), hex("5c5240")
local FAR_BUILDING = hex("0e0e1e")
local NEAR_COLS = { hex("16162a"), hex("1b1b31"), hex("131324") }
local CAR_COL = {
  B = hex("d84c3a"), D = hex("8f2e24"), W = hex("8fc8f2"), T = hex("101018"), H = hex("6a6a80"),
  L = hex("fff4c8"), R = hex("ff3b3b"),
}
local craters = { { -0.36, -0.36, 0.3 }, { 0.36, 0.32, 0.22 }, { -0.22, 0.5, 0.15 }, { 0.4, -0.45, 0.11 } }

-- timeline (same as intro.lua) ------------------------------------------------
local function motionSeq(startOff)
  local fr = { 1, 0.81, 0.63, 0.47, 0.33, 0.21, 0.12, 0.06, 0.02, 0 }
  local seq = {}
  for i, v in ipairs(fr) do seq[i] = round(startOff * v) end
  local over = 1
  if startOff > 0 then over = -1 end
  for _, v in ipairs({ 6, 9, 6, 2, 0 }) do seq[#seq + 1] = over * v end
  return seq
end
local startOff = (SIDEWALK_Y + 2) - y0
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
local seed = 9001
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

-- sky, stars, moon ------------------------------------------------------------
local stars = {}
do
  local function nearMoon(x, y)
    local dx, dy = x - MOON.cx, y - MOON.cy
    return dx * dx + dy * dy < (MOON.r + 10) * (MOON.r + 10)
  end
  local maxY = math.floor(SIDEWALK_Y * 0.65)
  local tries = 0
  while #stars < 24 and tries < 800 do
    tries = tries + 1
    local sx, sy = rnd(W), rnd(maxY)
    if not nearMoon(sx, sy) then stars[#stars + 1] = { x = sx, y = sy, p = rnd(24) } end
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
  local band = math.max(4, math.floor(H / 40))
  local hazeFrom = SIDEWALK_Y * 0.65
  for y = 0, H - 1 do
    local yq = math.floor(y / band) * band
    local c = mix(SKY_TOP, SKY_MID, clamp(yq / SIDEWALK_Y, 0, 1))
    local hz = clamp((yq - hazeFrom) / (SIDEWALK_Y - hazeFrom), 0, 1)
    c = mix(c, SKY_HAZE, hz * hz)
    for x = 0, W - 1 do img:drawPixel(x, y, c) end
  end
  return img
end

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

-- letters (same as intro.lua) ---------------------------------------------------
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

-- street: building strips -----------------------------------------------------
-- Each row is a strip STRIP px wide that repeats. The last building is cut at the strip
-- edge so the seam between two copies is just two adjacent buildings.
local function genRow(minW, maxW, minH, maxH, gapMax, far)
  local list = {}
  local x = 0
  local id = 0
  while x < STRIP - 8 do
    local w = minW + rnd(maxW - minW + 1)
    local h = minH + rnd(maxH - minH + 1)
    if x + w > STRIP then w = STRIP - x end
    id = id + 1
    local b = { x = x, w = w, h = h, id = id, far = far }
    if far then
      b.c, b.ws, b.step = FAR_BUILDING, 1, 3
    else
      b.c, b.ws, b.step = NEAR_COLS[rnd(3) + 1], 2, 4
      b.ant = (rnd(4) == 0)
    end
    list[#list + 1] = b
    x = x + w + rnd(gapMax + 1)
  end
  return list
end
local farRow = genRow(14, 30, 28, 46, 3, true)
local nearRow = genRow(16, 34, 16, 44, 2, false)

local function drawBuilding(img, b, sx, f)
  local top = SIDEWALK_Y - b.h
  fillRect(img, sx, top, b.w, b.h, b.c)
  if not b.far then
    fillRect(img, sx, top, b.w, 1, mix(b.c, WHITE, 0.12))
    if b.ant then
      local ax = sx + math.floor(b.w / 2)
      local ah = 3 + hash(b.id, 1, 2) % 4
      fillRect(img, ax, top - ah, 1, ah, POLE_LIT)
      if (f + hash(b.id, 3, 4)) % 30 < 15 then put(img, ax, top - ah - 1, hex("ff4040")) end
    end
  end
  local wy = top + 2
  if not b.far then wy = top + 3 end
  while wy + b.ws <= SIDEWALK_Y - 2 do
    local wx = sx + 2
    local col = 0
    while wx + b.ws <= sx + b.w - 2 do
      local hsh = hash(b.id, col, wy - top)
      local lit
      if b.far then lit = (hsh % 100) < 40 else lit = (hsh % 100) < 55 end
      if (hsh % 9) == 0 then lit = ((f + hsh) % 60) < 30 end
      if lit then
        local c = WIN_LIT
        if b.far then c = WIN_FAR elseif (hsh % 5) == 0 then c = WIN_WARM end
        fillRect(img, wx, wy, b.ws, b.ws, c)
      end
      wx = wx + b.step
      col = col + 1
    end
    wy = wy + b.step + 1
  end
end

local function drawRow(img, list, offset, f)
  for _, b in ipairs(list) do
    for k = -1, 1 do
      local sx = round(b.x - offset + k * STRIP)
      if sx + b.w > 0 and sx < W then drawBuilding(img, b, sx, f) end
    end
  end
end

-- street: ground and road -----------------------------------------------------
local function drawGround(img, offset)
  fillRect(img, 0, SIDEWALK_Y, W, CURB_Y - SIDEWALK_Y, SIDEWALK)
  fillRect(img, 0, SIDEWALK_Y, W, 1, SIDEWALK_EDGE)
  fillRect(img, 0, CURB_Y, W, ROAD_Y - CURB_Y, CURB)
  fillRect(img, 0, CURB_Y, W, 1, CURB_TOP)
  fillRect(img, 0, ROAD_Y, W, H - ROAD_Y, ROAD)
  for y = ROAD_Y + 6, H - 1, 6 do fillRect(img, 0, y, W, 1, ROAD_LINE) end
  fillRect(img, 0, ROAD_Y, W, 1, EDGE)
  local first = -(round(offset) % 20) - 20
  for x = first, W + 20, 20 do fillRect(img, x, DASH_Y, 10, 2, DASH) end
end

-- street: lamps ---------------------------------------------------------------
local ARM_LEN = 9
local POLE_H = 36
local function drawLampPole(img, sx)
  local base = CURB_Y - 1
  local top = base - POLE_H
  fillRect(img, sx, top, 2, POLE_H, POLE)
  fillRect(img, sx, top, 1, POLE_H, POLE_LIT)
  fillRect(img, sx - 1, base - 1, 4, 2, POLE)
  local ex, ey = sx + 1, top
  for i = 1, ARM_LEN do
    local rise = round(math.sqrt(i / ARM_LEN) * 4)
    ex, ey = sx + 1 + i, top - rise
    fillRect(img, ex, ey, 1, 2, POLE)
  end
  put(img, ex, ey, POLE_LIT)
  local hx = ex - 4
  fillRect(img, hx, ey + 2, 6, 2, HEAD)
  fillRect(img, hx, ey + 4, 6, 1, HEAD_LIT)
  return hx + 3, ey + 5
end

local function drawLampLight(lights, lcx, ly)
  local coneH = (H - 6) - ly
  for yy = 0, coneH do
    local t = yy / coneH
    local hw = round(3 + 19 * t)
    local a = round(58 - 44 * t)
    for xx = -hw, hw do
      local frac = math.abs(xx) / math.max(1, hw)
      local aa = a
      if frac > 0.75 then aa = round(a * 0.35) elseif frac > 0.45 then aa = round(a * 0.7) end
      put(lights, lcx + xx, ly + yy, rgba(255, 236, 190, aa))
    end
  end
  for yy = -3, 3 do
    for xx = -3, 3 do
      if xx * xx + yy * yy <= 9 then put(lights, lcx + xx, ly - 1 + yy, rgba(255, 245, 210, 85)) end
    end
  end
end

local function drawLamps(img, lights, offset)
  local first = -(round(offset) % LAMP_GAP) - LAMP_GAP
  for x = first, W + LAMP_GAP, LAMP_GAP do
    local lcx, ly = drawLampPole(img, x + 20)
    drawLampLight(lights, lcx, ly)
  end
end

-- street: car -----------------------------------------------------------------
local CAR = {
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
}

local function carX(f)
  local k = (f - 1) % CAR_PERIOD
  return -CAR_W - 4 + k * CAR_SPEED
end

local function drawCar(img, lights, f)
  local cx = carX(f)
  if cx > W or cx + CAR_W < 0 then return end
  for r = 1, CAR_H do
    local row = CAR[r]
    for c = 1, CAR_W do
      local ch = row:sub(c, c)
      if ch ~= "." then put(img, cx + c - 1, CAR_Y + r - 1, CAR_COL[ch]) end
    end
  end
  local hy = CAR_Y + 5
  for i = 1, 16 do
    local hw = round(1 + i * 0.35)
    local a = round(75 - i * 4)
    for yy = -hw, hw do put(lights, cx + CAR_W + i - 1, hy + yy, rgba(255, 240, 180, a)) end
  end
  for yy = -1, 1 do
    for xx = -3, -1 do put(lights, cx + xx, hy + yy, rgba(255, 60, 60, 60)) end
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
local farLayer = sprite:newLayer(); farLayer.name = "city-far"
local nearLayer = sprite:newLayer(); nearLayer.name = "city-near"
local groundLayer = sprite:newLayer(); groundLayer.name = "ground"
local carLayer = sprite:newLayer(); carLayer.name = "car"
local lampLayer = sprite:newLayer(); lampLayer.name = "lamps"
local lightsLayer = sprite:newLayer(); lightsLayer.name = "lights"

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
  local offNear = (f - 1) * SPEED
  local offFar = (f - 1) * FAR_SPEED
  local mask = buildMask(f)
  local bg = bgBase:clone(); drawStars(bg, f)
  local moon = Image(W, H, ColorMode.RGB); drawMoon(moon, moonRadius(f))
  local sh = Image(W, H, ColorMode.RGB); drawShadow(sh, mask)
  local lt = Image(W, H, ColorMode.RGB); drawLetters(lt, mask, f)
  local sn = Image(W, H, ColorMode.RGB); drawShine(sn, mask, f)
  local ul = Image(W, H, ColorMode.RGB); drawUnderline(ul, f)
  local ti = Image(W, H, ColorMode.RGB); drawTitle(ti, f)
  local far = Image(W, H, ColorMode.RGB); drawRow(far, farRow, offFar, f)
  local near = Image(W, H, ColorMode.RGB); drawRow(near, nearRow, offNear, f)
  local ground = Image(W, H, ColorMode.RGB); drawGround(ground, offNear)
  local car = Image(W, H, ColorMode.RGB)
  local lamps = Image(W, H, ColorMode.RGB)
  local lights = Image(W, H, ColorMode.RGB)
  drawLamps(lamps, lights, offNear)
  drawCar(car, lights, f)
  setCel(bgLayer, f, bg)
  setCel(moonLayer, f, moon)
  setCel(shadowLayer, f, sh)
  setCel(lettersLayer, f, lt)
  setCel(shineLayer, f, sn)
  setCel(ulLayer, f, ul)
  setCel(titleLayer, f, ti)
  setCel(farLayer, f, far)
  setCel(nearLayer, f, near)
  setCel(groundLayer, f, ground)
  setCel(carLayer, f, car)
  setCel(lampLayer, f, lamps)
  setCel(lightsLayer, f, lights)
end

local t1 = sprite:newTag(1, LAND); t1.name = "letters"
local t2 = sprite:newTag(LAND + 1, TY_DONE); t2.name = "underline+title"
local t3 = sprite:newTag(TY_DONE + 1, FRAMES); t3.name = "hold"

sprite:saveAs(OUT .. NAME .. ".aseprite")
print("done: design=" .. DESIGN .. " canvas=" .. W .. "x" .. H .. " title lines=" .. #titleLines .. " title y=" .. TITLE_Y .. " typing done frame=" .. TY_DONE)
