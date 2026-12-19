--!strict
-- Seafood dip: the steps in order, and the held blend's windows.
local C = require("../src/shared/Config/GameConfig")
local Dip = require("../src/shared/Core/Dip")

local CFG = C.Dip

return {
	["the steps run in order and end with the pour"] = function()
		assert(Dip.next(0, CFG) == CFG.Steps[1])
		assert(Dip.next(#CFG.Steps - 1, CFG) == "Pour" and Dip.next(#CFG.Steps, CFG) == nil)
	end,
	["every blend step has its window, Good before Over"] = function()
		for _, s in CFG.Steps do
			local w = CFG.Blends[s]
			if w then
				assert(w.Good > 0 and w.Good < w.Over, s)
			end
		end
		assert(CFG.Blends.Blend and CFG.Blends.Pulse)
	end,
	["let go early is short, inside is good, held too long pops"] = function()
		local w = CFG.Blends.Blend
		assert(Dip.blend(w.Good / 2, w) == "short")
		assert(Dip.blend((w.Good + w.Over) / 2, w) == "good")
		assert(Dip.blend(w.Over, w) == "over")
	end,
}
