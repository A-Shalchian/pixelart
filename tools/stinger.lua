-- Aseprite batch script: ARASH stinger transition for OBS and Premiere.
-- 320x180 with alpha, 30 fps, 36 frames: blocks sweep in from the left (14), the logo holds (8), blocks sweep out (14).
-- The transition point is the first hold frame, frame 15 = 467 ms.
-- Params: --script-param theme=night|day  --script-param out=<folder>  --script-param name=...
-- Run through tools/stinger.ps1.

local P = app.params or {}
local THEME = string.lower(P.theme or "night")
local NAME = P.name or ("arash-stinger-" .. THEME)
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local W, H = 320, 180
local FPS = 30
local IN_F, HOLD_F, OUT_F = 14, 8, 14
local FRAMES = IN_F + HOLD_F + OUT_F
local TILE = 10
local COLS, ROWS = W / TILE, H / TILE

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
local function put(img, x, y, c)
  if x >= 0 and x < W and y >= 0 and y < H then img:drawPixel(x, y, c) end
end
local function fillRect(img, x, y, w, h, c)
  for yy = clamp(y, 0, H), clamp(y + h, 0, H) - 1 do
    for xx = clamp(x, 0, W), clamp(x + w, 0, W) - 1 do img:drawPixel(xx, yy, c) end
  end
end

local THEMES = {
  night = { tiles = { "16162a", "1b1b31", "131324", "1c1a36" }, edge = "272740", face = "23223a", shadow = "05050c", outline = "121126" },
  day = { tiles = { "5b6b8a", "6b7a9a", "4f5d7c", "3f8fe0" }, edge = "8ea6c8", face = "7fbdf0", shadow = "0d1830", outline = "121a2e" },
}
local TH = THEMES[THEME] or THEMES.night
local TILE_COLS = {}
for i, h in ipairs(TH.tiles) do TILE_COLS[i] = hex(h) end
local TILE_EDGE, TILE_FACE = hex(TH.edge), hex(TH.face)
local WHITE, BLACK = rgba(255, 255, 255), rgba(0, 0, 0)
local OUTLINE, SHADOW = hex(TH.outline), hex(TH.shadow)
local BLUE, BLUE_DARK = hex("3aa8ff"), hex("1e6fd9")

local function hash(a, b, c) return (a * 7919 + b * 104729 + c * 1299709 + 17) % 1000 end

-- tiles -----------------------------------------------------------------------
-- Each tile starts its slide at a delay that grows with its column, plus a little per row jitter.
-- Slide in: from x - TILE * 4 to x over 5 frames. Slide out: same direction, x to x + TILE * 4.
local SLIDE = 5
local function tileDelay(c, r, phaseFrames)
  local spread = phaseFrames - SLIDE
  local base = (c / (COLS - 1)) * spread
  local jitter = (hash(c, r, 3) % 3) - 1
  return clamp(round(base + jitter), 0, spread)
end

local function ease(t) return 1 - (1 - t) * (1 - t) end

local function drawTile(img, x, y, c, r)
  local col = TILE_COLS[1 + hash(c, r, 1) % #TILE_COLS]
  fillRect(img, x, y, TILE, TILE, col)
  fillRect(img, x, y, TILE, 1, mix(col, WHITE, 0.10))
  fillRect(img, x, y, 1, TILE, mix(col, WHITE, 0.06))
  fillRect(img, x, y + TILE - 1, TILE, 1, mix(col, BLACK, 0.25))
  fillRect(img, x + TILE - 1, y, 1, TILE, mix(col, BLACK, 0.18))
  if hash(c, r, 2) % 7 == 0 then fillRect(img, x + 3, y + 3, 2, 2, mix(col, WHITE, 0.18)) end
end

local function drawBlocks(img, f)
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      local x, y = c * TILE, r * TILE
      local dx
      if f <= IN_F then
        local d = tileDelay(c, r, IN_F)
        local k = f - 1 - d
        if k < 0 then dx = nil
        elseif k >= SLIDE then dx = 0
        else dx = -round(TILE * 4 * (1 - ease(k / SLIDE))) end
      elseif f <= IN_F + HOLD_F then
        dx = 0
      else
        local d = tileDelay(c, r, OUT_F)
        local k = f - (IN_F + HOLD_F) - 1 - d
        if k < 0 then dx = 0
        elseif k >= SLIDE then dx = nil
        else dx = round(TILE * 4 * ease(k / SLIDE)) end
      end
      if dx then drawTile(img, x + dx, y, c, r) end
    end
  end
end

-- logo ------------------------------------------------------------------------
local GLYPHS = {
  A = { "..###..", ".#####.", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##" },
  R = { "######.", "#######", "##...##", "##...##", "######.", "######.", "##..##.", "##...##", "##...##" },
  S = { ".######", "#######", "##.....", "##.....", "######.", ".######", ".....##", "#######", "######." },
  H = { "##...##", "##...##", "##...##", "#######", "#######", "##...##", "##...##", "##...##", "##...##" },
}
local text = "ARASH"
local SCALE, GAP = 5, 5
local LW, LH = 7 * SCALE, 9 * SCALE
local totalW = 5 * LW + 4 * GAP
local x0 = math.floor((W - totalW) / 2)
local y0 = math.floor((H - LH) / 2) - 8
local UL_Y = y0 + LH + 9
local bands = {
  { 0.12, hex("ffffff") },
  { 0.45, hex("f3f4f9") },
  { 0.75, hex("e0e3ec") },
  { 1.01, hex("c8ccda") },
}
local function bandColor(t)
  for _, b in ipairs(bands) do if t < b[1] then return b[2] end end
  return bands[#bands][2]
end

local function buildMask()
  local rows = {}
  for i = 1, #text do
    local g = GLYPHS[text:sub(i, i)]
    local lx = x0 + (i - 1) * (LW + GAP)
    for gy = 1, 9 do
      for gx = 1, 7 do
        if g[gy]:sub(gx, gx) == "#" then
          for sy = 0, SCALE - 1 do
            local yy = y0 + (gy - 1) * SCALE + sy
            rows[yy] = rows[yy] or {}
            for sx = 0, SCALE - 1 do rows[yy][lx + (gx - 1) * SCALE + sx] = true end
          end
        end
      end
    end
  end
  return rows
end
local MASK = buildMask()
local function inMask(x, y) local r = MASK[y]; return r ~= nil and r[x] == true end
local function isEdge(x, y)
  for dy = -1, 1 do for dx = -1, 1 do if inMask(x + dx, y + dy) then return true end end end
  return false
end

-- The logo pops during the hold: scale up from the centre over 3 frames, sits, then pops back down over the
-- first 3 out frames, so it is gone before the tiles under it start to leave.
local function logoAlphaAndScale(f)
  local s = f - IN_F
  if s < 1 then return 0 end
  if s <= 3 then return s / 3 end
  local e = f - (IN_F + HOLD_F)
  if e >= 1 then return math.max(0, 1 - e / 3) end
  return 1
end

local function drawLogo(img, f)
  local k = logoAlphaAndScale(f)
  if k <= 0 then return end
  local cx, cy = x0 + totalW / 2, y0 + LH / 2
  local xa, xb, ya, yb = x0 - 3, x0 + totalW + 3, y0 - 3, y0 + LH + 3
  for y = ya, yb do
    for x = xa, xb do
      local c
      if inMask(x, y) then
        local t = (y - y0) / LH
        c = bandColor(t)
        if not inMask(x, y - 1) then c = WHITE
        elseif not inMask(x, y + 1) then c = mix(c, BLACK, 0.3)
        elseif not inMask(x + 1, y) then c = mix(c, BLACK, 0.12) end
      elseif isEdge(x, y) then
        c = OUTLINE
      end
      if c then
        if k >= 1 then
          put(img, x, y, c)
        else
          local sx = round(cx + (x - cx) * k)
          local sy = round(cy + (y - cy) * k)
          put(img, sx, sy, c)
        end
      end
    end
  end
  if k >= 1 then
    for y = ya, yb do
      for x = xa, xb do
        if (inMask(x, y) or isEdge(x, y)) and not inMask(x + 2, y + 2) and not isEdge(x + 2, y + 2) then
          put(img, x + 2, y + 2, SHADOW)
        end
      end
    end
    for yy = 0, 3 do
      local c = BLUE
      if yy == 3 then c = BLUE_DARK end
      fillRect(img, x0, UL_Y + yy, totalW, 1, c)
    end
  end
end

-- build sprite ----------------------------------------------------------------
local sprite = Sprite(W, H, ColorMode.RGB)
local blocksLayer = sprite.layers[1]; blocksLayer.name = "blocks"
local logoLayer = sprite:newLayer(); logoLayer.name = "logo"
for _ = 2, FRAMES do sprite:newEmptyFrame() end
for i = 1, FRAMES do sprite.frames[i].duration = 1 / FPS end

for f = 1, FRAMES do
  local blocks = Image(W, H, ColorMode.RGB)
  drawBlocks(blocks, f)
  local logo = Image(W, H, ColorMode.RGB)
  drawLogo(logo, f)
  sprite:newCel(blocksLayer, f, blocks, Point(0, 0))
  sprite:newCel(logoLayer, f, logo, Point(0, 0))
end
local t1 = sprite:newTag(1, IN_F); t1.name = "in"
local t2 = sprite:newTag(IN_F + 1, IN_F + HOLD_F); t2.name = "hold"
local t3 = sprite:newTag(IN_F + HOLD_F + 1, FRAMES); t3.name = "out"

sprite:saveAs(OUT .. NAME .. ".aseprite")
print("done: stinger theme=" .. THEME .. " frames=" .. FRAMES .. " transition point frame=" .. (IN_F + 1) .. " (" .. round((IN_F) * 1000 / FPS) .. " ms)")
