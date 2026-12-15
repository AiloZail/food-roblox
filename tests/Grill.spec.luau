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
	["salt fish takes half as long again as the prawns: raw at 5 s a side, cooked at 7.5"] = function()
		local fish = {
			DownPerSecond = 0.1333,
			UpPerSecond = 0.0027,
			Cooked = 1,
			BurnStart = 1.5,
			Burnt = 2.2,
		}
		assert(
			Grill.state(Grill.advance(Grill.advance({ 0, 0 }, 1, 5, fish), 2, 5, fish), fish)
				== "raw"
		)
		assert(
			Grill.state(Grill.advance(Grill.advance({ 0, 0 }, 1, 7.6, fish), 2, 7.6, fish), fish)
				== "cooked"
		)
	end,
	["salt packing: covered only once every stretch head to tail is rubbed enough"] = function()
		local c, done = Grill.rub({ 0, 0, 0 }, 1, 5, 2)
		assert(c[1] == 2 and not done)
		c, done = Grill.rub(c, 2, 2, 2)
		assert(not done)
		c, done = Grill.rub(c, 3, 1.5, 2)
		assert(not done and c[3] == 1.5)
		c, done = Grill.rub(c, 3, 0.5, 2)
		assert(done)
		assert(select(2, Grill.rub(c, 9, 1, 2)) == true) -- off the fish: nothing changes
	end,
}
