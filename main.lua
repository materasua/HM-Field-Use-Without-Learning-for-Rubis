-- Allows Ruby's field HMs without teaching them to a party member.
-- Badge and field-context checks remain in the native FieldMoves routines.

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

local function firstUsablePartyMon(party)
  if type(party) ~= "table" then return nil end
  for index = 1, #party do
    local mon = party[index]
    -- Pokémon entries may be engine-backed objects, not plain Lua tables.
    if mon ~= nil and not mon.isEgg and not mon.egg then
      return mon
    end
  end
  return nil
end

local function handleRubyFieldObject(next, game, target)
  if type(target) ~= "table" or type(target.def) ~= "table" then
    return next()
  end

  local Profile = require("src.core.game3.profile")
  local Field = require("src.core.game3.field")
  local FieldMoves = require("src.core.game3.field_moves")
  local session = Field.getSession()
  local profile = Profile.forSession(session)

  -- Ruby's native field-move scripts otherwise bypass Field.interact's
  -- graphics-based Cut / Rock Smash handling.
  if not profile or profile.id ~= "ruby"
      or not (profile.field and profile.field.fieldMoveScripts) then
    return next()
  end

  local gfx = target.def.graphicsId or target.def.gfx

  -- Strength needs an explicit first activation. Once active, let Ruby's
  -- native event script handle subsequent boulder interactions and movement.
  if gfx == FieldMoves.GFX_IDS.PUSHABLE_BOULDER then
    local Space = require("src.core.game3.scripting.space")
    local ctx = {
      party = session and session.party,
      store = Space.store,
      session = session,
      facingObject = target,
    }
    local result = FieldMoves.tryStrengthOW(ctx)

    if result.alreadyActive then
      return next()
    end

    local Message = require("src.ui.game3.message")
    if result.ask then
      local Choice = require("src.ui.game3.choice")
      Message.show(result.ask, function()
        Choice.yesNo(function(yes)
          if yes then
            Field.executeFieldMove(result)
          else
            Message.close()
          end
        end)
      end)
      return true
    end

    if result.text then
      Message.show(result.text)
      return true
    end

    return next()
  end

  local moveContext = {
    party = session and session.party,
    store = require("src.core.game3.scripting.space").store,
    session = session,
    facingObject = target,
  }

  local result
  if gfx == FieldMoves.GFX_IDS.CUT_TREE then
    result = FieldMoves.tryCutOW(moveContext)
  elseif gfx == FieldMoves.GFX_IDS.ROCK_SMASH_ROCK then
    result = FieldMoves.tryRockSmashOW(moveContext)
  else
    return next()
  end

  local Message = require("src.ui.game3.message")
  if result.ask then
    local Choice = require("src.ui.game3.choice")
    Message.show(result.ask, function()
      Choice.yesNo(function(yes)
        if yes then
          Field.executeFieldMove(result)
        else
          Message.close()
        end
      end)
    end)
    return true
  end

  if result.text then
    Message.show(result.text)
    return true
  end

  return next()
end

return function(mod)
  -- A real party member is supplied as the animation/user stand-in.
  -- The native field-move routines still enforce badges and context.
  mod.hooks:wrap("fieldmove.eligibility", function(next, moveId, ctx)
    local mon = next(moveId, ctx)
    if mon ~= nil or not HM_IDS[moveId] then return mon end

    local party = ctx and ctx.party
    mon = firstUsablePartyMon(party)
    if mon then return mon end

    -- Ruby's RSE water-script path calls partyMoveUser without a field
    -- context. Recover the active session party for that caller.
    if party == nil or #party == 0 then
      local ok, Field = pcall(require, "src.core.game3.field")
      local session = ok and Field.getSession and Field.getSession() or nil
      local sessionParty = session and session.party
      if sessionParty ~= party then
        mon = firstUsablePartyMon(sessionParty)
        if mon then return mon end
      end
    end

    -- Some callers expose the save party separately; only return an entry
    -- that is also a member of the party supplied to the field-move routine.
    local saveParty = ctx and ctx.save and ctx.save.party
    if type(saveParty) == "table" and type(party) == "table" then
      for _, candidate in ipairs(saveParty) do
        if candidate and not candidate.isEgg and not candidate.egg then
          for _, member in ipairs(party) do
            if rawequal(candidate, member) then return candidate end
          end
        end
      end
    end

    return nil
  end)

  -- Ruby event objects with native field-move scripts bypass the normal
  -- object-GFX branch for Cut and Rock Smash. Strength remains native.
  mod.hooks:wrap("world.talk", function(next, game, target)
    return handleRubyFieldObject(next, game, target)
  end)
end
