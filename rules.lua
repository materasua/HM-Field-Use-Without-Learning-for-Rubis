-- Pure rules: no engine access here.
local Rules = {}

Rules.NOBODY = 6 -- PARTY_SIZE: the ROM scripts' "no user" result

-- move id -> HM item and badge key (pokeruby include/constants)
Rules.HMS = {
  [15] = { item = 339, badge = "CUT" },          -- HM01
  [57] = { item = 341, badge = "SURF" },         -- HM03
  [70] = { item = 342, badge = "STRENGTH" },     -- HM04
  [249] = { item = 344, badge = "ROCK_SMASH" },  -- HM06
  [127] = { item = 345, badge = "WATERFALL" },   -- HM07
  [291] = { item = 346, badge = "DIVE" },        -- HM08
}

-- First non-egg party member; returns its 0-based slot and species.
function Rules.representative(party)
  for i = 1, 6 do
    local mon = party[i]
    local species = mon and tonumber(mon.species) or 0
    if species == 0 then break end
    if not mon.isEgg and not mon.egg then return i - 1, species end
  end
  return nil
end

return Rules
