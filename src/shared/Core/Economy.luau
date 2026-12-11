--!strict
-- Shop tiers, chef XP and card multipliers.

local Economy = {}

--- Cost of the next tier, or nil when maxed. `owned` is the tier already bought (0 = none).
function Economy.nextCost(tiers: { number }, owned: number): number?
	return tiers[owned + 1]
end

--- Add XP; returns (level, xpIntoLevel). Next level needs perLevel * level.
function Economy.addXp(
	level: number,
	xp: number,
	gain: number,
	perLevel: number,
	maxLevel: number
): (number, number)
	xp += gain
	while level < maxLevel and xp >= perLevel * level do
		xp -= perLevel * level
		level += 1
	end
	if level >= maxLevel then
		xp = 0
	end
	return level, xp
end

--- Product of `key` across held event cards (cards without it count as 1).
function Economy.cardMul(held: { string }, events: any, key: string): number
	local m = 1
	for _, name in held do
		local e = events[name]
		if e and type(e[key]) == "number" then
			m *= e[key]
		end
	end
	return m
end

--- Sum of `key` across held event cards.
function Economy.cardSum(held: { string }, events: any, key: string): number
	local s = 0
	for _, name in held do
		local e = events[name]
		if e and type(e[key]) == "number" then
			s += e[key]
		end
	end
	return s
end

--- Two cards to offer: one Menu card whose recipe exists, one Event card,
--- neither already held. Falls back to two events when no menu card is usable.
function Economy.offer(
	held: { string },
	cards: any,
	recipes: any,
	rng: (number, number) -> number
): { string }
	local isHeld = {}
	for _, n in held do
		isHeld[n] = true
	end
	local menus, events = {}, {}
	for _, n in cards.Menu do
		if recipes[n] and not isHeld[n] then
			table.insert(menus, n)
		end
	end
	for n, e in cards.Event do
		local needs = e.RequiresRecipe
		if not isHeld[n] and (needs == nil or recipes[needs] ~= nil) then
			table.insert(events, n)
		end
	end
	table.sort(events)
	local out = {}
	if #menus > 0 then
		table.insert(out, table.remove(menus, rng(1, #menus)) :: string)
	end
	while #out < 2 and #events > 0 do
		table.insert(out, table.remove(events, rng(1, #events)) :: string)
	end
	return out
end

return Economy
