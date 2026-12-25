-- Standalone: luajit tests/hm_field_use_ruby_test.lua
package.path = "./?.lua;./?/init.lua;" .. package.path

local T = require("tests.modkit")
local Runtime = require("src.mods.Runtime")
local Data = require("src.core.Data")
Data:load()

local run = T.sdk.loadMod(".", { data = Data })
T.eq(#run.errors, 0, "loads clean (" .. tostring(run.errors[1]) .. ")")

local party = {
  { species = "PIKACHU", moves = {}, isEgg = false },
  { species = "MUDKIP", moves = {}, isEgg = false },
}

local function vanilla(moveId, ctx)
  for slot, mon in ipairs(ctx.party or {}) do
    for _, known in ipairs(mon.moves or {}) do
      if known == moveId then return mon, slot - 1 end
    end
  end
  return nil, 6
end

local function eligible(moveId, members)
  return Runtime.call("fieldmove.eligibility", vanilla, moveId, { party = members })
end

local mon, slot = eligible(15, party)
T.eq(mon, party[1], "Cut can use a representative without being learned")
T.eq(slot, 0, "representative slot is returned")

mon, slot = eligible(57, party)
T.eq(mon, party[1], "Surf can use the representative")

mon, slot = eligible(15, {
  { species = "EGG", moves = {}, isEgg = true },
  { species = "MUDKIP", moves = {}, isEgg = false },
})
T.eq(mon.species, "MUDKIP", "eggs are skipped")
T.eq(slot, 1, "non-egg slot is preserved")

local known = { species = "SWELLOW", moves = { 15 }, isEgg = false }
mon, slot = eligible(15, { known, party[1] })
T.eq(mon, known, "a Pokémon that knows the HM keeps vanilla priority")
T.eq(slot, 0, "vanilla slot is preserved")

mon, slot = eligible(33, party)
T.eq(mon, nil, "ordinary field moves are not granted")
T.eq(slot, 6, "ordinary field move fallback is unchanged")

mon, slot = eligible(15, {})
T.eq(mon, nil, "empty party does not invent an HM user")
T.eq(slot, 6, "empty-party fallback remains vanilla")

run.release()
T.finish("hm_field_use_ruby")
