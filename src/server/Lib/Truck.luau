--!strict
-- The red songthaew (approved stud model, design/songthaew-model.md), welded to the invisible Vehicle so the ride
-- moves it all, plus one invisible Roblox Seat per rider.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Cfg = require(ReplicatedStorage.Shared.Config.Cutscene)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local Truck = {}

function Truck.build(vehicle: BasePart): Model
	-- model origin = the ground under the truck's middle; front = -z like the vehicle
	local model = ModelBuild(
		require(Models.SongthaewData) :: any,
		vehicle.CFrame * CFrame.new(0, Cfg.TruckGround, 0),
		"Truck"
	) :: Model
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, true
		end
	end
	local root = model.PrimaryPart :: BasePart
	root.Anchored = false
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = vehicle, root, root

	-- one invisible Roblox Seat per rider (CutsceneService sits them with Seat:Sit); no touch, so nobody sits by bumping
	for i, st in Cfg.Seats do
		local seat = Instance.new("Seat")
		seat.Name = "RideSeat" .. i
		seat.Size = Vector3.new(1.2, 0.1, 1.2)
		seat.Transparency, seat.CanCollide, seat.CanTouch, seat.CanQuery, seat.Massless =
			1, false, false, false, true
		seat.CFrame = vehicle.CFrame
			* CFrame.new(st[1], Cfg.SeatTop, st[3])
			* CFrame.Angles(0, math.rad(st[4]), 0)
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = vehicle, seat, seat
		seat.Parent = model
	end
	model.Parent = vehicle
	return model
end

return Truck
