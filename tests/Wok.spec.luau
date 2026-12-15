--!strict
-- Stir-fry wok: order of the ingredients, tosses, what flies out, burning, and what a short plate is paid.
local C = require("../src/shared/Config/GameConfig")
local Wok = require("../src/shared/Core/Wok")

local CFG = C.Wok
local GOOD = (CFG.FlickMin + CFG.FlickMax) / 2

local function cook(speed: number): Wok.Pan
	local pan = Wok.empty()
	for _, s in CFG.Steps do
		pan = assert(Wok.add(pan, s.Add, CFG), s.Add)
		for _ = 1, s.Toss do
			pan = Wok.toss(pan, speed, CFG)
		end
	end
	return pan
end

return {
	["every step with good tosses is done and loses nothing"] = function()
		local pan = cook(GOOD)
		assert(Wok.state(pan, CFG) == "done" and pan.lost == 0 and Wok.next(pan, CFG) == nil)
	end,
	["the squid waits for the chilli, and for the toss after it"] = function()
		local pan = Wok.empty()
		assert(Wok.add(pan, "Squid", CFG) == nil)
		pan = assert(Wok.add(pan, "Paste", CFG))
		assert(Wok.next(pan, CFG) == "Toss" and Wok.add(pan, "Squid", CFG) == nil)
		assert(Wok.next(Wok.toss(pan, GOOD, CFG), CFG) == "Squid")
	end,
	["a soft flick turns nothing, the limits themselves are good"] = function()
		local pan = assert(Wok.add(Wok.empty(), "Paste", CFG))
		assert(Wok.toss(pan, CFG.FlickMin - 0.01, CFG).tossed == 0)
		assert(Wok.toss(pan, CFG.FlickMin, CFG).tossed == 1)
		assert(Wok.toss(pan, CFG.FlickMax, CFG).lost == 0)
	end,
	["one wild toss is still served, two are cooked again"] = function()
		local pan = assert(Wok.add(Wok.empty(), "Paste", CFG))
		pan = Wok.toss(pan, 99, CFG)
		assert(pan.lost == CFG.SpillMost and Wok.state(pan, CFG) == "cooking")
		assert(Wok.state(Wok.toss(pan, 99, CFG), CFG) == "spilled")
	end,
	["burnt or spilled takes nothing more"] = function()
		local pan = cook(GOOD)
		pan.burnt = true
		assert(Wok.state(pan, CFG) == "burnt" and Wok.next(pan, CFG) == nil)
	end,
	["it darkens before it is burnt"] = function()
		assert(Wok.burn(CFG.BurnStart, CFG) == 0 and Wok.burn(CFG.BurnSeconds, CFG) == 1)
		assert(Wok.burn((CFG.BurnStart + CFG.BurnSeconds) / 2, CFG) == 0.5)
	end,
	["a plate short of a fifth is paid a fifth less"] = function()
		assert(Wok.pay(50, 0) == 50 and Wok.pay(50, 0.2) == 40)
	end,
	["a full plate never upsets a guest"] = function()
		assert(not Wok.upset(0, 0) and Wok.upset(0.2, 0.1) and not Wok.upset(0.2, 0.5))
	end,
}
