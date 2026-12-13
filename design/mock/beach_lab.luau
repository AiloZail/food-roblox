-- Beach + pier lab for ครัวริมเล (section 3, map). Not game code.
-- Layout A chosen 2026-12-12 ("A ท่ากลางอ่าว"): the shoreline bows in toward the land in the middle (a bay),
-- the pier stands out from the middle of the bay beside the shop, the long-tail boat moors beside its lower landing.
-- Ref: design/refs/shop/K-beach-overview.jpeg, design/refs/pier/J-pier-boat.jpeg
-- Rule (user 2026-12-12): only stud models that came from an approved image go in (ModelBuild data in
-- Shared.Models), never plain stand-in parts. Ground and sea are Terrain (GDD ✅).
-- 2026-12-12: the beach, pier and boat are now game code (Layout.Beach / Layout.Pier, Core/Beach, WorldService)
-- and build on every Play; Lab.build() is kept only as the record of the experiment. Lab.stand() is still used.
-- Run on the SERVER during Play (after WorldService has built the sea), so nothing is saved into the place:
--   _G.BeachLab.build()   -- reshape the shore terrain, place Pier + LongtailBoat in workspace.Lab_Beach
--   _G.BeachLab.stand()   -- the equipment stand on a temporary floor west of the land, to walk through
--   _G.BeachLab.clear()   -- remove the models (terrain stays until Stop)

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local terrain = workspace.Terrain
local Models = (ReplicatedStorage :: any).Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local P = {
	-- shoreline x (water line) as a function of z: closest to the land at z = 0, further out at the ends
	shoreMid = 12, -- x of the water line at the middle of the bay
	shoreEnd = 34, -- x of the water line at z = +-120
	zMin = -120,
	zMax = 120,
	landX = -16, -- where the terrain beach starts (the Land part ends at x = 0, top y = 0)
	dryTop = 0.5, -- sand height at landX
	wetTop = 0.15, -- sand height 4 studs before the water line
	lagoonFloor = -10, -- floor 20 studs past the water line
	seaFloor = -25, -- Layout.Sea.floors[1] (the shallow box) - blend into it 44 studs past the water line
	res = 4, -- terrain voxel size
	lift = 2, -- a partial voxel resting on a full one shows its surface 2 studs above bottom + 4 * occupancy (measured 2026-12-12)
	rampTop = 3.9, -- sand bank up to the pier: just under the planks (deck top 4.5), the last 0.6 is a normal step

	-- Pier model (models/pier.py, STUDS 4.5, Blender (x, y, z) -> Roblox (-x, z, y)): deck 27 x 10.8, top 4.5,
	-- ladder at the sea end (+x), lower landing on the -z side near the sea end (top 2.25)
	pierRoot = Vector3.new(22, 0, 0),
	deck = { 8.5, 35.5, -5.4, 5.4, 4.5 }, -- x0, x1, z0, z1, top (walk box: the visual boxes never collide)
	landing = { 27.9, 33.75, -10.35, -5.58, 2.25 },
	boatCentre = Vector3.new(33, 0, -14.5), -- turned to run along the pier, clear of the sand under the bow
}

local function shoreX(z: number): number
	local t = (z / P.zMax) ^ 2
	return P.shoreMid + (P.shoreEnd - P.shoreMid) * t
end

local function smooth(a: number, b: number, t: number): number
	t = math.clamp(t, 0, 1)
	return a + (b - a) * t * t * (3 - 2 * t)
end

-- sand height at (x, z): dry beach, wet edge, underwater slope, lagoon, blend to the old shallow floor
local function height(x: number, z: number): number
	local sx = shoreX(z)
	local n = math.noise(x / 18, z / 18, 2.7) * 0.6
	if x < sx - 4 then
		return smooth(P.dryTop, P.wetTop, (x - P.landX) / (sx - 4 - P.landX))
	elseif x < sx + 20 then
		return smooth(P.wetTop, P.lagoonFloor, (x - (sx - 4)) / 24) + n
	else
		return smooth(P.lagoonFloor, P.seaFloor, (x - (sx + 20)) / 24) + n
	end
end

-- sand bank from the beach up to the shore end of the pier deck (x 8.5, 10.8 wide), fading out to the sides
local function ramp(x: number, z: number): number
	local wz = 1 - smooth(0, 1, (math.abs(z) - 5) / 4)
	if wz <= 0 then
		return -math.huge
	end
	local h
	if x < P.deck[1] then
		h = smooth(P.dryTop, P.rampTop, (x + 8) / (P.deck[1] + 8))
	elseif x < P.deck[1] + 2 then
		h = P.rampTop
	else
		h = smooth(P.rampTop, height(x, z), (x - P.deck[1] - 2) / 5)
	end
	return P.dryTop + (h - P.dryTop) * wz
end

local function surface(x: number, z: number): number
	return math.max(height(x, z), ramp(x, z))
end

local Lab = {}

local function place(kind: string, cf: CFrame, parent: Instance): Model
	local m = ModelBuild(require(Models[kind .. "Data"]), cf, kind)
	m:SetAttribute("Kind", kind)
	CollectionService:AddTag(m, "Animated") -- PropController plays its Idle on each client
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = parent
	return m
end

local function walkBox(parent: Instance, name: string, b: { number })
	local c = Instance.new("Part")
	c.Name = name
	c.Anchored, c.Transparency, c.CanTouch = true, 1, false
	c.Size = Vector3.new(b[2] - b[1], 0.6, b[4] - b[3])
	c.Position = Vector3.new((b[1] + b[2]) / 2, b[5] - 0.3, (b[3] + b[4]) / 2)
	c.Parent = parent
end

function Lab.clear()
	local old = workspace:FindFirstChild("Lab_Beach")
	if old then
		old:Destroy()
	end
end

function Lab.build()
	Lab.clear()
	local root = workspace:FindFirstChild("KruaMap")
	local shore = root and root:FindFirstChild("Shore")
	if shore then
		shore:Destroy() -- the old 30-degree ramp
	end

	-- terrain beach written voxel by voxel (FillBlock columns snapped to the 4-stud grid and left 2-stud ledges):
	-- solid sand up to surface(), water (liquid channel) up to y = 0 on the sea side, so the shoreline is smooth
	local R = P.res
	local region = Region3.new(Vector3.new(P.landX, -132, P.zMin), Vector3.new(80, 8, P.zMax))
		:ExpandToGrid(R)
	local lo = region.CFrame.Position - region.Size / 2
	local nx, ny, nz = region.Size.X / R, region.Size.Y / R, region.Size.Z / R
	local mat, occ, liq = {}, {}, {}
	for i = 1, nx do
		mat[i], occ[i], liq[i] = {}, {}, {}
		local cx = lo.X + (i - 0.5) * R
		for j = 1, ny do
			mat[i][j], occ[i][j], liq[i][j] = {}, {}, {}
			local yb = lo.Y + (j - 1) * R
			for k = 1, nz do
				local h = surface(cx, lo.Z + (k - 0.5) * R)
				local o = math.clamp((h - P.lift - yb) / R, 0, 1)
				mat[i][j][k] = if o > 0 then Enum.Material.Sand else Enum.Material.Air
				occ[i][j][k] = o
				liq[i][j][k] = if cx >= 0 or h < 0 then math.clamp(-yb / R, 0, 1) else 0
			end
		end
		if i % 4 == 0 then
			task.wait() -- keep Studio responsive
		end
	end
	terrain:WriteVoxelChannels(
		region,
		R,
		{ SolidMaterial = mat, SolidOccupancy = occ, LiquidOccupancy = liq }
	)

	local lab = Instance.new("Folder")
	lab.Name = "Lab_Beach"
	lab.Parent = workspace
	local pier = place("Pier", CFrame.new(P.pierRoot), lab)
	walkBox(pier, "CollideDeck", P.deck)
	walkBox(pier, "CollideLanding", P.landing)
	local boat = place("LongtailBoat", CFrame.Angles(0, math.pi / 2, 0), lab)
	local cf = boat:GetBoundingBox()
	boat:PivotTo(boat:GetPivot() + Vector3.new(P.boatCentre.X - cf.X, 0, P.boatCentre.Z - cf.Z))
	return lab
end

-- the equipment stand (every model on its pad, ServerStorage.DevScenes.Stand, 146 x 244 studs) on a temporary
-- sand floor west of the land (the Land part ends at x = -220), so it can be walked through during Play
function Lab.stand()
	for _, name in { "Stand", "Lab_StandFloor" } do
		local old = workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	local floor = Instance.new("Part")
	floor.Name = "Lab_StandFloor"
	floor.Anchored = true
	floor.Size = Vector3.new(170, 2, 262)
	floor.Position = Vector3.new(-305, -1, 0)
	floor.Color = Color3.fromRGB(232, 214, 166)
	floor.Material = Enum.Material.Sand
	floor.TopSurface = Enum.SurfaceType.Smooth
	floor.Parent = workspace
	local s = (ServerStorage :: any).DevScenes.Stand:Clone()
	local cf, size = s:GetBoundingBox()
	s:PivotTo(s:GetPivot() + Vector3.new(-305 - cf.X, -(cf.Y - size.Y / 2), -cf.Z))
	s.Parent = workspace
	return s
end

Lab.P = P
Lab.shoreX = shoreX
_G.BeachLab = Lab
return Lab
