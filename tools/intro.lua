-- Aseprite batch script: ARASH pixel-art video intro.
-- Params (all optional):
--   --script-param design=street|city|moon|blocks
--   --script-param orient=landscape|portrait   (landscape 320x180 -> x6 = 1920x1080, portrait 270x480 -> x4 = 1080x1920)
--   --script-param theme=night|day|sunset|sunrise
--   --script-param title="..."                 ("none" = no title)
--   --script-param name=...
--   --script-param out=<folder for the .aseprite>
-- Renders at 30 fps with whole-pixel movement per frame, so scrolling stays even.
-- Run through tools/build.ps1, see prompts/arash-intro.md.

local P = app.params or {}
local DESIGN = string.lower(P.design or "street")
local ORIENT = string.lower(P.orient or "landscape")
local THEME = string.lower(P.theme or "night")
local TITLE = string.upper(P.title or "TRYING THE NEW DUNGEON UPDATE AND IT WENT VERY WRONG")
if TITLE == "NONE" then TITLE = "" end
local NAME = P.name or ("arash-" .. DESIGN .. "-" .. THEME .. "-" .. ORIENT)
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local W, H
if ORIENT == "landscape" then W, H = 320, 180 else W, H = 270, 480 end
local FPS = 30
local T = FPS / 15
local FRAMES = 80 * T
local FRAME_SEC = 1 / FPS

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
local function withAlpha(c, a) return rgba(pc.rgbaR(c), pc.rgbaG(c), pc.rgbaB(c), a) end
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

-- themes ----------------------------------------------------------------------
local THEMES = {
  night = {
    sky = { "05050c", "0a0a1c", "1c1a36" }, flat = "07070e", stars = 1.0, starTop = 0.65,
    celestial = "moon", clouds = false,
    farB = "0e0e1e", nearCols = { "16162a", "1b1b31", "131324" }, roofLight = 0.12,
    winFar = "5c5240", winLit = "ffd36b", winWarm = "fff0b8", litNear = 55, litFar = 40, blink = true, glass = false,
    lampsOn = true,
    sidewalk = "1a1a30", sidewalkEdge = "272740", curb = "2c2c44", curbTop = "3c3c58",
    road = "1e1e30", roadLine = "1a1a2b", edge = "c9cad8", dash = "e8d38a",
    groundCity = "0b0b16", sidewalkCity = "15152a", roadFar = "181828", roadNear = "222236",
    pole = "3c3c54", poleLit = "6a6a84", head = "4a4a60", headLit = "fff3c4",
    shadow = "232238", outline = "121126", titleShadow = "05050c",
    star = { "34324f", "8d8ab0" },
    blocks = { grass = "2f6a3a", grassTop = "3a7a44", grassTop2 = "32693b", dirt = "4a3424", stone = "3a3a48", sand = "6a6248", water = "1a3a6a", waterTop = "2c5a8c", leaf = "2a5c33", leafDark = "1c4024", leafTop = "367a40", log = "4a3322", logTop = "6a5238", coal = "121216", iron = "6a5a48", flowerA = "b03838", flowerB = "c0a030" },
  },
  day = {
    sky = { "3f8fe0", "7fbdf0", "cfe8fb" }, flat = "5aa3e8", stars = 0, starTop = 0,
    celestial = "sun", clouds = true, cloud = { "ffffff", "dbe9f6" },
    farB = "8ea6c8", nearCols = { "5b6b8a", "6b7a9a", "4f5d7c" }, roofLight = 0.22,
    winFar = "7f94b5", winLit = "d7e6f5", winWarm = "ffffff", winDark = "2f3a52", litNear = 12, litFar = 100, blink = false, glass = true,
    lampsOn = false,
    sidewalk = "9a9aa8", sidewalkEdge = "b6b6c2", curb = "7c7c8c", curbTop = "a2a2b0",
    road = "5e5e6c", roadLine = "565664", edge = "ececf2", dash = "f2d264",
    groundCity = "6f7a66", sidewalkCity = "9a9aa8", roadFar = "56566a", roadNear = "666676",
    pole = "3a3f52", poleLit = "6c7288", head = "44495c", headLit = "5a6072",
    shadow = "22304a", outline = "121a2e", titleShadow = "0d1830",
    star = { "34324f", "8d8ab0" },
    sun = { "fff6b0", "ffe066" },
    blocks = { grass = "5fb14c", grassTop = "7ccf5a", grassTop2 = "6bbf4e", dirt = "8a5a34", stone = "8d8d96", sand = "e6d8a0", water = "3a7fd8", waterTop = "5aa0ea", leaf = "3f9a3c", leafDark = "2f7a2e", leafTop = "5ab84a", log = "6b4a2c", logTop = "a8865a", coal = "2a2a2e", iron = "c8a878", flowerA = "e04848", flowerB = "f0d048" },
  },
  sunset = {
    sky = { "2a1a4e", "c24a3a", "ffb35a" }, flat = "6a2a4a", stars = 0.25, starTop = 0.35,
    celestial = "sun", clouds = true, cloud = { "ffd0b0", "c8788c" },
    farB = "2a1838", nearCols = { "1e1230", "251838", "1a1028" }, roofLight = 0.15,
    winFar = "6a4a4a", winLit = "ffc069", winWarm = "ffe0a0", litNear = 35, litFar = 25, blink = true, glass = false,
    lampsOn = true,
    sidewalk = "2a1f3a", sidewalkEdge = "3a2d4c", curb = "3a2c4a", curbTop = "4c3c5e",
    road = "261c34", roadLine = "221830", edge = "d8c8c8", dash = "e8c878",
    groundCity = "1a1226", sidewalkCity = "2a1f3a", roadFar = "221a30", roadNear = "2c2238",
    pole = "3a2c48", poleLit = "6a5a78", head = "48384c", headLit = "fff3c4",
    shadow = "3a1a2e", outline = "1a0e22", titleShadow = "1a0a18",
    star = { "4a3a5a", "b8a0c0" },
    sun = { "fff0a0", "ff9a3a" }, sunMove = 1,
    blocks = { grass = "6a7a3a", grassTop = "8a9a4a", grassTop2 = "7a8a40", dirt = "6a4030", stone = "5a4a58", sand = "b09a70", water = "3a4a7a", waterTop = "7a6a8a", leaf = "4a6a38", leafDark = "34502a", leafTop = "6a8a48", log = "5a3a28", logTop = "8a6a48", coal = "1a1420", iron = "9a7a5a", flowerA = "d04040", flowerB = "e0b040" },
  },
  sunrise = {
    sky = { "1a2a5e", "e07a8c", "ffd27a" }, flat = "2a3a6a", stars = 0.2, starTop = 0.35,
    celestial = "sun", clouds = true, cloud = { "ffc8d8", "d890a8" },
    farB = "26304a", nearCols = { "1e2840", "263050", "1a2238" }, roofLight = 0.15,
    winFar = "5a5a6a", winLit = "ffd08a", winWarm = "ffe8b0", litNear = 25, litFar = 15, blink = true, glass = false,
    lampsOn = true,
    sidewalk = "2c3048", sidewalkEdge = "3c4058", curb = "3a3e56", curbTop = "4c5068",
    road = "262a3e", roadLine = "22263a", edge = "d0d4e0", dash = "e8d38a",
    groundCity = "1c2236", sidewalkCity = "2c3048", roadFar = "222638", roadNear = "2c3044",
    pole = "343a52", poleLit = "646a84", head = "424858", headLit = "fff3c4",
    shadow = "1e2a44", outline = "121a2e", titleShadow = "0a1020",
    star = { "3a4260", "b0b8d0" },
    sun = { "fff4b0", "ffb050" }, sunMove = -1,
    blocks = { grass = "5a7a44", grassTop = "7a9a52", grassTop2 = "6a8a48", dirt = "5e4232", stone = "56505e", sand = "a89a78", water = "3a5a8a", waterTop = "6a8aa8", leaf = "3f6a3e", leafDark = "2c4c2c", leafTop = "5a8a50", log = "563a2a", logTop = "806450", coal = "16141c", iron = "907860", flowerA = "d04848", flowerB = "e8c048" },
  },
}
local TH = THEMES[THEME] or THEMES.night

-- layout per design and orientation -------------------------------------------
local D, R, S, K
if DESIGN == "moon" then
  if ORIENT == "landscape" then
    D = { scale = 6, gap = 6, y0 = 36, moon = { cx = 296, cy = 24, r = 13 }, titleScale = 1, mode = "drop", skyH = 112 }
  else
    D = { scale = 6, gap = 6, y0 = 150, moon = { cx = 222, cy = 62, r = 20 }, titleScale = 2, mode = "drop", skyH = 300 }
  end
elseif DESIGN == "city" then
  if ORIENT == "landscape" then
    D = { scale = 5, gap = 5, y0 = 10, moon = { cx = 292, cy = 24, r = 13 }, titleScale = 1, mode = "rise", skyH = 130 }
    R = { hwFar = 5, hwNear = 140, lat = 150, poleH = 44, arm = 12, head = 6, cone = 42, dashW = 3,
          sidewalk = 8, farH = { 18, 40 }, nearH = { 12, 32 }, bw = { 12, 30 }, winNear = { 2, 4 }, winFar = { 1, 3 },
          maxD = 9 }
  else
    D = { scale = 5, gap = 5, y0 = 95, moon = { cx = 222, cy = 50, r = 16 }, titleScale = 2, mode = "rise", skyH = 330 }
    R = { hwFar = 6, hwNear = 114, lat = 118, poleH = 115, arm = 13, head = 7, cone = 38, dashW = 4,
          sidewalk = 15, farH = { 70, 120 }, nearH = { 35, 83 }, bw = { 18, 42 }, winNear = { 3, 5 }, winFar = { 2, 4 },
          maxD = 14 }
  end
elseif DESIGN == "blocks" then
  -- front, mid, back are block-count ranges per depth row; skyH is where the letters start, just under the
  -- lowest middle row top so they are hidden until they rise past the terrain
  if ORIENT == "landscape" then
    D = { scale = 5, gap = 5, y0 = 10, moon = { cx = 292, cy = 24, r = 13 }, titleScale = 1, mode = "rise", skyH = 140 }
    K = { block = 8, stripBlocks = 96, front = { 3, 5 }, mid = { 5, 7 }, back = { 7, 9 }, minTreeTop = 92, sunLift = 86 }
  else
    D = { scale = 5, gap = 5, y0 = 95, moon = { cx = 222, cy = 50, r = 16 }, titleScale = 2, mode = "rise", skyH = 376 }
    K = { block = 9, stripBlocks = 72, front = { 8, 11 }, mid = { 11, 14 }, back = { 14, 18 }, minTreeTop = 226, sunLift = 262 }
  end
else
  DESIGN = "street"
  if ORIENT == "landscape" then
    D = { scale = 5, gap = 5, y0 = 10, moon = { cx = 292, cy = 24, r = 13 }, titleScale = 1, mode = "rise", skyH = 134 }
    S = { sidewalkY = 134, curbY = 141, roadY = 143, dashY = 160, carY = 165, poleH = 36, strip = 640, lampGap = 80,
          farB = { 14, 30, 28, 46 }, nearB = { 16, 34, 16, 44 } }
  else
    D = { scale = 5, gap = 5, y0 = 95, moon = { cx = 222, cy = 50, r = 16 }, titleScale = 2, mode = "rise", skyH = 372 }
    S = { sidewalkY = 372, curbY = 382, roadY = 386, dashY = 430, carY = 445, poleH = 48, strip = 540, lampGap = 90,
          farB = { 18, 36, 60, 100 }, nearB = { 20, 40, 40, 90 } }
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
local SKY_H = D.skyH
local CX = math.floor(W / 2)

-- colors ----------------------------------------------------------------------
local bands = {
  { 0.12, hex("ffffff") },
  { 0.45, hex("f3f4f9") },
  { 0.75, hex("e0e3ec") },
  { 1.01, hex("c8ccda") },
}
local OUTLINE = hex(TH.outline)
local SHADOW = hex(TH.shadow)
local BLUE, BLUE_DARK = hex("3aa8ff"), hex("1e6fd9")
local STAR_DIM, STAR_LIT = hex(TH.star[1]), hex(TH.star[2])
local TITLE_COL, TITLE_SHADOW = hex("eef0f8"), hex(TH.titleShadow)
local MOON_FILL, MOON_SHADE, MOON_CRATER = hex("ebe8f5"), hex("d3d0e4"), hex("c6c2da")
local MOON_GLOW1, MOON_GLOW2 = hex("15142a"), hex("0e0d1c")
local SKY_TOP, SKY_MID, SKY_HAZE = hex(TH.sky[1]), hex(TH.sky[2]), hex(TH.sky[3])
local BG_FLAT = hex(TH.flat)
local WIN_LIT, WIN_WARM, WIN_FAR = hex(TH.winLit), hex(TH.winWarm), hex(TH.winFar)
local WIN_DARK = nil
if TH.winDark then WIN_DARK = hex(TH.winDark) end
local POLE, POLE_LIT, HEAD, HEAD_LIT = hex(TH.pole), hex(TH.poleLit), hex(TH.head), hex(TH.headLit)
local SIDEWALK, SIDEWALK_EDGE, CURB, CURB_TOP = hex(TH.sidewalk), hex(TH.sidewalkEdge), hex(TH.curb), hex(TH.curbTop)
local ROAD, ROAD_LINE, EDGE, DASH = hex(TH.road), hex(TH.roadLine), hex(TH.edge), hex(TH.dash)
local GROUND_C, SIDEWALK_C, ROAD_FAR, ROAD_NEAR = hex(TH.groundCity), hex(TH.sidewalkCity), hex(TH.roadFar), hex(TH.roadNear)
local FAR_BUILDING = hex(TH.farB)
local NEAR_COLS = { hex(TH.nearCols[1]), hex(TH.nearCols[2]), hex(TH.nearCols[3]) }
local LAMPS_ON = TH.lampsOn
local CAR_COL = {
  B = hex("d84c3a"), D = hex("8f2e24"), W = hex("8fc8f2"), T = hex("101018"), H = hex("6a6a80"),
  L = hex("fff4c8"), R = hex("ff3b3b"),
}
if not LAMPS_ON then CAR_COL.L = hex("c8c8d0"); CAR_COL.R = hex("a83030") end
local craters = { { -0.36, -0.36, 0.3 }, { 0.36, 0.32, 0.22 }, { -0.22, 0.5, 0.15 }, { 0.4, -0.45, 0.11 } }

-- timeline --------------------------------------------------------------------
local function motionSeq(startOff)
  local fr = { 1, 0.81, 0.63, 0.47, 0.33, 0.21, 0.12, 0.06, 0.02, 0 }
  local base = {}
  for i, v in ipairs(fr) do base[i] = startOff * v end
  local over = 1
  if startOff > 0 then over = -1 end
  for _, v in ipairs({ 6, 9, 6, 2, 0 }) do base[#base + 1] = over * v end
  local seq = {}
  for i = 1, #base do
    local a = base[i]
    local b = base[math.min(i + 1, #base)]
    for k = 0, T - 1 do seq[#seq + 1] = round(a + (b - a) * (k / T)) end
  end
  return seq
end
local startOff
if D.mode == "drop" then startOff = -(y0 + LH + 6) else startOff = (SKY_H + 2) - y0 end
local seq = motionSeq(startOff)
local STAGGER = 3 * T
local LAND = 1 + 4 * STAGGER + #seq - 1
local UL_S, UL_E = LAND + 2 * T, LAND + 8 * T
local SH_S, SH_E = LAND + 4 * T, LAND + 17 * T
local MO_S, MO_E = LAND + 6 * T, LAND + 11 * T
local TY_S, TY_RATE = LAND + 10 * T, 1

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
  if cx and f < TY_DONE + 8 * T and (f % (6 * T)) < 3 * T then
    fillRect(img, cx, cy, 5 * s, 7 * s, BLUE)
  end
end

-- sky: stars, clouds, sun, moon -------------------------------------------------
local stars = {}
do
  local function nearMoon(x, y)
    local dx, dy = x - MOON.cx, y - MOON.cy
    return dx * dx + dy * dy < (MOON.r + 10) * (MOON.r + 10)
  end
  local function inText(x, y)
    return y > y0 - 6 and y < TITLE_Y + 3 * 9 * TITLE_SCALE and x > x0 - 8 and x < x0 + totalW + 8
  end
  local want = 30
  if ORIENT == "landscape" then want = 24 end
  want = round(want * TH.stars)
  local maxY = math.floor(SKY_H * TH.starTop)
  local tries = 0
  while #stars < want and tries < 800 do
    tries = tries + 1
    local sx, sy = rnd(W), rnd(math.max(1, maxY))
    if not nearMoon(sx, sy) and (DESIGN ~= "moon" or not inText(sx, sy)) then
      stars[#stars + 1] = { x = sx, y = sy, p = rnd(24 * T) }
    end
  end
end

local function drawStars(img, f)
  for _, s in ipairs(stars) do
    local b = (f + s.p) % (24 * T)
    local col = STAR_DIM
    if b < T then col = STAR_LIT elseif b < 2 * T or b >= 23 * T then col = mix(STAR_DIM, STAR_LIT, 0.5) end
    img:drawPixel(s.x, s.y, col)
  end
end

local clouds = {}
if TH.clouds then
  local n = 4
  if ORIENT == "portrait" then n = 5 end
  for i = 1, n do
    local w = 18 + rnd(16)
    clouds[#clouds + 1] = { x = rnd(W), y = 6 + rnd(math.max(8, math.floor(SKY_H * 0.45))), w = w, h = 5 + rnd(3), v = 0.2 + rnd(3) * 0.1 }
  end
end

local function drawCloud(img, x, y, w, h)
  local c1, c2 = hex(TH.cloud[1]), hex(TH.cloud[2])
  fillRect(img, x, y + h - 2, w, 2, c2)
  fillRect(img, x + 1, y + 2, w - 2, h - 4, c1)
  fillRect(img, x, y + 3, w, h - 5, c1)
  local b1 = math.floor(w * 0.25)
  local b2 = math.floor(w * 0.6)
  fillRect(img, x + b1, y, math.floor(w * 0.3), 3, c1)
  fillRect(img, x + b2, y + 1, math.floor(w * 0.25), 2, c1)
end

local function drawClouds(img, f)
  for _, c in ipairs(clouds) do
    local cx = round(c.x - (f - 1) * c.v)
    local span = W + c.w
    cx = ((cx + c.w) % span) - c.w
    drawCloud(img, cx, c.y, c.w, c.h)
  end
end

local function buildBg()
  local img = Image(W, H, ColorMode.RGB)
  if DESIGN == "moon" then
    if THEME == "night" then
      fillRect(img, 0, 0, W, H, BG_FLAT)
      return img
    end
  end
  local band = math.max(4, math.floor(H / 40))
  local hazeFrom = SKY_H * 0.55
  for y = 0, H - 1 do
    local yq = math.floor(y / band) * band
    local c = mix(SKY_TOP, SKY_MID, clamp(yq / SKY_H, 0, 1))
    local hz = clamp((yq - hazeFrom) / (SKY_H - hazeFrom), 0, 1)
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

local function sunPos(f)
  local core, edge = hex(TH.sun[1]), hex(TH.sun[2])
  if not TH.sunMove then
    return MOON.cx, MOON.cy + 2, MOON.r - 1, core, edge
  end
  local r = 16
  local cx = W - 70
  if ORIENT == "portrait" then r = 20; cx = W - 68 end
  local t = (f - 1) / (FRAMES - 1)
  local cy
  if TH.sunMove > 0 then cy = (SKY_H - r - 20) + 8 * t else cy = (SKY_H - r - 4) - 12 * t end
  return cx, round(cy), r, core, edge
end

local function drawSun(img, f)
  local cx, cy, r, core, edge = sunPos(f)
  for y = cy - r - 10, cy + r + 10 do
    for x = cx - r - 10, cx + r + 10 do
      local dx, dy = x - cx, y - cy
      local d2 = dx * dx + dy * dy
      if d2 <= r * r then
        if d2 > (r - 2) * (r - 2) then put(img, x, y, edge) else put(img, x, y, core) end
      elseif d2 <= (r + 4) * (r + 4) then
        put(img, x, y, withAlpha(edge, 80))
      elseif d2 <= (r + 10) * (r + 10) then
        put(img, x, y, withAlpha(edge, 35))
      end
    end
  end
end

local function drawCelestial(img, f)
  if TH.celestial == "moon" then drawMoon(img, moonRadius(f)) else drawSun(img, f) end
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

-- windows shared by both city styles -------------------------------------------
local function windowColor(b, hsh, f)
  local lit
  if b.far then lit = (hsh % 100) < TH.litFar else lit = (hsh % 100) < TH.litNear end
  if TH.blink and (hsh % 9) == 0 then lit = ((f + hsh) % (60 * T)) < 30 * T end
  if TH.glass then
    if b.far then return WIN_FAR end
    if lit then return WIN_LIT end
    return WIN_DARK
  end
  if not lit then return nil end
  if b.far then return WIN_FAR end
  if (hsh % 5) == 0 then return WIN_WARM end
  return WIN_LIT
end

-- street: side view, scrolling right to left -------------------------------------
-- scene sections live in do blocks: the main chunk is close to Lua's 200 local limit
local Street = {}
do
local farRow, nearRow = {}, {}
local function genRow(minW, maxW, minH, maxH, gapMax, far)
  local list = {}
  local x = 0
  local id = 0
  while x < S.strip - 8 do
    local w = minW + rnd(maxW - minW + 1)
    local h = minH + rnd(maxH - minH + 1)
    if x + w > S.strip then w = S.strip - x end
    id = id + 1
    local b = { x = x, w = w, h = h, id = id, far = far }
    if far then
      b.c, b.ws, b.step = FAR_BUILDING, 1, 3
      if ORIENT == "portrait" then b.ws, b.step = 2, 4 end
    else
      b.c, b.ws, b.step = NEAR_COLS[rnd(3) + 1], 2, 4
      if ORIENT == "portrait" then b.ws, b.step = 3, 5 end
      b.ant = (rnd(4) == 0)
    end
    list[#list + 1] = b
    x = x + w + rnd(gapMax + 1)
  end
  return list
end
if S then
  farRow = genRow(S.farB[1], S.farB[2], S.farB[3], S.farB[4], 3, true)
  nearRow = genRow(S.nearB[1], S.nearB[2], S.nearB[3], S.nearB[4], 2, false)
end

local function drawStreetBuilding(img, b, sx, f)
  local top = S.sidewalkY - b.h
  fillRect(img, sx, top, b.w, b.h, b.c)
  if not b.far then
    fillRect(img, sx, top, b.w, 1, mix(b.c, WHITE, TH.roofLight))
    if b.ant then
      local ax = sx + math.floor(b.w / 2)
      local ah = 3 + hash(b.id, 1, 2) % 4
      fillRect(img, ax, top - ah, 1, ah, POLE_LIT)
      if (f + hash(b.id, 3, 4)) % (30 * T) < 15 * T then put(img, ax, top - ah - 1, hex("ff4040")) end
    end
  end
  local wy = top + 2
  if not b.far then wy = top + 3 end
  while wy + b.ws <= S.sidewalkY - 2 do
    local wx = sx + 2
    local col = 0
    while wx + b.ws <= sx + b.w - 2 do
      local c = windowColor(b, hash(b.id, col, wy - top), f)
      if c then fillRect(img, wx, wy, b.ws, b.ws, c) end
      wx = wx + b.step
      col = col + 1
    end
    wy = wy + b.step + 1
  end
end

local function drawStreetRow(img, list, offset, f)
  for _, b in ipairs(list) do
    for k = -1, 1 do
      local sx = b.x - offset + k * S.strip
      if sx + b.w > 0 and sx < W then drawStreetBuilding(img, b, sx, f) end
    end
  end
end

local function drawStreetGround(img, offset)
  fillRect(img, 0, S.sidewalkY, W, S.curbY - S.sidewalkY, SIDEWALK)
  fillRect(img, 0, S.sidewalkY, W, 1, SIDEWALK_EDGE)
  fillRect(img, 0, S.curbY, W, S.roadY - S.curbY, CURB)
  fillRect(img, 0, S.curbY, W, 1, CURB_TOP)
  fillRect(img, 0, S.roadY, W, H - S.roadY, ROAD)
  for y = S.roadY + 6, H - 1, 6 do fillRect(img, 0, y, W, 1, ROAD_LINE) end
  fillRect(img, 0, S.roadY, W, 1, EDGE)
  local first = -(offset % 20) - 20
  for x = first, W + 20, 20 do fillRect(img, x, S.dashY, 10, 2, DASH) end
end

local ARM_LEN = 9
local function drawLampPole(img, sx)
  local base = S.curbY - 1
  local top = base - S.poleH
  fillRect(img, sx, top, 2, S.poleH, POLE)
  fillRect(img, sx, top, 1, S.poleH, POLE_LIT)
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

local function drawStreetLamps(img, lights, offset)
  local first = -(offset % S.lampGap) - S.lampGap
  for x = first, W + S.lampGap, S.lampGap do
    local lcx, ly = drawLampPole(img, x + 20)
    if LAMPS_ON then drawLampLight(lights, lcx, ly) end
  end
end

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
local CAR_W, CAR_H = 26, 11
local CAR_SPEED = 3
local CAR_PERIOD = 72 * T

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
      if ch ~= "." then put(img, cx + c - 1, S.carY + r - 1, CAR_COL[ch]) end
    end
  end
  if not LAMPS_ON then return end
  local hy = S.carY + 5
  for i = 1, 16 do
    local hw = round(1 + i * 0.35)
    local a = round(75 - i * 4)
    for yy = -hw, hw do put(lights, cx + CAR_W + i - 1, hy + yy, rgba(255, 240, 180, a)) end
  end
  for yy = -1, 1 do
    for xx = -3, -1 do put(lights, cx + xx, hy + yy, rgba(255, 60, 60, 60)) end
  end
end
Street.farRow, Street.nearRow = farRow, nearRow
Street.drawRow, Street.drawGround, Street.drawLamps, Street.drawCar = drawStreetRow, drawStreetGround, drawStreetLamps, drawCar
end

-- city: perspective road running away from the viewer ---------------------------
local City = {}
do
local cityFar, cityNear = {}, {}
if R then
  local x = -6
  while x < W + 6 do
    local w = R.bw[1] + rnd(R.bw[2] - R.bw[1])
    local h = R.farH[1] + rnd(R.farH[2] - R.farH[1])
    cityFar[#cityFar + 1] = { x = x, w = w, h = h, c = FAR_BUILDING, ws = R.winFar[1], step = R.winFar[2], far = true, id = #cityFar + 1 }
    x = x + w + rnd(4)
  end
  x = -4
  while x < W + 4 do
    local w = R.bw[1] + 2 + rnd(R.bw[2] - R.bw[1])
    local h = R.nearH[1] + rnd(R.nearH[2] - R.nearH[1])
    cityNear[#cityNear + 1] = { x = x, w = w, h = h, c = NEAR_COLS[rnd(3) + 1], ws = R.winNear[1], step = R.winNear[2], far = false, ant = (rnd(4) == 0), id = 1000 + #cityNear }
    x = x + w + 1 + rnd(3)
  end
end

local function drawCityBuildings(img, list, f)
  for _, b in ipairs(list) do
    local top = SKY_H - b.h
    fillRect(img, b.x, top, b.w, b.h, b.c)
    if not b.far then
      fillRect(img, b.x, top, b.w, 1, mix(b.c, WHITE, TH.roofLight))
      if b.ant then
        local ax = b.x + math.floor(b.w / 2)
        local ah = 3 + hash(b.x, 1, 2) % 4
        if ORIENT == "portrait" then ah = ah + 2 end
        fillRect(img, ax, top - ah, 1, ah, POLE_LIT)
        if (f + hash(b.x, 3, 4)) % (30 * T) < 15 * T then put(img, ax, top - ah - 1, hex("ff4040")) end
      end
    end
    local wy = top + 2
    if not b.far then wy = top + 3 end
    while wy + b.ws <= SKY_H - 2 do
      local wx = b.x + 2
      while wx + b.ws <= b.x + b.w - 2 do
        local c = windowColor(b, hash(b.x, wx, wy), f)
        if c then fillRect(img, wx, wy, b.ws, b.ws, c) end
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

local function drawCityGround(img)
  for y = SKY_H, H - 1 do
    local hw, t = halfWidthAt(y)
    local ew = 0.5 + 1.5 * t
    local sw = 3 + R.sidewalk * t
    local xl, xr = CX - hw, CX + hw
    local road = mix(ROAD_FAR, ROAD_NEAR, t)
    for x = 0, W - 1 do
      local c = GROUND_C
      if x >= xl and x <= xr then c = road
      elseif x >= xl - sw and x <= xr + sw then c = SIDEWALK_C end
      if math.abs(x - xl) <= ew or math.abs(x - xr) <= ew then c = EDGE end
      img:drawPixel(x, y, c)
    end
  end
  fillRect(img, 0, SKY_H, W, 2, CURB)
end

local CITY_SPEED = 0.1 / T
local POLE_GAP = 2.0

local function drawCityDashes(img, f)
  local phase = (f * CITY_SPEED) % 1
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

local function drawCityLamp(img, lights, d, side)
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
  if not LAMPS_ON then return end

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

local function drawCityLamps(img, lights, f)
  local phase = (f * CITY_SPEED / POLE_GAP) % 1
  for k = 7, 1, -1 do
    local d = (k - phase) * POLE_GAP + 0.6
    if d >= 0.7 and d <= R.maxD then
      drawCityLamp(img, lights, d, -1)
      drawCityLamp(img, lights, d, 1)
    end
  end
end
City.far, City.near = cityFar, cityNear
City.drawBuildings, City.drawGround, City.drawDashes, City.drawLamps = drawCityBuildings, drawCityGround, drawCityDashes, drawCityLamps
end

-- blocks: 2.5D voxel terrain in three depth rows, scrolling right to left ---------
-- Cabinet projection: 8x8 front face, a 4 row top face skewed 1 px right per row,
-- and a 4 px right side face with the same skew, so faces never overlap between neighbours.
local Blocks = {}
do
local B = 8
if K then B = K.block end
local TOPH = 4
local DEPTH_UP = 6
local FOG = { [0] = 0, [1] = 0.2, [2] = 0.4 }
local PAL = {}
local rows = {}

local function smoothTail(hs, n)
  local a = hs[n - 4]
  for i = 1, 4 do hs[n - 4 + i] = round(a + (hs[1] - a) * i / 4) end
end

local function genHeights(n, kMin, kMax)
  local hs = {}
  local h = kMin + rnd(kMax - kMin + 1)
  for c = 1, n do
    hs[c] = h
    local r = rnd(10)
    local step = 0
    if r < 3 then step = 1 elseif r < 6 then step = -1 elseif r == 9 then step = 2 * (rnd(2) * 2 - 1) end
    h = clamp(h + step, kMin, kMax)
  end
  smoothTail(hs, n)
  return hs
end

local function buildPalette(z)
  local p = {}
  for k, v in pairs(TH.blocks) do p[k] = mix(hex(v), SKY_HAZE, FOG[z]) end
  p.dirtDark = mix(p.dirt, BLACK, 0.22); p.dirtLight = mix(p.dirt, WHITE, 0.12)
  p.stoneDark = mix(p.stone, BLACK, 0.3); p.stoneLight = mix(p.stone, WHITE, 0.12)
  p.grassSide = mix(p.grass, BLACK, 0.15)
  p.sandDark = mix(p.sand, BLACK, 0.2); p.sandTop = mix(p.sand, WHITE, 0.15)
  p.waterDark = mix(p.water, BLACK, 0.25); p.waterLine = mix(p.waterTop, WHITE, 0.35)
  p.logDark = mix(p.log, BLACK, 0.3); p.logRing = mix(p.logTop, BLACK, 0.25)
  p.leafSide = mix(p.leaf, BLACK, 0.25); p.leafDarkSide = mix(p.leafDark, BLACK, 0.3)
  p.leafDarkTop = mix(p.leafTop, BLACK, 0.2)
  p.bush = mix(p.log, BLACK, 0.15)
  return p
end

local function buildRow(z, kMin, kMax)
  local n = K.stripBlocks
  local row = { h = genHeights(n, kMin, kMax), mat = {}, dirt = {}, prop = {}, trunk = {} }
  for c = 1, n do row.mat[c] = "grass"; row.dirt[c] = 2 + hash(z, c, 1) % 2 end
  if z == 0 then
    local ponds = 1
    if n >= 90 then ponds = 2 end
    for p = 1, ponds do
      local start = math.floor(n * (p - 0.5) / ponds) + rnd(8)
      local width = 3 + rnd(4)
      local base = row.h[start]
      for c = start, start + width + 1 do
        if c == start or c == start + width + 1 then row.h[c] = base; row.mat[c] = "sand"
        else row.h[c] = base - 1; row.mat[c] = "water" end
      end
    end
  end
  return row
end

local function placeProps(row, z)
  local n = K.stripBlocks
  local nextTree = 2 + rnd(5)
  local nextTorch = 5 + rnd(4)
  local tallDone = false
  local blocked = {}
  for c = 2, n - 2 do
    local top = H - row.h[c] * B - z * DEPTH_UP
    local mat = row.mat[c]
    local prop = nil
    if mat == "grass" and c >= nextTree and not blocked[c] then
      local allowed = math.floor((top - K.minTreeTop) / B) - 3
      local trunk = math.min(3, allowed)
      if trunk >= 1 then
        if tallDone and trunk == 3 then trunk = 1 + hash(c, 4, 4) % 2 end
        if trunk == 3 then tallDone = true end
        prop = "tree"; row.trunk[c] = trunk
        blocked[c + 1] = true
        if row.prop[c - 1] and row.prop[c - 1] ~= "tree" then row.prop[c - 1] = nil end
        nextTree = c + 7 + rnd(6)
        if z > 0 then nextTree = c + 16 + rnd(10) end
      else
        nextTree = c + 1
      end
    end
    if z == 0 and not blocked[c] then
      if not prop and mat == "grass" and c >= nextTorch then prop = "torch"; nextTorch = c + 9 + rnd(3) end
      if not prop and mat == "sand" and hash(c, 3, 3) % 3 == 0 then prop = "bush" end
      if not prop and mat == "grass" then
        local hsh = hash(c, 5, 5)
        if hsh % 13 == 0 then prop = "flower" elseif hsh % 5 == 0 then prop = "tuft" end
      end
    end
    row.prop[c] = prop
  end
end

if K then
  for z = 0, 2 do PAL[z] = buildPalette(z) end
  rows[0] = buildRow(0, K.front[1], K.front[2])
  rows[1] = buildRow(1, K.mid[1], K.mid[2])
  rows[2] = buildRow(2, K.back[1], K.back[2])
  placeProps(rows[0], 0)
  placeProps(rows[1], 1)
end

-- faces --------------------------------------------------------------------------
local function faceTop(img, x, y, c)
  for r = 1, TOPH do fillRect(img, x + r, y - r, B, 1, c) end
end

local function faceSide(img, x, y, c)
  for d = 0, TOPH - 1 do fillRect(img, x + B + d, y - d, 1, B, c) end
end

local function specks(img, x, y, c, L, seed, count, col)
  for i = 1, count do
    local hsh = hash(c, L, seed + i)
    put(img, x + hsh % (B - 1), y + math.floor(hsh / 9) % (B - 1), col)
  end
end

local function frontFace(img, x, y, mat, P, c, L)
  local base
  if mat == "grass" then
    base = P.dirt
    fillRect(img, x, y, B, B, P.dirt)
    specks(img, x, y, c, L, 10, 3, P.dirtDark)
    specks(img, x, y, c, L, 20, 1, P.dirtLight)
    fillRect(img, x, y, B, 2, P.grass)
    for i = 0, B - 1 do if hash(c, L, 60 + i) % 3 ~= 0 then put(img, x + i, y + 2, P.grass) end end
  elseif mat == "dirt" then
    base = P.dirt
    fillRect(img, x, y, B, B, P.dirt)
    specks(img, x, y, c, L, 10, 3, P.dirtDark)
    specks(img, x, y, c, L, 20, 2, P.dirtLight)
  elseif mat == "sand" then
    base = P.sand
    fillRect(img, x, y, B, B, P.sand)
    specks(img, x, y, c, L, 10, 3, P.sandDark)
  elseif mat == "water" then
    base = nil
    fillRect(img, x, y, B, B, P.water)
    local hx = 1 + hash(c, L, 30) % (B - 3)
    fillRect(img, x + hx, y + 2 + hash(c, L, 31) % 3, 2, 1, P.waterTop)
    fillRect(img, x + (hx + 3) % (B - 2), y + B - 3, 2, 1, P.waterDark)
  elseif mat == "log" then
    base = P.log
    fillRect(img, x, y, B, B, P.log)
    fillRect(img, x + 1, y, 1, B, P.logDark)
    fillRect(img, x + B - 3, y, 1, B, P.logDark)
    fillRect(img, x + 4, y + 1 + hash(c, L, 35) % 4, 1, 2, P.logDark)
  elseif mat == "leaf" or mat == "leafDark" then
    base = P[mat]
    fillRect(img, x, y, B, B, base)
    specks(img, x, y, c, L, 40, 3, mix(base, BLACK, 0.25))
    specks(img, x, y, c, L, 50, 2, mix(base, WHITE, 0.15))
  else
    base = P.stone
    fillRect(img, x, y, B, B, P.stone)
    if mat == "gravel" then
      specks(img, x, y, c, L, 10, 5, P.stoneDark)
      specks(img, x, y, c, L, 20, 4, P.stoneLight)
    else
      local hx, hy = 1 + hash(c, L, 70) % (B - 4), 1 + hash(c, L, 71) % (B - 3)
      fillRect(img, x + hx, y + hy, 3, 1, P.stoneDark)
      put(img, x + hx + 3, y + hy + 1, P.stoneDark)
      fillRect(img, x + hash(c, L, 72) % (B - 2), y + hash(c, L, 73) % (B - 2), 2, 1, P.stoneLight)
      if mat == "coal" then
        for i = 1, 4 do
          local hsh = hash(c, L, 80 + i)
          fillRect(img, x + 1 + hsh % (B - 3), y + 1 + math.floor(hsh / 11) % (B - 3), 2, 1, P.coal)
        end
      elseif mat == "iron" then
        for i = 1, 3 do
          local hsh = hash(c, L, 85 + i)
          fillRect(img, x + 1 + hsh % (B - 3), y + 1 + math.floor(hsh / 11) % (B - 3), 2, 1, P.iron)
        end
      end
    end
  end
  if base then
    local edge = mix(base, BLACK, 0.16)
    fillRect(img, x, y + B - 1, B, 1, edge)
    fillRect(img, x + B - 1, y, 1, B, edge)
  end
end

local function sideFace(img, x, y, mat, P)
  local col
  if mat == "grass" then col = P.dirtDark
  elseif mat == "dirt" then col = P.dirtDark
  elseif mat == "sand" then col = P.sandDark
  elseif mat == "water" then col = P.waterDark
  elseif mat == "log" then col = P.logDark
  elseif mat == "leaf" then col = P.leafSide
  elseif mat == "leafDark" then col = P.leafDarkSide
  else col = P.stoneDark end
  faceSide(img, x, y, col)
  if mat == "grass" then
    for d = 0, TOPH - 1 do fillRect(img, x + B + d, y - d, 1, 2, P.grassSide) end
  end
end

local function topFace(img, x, y, mat, P, c, f)
  if mat == "grass" then
    faceTop(img, x, y, P.grassTop)
    for i = 1, 5 do
      local hsh = hash(c, 90, i)
      local r = 1 + hsh % TOPH
      put(img, x + r + hsh % (B - 1), y - r, P.grassTop2)
    end
  elseif mat == "sand" then
    faceTop(img, x, y, P.sandTop)
  elseif mat == "water" then
    faceTop(img, x, y, P.waterTop)
    local r = 2
    if math.floor((f - 1) / 15) % 2 == 1 then r = 3 end
    fillRect(img, x + r + 1, y - r, B - 3, 1, P.waterLine)
  elseif mat == "log" then
    faceTop(img, x, y, P.logTop)
    fillRect(img, x + 4, y - 2, B - 5, 1, P.logRing)
    put(img, x + 3, y - 3, P.logRing)
  elseif mat == "leaf" then
    faceTop(img, x, y, P.leafTop)
  elseif mat == "leafDark" then
    faceTop(img, x, y, P.leafDarkTop)
  elseif mat == "dirt" then
    faceTop(img, x, y, P.dirtLight)
  else
    faceTop(img, x, y, P.stoneLight)
  end
end

local function cube(img, x, y, mat, P, c, L, f)
  frontFace(img, x, y, mat, P, c, L)
  sideFace(img, x, y, mat, P)
  topFace(img, x, y, mat, P, c, f)
end

-- terrain ------------------------------------------------------------------------
local function subMat(row, c, L, h)
  if L == h then return row.mat[c] end
  if row.mat[c] == "water" and L == h - 1 then return "sand" end
  if L >= h - row.dirt[c] then return "dirt" end
  local hsh = hash(c, L, 90)
  if hsh % 25 == 0 then return "iron" end
  if hsh % 12 == 0 then return "coal" end
  if hsh % 17 == 0 then return "gravel" end
  return "stone"
end

local function drawColumn(img, z, row, c, sx, f)
  local P = PAL[z]
  local h = row.h[c]
  local hn = row.h[c % K.stripBlocks + 1]
  local yShift = z * DEPTH_UP
  for L = 1, h do
    frontFace(img, sx, H - L * B - yShift, subMat(row, c, L, h), P, c, L)
  end
  for L = hn + 1, h do
    sideFace(img, sx, H - L * B - yShift, subMat(row, c, L, h), P)
  end
  topFace(img, sx, H - h * B - yShift, row.mat[c], P, c, f)
end

-- props ---------------------------------------------------------------------------
local LEAVES = {
  { { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 }, { 0, 2 } },
  { { -1, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 }, { 0, 2 }, { 1, 2 } },
  { { -1, 0 }, { 0, 0 }, { 1, 0 }, { -1, 1 }, { 0, 1 }, { 1, 1 }, { -1, 2 }, { 0, 2 } },
}

local function drawTree(img, z, c, sx, top, trunk, f)
  local P = PAL[z]
  for t = 1, trunk do cube(img, sx, top - t * B, "log", P, c, 100 + t, f) end
  local layout = LEAVES[1 + hash(c, 6, 6) % #LEAVES]
  local base = top - trunk * B
  for lvl = 0, 2 do
    for _, l in ipairs(layout) do
      if l[2] == lvl then
        local mat = "leaf"
        if l[1] == 0 and lvl == 1 then mat = "leafDark" end
        cube(img, sx + l[1] * B, base - lvl * B, mat, P, c + l[1], 200 + lvl, f)
      end
    end
  end
end

local function drawTorch(img, lights, sx, top, f)
  local P = PAL[0]
  local x = sx + math.floor(B / 2) + 1
  local base = top - 2
  fillRect(img, x, base - 4, 1, 4, P.log)
  put(img, x + 1, base - 1, P.logDark)
  local orange, yellow = hex("ffb340"), hex("ffe890")
  if math.floor((f - 1) / 8) % 2 == 0 then
    put(img, x, base - 6, yellow); put(img, x + 1, base - 6, orange)
    put(img, x, base - 5, orange); put(img, x + 1, base - 5, orange)
  else
    put(img, x, base - 7, yellow)
    put(img, x, base - 6, orange); put(img, x + 1, base - 6, yellow)
    put(img, x, base - 5, orange); put(img, x + 1, base - 5, orange)
  end
  for yy = -8, 8 do
    for xx = -8, 8 do
      local q = xx * xx + yy * yy
      if q <= 64 then
        local a = 28
        if q <= 20 then a = 60 end
        put(lights, x + xx, base - 5 + yy, rgba(255, 190, 90, a))
      end
    end
  end
  for yy = -2, 2 do
    for xx = -11, 11 do
      if (xx * xx) / 121 + (yy * yy) / 4 <= 1 then put(lights, x + xx, top - 1 + yy, rgba(255, 200, 110, 35)) end
    end
  end
end

local function drawTuft(img, z, sx, top)
  local P = PAL[z]
  local x = sx + math.floor(B / 2)
  local y = top - 2
  put(img, x, y - 1, P.grass); put(img, x + 2, y - 1, P.grass)
  put(img, x, y - 2, P.grassTop2); put(img, x + 1, y - 2, P.grass); put(img, x + 2, y - 2, P.grassTop2)
  put(img, x + 1, y - 3, P.grass)
end

local function drawFlower(img, z, c, sx, top)
  local P = PAL[z]
  local x = sx + math.floor(B / 2)
  local y = top - 2
  fillRect(img, x + 1, y - 3, 1, 3, P.grass)
  local head = P.flowerA
  if hash(c, 9, 9) % 2 == 0 then head = P.flowerB end
  fillRect(img, x, y - 5, 2, 2, head)
  put(img, x + 1, y - 5, mix(head, WHITE, 0.3))
end

local function drawBush(img, z, sx, top)
  local P = PAL[z]
  local x = sx + math.floor(B / 2)
  local y = top - 2
  put(img, x, y - 1, P.bush); put(img, x, y - 2, P.bush)
  put(img, x - 1, y - 3, P.bush); put(img, x + 1, y - 3, P.bush); put(img, x, y - 3, P.bush)
  put(img, x - 2, y - 4, P.bush); put(img, x + 2, y - 4, P.bush)
end

local function drawProps(img, lights, z, row, c, sx, f)
  local prop = row.prop[c]
  if not prop then return end
  local top = H - row.h[c] * B - z * DEPTH_UP
  if prop == "tree" then drawTree(img, z, c, sx, top, row.trunk[c], f)
  elseif prop == "torch" then
    if LAMPS_ON and lights then drawTorch(img, lights, sx, top, f) else drawTuft(img, z, sx, top) end
  elseif prop == "tuft" then drawTuft(img, z, sx, top)
  elseif prop == "flower" then drawFlower(img, z, c, sx, top)
  elseif prop == "bush" then drawBush(img, z, sx, top) end
end

local function drawRow(img, lights, z, offset, f)
  local row = rows[z]
  local n = K.stripBlocks
  local strip = n * B
  for pass = 1, 2 do
    for c = 1, n do
      for k = -1, 1 do
        local sx = (c - 1) * B - offset + k * strip
        if sx + 2 * B + TOPH > 0 and sx - 2 * B < W then
          if pass == 1 then drawColumn(img, z, row, c, sx, f) else drawProps(img, lights, z, row, c, sx, f) end
        end
      end
    end
  end
end

-- sky: square sun and moon, flat blocky clouds -------------------------------------
local clouds = {}
if K and TH.clouds then
  local n = 5
  if ORIENT == "portrait" then n = 6 end
  local maxY = math.floor(SKY_H * 0.35)
  for i = 1, n do
    local w = 24 + rnd(25)
    clouds[i] = { x = rnd(W + 60), y = 4 + rnd(math.max(6, maxY)), w = w, w2 = math.floor(w * 0.5) + rnd(6), dx2 = 4 + rnd(math.max(1, w - 14)) }
  end
end

local function drawClouds(img, f)
  if #clouds == 0 then return end
  local c1, c2 = hex(TH.cloud[1]), hex(TH.cloud[2])
  local off = math.floor((f - 1) / 6)
  for _, c in ipairs(clouds) do
    local span = W + c.w + 60
    local x = ((c.x - off) % span) - (c.w + 30)
    fillRect(img, x, c.y, c.w, 3, c1)
    fillRect(img, x, c.y + 3, c.w, 1, c2)
    fillRect(img, x + c.dx2, c.y - 3, c.w2, 3, c1)
  end
end

local function blockSunPos(f)
  local cx, cy, r, core, edge = sunPos(f)
  if TH.sunMove then
    local t = (f - 1) / (FRAMES - 1)
    local lift = K.sunLift
    if TH.sunMove > 0 then cy = round(lift + 8 * t) else cy = round(lift + 14 - 12 * t) end
  end
  return cx, cy, r, core, edge
end

local function drawSky(img, f)
  if TH.celestial == "moon" then
    local r = moonRadius(f)
    if r <= 0 then return end
    local cx, cy = MOON.cx, MOON.cy
    fillRect(img, cx - r - 1, cy - r - 1, 2 * r + 2, 2 * r + 2, mix(MOON_SHADE, BLACK, 0.4))
    fillRect(img, cx - r, cy - r, 2 * r, 2 * r, MOON_FILL)
    for y = cy - r, cy + r - 1 do
      for x = cx - r, cx + r - 1 do
        if (x - cx) + (y - cy) > r * 0.45 then put(img, x, y, MOON_SHADE) end
      end
    end
    if r == MOON.r then
      fillRect(img, cx - r + 3, cy - r + 3, 2, 2, MOON_CRATER)
      fillRect(img, cx + 1, cy - 3, 3, 2, MOON_CRATER)
      fillRect(img, cx - r + 5, cy + 3, 2, 2, MOON_CRATER)
    end
  else
    local cx, cy, r, core, edge = blockSunPos(f)
    if TH.sunMove then
      for k = 3, 1, -1 do
        local d = r + 1 + k * 2
        fillRect(img, cx - d, cy - d, 2 * d, 2 * d, withAlpha(edge, 22))
      end
    end
    fillRect(img, cx - r - 1, cy - r - 1, 2 * r + 2, 2 * r + 2, mix(edge, BLACK, 0.3))
    fillRect(img, cx - r, cy - r, 2 * r, 2 * r, edge)
    fillRect(img, cx - r + 2, cy - r + 2, 2 * r - 4, 2 * r - 4, core)
  end
end

Blocks.drawRow = drawRow
Blocks.drawClouds = drawClouds
Blocks.drawSky = drawSky
end

-- build sprite ----------------------------------------------------------------
local sprite = Sprite(W, H, ColorMode.RGB)
local bgLayer = sprite.layers[1]; bgLayer.name = "bg"
local skyLayer = sprite:newLayer(); skyLayer.name = "sky-objects"
local shadowLayer = sprite:newLayer(); shadowLayer.name = "shadow"
local lettersLayer = sprite:newLayer(); lettersLayer.name = "letters"
local shineLayer = sprite:newLayer(); shineLayer.name = "shine"
local ulLayer = sprite:newLayer(); ulLayer.name = "underline"
local titleLayer = sprite:newLayer(); titleLayer.name = "title"
local farLayer, nearLayer, groundLayer, carLayer, lampLayer, lightsLayer
if S then
  farLayer = sprite:newLayer(); farLayer.name = "city-far"
  nearLayer = sprite:newLayer(); nearLayer.name = "city-near"
  groundLayer = sprite:newLayer(); groundLayer.name = "ground"
  carLayer = sprite:newLayer(); carLayer.name = "car"
  lampLayer = sprite:newLayer(); lampLayer.name = "lamps"
  lightsLayer = sprite:newLayer(); lightsLayer.name = "lights"
elseif R then
  nearLayer = sprite:newLayer(); nearLayer.name = "city"
  lightsLayer = sprite:newLayer(); lightsLayer.name = "lights"
elseif K then
  farLayer = sprite:newLayer(); farLayer.name = "terrain-back"
  nearLayer = sprite:newLayer(); nearLayer.name = "terrain-front"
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
  local bg = bgBase:clone()
  if K then Blocks.drawClouds(bg, f) else drawClouds(bg, f) end
  drawStars(bg, f)
  local sky = Image(W, H, ColorMode.RGB)
  if K then Blocks.drawSky(sky, f) else drawCelestial(sky, f) end
  local sh = Image(W, H, ColorMode.RGB); drawShadow(sh, mask)
  local lt = Image(W, H, ColorMode.RGB); drawLetters(lt, mask, f)
  local sn = Image(W, H, ColorMode.RGB); drawShine(sn, mask, f)
  local ul = Image(W, H, ColorMode.RGB); drawUnderline(ul, f)
  local ti = Image(W, H, ColorMode.RGB); drawTitle(ti, f)
  setCel(bgLayer, f, bg)
  setCel(skyLayer, f, sky)
  setCel(shadowLayer, f, sh)
  setCel(lettersLayer, f, lt)
  setCel(shineLayer, f, sn)
  setCel(ulLayer, f, ul)
  setCel(titleLayer, f, ti)
  if S then
    local offNear = f - 1
    local offFar = math.floor((f - 1) / 2)
    local far = Image(W, H, ColorMode.RGB); Street.drawRow(far, Street.farRow, offFar, f)
    local near = Image(W, H, ColorMode.RGB); Street.drawRow(near, Street.nearRow, offNear, f)
    local ground = Image(W, H, ColorMode.RGB); Street.drawGround(ground, offNear)
    local car = Image(W, H, ColorMode.RGB)
    local lamps = Image(W, H, ColorMode.RGB)
    local lights = Image(W, H, ColorMode.RGB)
    Street.drawLamps(lamps, lights, offNear)
    Street.drawCar(car, lights, f)
    setCel(farLayer, f, far)
    setCel(nearLayer, f, near)
    setCel(groundLayer, f, ground)
    setCel(carLayer, f, car)
    setCel(lampLayer, f, lamps)
    setCel(lightsLayer, f, lights)
  elseif R then
    local city = Image(W, H, ColorMode.RGB)
    local lights = Image(W, H, ColorMode.RGB)
    City.drawBuildings(city, City.far, f)
    City.drawBuildings(city, City.near, f)
    City.drawGround(city)
    City.drawDashes(city, f)
    City.drawLamps(city, lights, f)
    setCel(nearLayer, f, city)
    setCel(lightsLayer, f, lights)
  elseif K then
    local far = Image(W, H, ColorMode.RGB)
    Blocks.drawRow(far, nil, 2, math.floor((f - 1) / 3), f)
    Blocks.drawRow(far, nil, 1, math.floor((f - 1) / 2), f)
    local ground = Image(W, H, ColorMode.RGB)
    local lights = Image(W, H, ColorMode.RGB)
    Blocks.drawRow(ground, lights, 0, f - 1, f)
    setCel(farLayer, f, far)
    setCel(nearLayer, f, ground)
    setCel(lightsLayer, f, lights)
  end
end

local t1 = sprite:newTag(1, LAND); t1.name = "letters"
local t2 = sprite:newTag(LAND + 1, math.max(LAND + 1, TY_DONE)); t2.name = "underline+title"
local t3 = sprite:newTag(math.max(LAND + 1, TY_DONE) + 1, FRAMES); t3.name = "hold"

sprite:saveAs(OUT .. NAME .. ".aseprite")
print("done: design=" .. DESIGN .. " theme=" .. THEME .. " orient=" .. ORIENT .. " canvas=" .. W .. "x" .. H .. " fps=" .. FPS .. " frames=" .. FRAMES .. " title lines=" .. #titleLines .. " typing done frame=" .. TY_DONE)
