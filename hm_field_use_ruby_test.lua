-- Headless, no ROM needed. Run from a gen1recomp v0.4.10 checkout:
--   MOD_DIR=/path/to/mod luajit /path/to/mod/tests/hm_field_use_ruby_test.lua
package.path = "./?.lua;./?/init.lua;" .. package.path

local T = require("tests.modkit")
local Loader = require("src.mods.Loader")
local Version = require("src.core.GameVersion")
local Versions = require("src.import.gba.versions")
local Profile = require("src.core.game3.profile")
local Runtime = require("src.core.game3.runtime")
local Space = require("src.core.game3.scripting.space")
local Ctx = require("src.core.game3.scripting.ctx")
local Flags = require("src.core.game3.scripting.flags")
local Ops = require("src.core.game3.scripting.ops_a")
local Bag = require("src.core.game3.bag")
local FieldMoves = require("src.core.game3.field_moves")

Version.set("ruby"); Versions.select("ruby"); Profile.reset()
-- Minimal item table: the real one is extracted from the ROM.
require("src.core.game3.items_data").installPack({ count = 1,
  items = (function()
    local t = {}
    for id = 339, 346 do t[id] = { id = id, name = "HM" .. (id - 338), pocket = "tmCase" } end
    return t
  end)() })

local dir = os.getenv("MOD_DIR") or "."
local files = {}
for _, path in ipairs({ "manifest.json", "main.lua", "src/rules.lua",
    "src/adapters.lua", "src/hooks_script.lua", "src/hooks_eligibility.lua" }) do
  local f = assert(io.open(dir .. "/" .. path, "rb"))
  files["mods/hm_field_use_ruby/" .. path] = f:read("*a")
  f:close()
end

local session = { version = "ruby", party = {}, flags = {}, vars = {}, options = {} }
local data = T.sdk.gen3Data()
local game = { data = data, session = session, save = { position = {} },
  options = session.options, phase = "field", input = {} }
session.game = game
Runtime.active, Runtime.session, Runtime._game = true, session, game
Space.store = session

local loader = Loader.new({ fs = T.sdk.memfs(files), generation = 3,
  version = "ruby", dev = true })
loader.game = game
T.eq(loader:load(data), true, "mod loads")
T.eq(#loader.errors, 0, "no load error: " .. tostring(loader.errors[1] and loader.errors[1].message or loader.errors[1]))

local function mon(species, moves, isEgg)
  return { species = species, moves = moves or {}, isEgg = isEgg, hp = 10, maxHp = 10 }
end

local function check(opts)
  session.party = opts.party or { mon(16), mon(4) }
  session.flags = {}
  session.bag = Bag.new()
  if opts.badge then Flags.setFlag(session, nil, FieldMoves.badgeFlag("CUT"), true) end
  if opts.hm then session.bag.stacks["339"] = 1 end -- no ROM item pack here
  local vm = { ctx = Ctx.new({ version = "ruby" }), store = session }
  Ops.dispatch(vm, { op = "checkpartymove", [1] = opts.move or 15 })
  return Flags.getVar(session, vm.ctx, Ctx.VAR_RESULT), Flags.getVar(session, vm.ctx, 0x8004)
end

T.check(FieldMoves.badgeFlag("CUT") ~= nil, "Ruby Cut badge flag resolves")
local slot, species = check({ badge = true, hm = true })
T.eq(slot, 0, "HM + badge: first mon is the user")
T.eq(species, 16, "its species is given to the script")
T.eq(check({ hm = true }), 6, "no badge: refused")
T.eq(check({ badge = true }), 6, "no HM: refused")
T.eq(check({}), 6, "nothing: refused")
T.eq(check({ badge = true, hm = true, party = { mon(412, {}, true), mon(4) } }), 1, "egg skipped")
T.eq(check({ badge = true, hm = true, party = {} }), 6, "empty party")
T.eq(check({ badge = true, hm = true, party = { mon(412, {}, true) } }), 6, "eggs only")
T.eq(check({ party = { mon(16), mon(4, { 15 }) } }), 1, "a mon that knows Cut keeps vanilla behaviour")
T.eq(check({ badge = true, hm = true, move = 19 }), 6, "Fly is not covered yet")

-- Every covered HM: needs its own badge AND its own item.
local HMS = { CUT = { 15, 339 }, SURF = { 57, 341 }, STRENGTH = { 70, 342 },
  ROCK_SMASH = { 249, 344 }, WATERFALL = { 127, 345 }, DIVE = { 291, 346 } }
local function prepare(badge, item, party)
  session.party = party or { mon(16), mon(4) }
  session.flags = {}
  session.bag = Bag.new()
  if badge then Flags.setFlag(session, nil, FieldMoves.badgeFlag(badge), true) end
  if item then session.bag.stacks[tostring(item)] = 1 end
end
local function script(move)
  local vm = { ctx = Ctx.new({ version = "ruby" }), store = session }
  Ops.dispatch(vm, { op = "checkpartymove", [1] = move })
  return Flags.getVar(session, vm.ctx, Ctx.VAR_RESULT)
end
for name, hm in pairs(HMS) do
  prepare(name, hm[2]); T.eq(script(hm[1]), 0, name .. ": HM + badge")
  T.check(FieldMoves.partyMoveUser(session.party, name) == session.party[1], name .. ": eligible")
  prepare(nil, hm[2]); T.eq(script(hm[1]), 6, name .. ": no badge")
  T.check(not FieldMoves.partyMoveUser(session.party, name), name .. ": not eligible without badge")
  prepare(name, nil); T.eq(script(hm[1]), 6, name .. ": no HM")
  T.check(not FieldMoves.partyMoveUser(session.party, name), name .. ": not eligible without HM")
end

-- Surf: the engine's own gate in front of the ROM script.
local Field = require("src.core.game3.field")
local Collision = require("src.core.game3.collision")
local Player = require("src.core.game3.player")
Field._session, Collision.isWater = session, function() return true end
Player.surfing, Player.underwater = false, false
prepare("SURF", 341)
T.eq(Field.rseWaterScript(0, 0, 0), "EventScript_UseSurf", "water: Surf script starts")
prepare("SURF", nil)
T.eq(Field.rseWaterScript(0, 0, 0), nil, "water: nothing without HM03")
prepare(nil, 341)
T.eq(Field.rseWaterScript(0, 0, 0), nil, "water: nothing without badge")
T.eq(#loader.errors, 0, "no runtime error")

T.finish("hm_field_use_ruby")
