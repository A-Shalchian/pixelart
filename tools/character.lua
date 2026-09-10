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

-- bust, 48x48 -----------------------------------------------------------------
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
  ".10 o1 H2 h9 l5 h10 o1 .10",
  ".10 o1 H2 h8 l7 h9 o1 .10",
  ".10 o1 H2 h7 l9 h8 o1 .10",
  ".10 o1 H2 h5 s1 h2 s9 h2 s1 h4 o1 .10",
  ".10 o1 H2 h3 s4 h1 s10 h1 s2 h3 o1 .10",
  ".10 o1 H1 h3 s2 h6 s2 h6 s2 h4 o1 .10",
  ".10 o1 h4 s3 h5 s2 h5 s3 h4 o1 .10",
  ".10 o1 h4 s18 h4 o1 .10",
  ".10 o1 h4 s3 e4 s4 e4 s3 h4 o1 .10",
  ".10 o1 h4 s3 S1 e1 w1 S1 s4 S1 w1 e1 S1 s3 h4 o1 .10",
  ".9 o1 h5 s8 S1 s9 h5 o1 .9",
  ".9 o1 h5 s1 l1 s6 S1 s6 l1 s2 h5 o1 .9",
  ".9 o1 h4 o1 s7 S2 l1 s8 o1 h4 o1 .9",
  ".10 o1 h3 o1 s18 o1 h3 o1 .10",
  ".11 o1 h2 o1 s18 o1 h2 o1 .11",
  ".12 o1 h1 o1 s18 o1 h1 o1 .12",
  ".14 o1 s5 m1 s6 m1 s4 S1 o1 .14",
  ".15 o1 s5 m6 s4 S1 o1 .15",
  ".15 o1 s5 l4 s5 S2 o1 .15",
  ".16 o1 s12 S2 o1 .16",
  ".17 o1 s10 S2 o1 .17",
  ".18 o1 s8 S2 o1 .18",
  ".19 o2 S6 o2 .19",
  ".20 o1 S6 o1 .20",
  ".19 o1 s8 o1 .19",
  ".13 o1 t5 o1 s8 o1 t5 o1 .13",
  ".10 o1 u3 t5 T1 s8 T1 t5 u3 o1 .10",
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

-- idle sprite, 20x32, four frames ---------------------------------------------
local IDLE_W, IDLE_H = 20, 32
local BODY = {
  ".7 o6 .7",
  ".6 o1 h6 o1 .6",
  ".5 o1 H2 i2 h4 o1 .5",
  ".5 o1 H1 i1 h6 o1 .5",
  ".5 o1 h2 l4 h2 o1 .5",
  ".5 o1 h1 s6 h1 o1 .5",
  ".5 o1 h3 s2 h3 o1 .5",
  ".5 o1 h1 s1 e1 s2 e1 s1 h1 o1 .5",
  ".5 o1 h1 s3 S1 s2 h1 o1 .5",
  ".6 o1 s2 m2 s2 o1 .6",
  ".7 o1 s4 o1 .7",
  ".8 o1 S2 o1 .8",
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
local BLINK_ROW = 7
local BLINK = ".5 o1 h1 s1 S1 s2 S1 s1 h1 o1 .5"
local TORSO_LAST = 21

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

local function drawRows(img, rows, width, ox, oy, override)
  for y, row in ipairs(rows) do
    local cells = expand(override and override[y] or row, width, "row " .. y)
    for x, ch in ipairs(cells) do
      if ch ~= "." then
        local c = COL[ch]
        if not c then error("unknown palette key " .. ch) end
        img:drawPixel(ox + x - 1, oy + y - 1, c)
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

-- bust ------------------------------------------------------------------------
do
  local sprite = Sprite(BUST_W, BUST_H, ColorMode.RGB)
  sprite.layers[1].name = "bust"
  local img = Image(BUST_W, BUST_H, ColorMode.RGB)
  drawRows(img, BUST, BUST_W, 0, 0)
  local cel = sprite.layers[1]:cel(1)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(sprite.layers[1], 1, img, Point(0, 0))
  sprite:saveAs(OUT .. "arash-character-bust.aseprite")
end

-- bust on a dark rounded panel ------------------------------------------------
do
  local PW, PH = 56, 56
  local sprite = Sprite(PW, PH, ColorMode.RGB)
  sprite.layers[1].name = "panel"
  local panel = Image(PW, PH, ColorMode.RGB)
  fillRoundRect(panel, 0, 0, PW, PH, 6, hex("2a2740"))
  fillRoundRect(panel, 1, 1, PW - 2, PH - 2, 5, hex("12111c"))
  local cel = sprite.layers[1]:cel(1)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(sprite.layers[1], 1, panel, Point(0, 0))
  local bustLayer = sprite:newLayer(); bustLayer.name = "bust"
  local img = Image(PW, PH, ColorMode.RGB)
  drawRows(img, BUST, BUST_W, 4, 5)
  sprite:newCel(bustLayer, 1, img, Point(0, 0))
  sprite:saveAs(OUT .. "arash-character-bust-panel.aseprite")
end

-- idle animation --------------------------------------------------------------
do
  local sprite = Sprite(IDLE_W, IDLE_H, ColorMode.RGB)
  sprite.layers[1].name = "idle"
  for _ = 2, 4 do sprite:newEmptyFrame() end
  for f = 1, 4 do sprite.frames[f].duration = 1 / 8 end
  for f = 1, 4 do
    local img = Image(IDLE_W, IDLE_H, ColorMode.RGB)
    local rows = {}
    for i, r in ipairs(BODY) do rows[i] = r end
    if f == 4 then rows[BLINK_ROW + 1] = BLINK end
    local breathe = (f == 2 or f == 3)
    if breathe then
      local upper, lower = {}, {}
      for i = 1, TORSO_LAST + 1 do upper[i] = rows[i] end
      for i = TORSO_LAST + 2, #rows do lower[#lower + 1] = rows[i] end
      drawRows(img, lower, IDLE_W, 0, TORSO_LAST + 1)
      drawRows(img, upper, IDLE_W, 0, -1)
      drawRows(img, { rows[TORSO_LAST + 1] }, IDLE_W, 0, TORSO_LAST)
    else
      drawRows(img, rows, IDLE_W, 0, 0)
    end
    local cel = sprite.layers[1]:cel(f)
    if cel then sprite:deleteCel(cel) end
    sprite:newCel(sprite.layers[1], f, img, Point(0, 0))
  end
  local tag = sprite:newTag(1, 4); tag.name = "idle"
  sprite:saveAs(OUT .. "arash-character-idle.aseprite")
end

print("done: bust " .. BUST_W .. "x" .. BUST_H .. ", idle " .. IDLE_W .. "x" .. IDLE_H .. " x4")
