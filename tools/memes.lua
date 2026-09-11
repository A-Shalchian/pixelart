-- Aseprite batch script: meme emotes for Twitch, 28x28, static and animated.
-- Every emote is a list of frames, every frame a list of parts { grid, x, y }. A grid is rows of letters from PAL,
-- "." transparent. Rows shorter than the grid width are padded on the right. Static emotes have one frame.
-- Run through tools/memes.ps1. Output: one .aseprite per emote in --script-param out=<folder>.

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
  k = "101018", -- black
  w = "ffffff", -- white
  W = "f0f0f4", -- bone, keycap top
  V = "c0c0c8", -- grey
  v = "8a8a96", -- grey dark
  s = "d6a078", -- skin
  S = "b8805a", -- skin shade
  D = "e8c07a", -- doge tan
  d = "c9964a", -- doge tan dark
  c = "f3e3b8", -- doge cream
  p = "f28ca0", -- pink, tongue
  P = "f0a0b0", -- pink light, ears
  g = "6a8a3a", -- komodo green
  G = "4a6a2a", -- komodo dark
  L = "a0b860", -- komodo light
  M = "3a1a20", -- mouth inside
  y = "ffd36b", -- yellow
  O = "ff8a3a", -- orange
  r = "ff4040", -- red
  R = "d84c3a", -- red dark
  E = "5ce08a", -- green
  e = "2f9a5a", -- green dark
  b = "3aa8ff", -- blue
  B = "1e6fd9", -- blue dark
  Q = "b48cff", -- purple
  T = "8a5a3a", -- wood
  t = "6a4028", -- wood dark
}
local COL = {}
for k, v in pairs(PAL) do COL[k] = hex(v) end

local SIZE = 28

-- fonts -----------------------------------------------------------------------
local FONT5 = {
  ["6"] = { "..##.", ".#...", "#....", "####.", "#...#", "#...#", ".###." },
  ["7"] = { "#####", "....#", "...#.", "..#..", ".#...", ".#...", ".#..." },
  G = { ".####", "#....", "#....", "#.###", "#...#", "#...#", ".####" },
}
local FONT3 = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, C = { ".##", "#..", "#..", "#..", ".##" }, D = { "##.", "#.#", "#.#", "#.#", "##." },
  E = { "###", "#..", "##.", "#..", "###" }, H = { "#.#", "#.#", "###", "#.#", "#.#" }, I = { "###", ".#.", ".#.", ".#.", "###" },
  K = { "#.#", "#.#", "##.", "#.#", "#.#" }, L = { "#..", "#..", "#..", "#..", "###" }, M = { "#.#", "###", "###", "#.#", "#.#" },
  N = { "##.", "#.#", "#.#", "#.#", "#.#" }, O = { ".#.", "#.#", "#.#", "#.#", ".#." }, P = { "##.", "#.#", "##.", "#..", "#.." },
  S = { ".##", "#..", ".#.", "..#", "##." }, T = { "###", ".#.", ".#.", ".#.", ".#." }, U = { "#.#", "#.#", "#.#", "#.#", ".#." },
  W = { "#.#", "#.#", "###", "###", "#.#" }, [" "] = { "..", "..", "..", "..", ".." },
}

-- white letters with a one pixel outline, returns a grid
local function badge(str, font, gw, gh)
  local w = 1
  local widths = {}
  for i = 1, #str do
    local g = font[str:sub(i, i)]
    if not g then error("no glyph for " .. str:sub(i, i)) end
    widths[i] = #g[1]
    w = w + widths[i] + 1
  end
  local rows = {}
  for r = 1, gh + 2 do
    rows[r] = {}
    for c = 1, w do rows[r][c] = "." end
  end
  local cx0 = 2
  for i = 1, #str do
    local g = font[str:sub(i, i)]
    for gy = 1, gh do
      for gx = 1, widths[i] do
        if g[gy]:sub(gx, gx) == "#" then
          local cx, cy = cx0 + gx - 1, gy + 1
          for dy = -1, 1 do
            for dx = -1, 1 do
              if rows[cy + dy][cx + dx] == "." then rows[cy + dy][cx + dx] = "o" end
            end
          end
          rows[cy][cx] = "w"
        end
      end
    end
    cx0 = cx0 + widths[i] + 1
  end
  local out = {}
  for r = 1, gh + 2 do out[r] = table.concat(rows[r]) end
  return out
end
local function badge3(str) return badge(str, FONT3, 3, 5) end
local function badge5(str) return badge(str, FONT5, 5, 7) end

-- grid helpers -----------------------------------------------------------------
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
-- puts an outline around every painted cell that touches transparency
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
local function mirror(rows)
  local out = {}
  for i, r in ipairs(rows) do out[i] = r:reverse() end
  return out
end

-- drawings --------------------------------------------------------------------
local DOGE = {
  "...oo..................oo...",
  "..oDDo................oDDo..",
  "..oDDDo..............oDDDo..",
  "..oDDDDooooooooooooooDDDDo..",
  "..oddDDDDDDDDDDDDDDDDDDddo..",
  "..oDDDDDDDDDDDDDDDDDDDDDDo..",
  "..oDDDDDDDDDDDDDDDDDDDDDDo..",
  "..oDDDcccccDDDDDDcccccDDDo..",
  "..oDDckkkkcDDDDDDckkkkcDDo..",
  "..oDDckwkkcDDDDDDckwkkcDDo..",
  "..oDDDcccccDDDDDDcccccDDDo..",
  "..oDDDDDDDDDDDDDDDDDDDDDDo..",
  "..oDDDDDccccccccccccDDDDDo..",
  "..oDDDDccccckkkkcccccDDDDo..",
  "..oDDDDccccckkkkcccccDDDDo..",
  "..oDDDDccccccccccccccDDDDo..",
  "..oDDDDcckccccccccckccDDDDo..",
  "..oDDDDccckkkkkkkkcccDDDDo..",
  "..oDDDDcccckppppkccccDDDDo..",
  "..oDDDDDcccckppkccccDDDDDo..",
  "...oDDDDDcccckkccccDDDDDo...",
  "....oDDDDDccccccccDDDDDo....",
  ".....oDDDDDDDDDDDDDDDDo.....",
  "......oooooooooooooooo......",
}

local SKULL = {
  "........oooooooooooo........",
  "......ooWWWWWWWWWWWWoo......",
  ".....oWWWWWWWWWWWWWWWWo.....",
  "....oWWWWWWWWWWWWWWWWWWo....",
  "...oWWWWWWWWWWWWWWWWWWWWo...",
  "...oWWWWWWWWWWWWWWWWWWWWo...",
  "...oWWWWWWWWWWWWWWWWWWWWo...",
  "...oWWokkkkoWWWWokkkkoWWo...",
  "...oWokkkkkkoWWokkkkkkoWo...",
  "...oWokkkkkkoWWokkkkkkoWo...",
  "...oWokkkkkkoWWokkkkkkoWo...",
  "...oWWokkkkoWWWWokkkkoWWo...",
  "...oWWWooooWWkkWWooooWWWo...",
  "....oWWWWWWWkkkkWWWWWWWo....",
  "....oVWWWWWWWkkWWWWWWWVo....",
  ".....oVWWWWWWWWWWWWWWVo.....",
  ".....oVWWWWWWWWWWWWWWVo.....",
  "......oVWWWWWWWWWWWWVo......",
  "......oooooooooooooooo......",
  "......oWWoWWoWWoWWoWWo......",
  "......oWWoWWoWWoWWoWWo......",
  "......oooooooooooooooo......",
  "......oWWoWWoWWoWWoWWo......",
  "......oWWoWWoWWoWWoWWo......",
  ".......oooooooooooooo.......",
}

local KOMODO = {
  "",
  "",
  ".......oooooooooooo.........",
  ".....ooggggggggggggoo.......",
  "....ogggggggggggggggggo.....",
  "...oggggggggggggggggggggo...",
  "...ogggggokkkkoggggggggggo..",
  "..oggggggokwwkoggggggggggo..",
  "..oggggggokkkkoggggggggggo..",
  "..ogggggggoooogggggggggggo..",
  "..oggggggggggggggggggggggo..",
  "..oGgggggggggggggggggggggo..",
  "..oGGgggggggggggggggggkggo..",
  "..oGGGgggggggggggggggggggo..",
  "..oGGGGooooooooooooooooooo..",
  "..oGGGGoMMwMMwMMwMMwMMwMMo..",
  "..oGGGGoMMMMMMMMMMMMMMMMMo..",
  "..oGGGGoMMMpppppppppMMMMMo..",
  "..oGGGGoMMMMMMMMMMMMMMMMo...",
  "...oGGGoMMwMMwMMwMMwMMwMo...",
  "...oGGGGooooooooooooooooo...",
  "....oGGGLLLLLLLLLLLLLLLo....",
  ".....oGGLLLLLLLLLLLLLLo.....",
  "......oGLLLLLLLLLLLLo.......",
  ".......oooooooooooooo.......",
}

local FKEY = {
  "",
  ".......................yy...",
  "......................OyyO..",
  "......................OyyO..",
  ".......................OO...",
  ".....................oooooo.",
  "..oooooooooooooooo....owwwVo",
  "..oWWWWWWWWWWWWWWo....owwwVo",
  "..oWWWWWWWWWWWWWWo....owwwVo",
  "..oWWWWkkkkkkWWWWo....owwwVo",
  "..oWWWWkkkkkkWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWkkkkkWWWWWo....owwwVo",
  "..oWWWWkkkkkWWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWkkWWWWWWWWo....owwwVo",
  "..oWWWWWWWWWWWWWWo....owwwVo",
  "..oWWWWWWWWWWWWWWo....owwwVo",
  "..oooooooooooooooo....owwwVo",
  "..oVVVVVVVVVVVVVVo....owwwVo",
  "..oVVVVVVVVVVVVVVo....owwwVo",
  "..oooooooooooooooo....owwwVo",
  "......................oooooo",
}

-- fist with the sleeve on the left, knuckles facing right; the right fist is the mirror in a red sleeve
local FIST = {
  "......oooooo....",
  ".....osssssso...",
  "oooooossssssso..",
  "obbbbosssssssSo.",
  "obbbbossssoSoSo.",
  "obbbbossssoSoSo.",
  "obbbbosssssssSo.",
  "ooooooSssssssso.",
  "......oSSSSSSo..",
  ".......oooooo...",
}
local FIST_R = {}
for i, r in ipairs(mirror(FIST)) do FIST_R[i] = r:gsub("b", "R") end
local SPARK = { "y.y", ".y.", "y.y" }

-- green arrow up and to the right, shaft drawn by code
local STONKS = blank(SIZE, SIZE)
do
  for r = 1, 8 do
    for c = 18 + (r - 1), 25 do
      local ch = "E"
      if r == 1 or c == 25 or c == 18 + (r - 1) then ch = "o" end
      setCell(STONKS, c, r, ch)
    end
  end
  for r = 6, 23 do
    local c0 = 28 - r
    for c = c0 - 1, c0 + 1 do
      if getCell(STONKS, c, r) == "." then setCell(STONKS, c, r, "E") end
    end
  end
  for r = 2, 7 do
    for c = 19, 24 do if getCell(STONKS, c, r) == "E" and c > 18 + r then setCell(STONKS, c, r, "e") end end
  end
  outline(STONKS)
end

local GLASSES = {
  ".oooooooooooooooooooooooooo.",
  ".okkkkkkkkkkkkkkkkkkkkkkkko.",
  ".okkkkkkkkkkkkkkkkkkkkkkkko.",
  "..okkkkkkkkkkookkkkkkkkkko..",
  "..okVkkkkkkkookkVkkkkkkko...",
  "...okkkkkkkko..okkkkkkkko...",
  "....okkkkkko....okkkkkko....",
  ".....oooooo......oooooo.....",
}

local CLOWN = {
  "........oooooooooooo........",
  "......oorrOOyyEEbbQQoo......",
  ".....orrrOOOyyEEEbbbQQo.....",
  "....orrrOOoooooooooobbbQQo..",
  "...orrOOowwwwwwwwwwwwobbQQo.",
  "...orrOowwwwwwwwwwwwwwobQQo.",
  "..orrOowwwwwwwwwwwwwwwwobQo.",
  "..orrOowwwwwwwwwwwwwwwwobQo.",
  "..orrowwbbbwwwwwwwwbbbwwoQo.",
  "..orrowwbkbwwwwwwwwbkbwwoQo.",
  "..orrowwbbbwwwwwwwwbbbwwoQo.",
  "..orrowwwwwwwwwwwwwwwwwwoQo.",
  "..orrowwwwwwwwRRwwwwwwwwoQo.",
  "..orrowwwwwwwRRRRwwwwwwwoQo.",
  "..orrowwwwwwwRrRRwwwwwwwoQo.",
  "..orrowwwwwwwwRRwwwwwwwwoQo.",
  "...oowwrwwwwwwwwwwwwwrwwoo..",
  "...owwwwrrwwwwwwwwwwrrwwwo..",
  "...owwwwwrrrrrrrrrrrrwwwwo..",
  "....owwwwwrrrrrrrrrrwwwwo...",
  ".....owwwwwwwwwwwwwwwwo.....",
  "......owwwwwwwwwwwwwwo......",
  ".......oooooooooooooo.......",
}

local TANK = {
  ".............oo.............",
  "............oVVo............",
  "..........oooVVooo..........",
  "..........oVVVVVVo..........",
  "..........oooooooo..........",
  "........ooEEEEEEEEoo........",
  ".......oEEEEEEEEEEEEo.......",
}
for _ = 8, 27 do TANK[#TANK + 1] = ".......oELEEEEEEEEeo......." end
TANK[28] = "........oooooooooooo........"

local CAT_HEAD = {
  "........oo............oo....",
  "........oVVo........oVVo....",
  "........oVVVo......oVVVo....",
  "........oVPVVooooooVVPVo....",
  "........oVVVVVVVVVVVVVVo....",
  ".......oVVVVVVVVVVVVVVVVo...",
  ".......oVVVVVVVVVVVVVVVVo...",
  ".......oVVVkkVVVVVVkkVVVo...",
  ".......oVVkVVkVVVVkVVkVVo...",
  ".......oVVVVVVVVppVVVVVVo...",
  ".......oVVVVVVVkVkVVVVVVo...",
  ".......oVVVVVVVVVVVVVVVVo...",
  "........oVVVVVVVVVVVVVVo....",
  ".........oVVVVVVVVVVVVo.....",
  "..........oooooooooooo......",
}
local PAW = {
  ".oVVo.",
  ".oVVo.",
  "oVVVVo",
  "oVvVVo",
  "oooooo",
}
local TABLE = {
  "oooooooooooooooooooooooooooo",
  "TTTTTTTTTTTTTTTTTTTTTTTTTTTT",
  "tttttttttttttttttttttttttttt",
}

local RAT = {
  "........oooo........oooo....",
  ".......oPPPPo......oPPPPo...",
  ".......oPPPPPo....oPPPPPo...",
  ".......oPPPPPPooooPPPPPPo...",
  ".......oVPPPPVVVVVVPPPPVo...",
  "........oVVVVVVVVVVVVVVo....",
  "........oVVVVVVVVVVVVVVo....",
  ".......oVVVVVVVVVVVVVVVVo...",
  ".......oVVkkkVVVVVVkkkVVo...",
  ".......oVVkwkVVVVVVkwkVVo...",
  ".......oVVVVVVVVVVVVVVVVo...",
  ".......oVVVVVVVVVVVVVVVVo...",
  "........oVVVVVVVVVVVVVVo....",
  ".........oVVVVVVppVVVVo.....",
  "..........oVVVVVVVVVVo......",
  "...........oooooooooo.......",
}

local HAND_UP = {
  "..o.o.o.",
  ".ososos.",
  ".ossssso",
  "osssssso",
  "osssssso",
  ".oSsssSo",
  "..ooooo.",
}

-- emote list --------------------------------------------------------------------
local function static(group, name, parts) return { group = group, name = name, frames = { parts } } end

local EMOTES = {
  static("follower", "hi", { { DOGE, 0, 0 }, { badge3("HI"), 0, 21 } }),
  static("follower", "gg", { { FIST, 0, 13 }, { FIST_R, 13, 13 }, { SPARK, 12, 9 }, { badge5("GG"), 8, 0 } }),
  static("follower", "lul", { { SKULL, 0, 0 } }),
  static("follower", "pog", { { KOMODO, 0, 0 } }),
  static("follower", "f", { { FKEY, 0, 0 } }),
  static("sub", "stonks", { { STONKS, 0, 0 }, { badge3("STONKS"), 1, 21 } }),
  static("sub", "deal", { { GLASSES, 0, 3 }, { badge3("DEAL"), 6, 13 }, { badge3("WITH IT"), 0, 20 } }),
  static("sub", "clown", { { CLOWN, 0, 1 } }),
  static("sub", "copium", { { TANK, 0, 0 }, { badge3("COPIUM"), 1, 15 } }),
  static("sub", "vibe", { { CAT_HEAD, 0, 0 }, { TABLE, 0, 20 }, { PAW, 8, 15 }, { PAW, 17, 15 } }),
  static("sub", "rat", { { RAT, 0, 0 }, { badge3("SUS"), 8, 19 } }),
}

-- animated: bongo cat, head bobs one pixel, paws alternate
do
  local frames = {}
  local seq = { { 0, 15, 17 }, { 1, 17, 15 }, { 0, 15, 17 }, { 1, 17, 15 } }
  for _, s in ipairs(seq) do
    frames[#frames + 1] = { { CAT_HEAD, 0, s[1] }, { TABLE, 0, 20 }, { PAW, 8, s[2] }, { PAW, 17, s[3] } }
  end
  EMOTES[#EMOTES + 1] = { group = "sub", name = "vibe", anim = true, duration = 0.12, frames = frames }
end

-- animated: 6 7, palms up going up and down against each other
do
  local frames = {}
  local ys = { 6, 9, 12, 15, 12, 9 }
  for i, y in ipairs(ys) do
    local other = ys[((i - 1 + 3) % #ys) + 1]
    frames[#frames + 1] = { { HAND_UP, 0, y }, { mirror(HAND_UP), 20, other }, { badge5("6"), 7, 10 }, { badge5("7"), 14, 10 } }
  end
  EMOTES[#EMOTES + 1] = { group = "sub", name = "67", anim = true, duration = 0.1, frames = frames }
end

-- animated: deal with it, glasses drop onto the doge and the text pops
do
  local frames = {}
  local ys = { -8, -4, 0, 3, 5, 6 }
  for _, y in ipairs(ys) do frames[#frames + 1] = { { DOGE, 0, 0 }, { GLASSES, 0, y } } end
  for _ = 1, 8 do frames[#frames + 1] = { { DOGE, 0, 0 }, { GLASSES, 0, 6 }, { badge3("DEAL"), 6, 13 }, { badge3("WITH IT"), 0, 20 } } end
  frames[#frames] = { { DOGE, 0, 0 }, { GLASSES, 0, 6 } }
  EMOTES[#EMOTES + 1] = { group = "sub", name = "deal", anim = true, duration = 0.1, frames = frames }
end

-- render ----------------------------------------------------------------------
local function drawGrid(img, rows, ox, oy)
  for y, row in ipairs(rows) do
    if #row > SIZE + 4 then error(string.format("row %d '%s' is %d wide", y, row, #row)) end
    for x = 1, #row do
      local ch = row:sub(x, x)
      if ch ~= "." then
        local c = COL[ch]
        if not c then error("unknown palette key " .. ch .. " in row '" .. row .. "'") end
        local px, py = ox + x - 1, oy + y - 1
        if px >= 0 and py >= 0 and px < SIZE and py < SIZE then img:drawPixel(px, py, c) end
      end
    end
  end
end

for _, e in ipairs(EMOTES) do
  local sprite = Sprite(SIZE, SIZE, ColorMode.RGB)
  sprite.layers[1].name = "emote"
  for _ = 2, #e.frames do sprite:newEmptyFrame() end
  for f, parts in ipairs(e.frames) do
    sprite.frames[f].duration = e.duration or 0.1
    local img = Image(SIZE, SIZE, ColorMode.RGB)
    for _, part in ipairs(parts) do drawGrid(img, part[1], part[2], part[3]) end
    local cel = sprite.layers[1]:cel(f)
    if cel then sprite:deleteCel(cel) end
    sprite:newCel(sprite.layers[1], f, img, Point(0, 0))
  end
  local suffix = ""
  if e.anim then suffix = "-anim" end
  sprite:saveAs(OUT .. e.group .. "-" .. e.name .. suffix .. ".aseprite")
end
print("done: " .. #EMOTES .. " meme emotes at " .. SIZE .. "x" .. SIZE)
