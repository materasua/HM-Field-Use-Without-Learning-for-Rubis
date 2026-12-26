-- Field interactions: the ROM scripts ask "checkpartymove" who knows the move.
return function(mod, rules, engine)
  mod.hooks:wrap("script.command", function(next, ctx, op, row)
    local yield = next(ctx, op, row)
    if op ~= "checkpartymove" then return yield end

    local hm = rules.HMS[tonumber(row and row[1]) or 0]
    local vm = ctx and (ctx.vm or ctx.runner)
    if not (hm and vm) then return yield end

    -- Somebody really knows the move: keep the game's own choice.
    if engine.scriptResult(vm) ~= rules.NOBODY then return yield end
    if not (engine.hasItem(hm.item) and engine.hasBadge(vm, hm.badge)) then return yield end

    local slot, species = rules.representative(engine.party())
    if slot then engine.setScriptUser(vm, slot, species) end
    return yield
  end)
end
