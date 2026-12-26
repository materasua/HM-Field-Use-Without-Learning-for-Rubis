-- Every access to engine internals lives here (checked against v0.4.10).
local Engine = {}

local VAR_SPECIES = 0x8004

local function session()
  return require("src.core.game3.runtime").getSession()
end

function Engine.party()
  local s = session()
  return s and s.party or {}
end

function Engine.hasItem(item)
  local s = session()
  if not (s and s.bag) then return false end
  return require("src.core.game3.bag").has(s.bag, item, 1)
end

-- vm is nil outside a running script.
function Engine.hasBadge(vm, badge)
  local store = vm and vm.store or require("src.core.game3.scripting.space").store
  return require("src.core.game3.field_moves").hasBadge(
    { store = store, ctx = vm and vm.ctx, session = session() }, badge)
end

function Engine.scriptResult(vm)
  local ids = require("src.core.game3.scripting.ctx")
  return require("src.core.game3.scripting.flags").getVar(vm.store, vm.ctx, ids.VAR_RESULT)
end

function Engine.setScriptUser(vm, slot, species)
  local ids = require("src.core.game3.scripting.ctx")
  local Flags = require("src.core.game3.scripting.flags")
  Flags.setVar(vm.store, vm.ctx, ids.VAR_RESULT, slot)
  Flags.setVar(vm.store, vm.ctx, VAR_SPECIES, species)
end

return Engine
