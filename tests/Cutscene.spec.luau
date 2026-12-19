--!strict
-- The opening ride: where the truck is along its path at time t.
local Cutscene = require("../src/shared/Core/Cutscene")
local Cfg = require("../src/shared/Config/Cutscene")

local P = { { 0, 0, 0 }, { 0, 0, 10 }, { 10, 0, 10 } }
local L = { 2, 3 }

local function near(a: number, b: number): boolean
	return math.abs(a - b) < 1e-6
end

return {
	["the ride lasts the sum of its legs"] = function()
		assert(Cutscene.total(L) == 5)
	end,
	["starts at the first point, ends at the last, clamped outside the ride"] = function()
		local a, b = Cutscene.at(P, L, -1), Cutscene.at(P, L, 99)
		assert(near(a[1], 0) and near(a[3], 0))
		assert(near(b[1], 10) and near(b[3], 10))
	end,
	["passes through every middle point"] = function()
		-- the ease is symmetric, so the middle of the ride is t = 2.5 eased onto 2.5; find t where eased time = 2
		local lo, hi = 0, 5
		for _ = 1, 60 do
			local m = (lo + hi) / 2
			local k = m / 5
			if 5 * k * k * (3 - 2 * k) < 2 then
				lo = m
			else
				hi = m
			end
		end
		local p = Cutscene.at(P, L, lo)
		assert(near(p[1], 0) and math.abs(p[3] - 10) < 1e-4)
	end,
	["heading is a flat unit vector, along the first leg at the start, the last at the end"] = function()
		local x, z = Cutscene.heading(P, L, 0)
		assert(near(x * x + z * z, 1))
		assert(z > 0.9)
		x, z = Cutscene.heading(P, L, 5)
		assert(x > 0.9)
	end,
	["the real path has one leg per gap and ends at the shop"] = function()
		assert(#Cfg.Legs == #Cfg.Path - 1)
		local e = Cutscene.at(Cfg.Path, Cfg.Legs, Cutscene.total(Cfg.Legs))
		local last = Cfg.Path[#Cfg.Path]
		assert(near(e[1], last[1]) and near(e[3], last[3]))
		assert(#Cfg.Seats >= 4 and #Cfg.HopOff >= 4)
	end,
}
