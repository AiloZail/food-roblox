--!strict
-- Recipe matching. A station holds a multiset of ingredients; order never matters.

local Recipes = {}

local function counts(list: { string }): { [string]: number }
	local c = {}
	for _, n in list do
		c[n] = (c[n] or 0) + 1
	end
	return c
end

--- Is `have` a sub-multiset of `need`? (Could more ingredients still complete it?)
local function within(have: { [string]: number }, need: { [string]: number }): boolean
	for n, k in have do
		if (need[n] or 0) < k then
			return false
		end
	end
	return true
end

local function sameCounts(a: { [string]: number }, b: { [string]: number }): boolean
	return within(a, b) and within(b, a)
end

--- The recipe these contents complete at this station, or nil.
function Recipes.match(
	contents: { string },
	station: string,
	known: { [string]: boolean },
	recipes: any
): string?
	local have = counts(contents)
	for name, r in recipes do
		if known[name] and r.Station == station and sameCounts(have, counts(r.Ingredients)) then
			return name
		end
	end
	return nil
end

--- Can these contents still become some known recipe at this station?
function Recipes.isPrefix(
	contents: { string },
	station: string,
	known: { [string]: boolean },
	recipes: any
): boolean
	local have = counts(contents)
	for name, r in recipes do
		if known[name] and r.Station == station and within(have, counts(r.Ingredients)) then
			return true
		end
	end
	return false
end

--- Dishes customers may order tonight: known recipes whose appliance is owned, without the sides (rice comes with a dish).
function Recipes.menu(
	known: { [string]: boolean },
	owned: { [string]: number },
	recipes: any
): { string }
	local out = {}
	for name, r in recipes do
		if
			known[name]
			and not r.Side
			and (r.RequiresAppliance == nil or (owned[r.RequiresAppliance] or 0) > 0)
		then
			table.insert(out, name)
		end
	end
	table.sort(out)
	return out
end

--- What the market sells: the ingredients of every known recipe and of the sides.
function Recipes.goods(known: { [string]: boolean }, recipes: any): { [string]: boolean }
	local out = {}
	for dish, r in recipes do
		if known[dish] or r.Side then
			for _, list in { r.Ingredients, r.Extras or {} } do
				for _, item in list do
					out[item] = true
				end
			end
		end
	end
	return out
end

--- The least money that still makes one dish of `menu`, buying only what `stock` lacks. More than the shop has = it
--- can never earn again, the run is lost (user 2026-12-16 "ให้แพ้ไปเลย").
function Recipes.cheapest(
	menu: { string },
	recipes: any,
	stock: { [string]: number },
	price: (string) -> number
): number
	local least = math.huge
	for _, dish in menu do
		local cost = 0
		for _, list in { recipes[dish].Ingredients, recipes[dish].Extras or {} } do
			for _, item in list do -- a dish never takes two of one thing
				if (stock[item] or 0) <= 0 then
					cost += price(item)
				end
			end
		end
		least = math.min(least, cost)
	end
	return least
end

--- The dish the hands are closest to (most of its ingredients held, then fewest missing), and its first missing
--- ingredient (nil = complete); a tie goes by name. nil when the hands hold nothing for any dish.
function Recipes.nearest(hand: { string }, needs: { [string]: { string } }): (string?, string?)
	local best: string?, lack: string? = nil, nil
	local most, fewest = 0, math.huge
	for name, list in needs do
		local held, first = 0, nil
		for _, item in list do
			if table.find(hand, item) then
				held += 1
			else
				first = first or item
			end
		end
		local out = #list - held
		local even = held == most and held > 0
		if
			held > most
			or (even and (out < fewest or (out == fewest and best ~= nil and name < best)))
		then
			best, lack, most, fewest = name, first, held, out
		end
	end
	return best, lack
end

return Recipes
