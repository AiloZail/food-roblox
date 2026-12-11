--!strict
-- Diving rules: zones by depth, oxygen drain, bag weight. Plain numbers only.

local Dive = {}

--- Zone name for a depth in studs below the surface (0 = surface). Zones are
--- [MinDepth, MaxDepth); anything deeper than the last zone counts as the last.
function Dive.zoneFor(
	depth: number,
	zones: { [string]: { MinDepth: number, MaxDepth: number } }
): string
	local deepestName, deepestMax = "Shallow", -math.huge
	for name, z in zones do
		if depth >= z.MinDepth and depth < z.MaxDepth then
			return name
		end
		if z.MaxDepth > deepestMax then
			deepestName, deepestMax = name, z.MaxDepth
		end
	end
	return if depth < 0 then "Shallow" else deepestName
end

function Dive.drain(oxygen: number, dt: number, zone: string, oxCfg: any, extraMul: number): number
	local mul = oxCfg.ZoneDrainMultiplier[zone] or 1
	return math.max(0, oxygen - oxCfg.DrainPerSecond * mul * extraMul * dt)
end

--- Index of the most severe warning crossed (1 = first warn), or 0 for none.
function Dive.warnLevel(oxygen: number, tank: number, warnFractions: { number }): number
	if tank <= 0 then
		return #warnFractions
	end
	local level = 0
	for i, f in warnFractions do
		if oxygen / tank <= f then
			level = i
		end
	end
	return level
end

function Dive.canCarry(currentKg: number, itemKg: number, capacityKg: number): boolean
	return currentKg + itemKg <= capacityKg + 1e-9
end

--- Swim speed: overweight past the bag capacity slows the diver.
function Dive.swimSpeed(
	base: number,
	finsMul: number,
	bagKg: number,
	bagCap: number,
	overMul: number
): number
	local s = base * finsMul
	if bagKg > bagCap * 0.999 then
		s *= overMul
	end
	return s
end

--- Move as much of the bag as fits into the hold. Returns (movedToHold, leftInBag).
--- Items are { name, kg } records; order is kept so the oldest catch goes first.
function Dive.deposit(bag: { any }, holdKg: number, holdCap: number): ({ any }, { any })
	local moved, left = {}, {}
	for _, item in bag do
		if holdKg + item.kg <= holdCap + 1e-9 then
			holdKg += item.kg
			table.insert(moved, item)
		else
			table.insert(left, item)
		end
	end
	return moved, left
end

return Dive
