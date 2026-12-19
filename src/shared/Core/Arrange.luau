--!strict
-- Arrange - where shop items may stand. Three rules (GDD ✅):
--   1. each kind stands only in its zone (kitchen gear in the kitchen, tables in the dining room, decor anywhere)
--   2. no two footprints overlap, and nothing stands on a fixed blocker
--   3. from each zone's entry a person can still walk to every item and every keep point (doors, hatch)
-- Plain numbers only: x/z studs, rects as {x0, z0, x1, z1}. The same walk grid gives guests their route.

export type Rect = { number }
export type Item = { id: string, kind: string, x: number, z: number, rot: number }
export type Spec = {
	Cell: number,
	Zones: { [string]: { Rect } },
	Entries: { [string]: { number } },
	Keep: { [string]: { { number } } },
	Blockers: { [string]: { Rect } },
	Sizes: { [string]: { number } },
	ZoneOf: { [string]: string },
}

local Arrange = {}

local REACH = 2 -- cells: how close a walkable cell must come to an item to use it

--- Floor items from the saved/replicated layout map: id -> {x, z, rot}. Gear in a counter spot ({x, z, rot, counter, spot})
--- stands on the counter, not the floor: it is left out (Arrange.tops).
function Arrange.fromLayout(map: { [string]: { number } }): { Item }
	local out = {}
	for id, v in map do
		if not v[4] then
			table.insert(
				out,
				{ id = id, kind = Arrange.kindOf(id), x = v[1], z = v[2], rot = v[3] or 0 }
			)
		end
	end
	return out
end

-- counter spots (GDD ✅ "ช่องวางบนโต๊ะ"): bare counters "Counter<n>" on the floor, each with spots at spec.CounterSpots
-- offsets along its length; gear stands in a spot as {x, z, rot, n, spot} and moves with its counter

--- Where spot `s` of a counter stands: x, z, quarter turns (the counter's).
function Arrange.spot(offsets: { number }, counter: { number }, s: number): (number, number, number)
	local rot = counter[3] or 0
	local a, off = rot * math.pi / 2, offsets[s]
	return counter[1] + off * math.cos(a), counter[2] - off * math.sin(a), rot -- CFrame.Angles(0, a, 0) * (off, 0, 0)
end

--- The free spot nearest (x, z), within `reach` studs if given; `self` may keep its own. Returns {x, z, rot, n, spot} or nil.
function Arrange.freeSpot(
	offsets: { number },
	map: { [string]: { number } },
	x: number,
	z: number,
	self: string?,
	reach: number?
): { number }?
	local taken = {}
	for id, v in map do
		if v[4] and id ~= self then
			taken[v[4] * 100 + v[5]] = true
		end
	end
	local best, bestD = nil, reach or math.huge
	for id, v in map do
		local n = tonumber(string.match(id, "^Counter(%d+)$"))
		if n then
			for s in offsets do
				if not taken[n * 100 + s] then
					local sx, sz, rot = Arrange.spot(offsets, v, s)
					local d = math.sqrt((sx - x) ^ 2 + (sz - z) ^ 2)
					if d <= bestD then
						best, bestD = { sx, sz, rot, n, s }, d
					end
				end
			end
		end
	end
	return best
end

--- Put every piece of gear back on its counter's spot (after the counter moved); gear whose counter is gone is removed.
--- Returns whether anything changed.
function Arrange.settle(offsets: { number }, map: { [string]: { number } }): boolean
	local changed = false
	for id, v in table.clone(map) do
		if v[4] then
			local counter = map[`Counter{v[4]}`]
			if not counter or not offsets[v[5]] then
				map[id] = nil
				changed = true
			else
				local x, z, rot = Arrange.spot(offsets, counter, v[5])
				if x ~= v[1] or z ~= v[2] or rot ~= v[3] then
					map[id] = { x, z, rot, v[4], v[5] }
					changed = true
				end
			end
		end
	end
	return changed
end

--- Kind from an id: "Table3" -> "Table".
function Arrange.kindOf(id: string): string
	return (string.gsub(id, "%d+$", ""))
end

function Arrange.snap(v: number, cell: number): number
	return math.floor(v / cell + 0.5) * cell
end

--- Footprint {x0, z0, x1, z1}; odd quarter turns swap width and depth.
function Arrange.rect(spec: Spec, it: Item): (number, number, number, number)
	local s = spec.Sizes[it.kind]
	local w, d = s[1], s[2]
	if it.rot % 2 == 1 then
		w, d = d, w
	end
	return it.x - w / 2, it.z - d / 2, it.x + w / 2, it.z + d / 2
end

function Arrange.inZone(spec: Spec, zone: string, x: number, z: number): boolean
	for _, r in spec.Zones[zone] do
		if x >= r[1] and x <= r[3] and z >= r[2] and z <= r[4] then
			return true
		end
	end
	return false
end

-- the footprint lies inside the union of the zone's rects (sampled every cell, edges included)
local function rectInZone(
	spec: Spec,
	zone: string,
	x0: number,
	z0: number,
	x1: number,
	z1: number
): boolean
	local c = spec.Cell
	local nx, nz = math.ceil((x1 - x0) / c), math.ceil((z1 - z0) / c)
	for i = 0, nx do
		for j = 0, nz do
			if
				not Arrange.inZone(spec, zone, math.min(x0 + i * c, x1), math.min(z0 + j * c, z1))
			then
				return false
			end
		end
	end
	return true
end

--- The zone this item stands in, or nil if it is outside every zone it may use.
function Arrange.zoneFor(spec: Spec, it: Item): string?
	local allowed = spec.ZoneOf[it.kind] or "Any"
	local x0, z0, x1, z1 = Arrange.rect(spec, it)
	for zone in spec.Zones do
		if (allowed == "Any" or allowed == zone) and rectInZone(spec, zone, x0, z0, x1, z1) then
			return zone
		end
	end
	return nil
end

local function overlaps(a: Rect, b: Rect): boolean
	return a[1] < b[3] and b[1] < a[3] and a[2] < b[4] and b[2] < a[4]
end

type Grid = {
	x0: number,
	z0: number,
	nx: number,
	nz: number,
	walk: { [number]: boolean },
	seen: { [number]: number }, -- cell -> previous cell on the way from the entry (itself for the start)
}

local function bounds(spec: Spec, zone: string): (number, number, number, number)
	local x0, z0, x1, z1 = math.huge, math.huge, -math.huge, -math.huge
	for _, r in spec.Zones[zone] do
		x0, z0, x1, z1 =
			math.min(x0, r[1]), math.min(z0, r[2]), math.max(x1, r[3]), math.max(z1, r[4])
	end
	return x0, z0, x1, z1
end

-- walkable cells of a zone: in the zone, not under a footprint, with all 8 neighbours the same (3-cell wide body)
local function grid(spec: Spec, items: { Item }, zone: string): Grid
	local c = spec.Cell
	local bx0, bz0, bx1, bz1 = bounds(spec, zone)
	local nx, nz = math.floor((bx1 - bx0) / c), math.floor((bz1 - bz0) / c)
	local rects = table.clone(spec.Blockers[zone] or {})
	for _, it in items do
		local x0, z0, x1, z1 = Arrange.rect(spec, it)
		table.insert(rects, { x0, z0, x1, z1 })
	end
	local free = {}
	for i = 1, nx do
		local cx = bx0 + (i - 0.5) * c
		for j = 1, nz do
			local cz = bz0 + (j - 0.5) * c
			local ok = Arrange.inZone(spec, zone, cx, cz)
			if ok then
				for _, r in rects do
					if cx > r[1] and cx < r[3] and cz > r[2] and cz < r[4] then
						ok = false
						break
					end
				end
			end
			free[i * 100000 + j] = ok
		end
	end
	local walk = {}
	for i = 1, nx do
		for j = 1, nz do
			local ok = true
			for di = -1, 1 do
				for dj = -1, 1 do
					if not free[(i + di) * 100000 + j + dj] then
						ok = false
					end
				end
			end
			walk[i * 100000 + j] = ok
		end
	end
	return { x0 = bx0, z0 = bz0, nx = nx, nz = nz, walk = walk, seen = {} }
end

local function cellAt(g: Grid, c: number, x: number, z: number): (number, number)
	return math.clamp(math.floor((x - g.x0) / c) + 1, 1, g.nx),
		math.clamp(math.floor((z - g.z0) / c) + 1, 1, g.nz)
end

-- nearest walkable cell to (x, z) within `r` cells, optionally only ones already reached
local function nearest(
	g: Grid,
	c: number,
	x: number,
	z: number,
	r: number,
	reachedOnly: boolean
): number?
	local ci, cj = cellAt(g, c, x, z)
	local best, bestD = nil, math.huge
	for i = ci - r, ci + r do
		for j = cj - r, cj + r do
			local k = i * 100000 + j
			if g.walk[k] and (not reachedOnly or g.seen[k]) then
				local d = (i - ci) ^ 2 + (j - cj) ^ 2
				if d < bestD then
					best, bestD = k, d
				end
			end
		end
	end
	return best
end

local function flood(g: Grid, start: number)
	g.seen[start] = start
	local queue, head = { start }, 1
	while head <= #queue do
		local k = queue[head]
		head += 1
		for _, n in { k + 100000, k - 100000, k + 1, k - 1 } do
			if g.walk[n] and not g.seen[n] then
				g.seen[n] = k
				table.insert(queue, n)
			end
		end
	end
end

-- is some reached cell within REACH cells of the rect (or point when x0 == x1)
local function touches(g: Grid, c: number, x0: number, z0: number, x1: number, z1: number): boolean
	local i0, j0 = cellAt(g, c, x0, z0)
	local i1, j1 = cellAt(g, c, x1, z1)
	for i = i0 - REACH, i1 + REACH do
		for j = j0 - REACH, j1 + REACH do
			if g.seen[i * 100000 + j] then
				return true
			end
		end
	end
	return false
end

--- Can a person walk from the zone's entry to every item and keep point in it?
function Arrange.reachable(spec: Spec, items: { Item }, zone: string): boolean
	local inZone = {}
	for _, it in items do
		if Arrange.zoneFor(spec, it) == zone then
			table.insert(inZone, it)
		end
	end
	local g = grid(spec, inZone, zone)
	local e = spec.Entries[zone]
	local start = nearest(g, spec.Cell, e[1], e[2], 3, false)
	if not start then
		return false
	end
	flood(g, start)
	for _, it in inZone do
		local x0, z0, x1, z1 = Arrange.rect(spec, it)
		if not touches(g, spec.Cell, x0, z0, x1, z1) then
			return false
		end
	end
	for _, p in spec.Keep[zone] or {} do
		if not touches(g, spec.Cell, p[1], p[2], p[1], p[2]) then
			return false
		end
	end
	return true
end

--- Would `cand` be allowed in place of the item with the same id? Returns (ok, reason).
--- reason: "zone" | "overlap" | "blocked"
function Arrange.check(spec: Spec, items: { Item }, cand: Item): (boolean, string?)
	local zone = Arrange.zoneFor(spec, cand)
	if not zone then
		return false, "zone"
	end
	local x0, z0, x1, z1 = Arrange.rect(spec, cand)
	local mine = { x0, z0, x1, z1 }
	for _, r in spec.Blockers[zone] or {} do
		if overlaps(mine, r) then
			return false, "overlap"
		end
	end
	local after = { cand }
	for _, it in items do
		if it.id ~= cand.id then
			local a0, b0, a1, b1 = Arrange.rect(spec, it)
			if overlaps(mine, { a0, b0, a1, b1 }) then
				return false, "overlap"
			end
			table.insert(after, it)
		end
	end
	if not Arrange.reachable(spec, after, zone) then
		return false, "blocked"
	end
	-- moving out of a zone can't block it, but moving within the old zone was covered above
	return true, nil
end

--- First allowed spot for `cand`, searching outward from where it is. nil if the zone is full.
-- shortcut: tries every cell in rings (each try floods the zone); fine for one item at a time, not for bulk placing
function Arrange.findSpot(spec: Spec, items: { Item }, cand: Item): (number?, number?)
	local zone = spec.ZoneOf[cand.kind] or "Dining"
	local bx0, bz0, bx1, bz1 = bounds(spec, zone)
	local maxR = math.ceil(math.max(bx1 - bx0, bz1 - bz0) / spec.Cell)
	for r = 0, maxR do
		for di = -r, r do
			for dj = -r, r do
				if math.max(math.abs(di), math.abs(dj)) == r then
					local t = table.clone(cand)
					t.x, t.z = cand.x + di * spec.Cell, cand.z + dj * spec.Cell
					if Arrange.check(spec, items, t) then
						return t.x, t.z
					end
				end
			end
		end
	end
	return nil, nil
end

--- Walk route inside a zone as flat {x1, z1, x2, z2, ...} cell centres, corners only, ending at (tx, tz).
--- Empty when there is no way through (the caller then walks straight).
function Arrange.path(
	spec: Spec,
	items: { Item },
	zone: string,
	fx: number,
	fz: number,
	tx: number,
	tz: number
): { number }
	local g = grid(spec, items, zone)
	local c = spec.Cell
	local start = nearest(g, c, fx, fz, 8, false)
	if not start then
		return {}
	end
	flood(g, start)
	local goal = nearest(g, c, tx, tz, 10, true)
	if not goal then
		return {}
	end
	local cells = {}
	local k = goal
	while true do
		table.insert(cells, 1, k)
		local prev = g.seen[k]
		if prev == k then
			break
		end
		k = prev
	end
	local out = {}
	for n, cell in cells do
		local nxt, prv = cells[n + 1], cells[n - 1]
		if nxt == nil or prv == nil or (cell - prv) ~= (nxt - cell) then -- keep the ends and every turn
			local i, j = cell // 100000, cell % 100000
			table.insert(out, g.x0 + (i - 0.5) * c)
			table.insert(out, g.z0 + (j - 0.5) * c)
		end
	end
	table.insert(out, tx)
	table.insert(out, tz)
	return out
end

return Arrange
