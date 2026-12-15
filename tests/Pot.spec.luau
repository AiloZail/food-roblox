--!strict
local C = require("../src/shared/Config/GameConfig")
local Pot = require("../src/shared/Core/Pot")

local CFG = C.Pot
local LONG = 5 -- every boil in the config is shorter than this + its own time

local function upTo(name: string): Pot.Pot
	local pot = { step = 0, ruined = false }
	for _, s in CFG.Steps do
		pot = assert(Pot.add(pot, s.Add, LONG + 10, CFG), s.Add)
		if s.Add == name then
			break
		end
	end
	return pot
end

return {
	["the steps in order finish the soup"] = function()
		local pot = upTo("Lime")
		assert(Pot.state(pot, CFG) == "done" and Pot.next(pot, 0, CFG) == nil)
	end,
	["as in the real recipes: heads out before the herbs, milk after the prawns, off before the lime"] = function()
		local at = {}
		for i, s in CFG.Steps do
			at[s.Add] = i
		end
		assert(at.Heads < at.Scoop and at.Scoop < at.Herbs and at.Herbs < at.Paste)
		assert(at.Paste < at.Prawn and at.Prawn < at.Milk and at.Milk < at.Off)
		assert(at.Off < at.Fish and at.Off < at.Lime)
	end,
	["it has to boil before the next thing"] = function()
		local pot = upTo("Heads")
		assert(Pot.next(pot, 0, CFG) == "Wait" and Pot.add(pot, "Scoop", 0, CFG) == nil)
		assert(Pot.add(pot, "Wait", 0, CFG) == nil)
		assert(Pot.cooked(pot, 0, CFG) == 0 and Pot.cooked(pot, 99, CFG) == 1)
		assert(Pot.next(pot, CFG.Steps[1].Boil :: number, CFG) == "Scoop")
		assert(Pot.add(pot, "Herbs", 99, CFG) == nil)
	end,
	["it boils over only with the fire on"] = function()
		assert(Pot.foam({ step = 0, ruined = false }, 999, CFG) == 0)
		local pot = upTo("Prawn")
		local boil = CFG.Steps[pot.step].Boil :: number
		assert(Pot.foam(pot, boil + CFG.FoamStart, CFG) == 0)
		assert(Pot.foam(pot, boil + CFG.RuinSeconds, CFG) == 1)
		assert(Pot.foam(upTo("Off"), 999, CFG) == 0)
		assert(Pot.next({ step = 3, ruined = true }, 99, CFG) == nil)
	end,
}
