--!strict
-- WorldService - the map: land, sea terrain, walls, spawn, the shop, the bay beach, the pier and the long-tail boat.
-- Built at runtime from Config.Layout so it lives on disk; section 3 replaces the look.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local World = require(script.Parent.Parent.Lib.World)
local Storeroom = require(script.Parent.Parent.Lib.Storeroom)
local StoreroomLook = require(ReplicatedStorage.Shared.Config.StoreroomLook)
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

-- the shop: play-size pavilion (floor, walls, kitchen room); its invisible Collide boxes do the walking
local function buildPavilion(name: string)
	local S = L.Shop
	local data = require(Models:FindFirstChild(name .. "Data") :: ModuleScript) :: any
	local shop = ModelBuild(
		data,
		CFrame.new(World.v(S.Origin)) * CFrame.Angles(0, math.pi, 0),
		name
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
	shop:SetAttribute("Kind", name)
	CollectionService:AddTag(shop, "Animated") -- PropController plays its Idle on each client
	shop.Parent = World.root()
end

-- the shop as plain boxes (Layout.Shop.Greybox): deck, rails, roof, the kitchen room with its door, serving hatch and back
-- door, and a light under each lantern spot
local function buildGreybox()
	local S, G = L.Shop, L.Shop.Greybox
	local folder = Instance.new("Folder")
	folder.Name = "ShopGreybox"
	folder.Parent = World.root()
	local function box(
		name: string,
		x0: number,
		y0: number,
		z0: number,
		x1: number,
		y1: number,
		z1: number,
		color: Color3
	)
		return World.part(
			name,
			Vector3.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2),
			Vector3.new(math.abs(x1 - x0), math.abs(y1 - y0), math.abs(z1 - z0)),
			color,
			folder
		)
	end
	local DECK, RAIL, WALL =
		Color3.fromRGB(205, 190, 165), Color3.fromRGB(150, 140, 125), Color3.fromRGB(225, 222, 215)
	local d, y, t = G.Deck, S.FloorY, G.Wall
	box("Deck", d[1], 0, d[2], d[3], y, d[4], DECK)
	box("Roof", d[1], G.Roof, d[2], d[3], G.Roof + 1, d[4], RAIL)
	-- a wall along x at z from x0 to x1, with gaps {x0, x1, bottom, top} (a gap with a bottom above the deck is a window)
	local function wallX(
		name: string,
		z: number,
		x0: number,
		x1: number,
		top: number,
		gaps: { { number } },
		color: Color3
	)
		local x = x0
		for _, g in gaps do
			box(name, x, y, z - t / 2, g[1], top, z + t / 2, color)
			if g[3] > y then
				box(name, g[1], y, z - t / 2, g[2], g[3], z + t / 2, color)
			end
			if top > g[4] then
				box(name, g[1], g[4], z - t / 2, g[2], top, z + t / 2, color)
			end
			x = g[2]
		end
		box(name, x, y, z - t / 2, x1, top, z + t / 2, color)
	end
	local function wallZ(
		name: string,
		x: number,
		z0: number,
		z1: number,
		top: number,
		color: Color3
	)
		box(name, x - t / 2, y, z0, x + t / 2, top, z1, color)
	end
	-- rails round the deck, open at the steps
	local rail = y + G.Rail
	local front = G.FrontSteps
	-- the storeroom stands against the kitchen's back wall, over the deck's back edge: the rail opens for it
	local door = (G.BackDoor[1] + G.BackDoor[2]) / 2
	local half = StoreroomLook.Width / 2 + StoreroomLook.Wall
	wallX("Rail", d[4], d[1], d[3], rail, { { front[1], front[2], y, rail } }, RAIL)
	wallX("Rail", d[2], d[1], d[3], rail, { { door - half, door + half, y, rail } }, RAIL)
	wallZ("Rail", d[1], d[2], d[4], rail, RAIL)
	wallZ("Rail", d[3], d[2], d[4], rail, RAIL)
	-- steps down off the front
	local n = math.ceil(y / G.StepRise)
	for i = 1, n do
		local top, out = y - i * G.StepRise, (i - 1) * G.StepRun
		if top > 0 then
			box("Step", front[1], 0, d[4] + out, front[2], top, d[4] + out + G.StepRun, DECK)
		end
	end
	-- the kitchen room
	local k, top = G.Kitchen, G.Roof
	wallX("KitchenWall", k[4], k[1], k[3], top, {
		{ G.Door[1], G.Door[2], y, G.Door[3] },
		{ G.Hatch[1], G.Hatch[2], G.Hatch[3], G.Hatch[4] },
	}, WALL)
	wallX(
		"KitchenWall",
		k[2],
		k[1],
		k[3],
		top,
		{ { G.BackDoor[1], G.BackDoor[2], y, G.BackDoor[3] } },
		WALL
	)
	wallZ("KitchenWall", k[1], k[2], k[4], top, WALL)
	wallZ("KitchenWall", k[3], k[2], k[4], top, WALL)
	WorldService.StoreHomes = Storeroom.build(CFrame.new(door, y, k[2] - t / 2), folder)
	local lamp = S.Lamp
	for _, at in G.Lamps do
		local p = box(
			"Lamp",
			at[1] - 0.6,
			G.LampY - 0.6,
			at[2] - 0.6,
			at[1] + 0.6,
			G.LampY + 0.6,
			at[2] + 0.6,
			WALL
		)
		p.Material = Enum.Material.Neon
		p.CanCollide, p.CanQuery = false, false
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Shadows = lamp.Range, lamp.Brightness, false
		l.Color = Color3.fromRGB(lamp.Color[1], lamp.Color[2], lamp.Color[3])
		CollectionService:AddTag(l, "ShopLamp") -- LightController dims it at night (Config.Atmosphere)
		l.Parent = p
	end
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
	if L.Shop.Model then
		buildPavilion(L.Shop.Model)
	else
		buildGreybox()
	end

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
