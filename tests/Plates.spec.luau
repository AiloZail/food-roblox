--!strict
-- Plates: a fixed number, none lost, and no group that cannot be fed.
local C = require("../src/shared/Config/GameConfig")
local Plates = require("../src/shared/Core/Plates")

return {
	["one set to start with, more with every set bought"] = function()
		local per = C.Plates.PerSet
		assert(Plates.total(0, per) == per and Plates.total(2, per) == per * 3)
	end,
	["every dish leaves its own dirty plate"] = function()
		for dish in C.Recipes do
			local left = Plates.dirty(dish)
			assert(Plates.isDirty(left) and not Plates.isDirty(dish))
			assert(Plates.dirty(left) == left)
		end
	end,
	["what is not out is clean, never below none"] = function()
		assert(Plates.clean(6, 0) == 6 and Plates.clean(6, 6) == 0 and Plates.clean(6, 9) == 0)
	end,
	["a group too big for the plates goes without some rice, and still gets every dish"] = function()
		local wants, orders = {}, {}
		for i = 1, 4 do
			wants[i] = { "BasilSquid", "SteamedRice" }
			table.move(wants[i], 1, 2, #orders + 1, orders)
		end
		local g = { orders = orders, wants = wants }
		Plates.fit(g, C.Plates.PerSet, C.Recipes)
		assert(#g.orders == 6 and #wants[1] == 2 and #wants[2] == 2 and #wants[3] == 1)
		local dishes = 0
		for _, dish in g.orders do
			dishes += if dish == "BasilSquid" then 1 else 0
		end
		assert(dishes == 4)
		Plates.fit(g, 1, C.Recipes) -- only rice goes
		assert(#g.orders == 4)
	end,
	["the first set feeds the biggest group its dishes"] = function()
		for _, row in C.Customers.GroupSizeMaxByDay do
			assert(row.Max <= C.Plates.PerSet)
		end
	end,
}
