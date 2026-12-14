--!strict
-- Grilled prawn skewer: cooks side by side, must be flipped, black is burnt.
local Grill = require("../src/shared/Core/Grill")

local CFG = {
	DownPerSecond = 0.2,
	UpPerSecond = 0.004,
	Cooked = 1,
	BurnStart = 1.5,
	Burnt = 2.2,
	HitFrac = 0.9,
	GoodFrac = 0.4,
}

return {
	["never flipped stays raw: the top side barely cooks"] = function()
		local s = Grill.advance({ 0, 0 }, 1, 7, CFG)
		assert(Grill.state(s, CFG) == "raw")
	end,
	["five seconds a side is cooked"] = function()
		local s = Grill.advance(Grill.advance({ 0, 0 }, 1, 5, CFG), 2, 5, CFG)
		assert(Grill.state(s, CFG) == "cooked")
	end,
	["left too long on one side is burnt even if the other side is raw"] = function()
		local s = Grill.advance({ 0, 0 }, 2, 11, CFG)
		assert(Grill.state(s, CFG) == "burnt")
	end,
	["browning but not black is still served"] = function()
		local s = Grill.advance(Grill.advance({ 0, 0 }, 1, 9, CFG), 2, 5, CFG)
		assert(Grill.state(s, CFG) == "cooked")
		assert(Grill.look(s[1], CFG) > 1 and Grill.look(s[1], CFG) < 2)
	end,
	["doneness stops at black and never runs backwards"] = function()
		local s = Grill.advance({ 0, 0 }, 1, 100, CFG)
		assert(s[1] == CFG.Burnt)
		assert(Grill.advance(s, 1, -5, CFG)[1] == CFG.Burnt)
	end,
	["advance does not change the pair it was given"] = function()
		local s = { 0, 0 }
		Grill.advance(s, 1, 5, CFG)
		assert(s[1] == 0)
	end,
	["a stab through the middle of a prawn lying across the stick is clean"] = function()
		assert(Grill.stab(0.05, 0.2, 0.5, CFG) == "good")
	end,
	["lying along the stick it still sticks, but not cleanly"] = function()
		assert(Grill.stab(0, 0.5, 0.2, CFG) == "ok")
	end,
	["off the edge of the body it misses, from either side"] = function()
		assert(Grill.stab(0.48, 0.2, 0.5, CFG) == nil)
		assert(Grill.stab(-0.48, 0.2, 0.5, CFG) == nil)
	end,
}
