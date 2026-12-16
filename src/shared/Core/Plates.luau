--!strict
-- The shop's plates (GDD 6): a fixed number of them, washed to be used again. Only the plates that are out (with food, in
-- hands, on tables, waiting to be washed) are counted; every other one is clean on its shelf, so none can ever be lost.

local Plates = {}

--- How many the shop owns, with `bought` sets on top of the first.
function Plates.total(bought: number, perSet: number): number
	return (1 + bought) * perSet
end

function Plates.clean(total: number, out: number): number
	return math.max(0, total - out)
end

--- What a dish leaves behind: its plate, dirty, with that dish's own leftovers (Icons.DishModel). A dirty one stays as it is.
function Plates.dirty(dish: string): string
	return if Plates.isDirty(dish) then dish else "Dirty" .. dish
end

function Plates.isDirty(dish: string): boolean
	return string.sub(dish, 1, 5) == "Dirty"
end

--- One group never needs more plates than the shop has: its meal could not be finished. Rice is left out, from the last
--- guest on, until it fits. Changes the group (Core.Forecast).
function Plates.fit(
	group: { orders: { string }, wants: { { string } } },
	total: number,
	recipes: any
)
	for k = #group.wants, 1, -1 do
		local want = group.wants[k]
		for i = #want, 1, -1 do
			if #group.orders > total and recipes[want[i]].Side then
				table.remove(group.orders, table.find(group.orders, want[i]))
				table.remove(want, i)
			end
		end
	end
end

return Plates
