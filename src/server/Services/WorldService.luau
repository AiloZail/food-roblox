--!strict
-- WorldService - the placeholder blockout: land, sea terrain, walls, spawn.
-- Built at runtime from Config.Layout so it lives on disk; section 3 replaces the look.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local World = require(script.Parent.Parent.Lib.World)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local WorldService = Knit.CreateService({ Name = "WorldService" })

local SAND = Color3.fromRGB(230, 210, 160)
local WOOD = Color3.fromRGB(150, 105, 70)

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

	local sign = World.part("ShopSign", World.v(L.Sign), Vector3.new(20, 4, 1), WOOD)
	World.label(sign, "ครัวริมเล", 0)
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
			l.Parent = p
		end
	end
	shop:SetAttribute("Kind", S.Model)
	CollectionService:AddTag(shop, "Animated") -- PropController plays its Idle on each client
	shop.Parent = World.root()
	-- the shore slope down into the water
	local ramp = World.part("Shore", Vector3.new(6, -6, 0), Vector3.new(20, 1, 240), SAND)
	ramp.CFrame = CFrame.new(6, -5, 0) * CFrame.Angles(0, 0, math.rad(-30))
end

return WorldService
