--!strict
-- What may lie on the cards and the equipment stall (GDD 9). Pure: the rng (lo, hi) -> integer is passed in.

local Cards = {}

type Rng = (number, number) -> number

--- `n` different keys out of a pool of key -> weight; the heavier come up more often.
function Cards.draw(pool: { [string]: number }, n: number, rng: Rng): { string }
	local keys, total = {}, 0
	for key, weight in pool do
		if weight > 0 then
			table.insert(keys, key)
			total += weight
		end
	end
	table.sort(keys) -- the same rng gives the same draw
	local out = {}
	while #out < n and #keys > 0 do
		local at = rng(1, total)
		for i, key in keys do
			at -= pool[key]
			if at <= 0 then
				table.insert(out, key)
				table.remove(keys, i)
				total -= pool[key]
				break
			end
		end
	end
	return out
end

--- How often a thing comes up on the stall: the weight of the first rarity tier its price is under (GameConfig.Shop.Rarity)
function Cards.rarity(price: number, tiers: { { Below: number?, Weight: number } }): number
	for _, t in tiers do
		if t.Below == nil or price < t.Below then
			return t.Weight
		end
	end
	return 0
end

--- Special cards: each held once; one that takes back walkouts only when there are some, again and again.
function Cards.special(
	events: any,
	held: { string },
	walkouts: number,
	recipes: any
): { [string]: number }
	local pool = {}
	for name, e in events do
		local fits = e.RequiresRecipe == nil or recipes[e.RequiresRecipe] ~= nil
		if e.Forgive then
			fits = fits and walkouts > 0
		elseif table.find(held, name) then
			fits = false
		end
		if fits then
			pool[name] = 1
		end
	end
	return pool
end

--- Menu cards: recipes the kitchen can cook and the shop does not know yet.
function Cards.menu(
	menu: { string },
	known: { [string]: boolean },
	recipes: any
): { [string]: number }
	local pool = {}
	for _, dish in menu do
		if recipes[dish] and not known[dish] then
			pool[dish] = 1
		end
	end
	return pool
end

--- What the equipment seller may bring: the cards picked (twice = twice as often) and what a known recipe cannot be
--- cooked without; nothing that is already bought to its last tier (`left`).
function Cards.seller(
	picked: { [string]: number },
	known: { [string]: boolean },
	recipes: any,
	left: (string) -> boolean
): { [string]: number }
	local pool = table.clone(picked)
	for dish, r in recipes do
		local needs = r.RequiresAppliance
		if needs and known[dish] then
			pool[needs] = math.max(pool[needs] or 0, 1)
		end
	end
	for key in pool do
		if not left(key) then
			pool[key] = nil
		end
	end
	return pool
end

--- The card with the most votes; an even vote is drawn by lot (user 2026-12-16). Nil when nobody voted.
function Cards.winner(votes: { string }, rng: Rng): string?
	local count, most = {}, 0
	for _, name in votes do
		count[name] = (count[name] or 0) + 1
		most = math.max(most, count[name])
	end
	local best = {}
	for name, n in count do
		if n == most then
			best[name] = 1
		end
	end
	return Cards.draw(best, 1, rng)[1]
end

return Cards
