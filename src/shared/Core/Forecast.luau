--!strict
-- Customers: how many groups tonight, their sizes and orders, patience and tips.
-- Randomness comes in as `rng(lo, hi) -> integer` so specs can pin it.

local Forecast = {}

-- orders: everything the group ordered; wants: the same, guest by guest
export type Group = { size: number, orders: { string }, wants: { { string } } }

local function playerIndex(players: number, list: { any }): any
	return list[math.clamp(players, 1, #list)]
end

--- Number of groups on `day` for `players` players (before card multipliers).
function Forecast.groupCount(
	day: number,
	players: number,
	cfg: any,
	endless: any,
	runDays: number
): number
	local d = math.clamp(day, 1, runDays)
	local t = if runDays > 1 then (d - 1) / (runDays - 1) else 0
	local base = cfg.GroupsDay1 + (cfg.GroupsDay15 - cfg.GroupsDay1) * t
	if day > runDays then
		base += (day - runDays) * endless.ExtraGroupsPerDay
	end
	return math.max(1, math.floor(base * playerIndex(players, cfg.PlayerCountMultiplier) + 0.5))
end

function Forecast.maxGroupSize(day: number, rows: { { FromDay: number, Max: number } }): number
	local m = 1
	for _, row in rows do
		if day >= row.FromDay then
			m = row.Max
		end
	end
	return m
end

--- Seconds of patience per stage, the same for any player count. Endless days shave a fraction off each day.
--- `orders` (WaitFood only): the group's dishes; each adds its recipe's WaitSeconds to cfg.WaitFoodBaseSeconds.
function Forecast.patience(
	day: number,
	cfg: any,
	endless: any,
	runDays: number,
	orders: { string }?,
	recipes: any?
): number
	local p = cfg.PatienceSecondsPerStage
	if orders then
		p = cfg.WaitFoodBaseSeconds
		for _, dish in orders do
			p += recipes[dish].WaitSeconds or 0
		end
	end
	if day > runDays then
		p *= endless.PatienceMulPerDay ^ (day - runDays)
	end
	return p
end

--- Build tonight's groups. Every member orders one dish from `menu`, and steamed rice with it as often as that dish's
--- `RiceChance` says (kitchen-steps ✅: rice goes with some dishes, and nobody orders it alone).
function Forecast.groups(
	count: number,
	maxSize: number,
	sizeBonus: number,
	menu: { string },
	recipes: any,
	rng: (number, number) -> number
): { Group }
	local out = {}
	if #menu == 0 then
		return out
	end
	for _ = 1, count do
		local size = math.min(rng(1, maxSize) + sizeBonus, 4)
		local orders, wants = {}, {}
		for i = 1, size do
			local dish = menu[rng(1, #menu)]
			wants[i] = { dish }
			local chance = recipes[dish].RiceChance
			if chance and rng(1, 100) <= chance * 100 then
				table.insert(wants[i], "SteamedRice")
			end
			table.move(wants[i], 1, #wants[i], #orders + 1, orders)
		end
		table.insert(out, { size = size, orders = orders, wants = wants })
	end
	return out
end

--- Dish counts the board shows: true count +/- variance, never below 0.
function Forecast.board(
	groups: { Group },
	variance: number,
	rng: (number, number) -> number
): { [string]: number }
	local truth: { [string]: number } = {}
	for _, g in groups do
		for _, dish in g.orders do
			truth[dish] = (truth[dish] or 0) + 1
		end
	end
	local shown = {}
	for dish, n in truth do
		shown[dish] = math.max(0, n + rng(-variance, variance))
	end
	return shown
end

function Forecast.customers(groups: { Group }): number
	local n = 0
	for _, g in groups do
		n += g.size
	end
	return n
end

--- Tip for one dish, scaled by how much patience was left (0..1).
function Forecast.tip(price: number, patienceLeft: number, maxTipFraction: number): number
	return math.floor(price * maxTipFraction * math.clamp(patienceLeft, 0, 1) + 0.5)
end

return Forecast
