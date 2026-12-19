--!strict
-- CameraController - first-person headcam that rides the animated head (Config/Camera, GDD ✅ option B).
-- Runs after Roblox's own camera each frame and only moves the eye and rolls it: the look direction is left alone,
-- so the default camera never drifts. Your own body stays visible (head and hats hidden) so looking down shows it.
-- Any script that takes the camera (CameraType not Custom, e.g. a cooking close-up) is left alone.
-- The eye follows the head through a smoothed offset from the root, so walk-animation bob does not shake it,
-- and Camera.Focus is kept ahead of the eye: Roblox turns the body toward Focus, so a Focus left at the head
-- (behind the pushed-forward eye) turned the body backwards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Cfg = require(ReplicatedStorage.Shared.Config.Camera)

local CameraController = Knit.CreateController({ Name = "CameraController" })

local player = Players.LocalPlayer
local TAU = math.pi * 2

local phase, t = 0, 0
local roll, dip, dipVel = 0, 0, 0
local headOffset: Vector3? = nil -- smoothed head position relative to the root
local vignette: { Frame } = {}
local aimDot: Frame? = nil
local shake = 1 -- 0 when the player turned camera bob off (SettingsController)

local function hidden(part: BasePart, head: BasePart?): boolean
	if part == head then
		return true
	end
	-- hats and hair sit in front of the eye; every other accessory stays visible
	local acc = part.Parent
	if acc and acc:IsA("Accessory") then
		local weld = part:FindFirstChildWhichIsA("Weld")
		return weld == nil or weld.Part1 == head
	end
	return false
end

local function buildVignette()
	local gui = Instance.new("ScreenGui")
	gui.Name = "CamVignette"
	gui.IgnoreGuiInset = true
	gui.ResetOnSpawn = false
	gui.DisplayOrder = -10
	-- four edge bands, each fading from black at the screen edge to clear; corners darken where two overlap
	for i, rot in { 0, 90, 180, 270 } do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.BorderSizePixel = 0
		local side = i % 2 == 1
		f.Size = if side then UDim2.fromScale(0.28, 1) else UDim2.fromScale(1, 0.32)
		f.AnchorPoint = Vector2.new(if rot == 180 then 1 else 0, if rot == 270 then 1 else 0)
		f.Position = UDim2.fromScale(if rot == 180 then 1 else 0, if rot == 270 then 1 else 0)
		local g = Instance.new("UIGradient")
		g.Rotation = rot
		g.Parent = f
		f.Parent = gui
		table.insert(vignette, f)
	end
	-- the mouse arrow is hidden; a small dot marks the screen centre, where clicks and the arrange tool aim
	-- (user 2026-12-11 picked option B)
	local dot = Instance.new("Frame")
	dot.Name = "AimDot"
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Position = UDim2.fromScale(0.5, 0.5)
	dot.Size = UDim2.fromOffset(Cfg.DotSize, Cfg.DotSize)
	dot.BackgroundColor3 = Color3.new(1, 1, 1)
	dot.BorderSizePixel = 0
	Instance.new("UICorner", dot).CornerRadius = UDim.new(0.5, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Color = Color3.new(0, 0, 0)
	stroke.Transparency = 0.3
	stroke.Parent = dot
	dot.Parent = gui
	aimDot = dot
	gui.Parent = player:WaitForChild("PlayerGui")
end

local function applyVignette()
	local edge = 1 - Cfg.Vignette * shake * 0.85
	for _, f in vignette do
		local g = f:FindFirstChildOfClass("UIGradient") :: UIGradient
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, edge),
			NumberSequenceKeypoint.new(0.6, 1 - (1 - edge) * 0.15),
			NumberSequenceKeypoint.new(1, 1),
		})
	end
end

local function applyLook()
	workspace.CurrentCamera.FieldOfView = Cfg.Fov
	applyVignette()
end

local function onCharacter(char: Model)
	headOffset = nil
	local hum = char:WaitForChild("Humanoid") :: Humanoid
	hum.StateChanged:Connect(function(_, new)
		if new == Enum.HumanoidStateType.Landed then
			dipVel = -Cfg.LandDip * 8
		end
	end)
end

local function carrying(): boolean
	local carry = player:GetAttribute("Carry")
	return (carry ~= nil and carry ~= "")
		or player:GetAttribute("Hand") ~= nil
		or player:GetAttribute("Load") ~= nil
		or player:GetAttribute("Plates") ~= nil
end

local function step(dt: number)
	local cam = workspace.CurrentCamera
	if aimDot then
		-- the mouse arrow is hidden everywhere: when the mouse is free (the kitchen close-ups, the card screen) the dot follows it
		-- (user 2026-12-15 "ไม่เห็นมีจุดเลยจุดที่เอาไว้บอกเมาส์อะ")
		local m = UserInputService:GetMouseLocation() -- screen space, as the dot's gui (IgnoreGuiInset)
		-- the card screen and the losing scene free the mouse with a Modal button, which leaves MouseBehavior at LockCenter
		local gs = ReplicatedStorage:FindFirstChild("GameState")
		local free = gs ~= nil
				and (gs:GetAttribute("CardOffer") ~= nil or gs:GetAttribute("Lost") ~= nil)
			or player.PlayerGui:FindFirstChild("InfoCard") ~= nil -- the stall's big card (Ui/InfoCard)
			or player.PlayerGui:FindFirstChild("Receipt") ~= nil -- the day's bill (Ui/Receipt)
			or player.PlayerGui:FindFirstChild("LobbyBill") ~= nil -- the lobby (LobbyController)
			or player.PlayerGui:FindFirstChild("SettingsBill") ~= nil -- the settings (Ui/SettingsBill)
		aimDot.Position = if not free
				and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
			then UDim2.fromScale(0.5, 0.5)
			else UDim2.fromOffset(m.X, m.Y)
	end
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local head = char and char:FindFirstChild("Head") :: BasePart?
	if
		cam.CameraType ~= Enum.CameraType.Custom
		or not (hum and root and head)
		or hum.Health <= 0
	then
		return
	end
	local k = math.min(1, Cfg.Smooth * dt)
	local vel = root.AssemblyLinearVelocity
	local flatVel = Vector3.new(vel.X, 0, vel.Z)
	local walk = math.max(hum.WalkSpeed, 1)
	local ratio = math.clamp(flatVel.Magnitude / walk, 0, 1.5)
	local grounded = hum.FloorMaterial ~= Enum.Material.Air

	t += dt
	if grounded then
		phase += flatVel.Magnitude * dt * Cfg.BobFreq * TAU
	end
	local bobY = shake
		* (
			-math.abs(math.sin(phase)) * Cfg.BobAmp * ratio
			+ math.sin(t * 1.6) * Cfg.BreathAmp * (1 - math.min(ratio, 1))
		)
	local bobX = shake * math.cos(phase) * Cfg.BobAmp * 0.5 * ratio

	local rot = cam.CFrame.Rotation
	local right = rot.RightVector
	roll += ((-flatVel:Dot(right) / walk) * Cfg.StrafeRoll - roll) * k
	-- landing dip: a damped spring pulled back to 0
	dipVel += (-dip * 60 - dipVel * 12) * dt
	dip += dipVel * dt

	local lookVec = rot.LookVector
	local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
	flatLook = if flatLook.Magnitude > 1e-3 then flatLook.Unit else Vector3.zero
	local rawOffset = head.Position - root.Position
	local off = headOffset or rawOffset
	off += (rawOffset - off) * math.min(1, Cfg.HeadSmooth * dt)
	headOffset = off
	-- push the eye forward only when looking down, so looking ahead keeps the hands in front of the eye
	local forward = Cfg.Forward * math.clamp(-lookVec.Y * 2, 0, 1)
	local base = root.Position + off + Vector3.new(0, 0.15, 0)
	local pos = base + flatLook * forward + right * bobX + Vector3.new(0, bobY + dip * shake, 0)
	cam.CFrame = CFrame.new(pos) * rot * CFrame.Angles(0, 0, math.rad(roll * shake))
	cam.Focus = CFrame.new(pos + lookVec * 2)

	-- the swim animation raises the arms (and any hand accessory) across the eye, so hide the whole body underwater
	local swimming = hum:GetState() == Enum.HumanoidStateType.Swimming
	-- what you carry hangs from the camera: looking down, your own chest would cover it
	local gone = swimming or carrying()
	for _, p in char:GetDescendants() do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = if gone or hidden(p, head) then 1 else 0
		end
	end
end

--- Settings "CameraBob": off stills the bob, breathing, strafe tilt, landing dip and the dark screen edges.
function CameraController:SetShake(on: boolean)
	shake = if on then 1 else 0
	applyVignette() -- not the FOV: a cooking close-up may be holding its own
end

function CameraController:KnitStart()
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player.CameraMaxZoomDistance = 0.5
	UserInputService.MouseIconEnabled = false
	buildVignette()
	applyLook()
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		task.spawn(onCharacter, player.Character)
	end
	RunService:BindToRenderStep("KruaHeadcam", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local ok, err = pcall(step, dt)
		if not ok then
			warn(`[Camera] {err}`)
		end
	end)
end

return CameraController
