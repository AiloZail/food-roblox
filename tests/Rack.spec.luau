--!strict
-- The condiment rack: in reach only right beside the stove and facing the same way; it slides to the stove's end.
local Rack = require("../src/shared/Core/Rack")

local CFG = { Slide = 1.8, Reach = 5, Deep = 1.5 }

return {
	["beside the stove, on the cook's right or left"] = function()
		local at, side = Rack.place({ -34.3, -24.8, 2 }, { -39.9, -24.7, 2 }, CFG) -- the cook faces -Z: +X is right
		assert(side == 1 and math.abs(at - 1.8) < 1e-6, `{at} {side}`)
		at, side = Rack.place({ -45.5, -24.8, 2 }, { -39.9, -24.7, 2 }, CFG)
		assert(side == -1 and math.abs(at + 1.8) < 1e-6, `{at} {side}`)
	end,
	["the same on every wall"] = function()
		for rot = 0, 3 do
			local a = rot * math.pi / 2
			local _, side = Rack.place(
				{ 0, 0, rot },
				{ 5.6 * math.cos(a), -5.6 * math.sin(a), rot },
				CFG
			)
			assert(side == 1, `rot {rot}: {side}`)
		end
	end,
	["too far, turned away, behind, or no stove: the bottle has to be fetched"] = function()
		for _, stove in { { 9, 0, 0 }, { 5.6, 0, 1 }, { 0, 4, 0 } } do
			local _, side = Rack.place({ 0, 0, 0 }, stove, CFG)
			assert(side == nil, `{stove[1]} {stove[2]}`)
		end
		local at, side = Rack.place({ 0, 0, 0 }, nil, CFG)
		assert(at == 0 and side == nil)
	end,
}
