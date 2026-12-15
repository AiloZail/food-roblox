--!strict
-- DiveService - each diver's oxygen and bag, the shared boat hold, the drop buoy,
-- sea creatures, and blackout (oxygen 0: the bag is lost, the hold is safe).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Dive = require(ReplicatedStorage.Shared.Core.Dive)
local World = require(script.Parent.Parent.Lib.World)

local DiveService = Knit.CreateService({ Name = "DiveService" })

type Item = { name: string, kg: number }

local FISH_COLORS = {
	Shrimp = Color3.fromRGB(255, 140, 120),
	SeaBass = Color3.fromRGB(170, 190, 200),
	Squid = Color3.fromRGB(240, 230, 255),
}

local function kgOf(list: { Item }): number
	local kg = 0
	for _, i in list do
		kg += i.kg
	end
	return kg
end

function DiveService:KnitInit()
	self.Oxygen = {} :: { [Player]: number }
	self.Bag = {} :: { [Player]: { Item } }
	self.Hold = {} :: { Item }
	self.Open = false
	self.Fish = {} :: { BasePart }
	Players.PlayerRemoving:Connect(function(p)
		self.Oxygen[p], self.Bag[p] = nil, nil
	end)
end

function DiveService:KnitStart()
	if C.Phases.DiveSeconds <= 0 then
		return -- paused
	end
	self.Run = Knit.GetService("RunStateService")
	self.Progress = Knit.GetService("ProgressService")
	self:_buildBoatAndBuoy()
	self:_publishHold() -- the boat sign shows 0 before the first dive
	for name, item in C.SeaItems do
		for _ = 1, item.MaxAlive do
			self:_spawnFish(name)
		end
	end
	task.spawn(function()
		while true do
			local dt = task.wait(C.Tuning.TickSeconds)
			for _, p in Players:GetPlayers() do
				local ok, err = pcall(self._tickPlayer, self, p, dt)
				if not ok then
					warn(`[Dive] tick {p.Name}: {err}`)
				end
			end
		end
	end)
end

-- capacities, with upgrades ---------------------------------------------------

function DiveService:TankMax(): number
	return C.Oxygen.Tank * (1 + C.UpgradeEffects.OxygenTankPerTier * self.Run:Tier("OxygenTank"))
end

function DiveService:BagCap(): number
	return C.Carry.BagCapacityKg + C.UpgradeEffects.BagKgPerTier * self.Run:Tier("Bag")
end

function DiveService:HoldCap(): number
	return C.Carry.BoatHoldKg + C.UpgradeEffects.BoatHoldKgPerTier * self.Run:Tier("BoatHold")
end

-- phase hooks -------------------------------------------------------------------

function DiveService:Begin()
	self.Open = true
	self.Hold = {}
	for _, p in Players:GetPlayers() do
		self.Bag[p] = {}
		self.Oxygen[p] = self:TankMax()
		World.teleport(p, World.v(L.Boat))
	end
	self:_publishHold()
end

--- Dive over: the hold and every bag still carried go to the fridge.
function DiveService:Finish()
	self.Open = false
	local landed = table.clone(self.Hold)
	for p, bag in self.Bag do
		for _, i in bag do
			table.insert(landed, i)
		end
		self.Bag[p] = {}
	end
	for _, i in landed do
		self.Run:FridgeAdd(i.name, 1)
	end
	self.Hold = {}
	self:_publishHold()
	print(`[Dive] landed {#landed} items to the fridge`)
end

-- world -------------------------------------------------------------------------

function DiveService:_buildBoatAndBuoy()
	-- the hold is the long-tail boat moored at the pier (WorldService places the model): an invisible anchor box
	-- over its hull carries the deposit prompt and the hanging hold sign
	local B = L.Pier.Boat
	local boat = World.part(
		"BoatHold",
		Vector3.new(B.Centre[1], B.HoldY, B.Centre[2]),
		World.v(B.HoldSize),
		Color3.new(1, 1, 1),
		World.root():FindFirstChild(B.Model)
	)
	boat.Transparency = 1
	boat.CanCollide, boat.CanTouch = false, false
	local S = require(ReplicatedStorage.Shared.Config.Icons).Sign
	self.HoldLabel = World.sign(boat, Vector3.new(0, S.Boat.up, 0), S.Boat.yaw) -- wood, like the boat
	World.prompt(boat, "Put", "Boat", function(p)
		self:_deposit(p)
	end)
	local buoy =
		World.part("Buoy", World.v(L.Buoy), Vector3.new(3, 3, 3), Color3.fromRGB(255, 80, 40))
	buoy.Shape = Enum.PartType.Ball
	buoy.Material = Enum.Material.Neon
	World.prompt(buoy, "Put", "Buoy", function(p)
		self:_deposit(p)
	end)
end

function DiveService:_publishHold()
	local kg = kgOf(self.Hold)
	World.setLabel(self.HoldLabel, nil, "BoatHold", kg)
end

function DiveService:_deposit(p: Player)
	local bag = self.Bag[p]
	if not bag or #bag == 0 then
		return
	end
	local moved, left = Dive.deposit(bag, kgOf(self.Hold), self:HoldCap())
	for _, i in moved do
		table.insert(self.Hold, i)
	end
	self.Bag[p] = left
	if #left > 0 then
		World.toast(p, "No", "BoatHold")
	end
	self:_publishHold()
end

function DiveService:_spawnFish(name: string)
	local item = C.SeaItems[name]
	local box = L.FishBoxes[item.Zone]
	if not box then
		return
	end
	local r = Random.new()
	local function rnd(): Vector3
		return Vector3.new(
			r:NextNumber(box.min[1], box.max[1]),
			r:NextNumber(box.min[2], box.max[2]),
			r:NextNumber(box.min[3], box.max[3])
		)
	end
	local size = if name == "SeaBass" then Vector3.new(3, 1.5, 1) else Vector3.new(1.5, 1, 1)
	local fish = World.part(name, rnd(), size, FISH_COLORS[name] or Color3.new(1, 1, 1))
	fish.CanCollide = false
	fish.Material = Enum.Material.SmoothPlastic
	local prompt = World.prompt(fish, "Take", name, function(p)
		self:_catch(p, fish, name)
	end)
	prompt.MaxActivationDistance = C.Tuning.PromptDistance
	local alive = true
	fish.Destroying:Connect(function()
		alive = false
	end)
	task.spawn(function()
		while alive do
			local to = rnd()
			local secs = (to - fish.Position).Magnitude / 4
			fish.CFrame = CFrame.lookAt(fish.Position, to)
			TweenService
				:Create(fish, TweenInfo.new(secs, Enum.EasingStyle.Linear), { Position = to })
				:Play()
			task.wait(secs)
		end
	end)
end

function DiveService:_catch(p: Player, fish: BasePart, name: string)
	if not self.Open or fish.Parent == nil then
		return
	end
	local bag = self.Bag[p] or {}
	self.Bag[p] = bag
	local kg = C.SeaItems[name].WeightKg
	if not Dive.canCarry(kgOf(bag), kg, self:BagCap()) then
		World.toast(p, "No", "Bag")
		return
	end
	table.insert(bag, { name = name, kg = kg })
	self.Progress:Collect(p, name)
	fish:Destroy()
	task.delay(C.Tuning.FishRespawnSeconds, function()
		self:_spawnFish(name)
	end)
end

-- per-player tick -----------------------------------------------------------------

function DiveService:_tickPlayer(p: Player, dt: number)
	local hrp = World.rootPart(p)
	local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then
		return
	end
	local tank = self:TankMax()
	local ox = self.Oxygen[p] or tank
	local depth = -hrp.Position.Y
	local inSea = hrp.Position.X > L.Sea.minX and depth > 1
	local bag = self.Bag[p] or {}
	local bagKg = kgOf(bag)
	if inSea then
		local zone = Dive.zoneFor(depth, C.Zones)
		ox = Dive.drain(ox, dt, zone, C.Oxygen, self.Run:CardMul("OxygenDrainMul"))
		p:SetAttribute("Zone", zone)
	else
		ox = math.min(tank, ox + C.Tuning.SurfaceRefillPerSecond * dt)
		p:SetAttribute("Zone", "")
	end
	if ox <= 0 then
		-- blackout: the bag is lost, the boat hold is not
		self.Bag[p] = {}
		bagKg = 0
		ox = tank
		World.teleport(p, World.v(L.Boat))
		World.toast(p, "No", "OxygenTank")
		print(`[Dive] {p.Name} blacked out`)
	end
	self.Oxygen[p] = ox
	local finsMul = 1 + C.UpgradeEffects.FinsSpeedPerTier * self.Run:Tier("Fins")
	hum.WalkSpeed = if inSea
		then Dive.swimSpeed(
			C.Carry.SwimSpeed,
			finsMul,
			bagKg,
			self:BagCap(),
			C.Carry.OverweightSpeedMultiplier
		)
		else C.Carry.SwimSpeed
	p:SetAttribute("Oxygen", math.floor(ox))
	p:SetAttribute("OxygenMax", math.floor(tank))
	p:SetAttribute("OxygenWarn", Dive.warnLevel(ox, tank, C.Oxygen.WarnFractions))
	p:SetAttribute("Depth", math.max(0, math.floor(depth)))
	p:SetAttribute("BagKg", bagKg)
	p:SetAttribute("BagCap", self:BagCap())
	local names = {}
	for _, i in bag do
		table.insert(names, Names[i.name])
	end
	p:SetAttribute("Bag", table.concat(names, ", "))
end

return DiveService
