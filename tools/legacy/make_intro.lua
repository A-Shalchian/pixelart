-- Aseprite batch script: animated ARASH video intro.
-- Run: Aseprite.exe -b --script make_intro.lua
-- Canvas is 320x180, so scale 4 = 1280x720 and scale 6 = 1920x1080.

local OUT = "C:/Users/ryand/Desktop/arash-logo/"
local W, H = 320, 180
local SCALE = 7
local GAP = 6
local FRAMES = 52
local FRAME_SEC = 1 / 15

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
local y0 = 54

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

local BG = hex("07070e")
local bands = {
  { 0.12, hex("ffffff") },
  { 0.45, hex("f3f4f9") },
  { 0.75, hex("e0e3ec") },
  { 1.01, hex("c8ccda") },
}
local OUTLINE = hex("121126")
local SHADOW = hex("242239")
local BLUE, BLUE_DARK = hex("3aa8ff"), hex("1e6fd9")
local STAR_DIM, STAR_LIT = hex("34324f"), hex("8d8ab0")

local MOON = { cx = 291, cy = 25, r = 14 }
-- moon pops in after the letters land, radius eases 0 -> r over these frames
local MOON_IN_START, MOON_IN_END = 32, 37
local function moonRadius(f)
  if f < MOON_IN_START then return 0 end
  if f >= MOON_IN_END then return MOON.r end
  local t = (f - MOON_IN_START) / (MOON_IN_END - MOON_IN_START)
  t = 1 - (1 - t) * (1 - t)
  return math.floor(MOON.r * t + 0.5)
end
local MOON_FILL, MOON_SHADE, MOON_CRATER = hex("ebe8f5"), hex("d3d0e4"), hex("c6c2da")
local MOON_GLOW1, MOON_GLOW2 = hex("15142a"), hex("0e0d1c")
local craters = { { 285, 22, 3 }, { 295, 32, 2.2 }, { 287, 33, 1.6 }, { 296, 20, 1.2 } }

-- drop-in offsets, one entry per frame after a letter starts falling
local dropSeq = { -130, -100, -72, -48, -28, -13, -3, 0, 6, 9, 7, 3, 0 }
local function letterDy(i, f)
  local start = 1 + (i - 1) * 3
  local k = f - start + 1
  if k < 1 then return dropSeq[1] end
  if k > #dropSeq then return 0 end
  return dropSeq[k]
end

local stars = {}
do
  local seed = 777
  local function rnd(n)
    seed = (seed * 1103515245 + 12345) % 2147483648
    return seed % n
  end
  local function nearMoon(x, y)
    local dx, dy = x - MOON.cx, y - MOON.cy
    return dx * dx + dy * dy < (MOON.r + 10) * (MOON.r + 10)
  end
  local function inLetters(x, y)
    return y > y0 - 6 and y < y0 + LH + 20 and x > x0 - 8 and x < x0 + totalW + 8
  end
  local tries = 0
  while #stars < 16 and tries < 400 do
    tries = tries + 1
    local sx, sy = rnd(W), rnd(H)
    if not nearMoon(sx, sy) and not inLetters(sx, sy) then
      stars[#stars + 1] = { x = sx, y = sy, p = rnd(24) }
    end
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

local function drawBg(img, f)
  for y = 0, H - 1 do
    for x = 0, W - 1 do img:drawPixel(x, y, BG) end
  end
  for _, s in ipairs(stars) do
    local b = (f + s.p) % 24
    local col = STAR_DIM
    if b == 0 then col = STAR_LIT elseif b == 1 or b == 23 then col = mix(STAR_DIM, STAR_LIT, 0.5) end
    img:drawPixel(s.x, s.y, col)
  end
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
        if d2 > (r - 2) * (r - 2) and (dx + dy) > 4 then col = MOON_SHADE end
        if full then
          for _, c in ipairs(craters) do
            local ex, ey = x - c[1], y - c[2]
            if ex * ex + ey * ey <= c[3] * c[3] then col = MOON_CRATER end
          end
        end
      elseif d2 <= (r + 3) * (r + 3) then
        col = MOON_GLOW1
      elseif d2 <= (r + 6) * (r + 6) then
        col = MOON_GLOW2
      end
      if col and x >= 0 and x < W and y >= 0 and y < H then img:drawPixel(x, y, col) end
    end
  end
end

local function drawShadow(img, mask)
  local ox, oy = 5, 5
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
  if f < 28 or f > 41 then return end
  local t = (f - 28) / 13
  local smin = x0 + y0 - 16
  local smax = x0 + totalW + y0 + LH + 4
  local d = smin + t * (smax - smin)
  for y = 0, H - 1 do
    for x = 0, W - 1 do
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

local function drawAccent(img, f)
  if f < 26 then return end
  local t = math.min(1, (f - 26) / 6)
  t = 1 - (1 - t) * (1 - t)
  local w = math.floor(totalW * t + 0.5)
  local by = y0 + LH + 9
  for x = x0, x0 + w - 1 do
    for yy = 0, 3 do
      local c = BLUE
      if yy == 3 then c = BLUE_DARK end
      img:drawPixel(x, by + yy, c)
    end
  end
  if w > 0 and w < totalW then
    for yy = -1, 4 do img:drawPixel(x0 + w, by + yy, WHITE) end
  end
end

local sprite = Sprite(W, H, ColorMode.RGB)
local bgLayer = sprite.layers[1]; bgLayer.name = "bg"
local moonLayer = sprite:newLayer(); moonLayer.name = "moon"
local shadowLayer = sprite:newLayer(); shadowLayer.name = "shadow"
local lettersLayer = sprite:newLayer(); lettersLayer.name = "letters"
local shineLayer = sprite:newLayer(); shineLayer.name = "shine"
local accentLayer = sprite:newLayer(); accentLayer.name = "underline"

for _ = 2, FRAMES do sprite:newEmptyFrame() end
for i = 1, FRAMES do sprite.frames[i].duration = FRAME_SEC end
sprite.frames[FRAMES].duration = 0.5

local function setCel(layer, fr, img)
  local cel = layer:cel(fr)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(layer, fr, img, Point(0, 0))
end

for f = 1, FRAMES do
  local mask = buildMask(f)
  local bg = Image(W, H, ColorMode.RGB); drawBg(bg, f)
  local moonImg = Image(W, H, ColorMode.RGB); drawMoon(moonImg, moonRadius(f))
  local sh = Image(W, H, ColorMode.RGB); drawShadow(sh, mask)
  local lt = Image(W, H, ColorMode.RGB); drawLetters(lt, mask, f)
  local sn = Image(W, H, ColorMode.RGB); drawShine(sn, mask, f)
  local ac = Image(W, H, ColorMode.RGB); drawAccent(ac, f)
  setCel(bgLayer, f, bg)
  setCel(moonLayer, f, moonImg)
  setCel(shadowLayer, f, sh)
  setCel(lettersLayer, f, lt)
  setCel(shineLayer, f, sn)
  setCel(accentLayer, f, ac)
end

local t1 = sprite:newTag(1, 25); t1.name = "drop"
local t2 = sprite:newTag(26, 41); t2.name = "shine"
local t3 = sprite:newTag(42, FRAMES); t3.name = "hold"

sprite:saveAs(OUT .. "arash-intro.aseprite")
sprite:saveCopyAs(OUT .. "arash-intro-320x180.gif")
print("done: frames=" .. FRAMES .. " size=" .. W .. "x" .. H .. " letters y " .. y0 .. ".." .. (y0 + LH) .. " underline y " .. (y0 + LH + 9) .. ".." .. (y0 + LH + 12))
