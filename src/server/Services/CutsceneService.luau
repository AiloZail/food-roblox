--!strict
-- CutsceneService - the opening ride (Config/Cutscene, design/lobby-balance.md "cutscene (agent)").
-- Contract with DayCycleService:_lobby(): GameState.Phase "Lobby" = everyone sits on the vehicle at the road's start;
-- Phase "Departing" = drive to the shop, hop off, walk up, then GameState.RideDone = true. The day loop resets RideDone.
-- Also sets GameState.RideStart (server time the drive began) so CutsceneController films the same moment.
-- The vehicle is an invisible anchored box until its model is picked; a rider is welded to it, so the server moves all.
-- Late joiners and anyone who respawns after the go simply start at the shop's SpawnLocation.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local Cfg = require(ReplicatedStorage.Shared.Config.Cutscene)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Path = require(ReplicatedStorage.Shared.Core.Cutscene)
local World = require(script.Parent.Parent.Lib.World)
local Truck = require(script.Parent.Parent.Lib.Truck)

local CutsceneService = Knit.CreateService({ Name = "CutsceneService" })

local TOTAL = Path.total(Cfg.Legs)

local function frameAt(t: number): CFrame
	local p = Path.at(Cfg.Path, Cfg.Legs, t)
	local hx, hz = Path.heading(Cfg.Path, Cfg.Legs, t)
	local pos = Vector3.new(p[1], p[2] + Cfg.VehicleSize[2] / 2, p[3])
	return CFrame.lookAt(pos, pos + Vector3.new(hx, 0, hz))
end

function CutsceneService:KnitStart()
	self.State = Knit.GetService("RunStateService").State :: Folder
	self.Riders = {} :: { [Player]: number } -- player -> seat index
	self.RideId = 0
	self.Skips = {} :: { [Player]: true } -- riders who pressed skip this ride

	local v = World.part("Vehicle", Vector3.zero, World.v(Cfg.VehicleSize), Color3.new(1, 1, 1))
	v.Transparency = 1
	v.CanCollide = false
	v.CanQuery = false
	v.CanTouch = false
	v.CFrame = frameAt(0)
	self.Vehicle = v
	Truck.build(v)

	local function onPhase()
		local phase = self.State:GetAttribute("Phase")
		if phase == "Lobby" then
			self.RideId += 1 -- stops a ride still running
			v.CFrame = frameAt(0)
			for _, p in Players:GetPlayers() do
				self:_board(p)
			end
		elseif phase == "Departing" then
			self:_ride()
		elseif next(self.Riders) then
			self.RideId += 1 -- the day loop moved on (timeout, debug skip): drop everyone at the shop
			self:_hopOff()
		end
	end
	self.State:GetAttributeChangedSignal("Phase"):Connect(onPhase)

	local function added(p: Player)
		p.CharacterAdded:Connect(function(char)
			self.Riders[p] = nil -- the old body's weld went with it
			char:WaitForChild("HumanoidRootPart", 5)
			task.wait() -- let the SpawnLocation place the body first
			if self.State:GetAttribute("Phase") == "Lobby" and p.Character == char then
				self:_board(p)
			end
		end)
	end
	Players.PlayerAdded:Connect(added)
	for _, p in Players:GetPlayers() do
		added(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		self.Riders[p] = nil
		self.Skips[p] = nil
		self:_trySkip() -- the last rider who had not pressed may be the one leaving
	end)
	Net.server("RideSkip").OnServerEvent:Connect(function(p: Player)
		-- trust boundary: only a rider, only while driving, once each
		if
			self.State:GetAttribute("Phase") ~= "Departing"
			or not self.Riders[p]
			or self.Skips[p]
		then
			return
		end
		self.Skips[p] = true
		self:_trySkip()
	end)
	onPhase()
end

--- Sit `p` on the first free seat (or the last if more players than seats), welded to the vehicle.
function CutsceneService:_board(p: Player)
	local char = p.Character
	local hrp = World.rootPart(p)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hrp and hum) or self.Riders[p] then
		return
	end
	local taken = {}
	for _, i in self.Riders do
		taken[i] = true
	end
	local seat = #Cfg.Seats
	for i = 1, #Cfg.Seats do
		if not taken[i] then
			seat = i
			break
		end
	end
	local ride = self.Vehicle:FindFirstChild("Truck")
	local rideSeat = ride and ride:FindFirstChild("RideSeat" .. seat)
	if rideSeat and rideSeat:IsA("Seat") and not rideSeat.Occupant then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = rideSeat.CFrame + Vector3.new(0, 2, 0)
		rideSeat:Sit(hum) -- a real seat: sit pose, legs over the bench
		self.Riders[p] = seat
		return
	end
	local s = Cfg.Seats[seat]
	hrp.AssemblyLinearVelocity = Vector3.zero
	hrp.CFrame = self.Vehicle.CFrame
		* CFrame.new(s[1], s[2], s[3])
		* CFrame.Angles(0, math.rad(s[4]), 0)
	local weld = Instance.new("WeldConstraint")
	weld.Name = "RideWeld"
	weld.Part0 = self.Vehicle
	weld.Part1 = hrp
	weld.Parent = hrp
	hum.Sit = true
	self.Riders[p] = seat
end

--- Unweld every rider, put them at their hop-off spot and walk them up the front steps.
function CutsceneService:_hopOff()
	local entry = L.Shop.Entries.Dining
	local top = Vector3.new(entry[1], L.Shop.FloorY, entry[2])
	local riders = table.clone(self.Riders)
	table.clear(self.Riders)
	-- first stand everyone up; the client owns its body and still thinks it sits for a moment,
	-- so a teleport in the same frame gets pulled back onto the truck (seen in the 2-player test)
	for p in riders do
		local hrp = World.rootPart(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		local weld = hrp and hrp:FindFirstChild("RideWeld")
		if weld then
			weld:Destroy()
		end
		local sw = hum and hum.SeatPart and hum.SeatPart:FindFirstChild("SeatWeld")
		if sw then
			sw:Destroy()
		end
		if hum then
			hum.Sit = false
		end
	end
	task.wait(Cfg.StandUpSeconds)
	for p, seat in riders do
		local hrp = World.rootPart(p)
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.CFrame = CFrame.lookAt(World.v(Cfg.HopOff[math.min(seat, #Cfg.HopOff)]), top)
			hum:MoveTo(top)
		end
	end
end

--- Every rider still on board pressed skip: drop them at the shop now and end the ride.
function CutsceneService:_trySkip()
	if self.State:GetAttribute("Phase") ~= "Departing" or not next(self.Riders) then
		return
	end
	for p in self.Riders do
		if not self.Skips[p] then
			return
		end
	end
	self.RideId += 1 -- stops the drive loop
	self.Vehicle.CFrame = frameAt(TOTAL)
	self:_hopOff()
	self.Vehicle.CFrame = frameAt(0) -- skipped: no walk to wait for, the truck leaves at once
	self.State:SetAttribute("RideDone", true)
end

function CutsceneService:_ride()
	self.RideId += 1
	table.clear(self.Skips)
	if Cfg.SkipRide then
		-- no RideStart: the client never starts the drive; riders land at the shop at once
		self.State:SetAttribute("RideStart", nil)
		self.Vehicle.CFrame = frameAt(TOTAL)
		self:_hopOff()
		self.Vehicle.CFrame = frameAt(0)
		self.State:SetAttribute("RideDone", true)
		return
	end
	local id = self.RideId
	local v = self.Vehicle
	self.State:SetAttribute("RideStart", workspace:GetServerTimeNow())
	task.spawn(function()
		local t0 = os.clock()
		while id == self.RideId and os.clock() - t0 < TOTAL do
			v.CFrame = frameAt(os.clock() - t0)
			RunService.Heartbeat:Wait()
		end
		if id ~= self.RideId then
			return
		end
		v.CFrame = frameAt(TOTAL)
		self:_hopOff()
		task.wait(Cfg.WalkSeconds)
		if id == self.RideId then
			v.CFrame = frameAt(0) -- the truck leaves: the shop front stays clear for the day
			self.State:SetAttribute("RideDone", true)
		end
	end)
end

return CutsceneService
