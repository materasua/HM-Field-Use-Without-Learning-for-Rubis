-- HM field use without learning (Ruby). Field interactions: Cut, Rock Smash, Strength, Surf, Waterfall, Dive.

return function(mod)
  local function part(path)
    return assert(load(assert(mod:read(path)), "@" .. mod.id .. "/" .. path))()
  end

  local rules = part("src/rules.lua")
  local engine = part("src/adapters.lua")
  part("src/hooks_script.lua")(mod, rules, engine)
  part("src/hooks_eligibility.lua")(mod, rules, engine)
end
