-- Kitchen layout mock for kitchen type A (one station per step), 2026-12-14.
-- Three rooms side by side, built in Edit away from the map: Workspace.Lab_KitchenA / B / C.
-- Only the room shape changes between A, B and C; every room holds the same starting stations.
-- Run in Edit with execute_luau (paste the file). Re-running replaces the labs. Not saved into the place.
local M = game.ReplicatedStorage.Shared.Models
local build = require(M.ModelBuild)

local BASE_Y = 60
local WALL_H = 9
local WALL_T = 1
local COUNTER_TOP = 3.72 -- Counter work surface at its middle (the bounding box is 4.8 because of the back rail)
local FLOOR = Color3.fromRGB(196, 160, 120)
local WALL = Color3.fromRGB(236, 226, 204)

local function part(parent, name, size, cf, color)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Studs
	p.Parent = parent
	return p
end

-- wall from (x1,z1) to (x2,z2) along one axis, with optional gaps {center, width}
local function wall(parent, origin, x1, z1, x2, z2, gaps)
	gaps = gaps or {}
	local alongX = z1 == z2
	local a, b = if alongX then x1 else z1, if alongX then x2 else z2
	if a > b then
		a, b = b, a
	end
	local cuts = {}
	for _, g in gaps do
		table.insert(cuts, { g[1] - g[2] / 2, g[1] + g[2] / 2 })
	end
	table.sort(cuts, function(p, q)
		return p[1] < q[1]
	end)
	local segs, cur = {}, a
	for _, c in cuts do
		if c[1] > cur then
			table.insert(segs, { cur, c[1] })
		end
		cur = math.max(cur, c[2])
	end
	if cur < b then
		table.insert(segs, { cur, b })
	end
	for _, s in segs do
		local len, mid = s[2] - s[1], (s[1] + s[2]) / 2
		local size = if alongX then Vector3.new(len, WALL_H, WALL_T) else Vector3.new(WALL_T, WALL_H, len)
		local pos = if alongX then Vector3.new(mid, WALL_H / 2, z1) else Vector3.new(x1, WALL_H / 2, mid)
		part(parent, "Wall", size, origin * CFrame.new(pos), WALL)
	end
end

local function room(name, origin, w, d)
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
	local m = Instance.new("Model")
	m.Name = name
	part(m, "Floor", Vector3.new(w, 1, d), origin * CFrame.new(0, -0.5, 0), FLOOR)
	return m
end

-- kind at (x, z) in room space, turned rotY degrees; onCounter puts it on a Counter
local function put(parent, origin, kind, x, z, rotY, onCounter)
	local cf = origin * CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)
	if onCounter then
		local c = build(require(M.CounterData), cf, "Counter")
		c.Parent = parent
		cf = cf * CFrame.new(0, COUNTER_TOP + 0.02, 0)
	end
	if kind then
		local m = build(require(M[kind .. "Data"]), cf, kind)
		if onCounter then
			-- models start at different heights under their root: sit the lowest visible box on the surface
			local low = math.huge
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") and d.Transparency < 1 then
					-- boxes are rotated: take the world-space half height, not Size.Y
					local r, h = d.CFrame, d.Size / 2
					local ey = math.abs(r.RightVector.Y) * h.X + math.abs(r.UpVector.Y) * h.Y + math.abs(r.LookVector.Y) * h.Z
					low = math.min(low, r.Position.Y - ey)
				end
			end
			m:PivotTo(m:GetPivot() + Vector3.new(0, cf.Y - low, 0))
		end
		m.Parent = parent
	end
end

-- one marker per door so the photo reads: green = dining hatch / pass, blue = back door to the garden and fridge supply
local function doorMark(parent, origin, x, z, w, color)
	local p = part(parent, "DoorMark", Vector3.new(w, 0.1, w), origin * CFrame.new(x, 0.06, z), color)
	p.Material = Enum.Material.Neon
	p.Transparency = 0.4
	p.CanCollide = false
end

local GREEN, BLUE = Color3.fromRGB(80, 200, 120), Color3.fromRGB(80, 150, 230)
local built = {}

-- A: galley, two long rows facing each other, short walks, lots of turning around (48 x 20)
do
	local o = CFrame.new(-90, BASE_Y, 500)
	local m = room("Lab_KitchenA", o, 48, 20)
	wall(m, o, -24, -10, 24, -10, { { -20, 6 } }) -- back wall, back door left
	wall(m, o, -24, 10, 24, 10, { { 17, 8 } }) -- front wall, hatch right
	wall(m, o, -24, -10, -24, 10)
	wall(m, o, 24, -10, 24, 10)
	doorMark(m, o, -20, -8, 5, BLUE)
	doorMark(m, o, 17, 8, 5, GREEN)
	-- back row (prep): fridge, ice, board, mortar, rice
	put(m, o, "Fridge", -13, -7.4, 0)
	put(m, o, "IceCrate", -5, -7.5, 0, true)
	put(m, o, "Board", 3, -7.5, 0, true)
	put(m, o, "Mortar", 11, -7.5, 0, true)
	put(m, o, "RiceCooker", 19, -7.5, 0, true)
	-- front row (fire and plates): grill, grill, wok + seasoning, plating, pass in the hatch, trash
	put(m, o, "TrashBin", -21.5, 8, 180)
	put(m, o, "Grill", -15, 7.6, 180)
	put(m, o, "Grill", -8.5, 7.6, 180)
	put(m, o, "WokStove", -2, 7.8, 180)
	put(m, o, "SeasoningTray", 4, 7.5, 180, true)
	put(m, o, "Trays", 11, 7.5, 180, true)
	put(m, o, "PassShelf", 17, 9.4, 180)
	m.Parent = workspace
	built.A = m
end

-- B: square room with an island, run around the middle (36 x 32)
do
	local o = CFrame.new(0, BASE_Y, 500)
	local m = room("Lab_KitchenB", o, 36, 32)
	wall(m, o, -18, -16, 18, -16, { { 0, 6 } }) -- back door in the middle
	wall(m, o, -18, 16, 18, 16, { { 10, 8 } })
	wall(m, o, -18, -16, -18, 16)
	wall(m, o, 18, -16, 18, 16)
	doorMark(m, o, 0, -14, 5, BLUE)
	doorMark(m, o, 10, 14, 5, GREEN)
	-- back wall: storage either side of the back door
	put(m, o, "Fridge", -12, -13.4, 0)
	put(m, o, "IceCrate", 9, -13.5, 0, true)
	-- left wall: grills
	put(m, o, "Grill", -15.2, -4, 90)
	put(m, o, "Grill", -15.2, 3, 90)
	-- right wall: wok and its seasoning
	put(m, o, "WokStove", 15.4, -3, -90)
	put(m, o, "SeasoningTray", 15.5, 3.5, -90, true)
	-- island: board and mortar on one side, rice and plating on the other
	put(m, o, "Board", -3.7, -2, 0, true)
	put(m, o, "Mortar", 3.7, -2, 0, true)
	put(m, o, "RiceCooker", -3.7, 2, 180, true)
	put(m, o, "Trays", 3.7, 2, 180, true)
	-- front wall: pass in the hatch, trash
	put(m, o, "PassShelf", 10, 15.4, 180)
	put(m, o, "TrashBin", -15.5, 14, 180)
	m.Parent = workspace
	built.B = m
end

-- C: two rooms, cold prep room and hot fire room, one doorway between them (56 x 22)
do
	local o = CFrame.new(100, BASE_Y, 500)
	local m = room("Lab_KitchenC", o, 56, 22)
	wall(m, o, -28, -11, 28, -11, { { -22, 6 } })
	wall(m, o, -28, 11, 28, 11, { { 20, 8 } })
	wall(m, o, -28, -11, -28, 11)
	wall(m, o, 28, -11, 28, 11)
	wall(m, o, 0, -11, 0, 11, { { 0, 6 } }) -- the inner wall, one doorway
	doorMark(m, o, -22, -9, 5, BLUE)
	doorMark(m, o, 20, 9, 5, GREEN)
	-- prep room (left)
	put(m, o, "Fridge", -14, -8.4, 0)
	put(m, o, "IceCrate", -6, -8.5, 0, true)
	put(m, o, "Board", -20, 8.5, 180, true)
	put(m, o, "Mortar", -12, 8.5, 180, true)
	put(m, o, "RiceCooker", -4, 8.5, 180, true)
	-- fire room (right)
	put(m, o, "Grill", 6, -8.6, 0)
	put(m, o, "Grill", 12.5, -8.6, 0)
	put(m, o, "WokStove", 19, -8.8, 0)
	put(m, o, "SeasoningTray", 25, -8.5, 0, true)
	put(m, o, "Trays", 8, 8.5, 180, true)
	put(m, o, "PassShelf", 20, 10.4, 180)
	put(m, o, "TrashBin", 26, 9, 180)
	m.Parent = workspace
	built.C = m
end

return built
