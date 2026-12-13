--!strict
-- Specs for the bay beach and the sand bank up to the pier (GDD 11, layout A): a player walks from the beach
-- onto the deck without jumping, and the sand never pokes up through the planks.
local Beach = require("../src/shared/Core/Beach")
local L = require("../src/shared/Config/Layout")

local B = L.Beach :: any
local deck = L.Pier.Deck
local STEP = 0.25 -- sampling distance, studs
local MAX_STEP = 1 -- tallest rise a walking (non-jumping) character takes between samples

return {
	["the shoreline bows in toward the land in the middle of the bay"] = function()
		assert(Beach.shoreX(B, 0) == B.ShoreMid)
		assert(math.abs(Beach.shoreX(B, B.ZMax) - B.ShoreEnd) < 1e-9)
		assert(math.abs(Beach.shoreX(B, -B.ZMax) - B.ShoreEnd) < 1e-9)
		assert(Beach.shoreX(B, 60) > Beach.shoreX(B, 0))
	end,
	["the beach meets the land top where it starts"] = function()
		for z = B.ZMin, B.ZMax, 8 do
			local h = Beach.height(B, B.LandX, z)
			assert(math.abs(h - B.DryTop) < 1e-9, `z {z}: {h}`)
		end
	end,
	["the sand is under the water line out at sea"] = function()
		for z = B.ZMin, B.ZMax, 8 do
			local h = Beach.surface(B, deck, Beach.shoreX(B, z) + 6, z)
			assert(h < 0, `z {z}: {h}`)
		end
	end,
	["no step over 1 stud along z = 0 from the beach to the pier head"] = function()
		local prev = Beach.walk(B, deck, B.LandX, 0)
		local x = B.LandX + STEP
		while x <= deck[2] do
			local h = Beach.walk(B, deck, x, 0)
			assert(h - prev <= MAX_STEP, `x {x}: {prev} -> {h}`)
			prev = h
			x += STEP
		end
		assert(prev == deck[5], "ends on the plank top")
	end,
	["the walk up also works off-centre across the deck"] = function()
		for _, z in { -4, -2, 2, 4 } do
			local prev = Beach.walk(B, deck, B.LandX, z)
			local x = B.LandX + STEP
			while x <= deck[1] + 4 do
				local h = Beach.walk(B, deck, x, z)
				assert(h - prev <= MAX_STEP, `z {z} x {x}: {prev} -> {h}`)
				prev = h
				x += STEP
			end
		end
	end,
	["the sand bank stays at or under 3.9 under the planks"] = function()
		local x = deck[1]
		while x <= deck[2] do
			local z = deck[3]
			while z <= deck[4] do
				local h = Beach.surface(B, deck, x, z)
				assert(h <= B.Ramp.Top + 1e-9, `({x}, {z}): {h}`)
				assert(h < deck[5], `({x}, {z}) pokes through: {h}`)
				z += 0.5
			end
			x += 0.5
		end
	end,
	["the bank fades out to the sides"] = function()
		local edge = B.Ramp.HalfWidth + B.Ramp.Fade
		assert(Beach.ramp(B, deck, 0, edge) == -math.huge)
		assert(Beach.ramp(B, deck, 0, -edge - 1) == -math.huge)
		assert(Beach.ramp(B, deck, deck[1], 0) == B.Ramp.Top)
	end,
}
