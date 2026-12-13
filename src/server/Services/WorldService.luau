--!strict
-- WorldService - the map: land, sea terrain, walls, spawn, the shop, the bay beach, the pier and the long-tail boat.
-- Built at runtime from Config.Layout so it lives on disk; section 3 replaces the look.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local World = require(script.Parent.Parent.Lib.World)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local Beach = require(ReplicatedStorage.Shared.Core.Beach)

local WorldService = Knit.CreateService({ Name = "WorldService" })

local SAND = Color3.fromRGB(230, 210, 160)
local WOOD = Color3.fromRGB(150, 105, 70)

-- stud model from Shared.Models (approved image only), its idle played by PropController on each client
local function place(kind: string, cf: CFrame, clip: string?): Model
	local m =
		ModelBuild(require(Models:FindFirstChild(kind .. "Data") :: ModuleScript), cf, kind) :: Model
	m:SetAttribute("Kind", kind)
	if clip then
		m:SetAttribute("Clip", clip) -- PropController plays this instead of "Idle"
	end
	CollectionService:AddTag(m, "Animated")
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m.Parent = World.root()
	return m
end

-- invisible walk box whose top is the plank top: these models carry no Collide data
local function walkBox(parent: Instance, name: string, b: { number })
	local t = L.Pier.CollideThick
	local c = Instance.new("Part")
	c.Name = name
	c.Anchored, c.Transparency, c.CanTouch = true, 1, false
	c.Size = Vector3.new(b[2] - b[1], t, b[4] - b[3])
	c.Position = Vector3.new((b[1] + b[2]) / 2, b[5] - t / 2, (b[3] + b[4]) / 2)
	c.Parent = parent
end

-- the bay beach, written voxel by voxel over the sea's sand and water: solid sand up to Beach.surface, water up
-- to y = 0 on the sea side. (FillBlock columns snap to the 4-stud grid and leave 2-stud ledges.)
local function buildBeach()
	local B, deck = L.Beach, L.Pier.Deck
	local R = B.Res
	local region =
		Region3.new(Vector3.new(B.LandX, B.Bottom, B.ZMin), Vector3.new(B.MaxX, B.Top, B.ZMax))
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
				local h = Beach.surface(B, deck, cx, lo.Z + (k - 0.5) * R)
				local o = math.clamp((h - B.Lift - yb) / R, 0, 1)
				mat[i][j][k] = if o > 0 then Enum.Material.Sand else Enum.Material.Air
				occ[i][j][k] = o
				liq[i][j][k] = if cx >= 0 or h < 0 then math.clamp(-yb / R, 0, 1) else 0
			end
		end
		if i % B.RowsPerYield == 0 then
			task.wait() -- keep the server responsive while the grid is built
		end
	end
	workspace.Terrain:WriteVoxelChannels(
		region,
		R,
		{ SolidMaterial = mat, SolidOccupancy = occ, LiquidOccupancy = liq }
	)
end

function WorldService:KnitInit()
	for _, name in { "Baseplate", "SpawnLocation" } do
		local old = workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end

	local land = World.part("Land", World.v(L.Land.center), World.v(L.Land.size), SAND)
	land.Material = Enum.Material.Sand

	local s = L.Sea
	local t = workspace.Terrain
	local w, d = s.maxX - s.minX, s.maxZ - s.minZ
	local cx, cz = (s.minX + s.maxX) / 2, (s.minZ + s.maxZ) / 2
	t:FillBlock(CFrame.new(cx, s.bottom / 2, cz), Vector3.new(w, -s.bottom, d), Enum.Material.Water)
	for _, f in s.floors do
		local fx0, fx1, fy = f[1], f[2], f[3]
		t:FillBlock(
			CFrame.new((fx0 + fx1) / 2, (fy + s.bottom) / 2, cz),
			Vector3.new(fx1 - fx0, fy - s.bottom, d),
			Enum.Material.Sand
		)
	end
	-- invisible walls so nobody swims off the edge of the terrain
	local wallH = -s.bottom + 40
	local walls = {
		{ Vector3.new(s.maxX + 2, s.bottom / 2 + 20, cz), Vector3.new(4, wallH, d) },
		{ Vector3.new(cx, s.bottom / 2 + 20, s.minZ - 2), Vector3.new(w, wallH, 4) },
		{ Vector3.new(cx, s.bottom / 2 + 20, s.maxZ + 2), Vector3.new(w, wallH, 4) },
	}
	for i, wl in walls do
		local p = World.part(`SeaWall{i}`, wl[1], wl[2], Color3.new(1, 1, 1))
		p.Transparency = 1
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.Position = World.v(L.Spawn)
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Color = WOOD
	spawn.Parent = World.root()

	World.part("ShopSign", World.v(L.Sign), Vector3.new(20, 4, 1), WOOD)
	-- the shop: play-size pavilion (floor, walls, kitchen room); its invisible Collide boxes do the walking
	local S = L.Shop
	local data = require(Models:FindFirstChild(S.Model .. "Data") :: ModuleScript) :: any
	local shop = ModelBuild(
		data,
		CFrame.new(World.v(S.Origin)) * CFrame.Angles(0, math.pi, 0),
		S.Model
	) :: Model
	shop.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local lamp = S.Lamp
	for _, p in shop:GetDescendants() do
		if
			p:IsA("BasePart")
			and p.Name == "LT"
			and p.Size.X > lamp.MinSize
			and p.Size.Z > lamp.MinSize
		then
			local l = Instance.new("PointLight")
			l.Range, l.Brightness, l.Shadows = lamp.Range, lamp.Brightness, false
			l.Color = Color3.fromRGB(lamp.Color[1], lamp.Color[2], lamp.Color[3])
			CollectionService:AddTag(l, "ShopLamp") -- LightController dims it at night (Config.Atmosphere)
			l.Parent = p
		end
	end
	shop:SetAttribute("Kind", S.Model)
	CollectionService:AddTag(shop, "Animated") -- PropController plays its Idle on each client
	shop.Parent = World.root()

	buildBeach()
	local P = L.Pier
	local pier = place(P.Model, CFrame.new(World.v(P.Root)))
	walkBox(pier, "CollideDeck", P.Deck)
	walkBox(pier, "CollideLanding", P.Landing)
	local b = P.Boat
	local boat = place(b.Model, CFrame.Angles(0, math.rad(b.Yaw), 0), b.Clip)
	local box = boat:GetBoundingBox()
	boat:PivotTo(boat:GetPivot() + Vector3.new(b.Centre[1] - box.X, 0, b.Centre[2] - box.Z))
end

return WorldService
