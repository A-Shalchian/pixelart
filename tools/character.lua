-- Aseprite batch script: pixel character of Arash, drawn from photos.
-- Rows are run-length strings: "<char><count> <char><count> ..." and every row must add up to the canvas width.
-- Run through tools/character.ps1. Output .aseprite files go to --script-param out=<folder>.

local P = app.params or {}
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local pc = app.pixelColor
local function hex(h)
  return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

-- palette ---------------------------------------------------------------------
local PAL = {
  o = "1a1420", -- outline
  h = "17121a", -- hair dark
  H = "2b2230", -- hair mid
  i = "3c3042", -- hair highlight
  s = "d6a078", -- skin
  S = "b8805a", -- skin shade
  l = "ecbf98", -- skin light
  e = "1f1a22", -- eye
  w = "ffffff", -- eye highlight
  m = "9c5a50", -- mouth
  t = "23232d", -- tee
  T = "151520", -- tee shade
  u = "35353f", -- tee light
  c = "c9cdd8", -- chain
  p = "e6e9ef", -- pendant
  j = "9aa3b4", -- pants
  J = "7b8496", -- pants shade
  k = "e8e8ec", -- shoe
  K = "b8b8c0", -- shoe shade
}
local COL = {}
for k, v in pairs(PAL) do COL[k] = hex(v) end

local PANEL_FILL, PANEL_EDGE = hex("e8e4dc"), hex("cfc9be")

-- bust, 48x48 -----------------------------------------------------------------
-- rows 3 to 12 hair top, 13 to 18 fringe over the forehead with strands to the brows,
-- 18 and 19 brows, 21 and 22 eyes, 23 to 25 nose, 29 to 31 mouth, 25 to 39 mullet down the sides
local BUST_W, BUST_H = 48, 48
local BUST = {
  ".48",
  ".48",
  ".20 o3 .3 o3 .19",
  ".18 o1 h4 o1 .1 o1 h4 o1 .17",
  ".16 o1 H2 i3 h3 H1 h6 o1 .15",
  ".14 o1 H2 i5 h11 o1 .14",
  ".13 o1 H3 i5 h12 o1 .13",
  ".12 o1 H3 i5 h14 o1 .12",
  ".12 o1 H4 i3 h15 o1 .12",
  ".11 o1 H4 i2 h18 o1 .11",
  ".11 o1 H4 h20 o1 .11",
  ".10 o1 H4 h22 o1 .10",
  ".10 o1 H2 h24 o1 .10",
  ".10 o1 H2 h24 o1 .10",
  ".10 o1 H2 h8 s1 h7 s1 h7 o1 .10",
  ".10 o1 H2 h6 s2 h4 s1 h3 s2 h6 o1 .10",
  ".10 o1 H2 h4 s3 h3 s3 h2 s3 h1 s1 h4 o1 .10",
  ".10 o1 H1 h3 s2 h6 s1 h7 s1 h5 o1 .10",
  ".10 o1 h4 s2 h1 s12 h1 s2 h4 o1 .10",
  ".10 o1 h4 s18 h4 o1 .10",
  ".10 o1 h4 s3 e4 s4 e4 s3 h4 o1 .10",
  ".10 o1 h4 s3 S1 e1 w1 S1 s4 S1 w1 e1 S1 s3 h4 o1 .10",
  ".9 o1 h5 s8 S1 s9 h5 o1 .9",
  ".9 o1 h5 s1 l1 s6 S1 s6 l1 s2 h5 o1 .9",
  ".9 o1 H1 h4 s7 S2 l1 s8 h5 o1 .9",
  ".9 o1 H1 h4 s18 h5 o1 .9",
  ".9 o1 H1 h4 s18 h5 o1 .9",
  ".9 o1 H1 h4 s18 h5 o1 .9",
  ".9 o1 H1 h4 s5 m1 s6 m1 s4 S1 h5 o1 .9",
  ".9 o1 H1 h4 o1 s5 m6 s4 S1 o1 h5 o1 .9",
  ".8 o1 H1 h5 o1 s5 l4 s5 S2 o1 h6 o1 .8",
  ".8 o1 H1 h6 o1 s12 S2 o1 h7 o1 .8",
  ".9 o1 H1 h6 o1 s10 S2 o1 h7 o1 .9",
  ".10 o1 H1 h6 o1 s8 S2 o1 h7 o1 .10",
  ".12 o1 H1 h5 o2 S6 o2 h6 o1 .12",
  ".14 o1 h5 o1 S6 o1 h5 o1 .14",
  ".15 o1 h3 o1 s8 o1 h3 o1 .15",
  ".13 o1 t2 h2 t1 o1 s8 o1 t1 h2 t2 o1 .13",
  ".10 o1 u3 t4 h1 T1 s8 T1 h1 t4 u3 o1 .10",
  ".7 o1 u2 t9 T2 s6 T2 t9 u2 o1 .7",
  ".5 o1 t13 T10 t13 o1 .5",
  ".4 o1 t14 c1 t8 c1 t14 o1 .4",
  ".3 o1 t16 c1 t6 c1 t16 o1 .3",
  ".3 o1 t17 c1 t4 c1 t17 o1 .3",
  ".3 o1 t18 c1 t2 c1 t18 o1 .3",
  ".3 o1 t19 c2 t19 o1 .3",
  ".3 o1 t19 p2 t19 o1 .3",
  ".3 o1 t19 p2 t19 o1 .3",
}

-- idle sprite, 20x32, four directions, four frames each --------------------------
local IDLE_W, IDLE_H = 20, 32
local TORSO_LAST = 21 -- rows 1 to 22 rise one pixel on the breathing frames

local FRONT = {
  ".7 o6 .7",
  ".6 o1 h6 o1 .6",
  ".5 o1 H2 i2 h4 o1 .5",
  ".4 o1 H2 i1 h7 o1 .4",
  ".4 o1 h10 o1 .4",
  ".4 o1 h2 s1 h1 s3 h1 s1 h1 o1 .4",
  ".4 o1 h1 s1 H2 s2 H2 s1 h1 o1 .4",
  ".4 o1 h1 s1 e1 w1 s2 e1 w1 s1 h1 o1 .4",
  ".4 o1 h1 s3 S2 s3 h1 o1 .4",
  ".3 o1 h2 s3 m2 s3 h2 o1 .3",
  ".3 o1 h2 o1 s6 o1 h2 o1 .3",
  ".4 o1 h1 o1 .1 o1 S2 o1 .1 o1 h1 o1 .4",
  ".4 o1 t3 T1 S2 T1 t3 o1 .4",
  ".3 o1 t12 o1 .3",
  ".3 o1 t1 o1 t2 c1 t2 c1 t2 o1 t1 o1 .3",
  ".3 o1 t1 o1 t3 c2 t3 o1 t1 o1 .3",
  ".3 o1 t1 o1 t3 p2 t3 o1 t1 o1 .3",
  ".3 o1 t1 o1 t8 o1 t1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 T8 o1 s1 o1 .3",
  ".3 o1 s1 o1 j8 o1 s1 o1 .3",
  ".3 o1 s1 o1 j8 o1 s1 o1 .3",
  ".3 o3 j8 o3 .3",
  ".5 o1 j3 o2 j3 o1 .5",
  ".5 o1 j3 o2 j3 o1 .5",
  ".5 o1 j2 J1 o2 j2 J1 o1 .5",
  ".5 o1 j2 J1 o2 j2 J1 o1 .5",
  ".4 o1 k4 o2 k4 o1 .4",
  ".4 o1 K4 o2 K4 o1 .4",
  ".4 o12 .4",
}
local FRONT_BLINK = { [8] = ".4 o1 h1 s1 S2 s2 S2 s1 h1 o1 .4" }

-- back: hair fullest in the middle, layered outward, tufts flick out at ear level, tail ends at the collar
local BACK = {
  ".7 o6 .7",
  ".6 o1 h6 o1 .6",
  ".5 o1 H2 i2 h4 o1 .5",
  ".4 o1 H2 i1 h7 o1 .4",
  ".4 o1 H1 h9 o1 .4",
  ".4 o1 h10 o1 .4",
  ".4 o1 h10 o1 .4",
  ".4 o1 H1 h8 H1 o1 .4",
  ".3 o1 H1 h10 H1 o1 .3",
  ".3 o1 H2 h8 H2 o1 .3",
  ".4 o1 h1 o1 H1 h4 H1 o1 h1 o1 .4",
  ".7 o1 S1 h2 S1 o1 .7",
  ".4 o1 t3 T1 h2 T1 t3 o1 .4",
  ".3 o1 t12 o1 .3",
  ".3 o1 t1 o1 t8 o1 t1 o1 .3",
  ".3 o1 t1 o1 t8 o1 t1 o1 .3",
  ".3 o1 t1 o1 t8 o1 t1 o1 .3",
  ".3 o1 t1 o1 t8 o1 t1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 t8 o1 s1 o1 .3",
  ".3 o1 s1 o1 T8 o1 s1 o1 .3",
  ".3 o1 s1 o1 j8 o1 s1 o1 .3",
  ".3 o1 s1 o1 j8 o1 s1 o1 .3",
  ".3 o3 j8 o3 .3",
  ".5 o1 j3 o2 j3 o1 .5",
  ".5 o1 j3 o2 j3 o1 .5",
  ".5 o1 j2 J1 o2 j2 J1 o1 .5",
  ".5 o1 j2 J1 o2 j2 J1 o1 .5",
  ".4 o1 k4 o2 k4 o1 .4",
  ".4 o1 K4 o2 K4 o1 .4",
  ".4 o12 .4",
}

-- facing right: fringe over the forehead, ear, hair behind the ear, mullet tail behind the neck,
-- face front at columns 14 to 16 with the chin curving back under the mouth into the jaw
local RIGHT = {
  ".7 o6 .7",
  ".6 o1 h6 o1 .6",
  ".5 o1 H2 i1 h5 o1 .5",
  ".4 o1 H2 h8 o1 .4",
  ".4 o1 h10 o1 .4",
  ".4 o1 h8 s2 o1 .4",
  ".4 o1 h6 s1 h1 s2 o1 .4",
  ".4 o1 h4 S1 s2 e1 s2 o1 .4",
  ".4 o1 h4 s3 l1 s2 S1 o1 .3",
  ".3 o1 h5 s5 m1 o1 .4",
  ".3 o1 h4 s6 o1 .5",
  ".4 o1 h2 s3 S2 o2 .6",
  ".5 o1 h1 t1 S2 t3 o1 .6",
  ".5 o1 t7 o1 .6",
  ".5 o1 t2 o1 t2 o1 t1 o1 .6",
  ".5 o1 t2 o1 t2 o1 t1 o1 .6",
  ".5 o1 t2 o1 t2 o1 t1 o1 .6",
  ".5 o1 t2 o1 t2 o1 t1 o1 .6",
  ".5 o1 t2 o1 s2 o1 t1 o1 .6",
  ".5 o1 t2 o1 s2 o1 t1 o1 .6",
  ".5 o1 t2 o1 s2 o1 t1 o1 .6",
  ".5 o1 T2 o1 s2 o1 T1 o1 .6",
  ".5 o1 j2 o1 s2 o1 j1 o1 .6",
  ".5 o1 j2 o1 s2 o1 j1 o1 .6",
  ".5 o1 j2 o4 j1 o1 .6",
  ".6 o1 j2 J1 j2 o1 .7",
  ".6 o1 j2 J1 j2 o1 .7",
  ".6 o1 j2 J1 j2 o1 .7",
  ".6 o1 j2 J1 j2 o1 .7",
  ".6 o1 k6 o1 .6",
  ".6 o1 K6 o1 .6",
  ".6 o8 .6",
}
local RIGHT_BLINK = { [8] = ".4 o1 h4 S1 s2 S1 s2 o1 .4" }

-- walk cycle overrides, contact poses only, the pass poses reuse the idle rows raised one pixel.
-- front and back: the forward arm bends up with the hand out, the back arm hangs a pixel longer,
-- the back foot lifts two rows
local WALK_FRONT_A = {
  [19] = ".3 o1 s1 o1 t8 o1 s2 o1 .2",
  [20] = ".3 o1 s1 o1 t8 o1 s2 o1 .2",
  [21] = ".3 o1 s1 o1 t8 o3 .3",
  [22] = ".3 o1 s1 o1 T8 o1 .5",
  [23] = ".3 o1 s1 o1 j8 o1 .5",
  [24] = ".3 o1 s1 o1 j8 o1 .5",
  [25] = ".3 o1 s1 o1 j8 o1 .5",
  [26] = ".3 o3 j3 o2 j3 o1 .5",
  [28] = ".5 o1 j2 J1 o2 k4 o1 .4",
  [29] = ".5 o1 j2 J1 o2 K4 o1 .4",
  [30] = ".4 o1 k4 o7 .4",
  [31] = ".4 o1 K4 o1 .10",
  [32] = ".4 o6 .10",
}
local WALK_FRONT_C = {
  [19] = ".2 o1 s2 o1 t8 o1 s1 o1 .3",
  [20] = ".2 o1 s2 o1 t8 o1 s1 o1 .3",
  [21] = ".3 o3 t8 o1 s1 o1 .3",
  [22] = ".5 o1 T8 o1 s1 o1 .3",
  [23] = ".5 o1 j8 o1 s1 o1 .3",
  [24] = ".5 o1 j8 o1 s1 o1 .3",
  [25] = ".5 o1 j8 o1 s1 o1 .3",
  [26] = ".5 o1 j3 o2 j3 o3 .3",
  [28] = ".4 o1 k4 o2 j2 J1 o1 .5",
  [29] = ".4 o1 K4 o2 j2 J1 o1 .5",
  [30] = ".4 o7 k4 o1 .4",
  [31] = ".10 o1 K4 o1 .4",
  [32] = ".10 o6 .4",
}
-- side: the near arm swings two pixels forward or back from the elbow, legs scissor from the hips
local WALK_RIGHT_A = {
  [19] = ".5 o1 t3 o1 s2 o1 .7",
  [20] = ".5 o1 t3 o1 s2 o1 .7",
  [21] = ".5 o1 t4 o1 s2 o1 .6",
  [22] = ".5 o1 T4 o1 s2 o1 .6",
  [23] = ".5 o1 j4 o1 s2 o1 .6",
  [24] = ".5 o1 j5 o3 .6",
  [26] = ".6 o1 j5 o1 .7",
  [27] = ".5 o1 j2 o1 j3 o1 .7",
  [28] = ".5 o1 j2 o1 .1 o1 j2 J1 o1 .5",
  [29] = ".4 o1 j2 o1 .2 o1 j2 J1 o1 .5",
  [30] = ".3 o1 k4 o1 .2 o1 k4 o1 .3",
  [31] = ".3 o1 K4 o1 .2 o1 K4 o1 .3",
  [32] = ".3 o6 .2 o6 .3",
}
local WALK_RIGHT_C = {
  [19] = ".5 o1 t1 o1 s2 o1 t2 o1 .6",
  [20] = ".5 o1 t1 o1 s2 o1 t2 o1 .6",
  [21] = ".4 o1 s2 o1 t5 o1 .6",
  [22] = ".4 o1 s2 o1 T5 o1 .6",
  [23] = ".4 o1 s2 o1 j5 o1 .6",
  [24] = ".4 o4 j5 o1 .6",
  [26] = ".6 o1 j5 o1 .7",
  [27] = ".7 o1 j3 o1 j2 o1 .5",
  [28] = ".5 o1 J1 j2 o1 .1 o1 j2 o1 .5",
  [29] = ".5 o1 J1 j2 o1 .2 o1 j2 o1 .4",
  [30] = ".3 o1 k4 o1 .2 o1 k4 o1 .3",
  [31] = ".3 o1 K4 o1 .2 o1 K4 o1 .3",
  [32] = ".3 o6 .2 o6 .3",
}

-- helpers ---------------------------------------------------------------------
local function expand(row, width, label)
  local out = {}
  for ch, n in row:gmatch("(%S)(%d+)") do
    for _ = 1, tonumber(n) do out[#out + 1] = ch end
  end
  if #out ~= width then
    error(string.format("%s: row '%s' has %d cells, expected %d", label, row, #out, width))
  end
  return out
end

local function expandAll(rows, width, label, override)
  local grid = {}
  for y, row in ipairs(rows) do
    local src = row
    if override and override[y] then src = override[y] end
    grid[y] = expand(src, width, label .. " row " .. y)
  end
  return grid
end

local function mirror(grid)
  local out = {}
  for y, cells in ipairs(grid) do
    local r = {}
    for x = #cells, 1, -1 do r[#r + 1] = cells[x] end
    out[y] = r
  end
  return out
end

local function drawGrid(img, grid, ox, oy, fromRow, toRow)
  for y = fromRow or 1, toRow or #grid do
    local cells = grid[y]
    for x, ch in ipairs(cells) do
      if ch ~= "." then
        local c = COL[ch]
        if not c then error("unknown palette key " .. ch) end
        local px, py = ox + x - 1, oy + y - 1
        if px >= 0 and py >= 0 and px < img.width and py < img.height then img:drawPixel(px, py, c) end
      end
    end
  end
end

local function fillRoundRect(img, x, y, w, h, r, c)
  for yy = y, y + h - 1 do
    for xx = x, x + w - 1 do
      local dx = 0
      local dy = 0
      if xx < x + r then dx = x + r - xx elseif xx > x + w - 1 - r then dx = xx - (x + w - 1 - r) end
      if yy < y + r then dy = y + r - yy elseif yy > y + h - 1 - r then dy = yy - (y + h - 1 - r) end
      if dx * dx + dy * dy <= r * r + r then img:drawPixel(xx, yy, c) end
    end
  end
end

local function setCel(sprite, layer, frame, img)
  local cel = layer:cel(frame)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(layer, frame, img, Point(0, 0))
end

-- bust ------------------------------------------------------------------------
local bustGrid = expandAll(BUST, BUST_W, "bust")
do
  local sprite = Sprite(BUST_W, BUST_H, ColorMode.RGB)
  sprite.layers[1].name = "bust"
  local img = Image(BUST_W, BUST_H, ColorMode.RGB)
  drawGrid(img, bustGrid, 0, 0)
  setCel(sprite, sprite.layers[1], 1, img)
  sprite:saveAs(OUT .. "arash-character-bust.aseprite")
end

-- bust on a light rounded panel -----------------------------------------------
do
  local PW, PH = 56, 56
  local sprite = Sprite(PW, PH, ColorMode.RGB)
  sprite.layers[1].name = "panel"
  local panel = Image(PW, PH, ColorMode.RGB)
  fillRoundRect(panel, 0, 0, PW, PH, 6, PANEL_EDGE)
  fillRoundRect(panel, 1, 1, PW - 2, PH - 2, 5, PANEL_FILL)
  setCel(sprite, sprite.layers[1], 1, panel)
  local bustLayer = sprite:newLayer(); bustLayer.name = "bust"
  local img = Image(PW, PH, ColorMode.RGB)
  drawGrid(img, bustGrid, 4, 5)
  sprite:newCel(bustLayer, 1, img, Point(0, 0))
  sprite:saveAs(OUT .. "arash-character-bust-light.aseprite")
end

-- idle animation, 16 frames: front, back, left, right, 4 frames each -------------
do
  local dirs = {
    { name = "front", grid = expandAll(FRONT, IDLE_W, "front"), blink = expandAll(FRONT, IDLE_W, "front blink", FRONT_BLINK) },
    { name = "back", grid = expandAll(BACK, IDLE_W, "back"), blink = nil },
    { name = "left", grid = mirror(expandAll(RIGHT, IDLE_W, "right")), blink = mirror(expandAll(RIGHT, IDLE_W, "right blink", RIGHT_BLINK)) },
    { name = "right", grid = expandAll(RIGHT, IDLE_W, "right"), blink = expandAll(RIGHT, IDLE_W, "right blink", RIGHT_BLINK) },
  }
  local sprite = Sprite(IDLE_W, IDLE_H, ColorMode.RGB)
  sprite.layers[1].name = "idle"
  for _ = 2, 16 do sprite:newEmptyFrame() end
  for f = 1, 16 do sprite.frames[f].duration = 1 / 8 end
  local frame = 0
  for _, d in ipairs(dirs) do
    for k = 1, 4 do
      frame = frame + 1
      local grid = d.grid
      if k == 4 and d.blink then grid = d.blink end
      local img = Image(IDLE_W, IDLE_H, ColorMode.RGB)
      if k == 2 or k == 3 then
        drawGrid(img, grid, 0, 0, TORSO_LAST + 2, #grid)
        drawGrid(img, grid, 0, -1, 1, TORSO_LAST + 1)
        drawGrid(img, grid, 0, 0, TORSO_LAST + 1, TORSO_LAST + 1)
      else
        drawGrid(img, grid, 0, 0)
      end
      setCel(sprite, sprite.layers[1], frame, img)
    end
    local tag = sprite:newTag(frame - 3, frame); tag.name = d.name
  end
  sprite:saveAs(OUT .. "arash-character-idle.aseprite")
end

-- walk animation, 16 frames: front, back, left, right; contact, pass, contact, pass ---
do
  local function drawRaised(img, grid)
    drawGrid(img, grid, 0, 0, TORSO_LAST + 2, #grid)
    drawGrid(img, grid, 0, -1, 1, TORSO_LAST + 1)
    drawGrid(img, grid, 0, 0, TORSO_LAST + 1, TORSO_LAST + 1)
  end
  local dirs = {
    { name = "front", pass = expandAll(FRONT, IDLE_W, "front"),
      a = expandAll(FRONT, IDLE_W, "front walk a", WALK_FRONT_A), c = expandAll(FRONT, IDLE_W, "front walk c", WALK_FRONT_C) },
    { name = "back", pass = expandAll(BACK, IDLE_W, "back"),
      a = expandAll(BACK, IDLE_W, "back walk a", WALK_FRONT_A), c = expandAll(BACK, IDLE_W, "back walk c", WALK_FRONT_C) },
    { name = "left", pass = mirror(expandAll(RIGHT, IDLE_W, "right")),
      a = mirror(expandAll(RIGHT, IDLE_W, "right walk a", WALK_RIGHT_A)), c = mirror(expandAll(RIGHT, IDLE_W, "right walk c", WALK_RIGHT_C)) },
    { name = "right", pass = expandAll(RIGHT, IDLE_W, "right"),
      a = expandAll(RIGHT, IDLE_W, "right walk a", WALK_RIGHT_A), c = expandAll(RIGHT, IDLE_W, "right walk c", WALK_RIGHT_C) },
  }
  local sprite = Sprite(IDLE_W, IDLE_H, ColorMode.RGB)
  sprite.layers[1].name = "walk"
  for _ = 2, 16 do sprite:newEmptyFrame() end
  for f = 1, 16 do sprite.frames[f].duration = 1 / 8 end
  local frame = 0
  for _, d in ipairs(dirs) do
    for _, pose in ipairs({ d.a, d.pass, d.c, d.pass }) do
      frame = frame + 1
      local img = Image(IDLE_W, IDLE_H, ColorMode.RGB)
      if pose == d.pass then drawRaised(img, pose) else drawGrid(img, pose, 0, 0) end
      setCel(sprite, sprite.layers[1], frame, img)
    end
    local tag = sprite:newTag(frame - 3, frame); tag.name = d.name
  end
  sprite:saveAs(OUT .. "arash-character-walk.aseprite")
end

print("done: bust " .. BUST_W .. "x" .. BUST_H .. ", idle " .. IDLE_W .. "x" .. IDLE_H .. " x16 idle and x16 walk (front, back, left, right)")
