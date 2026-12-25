-- Allows Ruby's HMs in the field without teaching them to a party member.
-- Native field-move routines retain badge, location and event checks.

local HM_IDS = {
  [15]  = true, -- CUT
  [19]  = true, -- FLY
  [57]  = true, -- SURF
  [70]  = true, -- STRENGTH
  [148] = true, -- FLASH
  [249] = true, -- ROCK_SMASH
  [127] = true, -- WATERFALL
  [291] = true, -- DIVE
}

return function(mod)
  mod.hooks:wrap("fieldmove.eligibility", function(next, moveId, ctx)
    local mon, slot = next(moveId, ctx)
    if mon ~= nil then return mon, slot end
    if not HM_IDS[moveId] then return mon, slot end

    local party = ctx and ctx.party
    if type(party) ~= "table" then return nil, 6 end

    for index = 1, #party do
      local candidate = party[index]
      if candidate and not candidate.isEgg and not candidate.egg then
        return candidate, index - 1
      end
    end

    return nil, 6
  end)
end
