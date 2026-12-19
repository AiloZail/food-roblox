--!strict
-- CutsceneController - films the opening ride (CutsceneService, Config/Cutscene, storyboard design/prompts/67):
-- 1 pull away from behind, 2 track from the sea side, 3 a fixed shot as it arrives at the shop, 4 follow the last
-- rider up the front steps. Runs while GameState.Phase == "Departing" and RideStart is set, until RideDone.
-- No text, no UI: the player's ScreenGuis are hidden meanwhile. Then the camera goes back to CameraController (Custom).
-- A skip picture (bottom-right) sends Net "RideSkip"; the server ends the ride once every rider pressed it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Cfg = require(ReplicatedStorage.Shared.Config.Cutscene)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Path = require(ReplicatedStorage.Shared.Core.Cutscene)
local Net = require(ReplicatedStorage.Shared.Net)

local CutsceneController = Knit.CreateController({ Name = "CutsceneController" })

local STEP = "Cutscene"
local TOTAL = Path.total(Cfg.Legs)
local S = Cfg.Shots

local function v3(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

-- the vehicle's frame at t, worked out here from the same path so the camera glides even if replication steps
local function vehicleAt(t: number): CFrame
	local p = Path.at(Cfg.Path, Cfg.Legs, t)
	local hx, hz = Path.heading(Cfg.Path, Cfg.Legs, t)
	local pos = Vector3.new(p[1], p[2] + Cfg.VehicleSize[2] / 2, p[3])
	return CFrame.lookAt(pos, pos + Vector3.new(hx, 0, hz))
end

-- the rider farthest from the top of the front steps: the last one in
local function lastRider(): BasePart?
	local e = L.Shop.Entries.Dining
	local top = Vector3.new(e[1], L.Shop.FloorY, e[2])
	local best, far = nil, -1
	for _, p in Players:GetPlayers() do
		local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if r and r:IsA("BasePart") and (r.Position - top).Magnitude > far then
			best, far = r, (r.Position - top).Magnitude
		end
	end
	return best
end

local function shot(t: number): CFrame
	local up = Vector3.new(0, S.LookUp, 0)
	if t >= TOTAL then
		local r = lastRider()
		if r then
			return CFrame.lookAt(r.Position + v3(S.Follow), r.Position + up)
		end
	end
	local v = vehicleAt(t)
	if t < S.DepartSeconds then
		return CFrame.lookAt((v * CFrame.new(v3(S.Depart))).Position, v.Position + up)
	elseif t < TOTAL - S.ArriveSeconds then
		return CFrame.lookAt(v.Position + v3(S.Track), v.Position + up)
	end
	return CFrame.lookAt(v3(S.Arrive), v.Position + up)
end

function CutsceneController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	if not gs then
		return -- fail inert: the server ride still runs, the first-person camera rides along
	end
	local player = Players.LocalPlayer
	local stop: (() -> ())? = nil

	local function play(start: number)
		local cam = workspace.CurrentCamera
		local hidden: { ScreenGui } = {}
		for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled then
				g.Enabled = false
				table.insert(hidden, g)
			end
		end
		-- the first-person camera hides our own head; show the whole body in the shots
		for _, d in if player.Character then player.Character:GetDescendants() else {} do
			if d:IsA("BasePart") or d:IsA("Decal") then
				(d :: any).LocalTransparencyModifier = 0
			end
		end
		-- the skip picture, same corner and art as the losing scene's skip
		local skipGui = Instance.new("ScreenGui")
		skipGui.Name, skipGui.ResetOnSpawn, skipGui.IgnoreGuiInset = "RideSkip", false, true
		local skip = Instance.new("ImageButton")
		skip.BackgroundTransparency, skip.Image = 1, `{Icons.Base}btn_skip.png`
		skip.AnchorPoint, skip.Position = Vector2.one / 2, UDim2.fromScale(0.9, 0.84)
		skip.Size, skip.SizeConstraint = UDim2.fromScale(0.13, 0.13), Enum.SizeConstraint.RelativeYY
		skip.Parent = skipGui
		skip.Activated:Connect(function()
			skip.Visible = false
			local r = Net.client("RideSkip")
			if r then
				r:FireServer()
			end
		end)
		skipGui.Parent = player:WaitForChild("PlayerGui")
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = shot(workspace:GetServerTimeNow() - start)
		stop = function()
			stop = nil
			skipGui:Destroy()
			RunService:UnbindFromRenderStep(STEP)
			for _, g in hidden do
				g.Enabled = true
			end
			cam.CameraType = Enum.CameraType.Custom -- CameraController takes it back on its next frame
		end
		local walked = false
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
			local t = workspace:GetServerTimeNow() - start
			-- hop-off walk: this client owns its body and keeps it in the Seated state, so the server's MoveTo is
			-- ignored (QA 2026-12-18: riders stood still at the hop-off spot). Once the server has stood us up, walk here.
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if
				not walked
				and t >= TOTAL + Cfg.StandUpSeconds + 0.1
				and hum
				and not hum.SeatPart
			then
				walked = true
				local e = L.Shop.Entries.Dining
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.Running)
				hum:MoveTo(Vector3.new(e[1], L.Shop.FloorY, e[2]))
			end
			if t > TOTAL + Cfg.WalkSeconds + 2 then -- the server is late with RideDone: give the camera back anyway
				if stop then
					stop()
				end
				return
			end
			cam.CFrame = cam.CFrame:Lerp(shot(t), math.min(1, S.Smooth * dt))
		end)
	end

	local function refresh()
		local riding = gs:GetAttribute("Phase") == "Departing"
			and gs:GetAttribute("RideDone") ~= true
		local start = gs:GetAttribute("RideStart")
		if riding and type(start) == "number" and not stop then
			-- someone joining mid-drive (they spawn at the shop) watches the rest; after the drive, nothing
			if workspace:GetServerTimeNow() - start < TOTAL then
				play(start)
			end
		elseif not riding and stop then
			stop()
		end
	end
	for _, a in { "Phase", "RideStart", "RideDone" } do
		gs:GetAttributeChangedSignal(a):Connect(refresh)
	end
	refresh()
end

return CutsceneController
