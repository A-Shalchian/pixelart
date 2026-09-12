-- Aseprite batch script: Mikey, the user's small white long haired dog (Maltese type), drawn from the Telegram photos.
-- Bust 48x48 in six moods (normal, confused, thinking, idea, happy, sleeping) and a lying idle sprite 48x28, 4 frames.
-- The head is built by code: a fur blob with a ragged edge, shaded ear panels, fringe strands hanging over the eyes,
-- black nose, dark mouth with the underbite teeth, beard strands. Moods change eyes and mouth and add an overlay.
-- Run through tools/mikey.ps1. Output .aseprite files go to --script-param out=<folder>.

local P = app.params or {}
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/mikey/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local pc = app.pixelColor
local function hex(h)
  return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local PAL = {
  o = "2a2830", -- outline, soft so the white fur does not look inked
  w = "f4f4f2", -- fur
  s = "dcdad4", -- fur shade, ears, strands
  d = "b8b6b0", -- fur dark, strand tips
  k = "1c1a20", -- nose, eyes
  h = "ffffff", -- eye shine
  V = "55535a", -- nose shine
  m = "3a1a20", -- mouth
  T = "fafafa", -- teeth
  p = "f28ca0", -- tongue
  y = "ffd36b", -- bulb
  Y = "c9962a", -- bulb shade
  g = "8a8a96", -- bulb screw
}
local COL = {}
for k, v in pairs(PAL) do COL[k] = hex(v) end

-- grid helpers -------------------------------------------------------------------
local function blank(w, h)
  local rows = {}
  for r = 1, h do rows[r] = string.rep(".", w) end
  return rows
end
local function setCell(rows, x, y, ch)
  if y < 0 or y >= #rows then return end
  local row = rows[y + 1]
  if x < 0 or x >= #row then return end
  rows[y + 1] = row:sub(1, x) .. ch .. row:sub(x + 2)
end
local function getCell(rows, x, y)
  if y < 0 or y >= #rows then return "." end
  local row = rows[y + 1]
  if x < 0 or x >= #row then return "." end
  return row:sub(x + 1, x + 1)
end
local function outline(rows)
  local w = #rows[1]
  local adds = {}
  for y = 0, #rows - 1 do
    for x = 0, w - 1 do
      if getCell(rows, x, y) == "." then
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
          local n = getCell(rows, x + d[1], y + d[2])
          if n ~= "." and n ~= "o" then adds[#adds + 1] = { x, y }; break end
        end
      end
    end
  end
  for _, a in ipairs(adds) do setCell(rows, a[1], a[2], "o") end
  return rows
end
local function paste(dst, src, ox, oy)
  for y, row in ipairs(src) do
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then setCell(dst, ox + x - 1, oy + y - 1, ch) end
    end
  end
end
local function fillRect(g, x1, y1, x2, y2, ch)
  for y = y1, y2 do for x = x1, x2 do setCell(g, x, y, ch) end end
end
local function hash(a, b, c) return (a * 7919 + b * 104729 + c * 1299709 + 17) % 1000 end
local function scale2(rows)
  local out = {}
  for _, r in ipairs(rows) do
    local big = ""
    for x = 1, #r do big = big .. r:sub(x, x) .. r:sub(x, x) end
    out[#out + 1] = big
    out[#out + 1] = big
  end
  return out
end

local FONT5 = {
  ["?"] = { ".###.", "#...#", "....#", "...#.", "..#..", ".....", "..#.." },
  Z = { "#####", "....#", "...#.", "..#..", ".#...", "#....", "#####" },
}
local function badge5(ch)
  local g = FONT5[ch]
  local rows = blank(7, 9)
  for gy = 1, 7 do
    for gx = 1, 5 do
      if g[gy]:sub(gx, gx) == "#" then setCell(rows, gx, gy, "h") end
    end
  end
  return outline(rows)
end

-- bust ---------------------------------------------------------------------------
local BW, BH = 48, 48
-- skull half width per row (rows 2 to 40), centre between columns 23 and 24: flat wide top, chin narrows
local SKULL = { [2] = 8, [3] = 12, [4] = 14, [5] = 16, [6] = 17, [7] = 18, [8] = 18, [9] = 18, [10] = 18, [11] = 18, [12] = 18,
  [13] = 18, [14] = 18, [15] = 18, [16] = 18, [17] = 18, [18] = 18, [19] = 18, [20] = 18, [21] = 18, [22] = 18, [23] = 18,
  [24] = 18, [25] = 18, [26] = 18, [27] = 18, [28] = 18, [29] = 18, [30] = 18, [31] = 17, [32] = 16, [33] = 15, [34] = 14,
  [35] = 13, [36] = 11, [37] = 9, [38] = 7, [39] = 4, [40] = 2 }
-- ear lobe half width per row, lobes hang beside the skull from row 10 to 42, centres at columns 6 and 41
local LOBE = { [10] = 2, [11] = 3, [12] = 4, [13] = 5, [14] = 5, [15] = 5, [16] = 5, [17] = 5, [18] = 5, [19] = 5, [20] = 5,
  [21] = 5, [22] = 5, [23] = 5, [24] = 5, [25] = 5, [26] = 5, [27] = 5, [28] = 5, [29] = 5, [30] = 5, [31] = 5, [32] = 5,
  [33] = 5, [34] = 5, [35] = 5, [36] = 5, [37] = 5, [38] = 4, [39] = 4, [40] = 3, [41] = 2, [42] = 1 }

local function eyesNormal(g)
  fillRect(g, 13, 18, 17, 21, "k"); fillRect(g, 30, 18, 34, 21, "k")
  setCell(g, 14, 18, "h"); setCell(g, 31, 18, "h")
end
local function mouthNormal(g)
  setCell(g, 16, 30, "m"); setCell(g, 31, 30, "m")
  fillRect(g, 17, 31, 30, 33, "m")
  for _, x in ipairs({ 18, 22, 26 }) do fillRect(g, x, 32, x + 1, 33, "T") end
end

local BIG_Q = {
  "..ooooo..",
  ".ohhhhho.",
  "ohhooohho",
  "ohho.ohho",
  "oooo.ohho",
  "....ohho.",
  "...ohho..",
  "...ohho..",
  "...oooo..",
  "...ohho..",
  "...ohho..",
  "...oooo..",
}

local function bustGrid(mood)
  local g = blank(BW, BH)
  for r, hw in pairs(SKULL) do
    local jl = (hash(r, 1, 7) % 2)
    local jr = (hash(r, 2, 7) % 2)
    for x = 24 - hw - jl, 23 + hw + jr do setCell(g, x, r, "w") end
  end
  -- ear lobes: hanging hair, alternate columns shaded, darker line where the lobe meets the face
  for r, hw in pairs(LOBE) do
    for _, cx in ipairs({ 6, 41 }) do
      for x = cx - hw, cx + hw do
        local ch = "w"
        if x % 2 == 1 then ch = "s" end
        if r >= 38 and hash(x, r, 2) % 2 == 0 then ch = "s" end
        setCell(g, x, r, ch)
      end
    end
    if r >= 12 and r <= 38 then setCell(g, 11, r, "d"); setCell(g, 36, r, "d") end
  end
  -- fringe combed down over the forehead: shaded strands every other column, ends at different rows
  for x = 12, 35 do
    if x % 2 == 0 then
      local stop = 14 + hash(x, 4, 3) % 5
      for r = 4, stop do setCell(g, x, r, "s") end
      setCell(g, x, stop + 1, "d")
    end
  end
  -- fur specks on the plain parts
  for r = 20, 40 do
    for x = 12, 35 do
      if getCell(g, x, r) == "w" and hash(x, r, 9) % 19 == 0 then setCell(g, x, r, "s") end
    end
  end
  -- brow shadow so the eyes read as sitting under the hair
  fillRect(g, 12, 17, 18, 17, "d"); fillRect(g, 29, 17, 35, 17, "d")

  if mood == "confused" then
    fillRect(g, 13, 18, 17, 21, "k"); setCell(g, 14, 18, "h")
    fillRect(g, 30, 19, 34, 21, "k"); setCell(g, 31, 19, "h")
    fillRect(g, 19, 31, 28, 32, "m")
  elseif mood == "thinking" then
    fillRect(g, 13, 18, 17, 20, "k"); fillRect(g, 30, 18, 34, 20, "k")
    setCell(g, 16, 18, "h"); setCell(g, 33, 18, "h")
    fillRect(g, 18, 31, 26, 32, "m")
  elseif mood == "idea" then
    fillRect(g, 13, 17, 17, 22, "k"); fillRect(g, 30, 17, 34, 22, "k")
    fillRect(g, 14, 17, 15, 18, "h"); fillRect(g, 31, 17, 32, 18, "h")
    setCell(g, 16, 30, "m"); setCell(g, 31, 30, "m")
    fillRect(g, 17, 31, 30, 34, "m")
    for _, x in ipairs({ 18, 22, 26 }) do fillRect(g, x, 33, x + 1, 34, "T") end
  elseif mood == "happy" then
    setCell(g, 13, 19, "k"); setCell(g, 17, 19, "k"); fillRect(g, 14, 20, 16, 20, "k")
    setCell(g, 30, 19, "k"); setCell(g, 34, 19, "k"); fillRect(g, 31, 20, 33, 20, "k")
    setCell(g, 15, 29, "m"); setCell(g, 32, 29, "m"); setCell(g, 16, 30, "m"); setCell(g, 31, 30, "m")
    fillRect(g, 17, 31, 30, 33, "m")
    for _, x in ipairs({ 18, 22, 26 }) do fillRect(g, x, 32, x + 1, 33, "T") end
  elseif mood == "sleeping" then
    fillRect(g, 13, 20, 17, 20, "k"); fillRect(g, 30, 20, 34, 20, "k")
    fillRect(g, 21, 31, 26, 32, "m")
  else
    eyesNormal(g); mouthNormal(g)
  end

  -- nose
  fillRect(g, 21, 24, 26, 24, "k"); fillRect(g, 20, 25, 27, 28, "k"); fillRect(g, 21, 29, 26, 29, "k")
  fillRect(g, 21, 25, 22, 25, "V")
  -- beard strands under the mouth
  for x = 14, 33 do
    if x % 2 == 1 then
      local start = 35 + hash(x, 5, 3) % 2
      for r = start, 40 do if getCell(g, x, r) == "w" then setCell(g, x, r, "s") end end
    end
  end
  outline(g)

  if mood == "confused" then
    paste(g, BIG_Q, 37, 0)
  elseif mood == "thinking" then
    local DOT = { ".oo.", "ohho", "ohho", ".oo." }
    paste(g, DOT, 37, 9); paste(g, DOT, 41, 5); paste(g, DOT, 44, 1)
    local PAW = {
      "..oooooooo..",
      ".owwwwwwwwo.",
      "owwwwwwwwwwo",
      "owdwwdwwdwwo",
      "owdwwdwwdwwo",
      ".owwwwwwwwo.",
      "..oooooooo..",
    }
    paste(g, PAW, 27, 40)
  elseif mood == "idea" then
    local BULB = {
      "....oooo....",
      "..ooyyyyoo..",
      ".oyyyyyyyyo.",
      ".oyyhhyyyyo.",
      "oyyyhyyyyyyo",
      "oyyyyyyyyyyo",
      "oyyyyyyyyyyo",
      ".oyyyyyyyyo.",
      ".oYyyyyyyYo.",
      "..oYYYYYYo..",
      "...oggggo...",
      "...oggggo...",
      "....oooo....",
    }
    paste(g, BULB, 35, 0)
    for _, p in ipairs({ { 33, 2 }, { 32, 6 }, { 47, 3 }, { 34, 10 } }) do setCell(g, p[1], p[2], "y") end
  elseif mood == "happy" then
    local TONGUE = { "oppppo", "oppppo", "oppppo", "oppppo", ".oppo.", "..oo.." }
    paste(g, TONGUE, 21, 33)
  elseif mood == "sleeping" then
    paste(g, badge5("Z"), 36, 9)
    paste(g, scale2(badge5("Z")), 38, -4)
  end
  return g
end

-- lying sprite, facing right ---------------------------------------------------------
local LW, LH = 48, 28
local BODY = { [10] = 5, [11] = 8, [12] = 10, [13] = 12, [14] = 13, [15] = 14, [16] = 15, [17] = 15, [18] = 16, [19] = 16,
  [20] = 16, [21] = 16, [22] = 15, [23] = 14, [24] = 12, [25] = 8 }
local HEAD = { [2] = 4, [3] = 7, [4] = 9, [5] = 10, [6] = 10, [7] = 11, [8] = 11, [9] = 11, [10] = 11, [11] = 11, [12] = 11,
  [13] = 11, [14] = 11, [15] = 11, [16] = 10, [17] = 10, [18] = 9, [19] = 8, [20] = 6, [21] = 3 }
local TAIL_UP = {
  ".oooo...",
  "owwwwo..",
  "owswwwo.",
  ".owswwwo",
  "..owwwwo",
  "...owwwo",
  "....owwo",
}
local TAIL_DOWN = {}
for i = #TAIL_UP, 1, -1 do TAIL_DOWN[#TAIL_DOWN + 1] = TAIL_UP[i] end
local PAW_SIDE = { ".oooooo.", "owwwwwwo", "owdwdwwo", ".oooooo." }

local function lyingGrid(dy, tailUp, blink)
  local g = blank(LW, LH)
  for r, hw in pairs(BODY) do
    local j = (hash(r, 3, 5) % 2)
    for x = 18 - hw - j, 17 + hw do setCell(g, x, r + dy, "w") end
  end
  for r, hw in pairs(HEAD) do
    local j = (hash(r, 6, 5) % 2)
    for x = 35 - hw - j, 35 + hw do setCell(g, x, r + dy, "w") end
  end
  -- muzzle sticking out to the right
  for r = 9, 16 do for x = 44, 47 do setCell(g, x, r + dy, "w") end end
  -- ear lobe hanging on the near side, strands every other column
  for r = 7, 21 do
    for x = 25, 31 do
      if getCell(g, x, r + dy) ~= "." then
        if x % 2 == 1 then setCell(g, x, r + dy, "s") else setCell(g, x, r + dy, "w") end
      end
    end
    if r >= 9 and r <= 19 then setCell(g, 32, r + dy, "d") end
  end
  -- fringe over the forehead
  for x = 34, 43 do
    if x % 2 == 0 then
      local stop = 7 + hash(x, 8, 3) % 3
      for r = 3, stop do if getCell(g, x, r + dy) == "w" then setCell(g, x, r + dy, "s") end end
      setCell(g, x, stop + 1 + dy, "d")
    end
  end
  for r = 10, 25 do
    for x = 2, 24 do if getCell(g, x, r + dy) == "w" and hash(x, r, 11) % 17 == 0 then setCell(g, x, r + dy, "s") end end
  end
  -- face: eye under the fringe, nose on the muzzle, mouth with the underbite
  fillRect(g, 38, 10 + dy, 40, 10 + dy, "d")
  if blink then fillRect(g, 38, 12 + dy, 40, 12 + dy, "k") else fillRect(g, 38, 11 + dy, 40, 13 + dy, "k"); setCell(g, 39, 11 + dy, "h") end
  fillRect(g, 44, 10 + dy, 47, 13 + dy, "k"); setCell(g, 45, 10 + dy, "V")
  fillRect(g, 40, 16 + dy, 46, 16 + dy, "m"); fillRect(g, 41, 17 + dy, 46, 18 + dy, "m")
  setCell(g, 42, 17 + dy, "T"); setCell(g, 45, 17 + dy, "T")
  outline(g)
  paste(g, tailUp and TAIL_UP or TAIL_DOWN, 0, tailUp and 5 + dy or 9 + dy)
  paste(g, PAW_SIDE, 26, 23)
  paste(g, PAW_SIDE, 36, 24)
  return g
end

-- render ---------------------------------------------------------------------------
local function drawGrid(img, rows)
  for y, row in ipairs(rows) do
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then
        local c = COL[ch]
        if not c then error("unknown palette key " .. ch) end
        img:drawPixel(x - 1, y - 1, c)
      end
    end
  end
end
local function setCel(sprite, layer, frame, img)
  local cel = layer:cel(frame)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(layer, frame, img, Point(0, 0))
end

local MOODS = { "normal", "confused", "thinking", "idea", "happy", "sleeping" }
for _, mood in ipairs(MOODS) do
  local sprite = Sprite(BW, BH, ColorMode.RGB)
  sprite.layers[1].name = mood
  local img = Image(BW, BH, ColorMode.RGB)
  drawGrid(img, bustGrid(mood))
  setCel(sprite, sprite.layers[1], 1, img)
  sprite:saveAs(OUT .. "mikey-" .. mood .. ".aseprite")
end

do
  local sprite = Sprite(LW, LH, ColorMode.RGB)
  sprite.layers[1].name = "lying"
  local frames = { { 0, true, false }, { -1, true, false }, { 0, false, false }, { -1, false, true } }
  for _ = 2, #frames do sprite:newEmptyFrame() end
  for f, spec in ipairs(frames) do
    sprite.frames[f].duration = 0.25
    local img = Image(LW, LH, ColorMode.RGB)
    drawGrid(img, lyingGrid(spec[1], spec[2], spec[3]))
    setCel(sprite, sprite.layers[1], f, img)
  end
  sprite:saveAs(OUT .. "mikey-lying.aseprite")
end
print("done: mikey bust x" .. #MOODS .. " at " .. BW .. "x" .. BH .. ", lying " .. LW .. "x" .. LH .. " x4")
