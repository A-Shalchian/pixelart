-- Aseprite batch script: Twitch emotes of the pixel character, drawn at 28x28 (Twitch's smallest size, 1 px = 1 px).
-- Rows are plain 28 character strings, one letter per pixel, palette below. Each emote is the base head with
-- some rows replaced (expressions) plus optional overlays (hand, cup, glasses, crown, text badge).
-- Run through tools/emotes.ps1. Output: one .aseprite per emote in --script-param out=<folder>.

local P = app.params or {}
local OUT = P.out or "C:/Users/ryand/Desktop/pixelart/sources/emotes/"
OUT = OUT:gsub("\\", "/")
if OUT:sub(-1) ~= "/" then OUT = OUT .. "/" end

local pc = app.pixelColor
local function hex(h)
  return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), 255)
end

local PAL = {
  o = "1a1420", -- outline
  h = "17121a", -- hair dark
  H = "2b2230", -- hair mid
  i = "3c3042", -- hair highlight
  s = "d6a078", -- skin
  S = "b8805a", -- skin shade
  l = "ecbf98", -- skin light
  e = "1f1a22", -- eye
  w = "ffffff", -- eye highlight, teeth, text
  m = "9c5a50", -- mouth
  M = "3a1a20", -- open mouth inside
  t = "23232d", -- tee
  b = "5ec8ff", -- tear
  q = "ff4d6d", -- heart, gem
  r = "ff4040", -- anger mark
  R = "e0785c", -- angry cheek
  g = "101018", -- sunglasses
  G = "3c3c58", -- sunglasses shine
  v = "e6e9ef", -- cup
  V = "b8b8c0", -- cup shade
  y = "ffd36b", -- gold
  Y = "c9962a", -- gold shade
}
local COL = {}
for k, v in pairs(PAL) do COL[k] = hex(v) end

local SIZE = 28

-- base head: rows 0 to 7 hair, 8 to 10 fringe, 12 brows, 14 and 15 eyes, 16 and 17 nose, 19 and 20 mouth,
-- 21 to 24 jaw with the mullet widening at the sides, 25 to 27 collar and tee
local BASE = {
  "........oooooooooooo........",
  "......ooHHiihhhhhhhhoo......",
  ".....oHHiiihhhhhhhhhhho.....",
  "....oHHiiihhhhhhhhhhhhho....",
  "...oHHiihhhhhhhhhhhhhhhho...",
  "...oHHhhhhhhhhhhhhhhhhhho...",
  "...oHhhhhhhhhhhhhhhhhhhho...",
  "...oHhhhhhhhhhhhhhhhhhhho...",
  "...oHhhhsshhhsshhhsshhhho...",
  "...oHhhssshhssshhsssshhho...",
  "...oHhssssshssssshsssshho...",
  "...ohhsssssssssssssssshho...",
  "...ohhsshhhhsssshhhhsshho...",
  "...ohhsssssssssssssssshho...",
  "...ohhsseeeesssseeeesshho...",
  "...ohhssSewSssssSweSsshho...",
  "...ohhsssssssSsssssssshho...",
  "...ohhssssssSSlssssssshho...",
  "...ohhsssssssssssssssshho...",
  "...ohhsssssmmmmmmssssshho...",
  "...ohhssssssllllsssssshho...",
  "...ohhhosssssssssssSohhho...",
  "...ohhhhoosssssssSSoohhho...",
  "...ohhhhhoosssSSSoohhhhho...",
  "....oohhhoossSSSSoohhhoo....",
  ".....oootttssSSSStttooo.....",
  "..otttttttttssSSttttttttto..",
  ".otttttttttttttttttttttttto.",
}

-- face rows are written as the 20 cells between the outline columns, wrapped by face() into a full row
local function face(inner)
  if #inner ~= 20 then error("face row '" .. inner .. "' has " .. #inner .. " cells, expected 20") end
  return "...o" .. inner .. "o..."
end

local EYES_HAPPY = { [14] = face("hhssseesssssseessshh"), [15] = face("hhssessessssessesshh") }
local EYES_SAD = { [14] = face("hhssessessssessesshh"), [15] = face("hhssseesssssseessshh") }
local BROWS_SAD = { [11] = face("hhssssshhsshhssssshh"), [12] = face("hhsshhhsssssshhhsshh") }
local BROWS_ANGRY = { [11] = face("hhsshhsssssssshhsshh"), [12] = face("hhssssshhsshhssssshh") }
local MOUTH_SMILE = { [18] = face("hhsssmssssssssmssshh"), [19] = face("hhssssmmmmmmmmsssshh"), [20] = face("hhsssssswwwwsssssshh") }
local MOUTH_GRIN = { [18] = face("hhsssmssssssssmssshh"), [19] = face("hhssssmwwwwwwmsssshh"), [20] = face("hhsssssmmmmmmssssshh") }
local MOUTH_OPEN = { [18] = face("hhssssssmmmmsssssshh"), [19] = face("hhsssssmMMMMmssssshh"), [20] = face("hhsssssmMMMMmssssshh"), [21] = face("hhhossssmmmmsssSohhh") }
local MOUTH_LAUGH = { [18] = face("hhssssmmmmmmmmsssshh"), [19] = face("hhssssmMMMMMMmsssshh"), [20] = face("hhsssssmMMMMmssssshh"), [21] = face("hhhossssmmmmsssSohhh") }
local MOUTH_FROWN = { [18] = face("hhssssssmmmmsssssshh"), [19] = face("hhsssssmssssmssssshh"), [20] = face("hhsssssssssssssssshh") }
local MOUTH_WOBBLE = { [19] = face("hhsssssmmssmmssssshh"), [20] = face("hhssssssmmmmsssssshh") }
local MOUTH_TEETH = { [18] = face("hhsssssmmmmmmssssshh"), [19] = face("hhsssssmwmwmwmsssshh"), [20] = face("hhsssssmmmmmmssssshh") }
local MOUTH_SMIRK = { [18] = face("hhssssssssssssmssshh"), [19] = face("hhsssssssmmmmmsssshh"), [20] = face("hhsssssssssssssssshh") }

local function merge(...)
  local out = {}
  for _, t in ipairs({ ... }) do
    for k, v in pairs(t) do out[k] = v end
  end
  return out
end

-- overlays: small grids drawn on top at x, y; "." is transparent
local HAND = { x = 20, y = 8, rows = {
  "..o.o.o.",
  ".ososos.",
  ".ossssso",
  "osssssso",
  "osssssso",
  ".oSsssSo",
  "..ooooo.",
} }
local CUP = { x = 9, y = 17, rows = {
  "oooooooo.",
  "oVvvvvvo.",
  "oVvvvvvoo",
  "oVvvvvvoo",
  "oVvvvvvo.",
  ".oVVVVo..",
  "..oooo...",
} }
local STEAM = { x = 11, y = 13, rows = {
  ".w..w.",
  "w..w..",
  ".w..w.",
} }
local GLASSES = { x = 5, y = 13, rows = {
  "gggggggggggggggggg",
  ".gGggggggggGgggggg",
  ".gggggg..gggggg...",
  "..gggg....gggg....",
} }
local CROWN = { x = 6, y = 0, rows = {
  ".o.....o.....o.",
  "oyo...oyo...oyo",
  "oyyo.oyyyo.oyyo",
  "oyyyoyyyyyoyyyo",
  "oyyyyyyqyyyyyyo",
  "oYYYYYYYYYYYYYo",
  "ooooooooooooooo",
} }
local ANGER = { x = 19, y = 1, rows = {
  ".rr.rr.",
  "r..r..r",
  ".rr.rr.",
  "r..r..r",
  ".rr.rr.",
} }

-- text badge: 5x7 letters in white with a one pixel outline
local FONT = {
  G = { ".####", "#....", "#....", "#.###", "#...#", "#...#", ".####" },
  F = { "#####", "#....", "#....", "####.", "#....", "#....", "#...." },
}
local function badge(str, x, y)
  local w = #str * 6 - 1 + 2
  local rows = {}
  for r = 1, 9 do
    local line = {}
    for c = 1, w do line[c] = "." end
    rows[r] = line
  end
  for i = 1, #str do
    local g = FONT[str:sub(i, i)]
    for gy = 1, 7 do
      for gx = 1, 5 do
        if g[gy]:sub(gx, gx) == "#" then
          local cx, cy = 1 + (i - 1) * 6 + gx, 1 + gy
          for dy = -1, 1 do
            for dx = -1, 1 do
              if rows[cy + dy][cx + dx] == "." then rows[cy + dy][cx + dx] = "o" end
            end
          end
          rows[cy][cx] = "w"
        end
      end
    end
  end
  local out = {}
  for r = 1, 9 do out[r] = table.concat(rows[r]) end
  return { x = x, y = y, rows = out }
end

-- emotes ----------------------------------------------------------------------
local EMOTES = {
  { group = "follower", name = "hi", rows = MOUTH_SMILE, overlays = { HAND } },
  { group = "follower", name = "gg", rows = merge(EYES_HAPPY, MOUTH_GRIN), overlays = { badge("GG", 15, 0) } },
  { group = "follower", name = "lul", rows = merge(EYES_HAPPY, MOUTH_LAUGH, { [16] = face("hhbsssssssSssssssbhh"), [17] = face("hhbsssssSSlssssssbhh") }) },
  { group = "follower", name = "pog", rows = merge(MOUTH_OPEN, {
      [11] = face("hhsshhhhsssshhhhsshh"), [12] = face("hhsssssssssssssssshh"),
      [13] = face("hhsseeeesssseeeesshh"), [14] = face("hhsseewesssseewesshh"), [15] = face("hhsseeeesssseeeesshh") }) },
  { group = "follower", name = "f", rows = merge(BROWS_SAD, MOUTH_FROWN, { [16] = face("hhsssssssSsssssbsshh") }), overlays = { badge("F", 19, 0) } },
  { group = "sub", name = "love", rows = merge(MOUTH_SMILE, {
      [13] = face("hhsqqsqqssssqqsqqshh"), [14] = face("hhsqqqqqssssqqqqqshh"),
      [15] = face("hhssqqqssssssqqqsshh"), [16] = face("hhsssqsssSssssqssshh") }) },
  { group = "sub", name = "rage", rows = merge(BROWS_ANGRY, MOUTH_TEETH, { [17] = face("hhsRssssSSlssssRsshh") }), overlays = { ANGER } },
  { group = "sub", name = "cry", rows = merge(BROWS_SAD, EYES_SAD, MOUTH_WOBBLE, {
      [16] = face("hhssbbsssSssssbbsshh"), [17] = face("hhssbbssSSlsssbbsshh"), [18] = face("hhssbbssssssssbbsshh") }) },
  { group = "sub", name = "sip", rows = { [14] = face("hhsshhhhsssshhhhsshh"), [15] = face("hhsseeeesssseeeesshh") }, overlays = { CUP, STEAM } },
  { group = "sub", name = "cool", rows = MOUTH_SMIRK, overlays = { GLASSES } },
  { group = "sub", name = "king", rows = MOUTH_SMILE, overlays = { CROWN } },
}

-- drawing ---------------------------------------------------------------------
local function drawRows(img, rows, ox, oy, width)
  for y, row in ipairs(rows) do
    if width and #row ~= width then error(string.format("row %d '%s' has %d cells, expected %d", y, row, #row, width)) end
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then
        local c = COL[ch]
        if not c then error("unknown palette key " .. ch) end
        local px, py = ox + x - 1, oy + y - 1
        if px >= 0 and py >= 0 and px < img.width and py < img.height then img:drawPixel(px, py, c) end
      end
    end
  end
end

for _, e in ipairs(EMOTES) do
  local rows = {}
  for i = 1, SIZE do
    local r = BASE[i]
    if e.rows and e.rows[i - 1] then r = e.rows[i - 1] end
    rows[i] = r
  end
  local sprite = Sprite(SIZE, SIZE, ColorMode.RGB)
  sprite.layers[1].name = "face"
  local img = Image(SIZE, SIZE, ColorMode.RGB)
  drawRows(img, rows, 0, 0, SIZE)
  for _, ov in ipairs(e.overlays or {}) do drawRows(img, ov.rows, ov.x, ov.y) end
  local cel = sprite.layers[1]:cel(1)
  if cel then sprite:deleteCel(cel) end
  sprite:newCel(sprite.layers[1], 1, img, Point(0, 0))
  sprite:saveAs(OUT .. e.group .. "-" .. e.name .. ".aseprite")
end
print("done: " .. #EMOTES .. " emotes at " .. SIZE .. "x" .. SIZE)
