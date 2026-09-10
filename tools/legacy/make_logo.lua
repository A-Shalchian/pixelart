-- Aseprite batch script: builds the animated ARASH logo.
-- Run: Aseprite.exe -b --script make_logo.lua

local OUT = "C:/Users/ryand/Desktop/arash-logo/"
local W, H = 256, 144
local SCALE = 6
local GAP = 5
local FRAMES = 52
local FRAME_MS = 0.07

local glyphs = {
  A = { "..###..", ".#####.", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##" },
  R = { "######.", "#######", "##...##", "##...##", "######.", "######.", "##..##.", "##...##", "##...##" },
  S = { ".######", "#######", "##.....", "##.....", "######.", ".######", ".....##", "#######", "######." },
  H = { "##...##", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##", "##...##" },
}
local text = "ARASH"
local GW, GH = 7, 9
local LW, LH = GW * SCALE, GH * SCALE
local totalW = #text * LW + (#text - 1) * GAP
local x0 = math.floor((W - totalW) / 2)
local y0 = math.floor((H - LH) / 2) - 8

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
local WHITE = rgba(255, 255, 255)
local BLACK = rgba(0, 0, 0)

local bands = {
  { 0.14, hex("fff6c4") },
  { 0.38, hex("ffe14d") },
  { 0.62, hex("ffa62b") },
  { 0.85, hex("ff6a2a") },
  { 1.01, hex("e0392a") },
}
local OUTLINE = hex("1b0a2e")
local SHADOW = hex("2a1148")
local BG_TOP, BG_MID, BG_BOT = hex("0e0724"), hex("150b33"), hex("1b0f3f")
local DOT = hex("231650")
local CYAN, CYAN_DARK = hex("35e6ff"), hex("1c9ec6")

-- drop-in offsets, one entry per frame after a letter starts falling
local dropSeq = { -120, -92, -66, -44, -26, -12, -3, 0, 6, 9, 7, 3, 0 }
local function letterDy(i, f)
  local start = 1 + (i - 1) * 3
  local k = f - start + 1
  if k < 1 then return dropSeq[1] end
  if k > #dropSeq then return 0 end
  return dropSeq[k]
end

-- deterministic stars, kept out of the letter band
local stars = {}
do
  local seed = 1234
  local function rnd(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed % n
  end
  for _ = 1, 34 do
    local sx, sy = rnd(W), rnd(H)
    if sy > y0 - 4 and sy < y0 + LH + 16 and sx > x0 - 6 and sx < x0 + totalW + 6 then
      if sy < H / 2 then sy = rnd(y0 - 6) else sy = y0 + LH + 18 + rnd(H - y0 - LH - 20) end
    end
    stars[#stars + 1] = { x = sx, y = sy, p = rnd(12), kind = rnd(3) }
  end
end

local function buildMask(f)
  local mask = {}
  for y = 0, H - 1 do mask[y] = {} end
  local function put(x, y) if x >= 0 and x < W and y >= 0 and y < H then mask[y][x] = true end end
  for i = 1, #text do
    local g = glyphs[text:sub(i, i)]
    local lx = x0 + (i - 1) * (LW + GAP)
    local ly = y0 + letterDy(i, f)
    for gy = 1, GH do
      local row = g[gy]
      for gx = 1, GW do
        if row:sub(gx, gx) == "#" then
          for sy = 0, SCALE - 1 do
            for sx = 0, SCALE - 1 do
              put(lx + (gx - 1) * SCALE + sx, ly + (gy - 1) * SCALE + sy)
            end
          end
        end
      end
    end
  end
  return mask
end

local function inMask(mask, x, y)
  return x >= 0 and x < W and y >= 0 and y < H and mask[y][x] == true
end

local function letterTop(f, x)
  for i = 1, #text do
    local lx = x0 + (i - 1) * (LW + GAP)
    if x >= lx - 2 and x < lx + LW + 2 then return y0 + letterDy(i, f) end
  end
  return y0
end

local function drawBg(img, f)
  for y = 0, H - 1 do
    local c
    if y < 48 then c = BG_TOP elseif y < 100 then c = BG_MID else c = BG_BOT end
    for x = 0, W - 1 do
      local px = c
      if x % 8 == 0 and y % 8 == 0 then px = DOT end
      img:drawPixel(x, y, px)
    end
  end
  for _, s in ipairs(stars) do
    local b = (f + s.p) % 12
    local col
    if b == 0 then col = WHITE elseif b == 1 or b == 11 then col = hex("b8aaff") else col = hex("4d3d84") end
    if s.kind == 1 and b <= 1 then col = mix(col, CYAN, 0.5) end
    img:drawPixel(s.x, s.y, col)
    if b == 0 then
      local halo = hex("8f7fd6")
      img:drawPixel(s.x - 1, s.y, halo); img:drawPixel(s.x + 1, s.y, halo)
      img:drawPixel(s.x, s.y - 1, halo); img:drawPixel(s.x, s.y + 1, halo)
    end
  end
end

local function isEdge(mask, x, y)
  for dy = -1, 1 do
    for dx = -1, 1 do
      if inMask(mask, x + dx, y + dy) then return true end
    end
  end
  return false
end

local function drawShadow(img, mask)
  local ox, oy = 4, 4
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if inMask(mask, x, y) or isEdge(mask, x, y) then
        img:drawPixel(x + ox, y + oy, SHADOW)
      end
    end
  end
end

local function bandColor(t)
  for _, b in ipairs(bands) do if t < b[1] then return b[2] end end
  return bands[#bands][2]
end

local function drawLetters(img, mask, f)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if inMask(mask, x, y) then
        local top = letterTop(f, x)
        local t = (y - top) / LH
        local c = bandColor(t)
        if not inMask(mask, x, y - 1) then c = hex("fffdf0")
        elseif not inMask(mask, x, y + 1) then c = mix(c, BLACK, 0.35)
        elseif not inMask(mask, x - 1, y) then c = mix(c, WHITE, 0.3)
        elseif not inMask(mask, x + 1, y) then c = mix(c, BLACK, 0.18)
        end
        img:drawPixel(x, y, c)
      elseif isEdge(mask, x, y) then
        img:drawPixel(x, y, OUTLINE)
      end
    end
  end
end

local function drawShine(img, mask, f)
  if f < 28 or f > 41 then return end
  local t = (f - 28) / 13
  local smin = x0 + y0 - 16
  local smax = x0 + totalW + y0 + LH + 4
  local d = smin + t * (smax - smin)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if inMask(mask, x, y) then
        local s = x + y - d
        if s >= 0 and s < 7 then
          local a = 110
          if s >= 1 and s < 6 then a = 215 end
          img:drawPixel(x, y, rgba(255, 255, 255, a))
        end
      end
    end
  end
end

local function drawAccent(img, f)
  if f < 26 then return end
  local t = math.min(1, (f - 26) / 6)
  t = 1 - (1 - t) * (1 - t)
  local w = math.floor(totalW * t + 0.5)
  local by = y0 + LH + 9
  for x = x0, x0 + w - 1 do
    for yy = 0, 3 do
      local c = CYAN
      if yy == 3 then c = CYAN_DARK end
      img:drawPixel(x, by + yy, c)
    end
  end
  if w > 0 and w < totalW then
    for yy = -1, 4 do img:drawPixel(x0 + w, by + yy, WHITE) end
  end
end

local sprite = Sprite(W, H, ColorMode.RGB)
local bgLayer = sprite.layers[1]; bgLayer.name = "bg"
local shadowLayer = sprite:newLayer(); shadowLayer.name = "shadow"
local lettersLayer = sprite:newLayer(); lettersLayer.name = "letters"
local shineLayer = sprite:newLayer(); shineLayer.name = "shine"
local accentLayer = sprite:newLayer(); accentLayer.name = "accent"

for _ = 2, FRAMES do sprite:newEmptyFrame() end
for i = 1, FRAMES do sprite.frames[i].duration = FRAME_MS end
sprite.frames[FRAMES].duration = 0.45

local function setCel(layer, fr, img)
  local cel = layer:cel(fr)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(layer, fr, img, Point(0, 0))
end

for f = 1, FRAMES do
  local mask = buildMask(f)
  local bg = Image(W, H, ColorMode.RGB); drawBg(bg, f)
  local sh = Image(W, H, ColorMode.RGB); drawShadow(sh, mask)
  local lt = Image(W, H, ColorMode.RGB); drawLetters(lt, mask, f)
  local sn = Image(W, H, ColorMode.RGB); drawShine(sn, mask, f)
  local ac = Image(W, H, ColorMode.RGB); drawAccent(ac, f)
  setCel(bgLayer, f, bg)
  setCel(shadowLayer, f, sh)
  setCel(lettersLayer, f, lt)
  setCel(shineLayer, f, sn)
  setCel(accentLayer, f, ac)
end

local t1 = sprite:newTag(1, 25); t1.name = "drop"
local t2 = sprite:newTag(26, 41); t2.name = "shine"
local t3 = sprite:newTag(42, FRAMES); t3.name = "hold"

sprite:saveAs(OUT .. "arash-logo.aseprite")
sprite:saveCopyAs(OUT .. "arash-logo-256x144.gif")
print("done: frames=" .. FRAMES .. " size=" .. W .. "x" .. H)
