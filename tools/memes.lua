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
  B = { "##.", "#.#", "##.", "#.#", "##." }, F = { "###", "#..", "##.", "#..", "#.." }, G = { ".##", "#..", "#.#", "#.#", ".##" },
  J = { "..#", "..#", "..#", "#.#", ".#." }, Q = { ".#.", "#.#", "#.#", "##.", ".##" }, R = { "##.", "#.#", "##.", "#.#", "#.#" },
  V = { "#.#", "#.#", "#.#", "#.#", ".#." }, X = { "#.#", "#.#", ".#.", "#.#", "#.#" }, Y = { "#.#", "#.#", ".#.", ".#.", ".#." },
  Z = { "###", "..#", ".#.", "#..", "###" },
  ["0"] = { "###", "#.#", "#.#", "#.#", "###" }, ["1"] = { ".#.", "##.", ".#.", ".#.", "###" }, ["2"] = { "##.", "..#", ".#.", "#..", "###" },
  ["3"] = { "###", "..#", ".##", "..#", "###" }, ["4"] = { "#.#", "#.#", "###", "..#", "..#" }, ["5"] = { "###", "#..", "##.", "..#", "##." },
  ["6"] = { ".##", "#..", "###", "#.#", "###" }, ["7"] = { "###", "..#", ".#.", ".#.", ".#." }, ["8"] = { "###", "#.#", "###", "#.#", "###" },
  ["9"] = { "###", "#.#", "###", "..#", "##." }, ["+"] = { "...", ".#.", "###", ".#.", "..." }, ["?"] = { "##.", "..#", ".#.", "...", ".#." },
  ["!"] = { "#", "#", "#", ".", "#" },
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

-- second batch: cat expressions and more memes, all animated --------------------
local function copyRows(g) local o = {}; for i, r in ipairs(g) do o[i] = r end; return o end
local function anim(group, name, duration, frames)
  EMOTES[#EMOTES + 1] = { group = group, name = name, anim = true, duration = duration, frames = frames }
end

-- cat eye overlays sit at (9, 6), three rows: plain, eye top, eye bottom
local EYES_OPEN = { "VkkkVVVVVVkkkVV", "VkwkVVVVVVkwkVV", "VVVVVVVVVVVVVVV" }
local EYES_WIDE = { "VkkkkVVVVVkkkkV", "VkwwkVVVVVkwwkV", "VkkkkVVVVVkkkkV" }
local EYES_SCARED = { "VkkkkVVVVVkkkkV", "VkkwkVVVVVkkwkV", "VkkkkVVVVVkkkkV" }
local EYES_SAD = { "VVVVVVVVVVVVVVV", "VkVVkVVVVVkVVkV", "VVkkVVVVVVVkkVV" }
local EYES_LINE = { "VVVVVVVVVVVVVVV", "VkkkkVVVVVkkkkV", "VVVVVVVVVVVVVVV" }
local EYES_LEFT = { "VVVVVVVVVVVVVVV", "kkkVVVVVVkkkVVV", "kwkVVVVVVkwkVVV" }
local EYES_RIGHT = { "VVVVVVVVVVVVVVV", "VVVkkkVVVVVVkkk", "VVVkwkVVVVVVkwk" }
local MOUTH_FLAT = { "kkk" }
local MOUTH_FROWN = { "VVV", "kkk" }
local MOUTH_O = { "VkkV", "kMMk", "VkkV" }
local SHADES_S = {
  "ooooooooooooooooo",
  ".okkkkkoookkkkko.",
  "..okkko...okkko..",
  "...ooo.....ooo...",
}
local CAT_BACK = copyRows(CAT_HEAD)
for r = 8, 11 do CAT_BACK[r] = CAT_HEAD[7] end
local CAT_SIDE = {
  "...oo.....oo....",
  "...oVVo..oVVo...",
  "...oVVVooVVVo...",
  "..oVVVVVVVVVVo..",
  ".oVVVVVVVVVVVVo.",
  ".oVVVVVVVVVVVVVo",
  ".oVVVVVVVVVkkVVo",
  ".oVVVVVVVVVkkVVo",
  ".oVVVVVVVVVVVVpo",
  ".oVVVVVVVVVVVVVo",
  ".oVVVVVVVVVVVVo.",
  "..oVVVVVVVVVVo..",
  "...oVVVVVVVVo...",
  "....oooooooo....",
}
local CAT_BODY = {}
for _ = 1, 7 do CAT_BODY[#CAT_BODY + 1] = "oVVVVVVVVVVo" end
local LEGS_TOGETHER = { ".oVVVVo.", ".oVVVVo.", ".oooooo." }
local LEGS_APART = { "oVVo....oVVo", "oVVo....oVVo", "oooo....oooo" }
local PAW_NOSE = { "oooo", "osso", "osso", "oSSo", "oooo" }
local MASK = {
  "ooooooooooooooooo",
  "obbbbbbbbbbbbbbbo",
  "obwbbbbbbbbbbbbbo",
  "obbbbbbbbbbbbbbbo",
  "ooooooooooooooooo",
}
local TANK_S = { ".oo.", "oyyo", "oyyo", "oyyo", "oyyo", "oyyo", "oyyo", ".oo." }
local TEAR = { "b", "b", "b" }
local DROP = { ".b.", "bbb", ".b." }
local SPARK_S = { ".y.", "yyy", ".y." }
local NOTE = { "...o", "...o", "...o", ".ooo", ".ooo" }

-- scuba cat: nose held, other paw waves, knees open and close
do
  local frames = {}
  local seq = { { 0, 8, 0, LEGS_TOGETHER, 13 }, { 1, 7, 1, LEGS_APART, 11 }, { 2, 8, 0, LEGS_TOGETHER, 13 }, { 1, 7, 1, LEGS_APART, 11 } }
  for _, s in ipairs(seq) do
    frames[#frames + 1] = {
      { TANK_S, 23, 12 }, { CAT_BODY, 10, 15 + s[3] }, { s[4], s[5], 22 },
      { CAT_HEAD, 0, s[3] }, { MASK, 8, 4 + s[3] }, { PAW_NOSE, 14, 8 + s[3] }, { HAND_UP, s[1], s[2] },
    }
  end
  anim("sub", "scuba", 0.12, frames)
end

-- huh: wide eyes, head tilts, HUH? blinks
do
  local frames = {}
  for i, dx in ipairs({ 0, 1, 1, 0, -1, -1 }) do
    local f = { { CAT_HEAD, dx, 0 }, { EYES_WIDE, 9 + dx, 6 }, { MOUTH_O, 14 + dx, 10 } }
    if i % 3 ~= 0 then f[#f + 1] = { badge3("HUH?"), 5, 17 } end
    frames[#frames + 1] = f
  end
  anim("sub", "huh", 0.14, frames)
end

-- spin: front, right, back, left
anim("sub", "spin", 0.12, {
  { { CAT_HEAD, 0, 0 }, { EYES_OPEN, 9, 6 } },
  { { CAT_SIDE, 8, 0 } },
  { { CAT_BACK, 0, 0 } },
  { { mirror(CAT_SIDE), 4, 0 } },
})

-- rat jam: headbang with a note
anim("sub", "ratjam", 0.1, {
  { { RAT, 0, 0 }, { NOTE, 23, 1 } },
  { { RAT, 0, 2 }, { NOTE, 24, 3 } },
  { { RAT, 0, 0 }, { NOTE, 23, 5 } },
  { { RAT, 0, 2 }, { NOTE, 24, 3 } },
})

-- icant: skull shakes, tears run
do
  local frames = {}
  for i, dx in ipairs({ 0, 1, 0, -1 }) do
    frames[#frames + 1] = { { SKULL, dx, 0 }, { TEAR, 5 + dx, 11 + i }, { TEAR, 22 + dx, 11 + i } }
  end
  anim("sub", "icant", 0.09, frames)
end

-- banana cat: cat in a banana suit, sad eyes, tears grow
do
  local hood = blank(SIZE, SIZE)
  for y = 3, 17 do
    local inset = 0
    if y == 3 or y == 17 then inset = 3 elseif y == 4 or y == 16 then inset = 1 end
    for x = 5 + inset, 26 - inset do setCell(hood, x, y, "y") end
  end
  for y = 18, 26 do
    local inset = 0
    if y >= 25 then inset = y - 24 end
    for x = 8 + inset, 23 - inset do setCell(hood, x, y, "y") end
  end
  for y = 0, 2 do setCell(hood, 15, y, "G"); setCell(hood, 16, y, "G") end
  outline(hood)
  local frames = {}
  for i = 1, 4 do
    local t = {}
    for k = 1, i * 2 do t[k] = "b" end
    frames[#frames + 1] = { { hood, 0, 0 }, { CAT_HEAD, 0, 3 }, { EYES_SAD, 9, 9 }, { MOUTH_FROWN, 15, 13 }, { t, 11, 12 }, { t, 19, 12 } }
  end
  anim("sub", "banana", 0.15, frames)
end

-- tralalero tralala: shark in sneakers, walking
local SHARK = {
  "..............oo..........",
  ".............oBbo.........",
  "............oBBbbo........",
  "...........oBBbbbbo....oo.",
  "....ooooooBBBbbbbbboooBBo.",
  "..ooBBBBBBBBbbbbbbbbbboo..",
  ".oBBbbbbbbbbbbbbbbbbbbbbo.",
  "oBbbbkbbbbbbbbbbbbbbbbbbbo",
  "obbbbbbbbbbbbbbbbbbbbbbbbo",
  "owwwwwwwwwwwwwwwwwwwwbbbbo",
  ".oMwMwMwMwMwwwwwwwwwbbo...",
  "..oMMMMMMMMwwwwwwwwwbo....",
  "...oooooooowwwwwwwwoo.....",
  "...........oooooooo.......",
}
local LEG = { ".obo.", ".obo.", "oWWWo", "oRRRo", "ooooo" }
do
  local frames = {}
  for i, s in ipairs({ { 0, 14, 12, 14 }, { 1, 12, 14, 12 }, { 0, 14, 12, 14 }, { 1, 12, 14, 12 } }) do
    frames[#frames + 1] = { { SHARK, 1 + s[1], 1 }, { LEG, 4, s[2] }, { LEG, 11, s[3] }, { LEG, 18, s[4] } }
  end
  anim("sub", "shark", 0.12, frames)
end

-- bombardiro crocodilo: croc plane bobs and drops a bomb
local CROCPLANE = {
  "......................ooo.",
  ".....................oVVVo",
  "....................oVVVVo",
  "..oooooooooooooooooooVVVVo",
  ".oggggggoVVVVVVVVVVVVVVVVo",
  "ogggkggggoVVVVVVVVVVVVVVo.",
  "oggggggggoVVVVVVVVVVVVVVo.",
  "owMwMwMwMoVVVVVVVVVVVVVo..",
  "ogggggggggooooooooooooo...",
  ".ooooooooo.oVVVVVVVVo.....",
  "...........ooooooooo......",
}
local BOMB = { ".o.", "oko", "oko", ".o." }
anim("sub", "croc", 0.12, {
  { { CROCPLANE, 1, 4 }, { BOMB, 14, 16 } },
  { { CROCPLANE, 1, 5 }, { BOMB, 14, 19 } },
  { { CROCPLANE, 1, 4 }, { BOMB, 14, 22 } },
  { { CROCPLANE, 1, 3 }, { BOMB, 14, 25 } },
})

-- tung tung tung sahur: log with a bat
local LOG = { ".oooooooo." }
for r = 1, 22 do
  local row = "oTTTTTTTTo"
  if r == 2 or r == 10 or r == 18 then row = "oTtTTTTTto" end
  if r == 5 or r == 6 then row = "oTTkTTTkTo" end
  if r == 8 then row = "oTTkkkkTTo" end
  LOG[#LOG + 1] = row
end
LOG[#LOG + 1] = ".oooooooo."
local BAT_V = { ".oo." }
for _ = 1, 9 do BAT_V[#BAT_V + 1] = "otto" end
BAT_V[#BAT_V + 1] = "oyyo"; BAT_V[#BAT_V + 1] = "oyyo"; BAT_V[#BAT_V + 1] = ".oo."
local BAT_H = { ".ooooooooooo.", "oyyttttttttto", "oyyttttttttto", ".ooooooooooo." }
local ARM = { "oTTo", "oTTo" }
anim("sub", "sahur", 0.12, {
  { { LOG, 9, 2 }, { ARM, 18, 11 }, { BAT_V, 21, 0 } },
  { { LOG, 10, 2 }, { ARM, 19, 11 }, { BAT_V, 22, 1 } },
  { { LOG, 9, 2 }, { ARM, 5, 14 }, { BAT_H, 0, 21 } },
  { { LOG, 9, 3 }, { ARM, 5, 15 }, { BAT_H, 0, 22 } },
})

-- ballerina cappuccina: coffee cup with a tutu, twirls
local CUP_B = {
  "..oooooooooooo..",
  ".owwwwwwwwwwwwo.",
  ".oTTTTTTTTTTTTo.",
  "oTTTTTTTTTTTTTTo",
  "oWWWWWWWWWWWWWWo",
  ".oWWWWWWWWWWWWo.",
  ".oWWkWWWWWWkWWo.",
  ".oWWkWWWWWWkWWo.",
  ".oWWWWWWWWWWWWo.",
  ".oWWWWWppWWWWWo.",
  "..oWWWWWWWWWWo..",
  "..oooooooooooo..",
}
local HANDLE = { "ooo", "oWo", "oWo", "ooo" }
local TUTU_WIDE = { "...oooooooooooooooooo...", ".oppppppppppppppppppppo.", "oppppppppppppppppppppppo", ".oooooooooooooooooooooo." }
local TUTU_MID = { ".....oooooooooooooo.....", "...oppppppppppppppppo...", "..opppppppppppppppppo...", "...oooooooooooooooooo..." }
local TUTU_NARROW = { ".......oooooooooooo.....", ".....oppppppppppppo.....", ".....oppppppppppppo.....", ".....oooooooooooooo....." }
local LEGS_B = { "oso..oso", "oso..oso", "oso..oso", "oko..oko", "ooo..ooo" }
anim("sub", "cappuccina", 0.12, {
  { { CUP_B, 6, 3 }, { HANDLE, 21, 6 }, { TUTU_WIDE, 2, 15 }, { LEGS_B, 10, 19 } },
  { { CUP_B, 6, 2 }, { HANDLE, 21, 5 }, { TUTU_MID, 2, 14 }, { LEGS_B, 10, 18 } },
  { { CUP_B, 6, 3 }, { HANDLE, 21, 6 }, { TUTU_NARROW, 2, 15 }, { LEGS_B, 10, 19 } },
  { { CUP_B, 6, 2 }, { HANDLE, 21, 5 }, { TUTU_MID, 2, 14 }, { LEGS_B, 10, 18 } },
})

-- aura farming: cool cat, +1000 AURA floats up with sparkles
do
  local frames = {}
  -- head sits low, "+1000" then "AURA" float up through the empty top rows
  for i = 1, 8 do
    local f = { { CAT_HEAD, 0, 13 }, { SHADES_S, 8, 19 } }
    if i <= 4 then f[#f + 1] = { badge3("+1000"), 2, 12 - i * 3 } else f[#f + 1] = { badge3("AURA"), 5, 12 - (i - 4) * 3 } end
    f[#f + 1] = { SPARK_S, (i * 7) % 25, 14 + (i * 5) % 12 }
    frames[#frames + 1] = f
  end
  anim("sub", "aura", 0.12, frames)
end

-- sleep: eyes shut, Z rises
do
  local frames = {}
  local zs = { { 22, 6 }, { 24, 2 }, { 26, -2 } }
  for i = 1, 4 do
    local f = { { CAT_HEAD, 0, 8 }, { EYES_LINE, 9, 14 } }
    for k = 1, math.min(i, 3) do f[#f + 1] = { badge3("Z"), zs[k][1], zs[k][2] + (4 - i) * 2 } end
    frames[#frames + 1] = f
  end
  anim("sub", "sleep", 0.2, frames)
end

-- sweat: scared eyes, drop falls
do
  local frames = {}
  for i = 1, 4 do
    frames[#frames + 1] = { { CAT_HEAD, 0, 4 }, { EYES_SCARED, 9, 10 }, { MOUTH_FLAT, 15, 14 }, { DROP, 23, 4 + i * 3 } }
  end
  anim("sub", "sweat", 0.12, frames)
end

-- clap: paws come together, spark on contact
anim("sub", "clap", 0.1, {
  { { HAND_UP, 1, 6 }, { mirror(HAND_UP), 19, 6 }, { badge3("CLAP"), 5, 18 } },
  { { HAND_UP, 5, 5 }, { mirror(HAND_UP), 15, 5 }, { badge3("CLAP"), 5, 18 } },
  { { HAND_UP, 7, 5 }, { mirror(HAND_UP), 13, 5 }, { SPARK_S, 12, 0 }, { SPARK_S, 2, 2 }, { SPARK_S, 23, 2 }, { badge3("CLAP"), 5, 18 } },
  { { HAND_UP, 5, 5 }, { mirror(HAND_UP), 15, 5 }, { badge3("CLAP"), 5, 18 } },
})

-- pray: paws together, sparkle blinks
anim("sub", "pray", 0.25, {
  { { CAT_HEAD, 0, 1 }, { HAND_UP, 6, 17 }, { mirror(HAND_UP), 14, 17 }, { SPARK_S, 2, 3 } },
  { { CAT_HEAD, 0, 1 }, { HAND_UP, 6, 17 }, { mirror(HAND_UP), 14, 17 }, { SPARK_S, 23, 6 } },
})

-- modcheck: eyes dart left and right
anim("sub", "modcheck", 0.15, {
  { { CAT_HEAD, 0, 4 }, { EYES_LEFT, 9, 10 }, { badge3("?"), 2, 0 } },
  { { CAT_HEAD, 0, 4 }, { EYES_OPEN, 9, 10 } },
  { { CAT_HEAD, 0, 4 }, { EYES_RIGHT, 9, 10 }, { badge3("?"), 21, 0 } },
  { { CAT_HEAD, 0, 4 }, { EYES_OPEN, 9, 10 } },
})

-- cooked: pan on fire
local PAN = { "..oooooooooooooooo......", ".okkkkkkkkkkkkkkkkoVVVVo", ".okkkkkkkkkkkkkkkkoVVVVo", "..oooooooooooooooo.oooo." }
local FLAME_A = {
  "......y..........",
  ".....OyO....y....",
  "....OyyyO..OyO...",
  "...OyyyyyOOyyyO..",
  "..OyyyyyyyyyyyyO.",
  "..OyyyyyyyyyyyyO.",
  ".OOyyyyyyyyyyyyOO",
}
local FLAME_B = {
  "..y.........y....",
  ".OyO.......OyO...",
  ".OyyO.....OyyO...",
  "..OyyyO..OyyyyO..",
  "..OyyyyyOOyyyyyO.",
  ".OyyyyyyyyyyyyyyO",
  ".OOOyyyyyyyyyyOO.",
}
anim("sub", "cooked", 0.1, {
  { { FLAME_A, 5, 9 }, { PAN, 2, 16 }, { badge3("COOKED"), 1, 0 } },
  { { FLAME_B, 5, 9 }, { PAN, 2, 16 }, { badge3("COOKED"), 1, 0 } },
  { { FLAME_A, 6, 10 }, { PAN, 2, 16 }, { badge3("COOKED"), 1, 0 } },
  { { FLAME_B, 4, 9 }, { PAN, 2, 16 }, { badge3("COOKED"), 1, 0 } },
})

-- baked potato with ski goggles
local POTATO = {
  "......oooooooooo......",
  "....ooTTTTTTTTTToo....",
  "...oTTTTTTTTTTTTTTo...",
  "..oTTTTTTTTTTTTTTTTo..",
  ".oToooooooooooooooooTo",
  ".oTokOOOOOOkkOOOOOOkTo",
  ".oTokOwOOOOkkOOwOOOkTo",
  ".oTokOOOOOOkkOOOOOOkTo",
  ".oTTkkkkkkkkkkkkkkkTTo",
  ".oTTTTTTTTTTTTTTTTTTTo",
  ".oTTTTTTtTTTTTTTtTTTTo",
  ".oTTTTTTTkTTTTkTTTTTTo",
  ".oTTTTTTTTkkkkTTTTTTTo",
  "..oTTTtTTTTTTTTTtTTTo.",
  "..oTTTTTTTTTTTTTTTTTo.",
  "...oTTTTTTTTTTTTTTTo..",
  "....ooTTTTTTTTTToo....",
  "......oooooooooo......",
}
local STEAM = { "w..w", ".ww.", "w..w" }
anim("sub", "potato", 0.15, {
  { { POTATO, 3, 6 }, { STEAM, 8, 1 } },
  { { POTATO, 3, 7 }, { STEAM, 9, 0 } },
  { { POTATO, 3, 8 }, { STEAM, 15, 1 } },
  { { POTATO, 3, 7 }, { STEAM, 16, 0 } },
})

-- sadge: one tear falls
do
  local frames = {}
  for i = 1, 4 do
    frames[#frames + 1] = { { CAT_HEAD, 0, 4 }, { EYES_SAD, 9, 10 }, { MOUTH_FROWN, 15, 14 }, { TEAR, 11, 11 + i * 3 } }
  end
  anim("sub", "sadge", 0.15, frames)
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
