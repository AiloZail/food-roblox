--!strict
-- Specs for the loose queue huddle (Core/Huddle). Paths are relative to tests/.
local Huddle = require("../src/shared/Core/Huddle")

-- same numbers as CustomerLook.Huddle (that file uses Roblox types, so it is not loaded here)
local cfg: Huddle.Config = {
	Spacing = 2.55,
	Shapes = {
		{ { 0, 0 } },
		{ { -0.5, 0.05 }, { 0.45, -0.3 } },
		{ { -0.55, 0 }, { 0.5, 0.15 }, { 0.05, -0.85 } },
		{ { -0.6, 0 }, { 0.45, 0.2 }, { -0.3, -0.95 }, { 0.7, -0.75 } },
		{ { -0.6, 0.05 }, { 0.5, 0.2 }, { -0.95, -0.85 }, { 0.15, -0.9 }, { 1.1, -0.65 } },
		{
			{ -0.6, 0.05 },
			{ 0.5, 0.2 },
			{ -0.95, -0.85 },
			{ 0.15, -0.9 },
			{ 1.1, -0.65 },
			{ -0.4, -1.8 },
		},
	},
	Jitter = { 0.35, 0.3 },
	Drift = 0.6,
	Turn = { 0.25, 0.6 },
	YawJitter = 12,
	Ring = 2.8,
	-- made-up reaches: the spec checks the rule, not the real numbers
	Radius = { Big = 2.6, Mid = 2.0, Small = 1.2 },
	ApartPasses = 20,
}
local KINDS = { "Big", "Mid", "Small" }

local function gap(a: Huddle.Spot, b: Huddle.Spot): number
	return math.sqrt((a.side - b.side) ^ 2 + (a.fwd - b.fwd) ^ 2)
end

return {
	["one spot per guest for groups of 1 to 8"] = function()
		for n = 1, 8 do
			local s = Huddle.spots(n, 1234, cfg)
			assert(#s == n, `size {n} gave {#s}`)
		end
	end,
	["the same seed gives the same huddle (a group keeps its shape as the queue moves)"] = function()
		local a, b = Huddle.spots(4, 777, cfg), Huddle.spots(4, 777, cfg)
		for k = 1, 4 do
			assert(a[k].side == b[k].side and a[k].fwd == b[k].fwd and a[k].yaw == b[k].yaw)
		end
	end,
	["guests never stand inside each other (at least 1.4 studs apart, any seed)"] = function()
		for seed = 1, 300 do
			for n = 2, 8 do
				local s = Huddle.spots(n, seed, cfg)
				for i = 1, n do
					for j = i + 1, n do
						local d = gap(s[i], s[j])
						assert(d >= 1.4, `seed {seed} size {n}: guests {i},{j} only {d} apart`)
					end
				end
			end
		end
	end,
	["with kinds, every two friends stand at least their two reaches apart (any seed, any mix)"] = function()
		for seed = 1, 2000 do
			local n = 2 + seed % 3
			local kinds = {}
			for k = 1, n do
				kinds[k] = KINDS[(seed * 7 + k * 3) % 3 + 1]
			end
			local s = Huddle.spots(n, seed, cfg, kinds)
			for i = 1, n do
				for j = i + 1, n do
					local need = cfg.Radius[kinds[i]] + cfg.Radius[kinds[j]]
					local d = gap(s[i], s[j])
					assert(
						d >= need - 1e-6,
						`seed {seed} size {n}: guests {i},{j} {d} apart, need {need}`
					)
				end
			end
		end
	end,
	["pushing apart keeps the shape of a seed"] = function()
		local kinds = { "Big", "Big", "Mid", "Small" }
		local a, b = Huddle.spots(4, 4242, cfg, kinds), Huddle.spots(4, 4242, cfg, kinds)
		for k = 1, 4 do
			assert(a[k].side == b[k].side and a[k].fwd == b[k].fwd and a[k].yaw == b[k].yaw)
		end
	end,
	["depth covers every guest's reach toward the door and away from it"] = function()
		local kinds = { "Big", "Small", "Mid" }
		local s = Huddle.spots(3, 99, cfg, kinds)
		local front, rear = Huddle.depth(s, kinds, cfg)
		for k, p in s do
			local r = cfg.Radius[kinds[k]]
			assert(p.fwd + r <= front + 1e-9 and r - p.fwd <= rear + 1e-9, `guest {k} sticks out`)
		end
		assert(front > 0 and rear > 0)
	end,
	["not a grid: guests do not all face the door"] = function()
		local turned = 0
		for seed = 1, 50 do
			for _, p in Huddle.spots(3, seed, cfg) do
				if math.abs(p.yaw) > math.rad(8) then
					turned += 1
				end
			end
		end
		assert(turned > 50, `only {turned} of 150 guests turned`)
	end,
	["nobody turns their back on the door (within 100 degrees of it)"] = function()
		for seed = 1, 300 do
			for _, p in Huddle.spots(4, seed, cfg) do
				assert(math.abs(p.yaw) <= math.rad(100), `seed {seed}: yaw {math.deg(p.yaw)}`)
			end
		end
	end,
	["the group stays near its centre (within 5 studs, 6 guests)"] = function()
		for seed = 1, 300 do
			for _, p in Huddle.spots(6, seed, cfg) do
				assert(
					math.abs(p.side) <= 5 and math.abs(p.fwd) <= 5,
					`seed {seed}: {p.side},{p.fwd}`
				)
			end
		end
	end,
}
