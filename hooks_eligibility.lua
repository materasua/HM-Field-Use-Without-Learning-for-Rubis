-- Checks the engine makes before starting a script (in Ruby: Surf on water).
return function(mod, rules, engine)
  mod.hooks:wrap("fieldmove.eligibility", function(next, moveId, ctx)
    local mon = next(moveId, ctx)
    local hm = rules.HMS[tonumber(moveId) or 0]
    if mon or not (hm and ctx and ctx.party) then return mon end
    if not (engine.hasItem(hm.item) and engine.hasBadge(nil, hm.badge)) then return mon end

    local slot = rules.representative(ctx.party)
    return slot and ctx.party[slot + 1] or mon
  end)
end
