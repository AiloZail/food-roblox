--!strict
-- KitchenController - draws the grilled prawn skewers (design/kitchen-port.md): on each grill slot (GrillSlot tag,
-- KitchenService publishes SideA/SideB/Down/Since), loaded on the board (SkewerBoard tag, Loaded), and in the local
-- player's hand (Carry = "Skewer", SkewerA/SkewerB) held diagonally, tip up and left, like the kitchen lab.
-- Colour runs on from the server's numbers through Core.Grill, so cooking needs no packets.
-- Grill close-up (Net KitchenZoom, kitchen-steps ✅): the camera looks down at the slot, the mouse is free, prompts
-- are off; a tap on the skewer flips it, a drag takes it into the hand (Net Kitchen), walking leaves.
-- Fridge close-up (Zoom = "Fridge" on the part, design/prompts/37-fridge-pick.md A): looking straight in with the
-- doors hidden, the stock on the shelves (Ui/FridgeShelves); a click on an item takes it, until the hands are full;
-- a click outside the items leaves.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Look = require(ReplicatedStorage.Shared.Config.KitchenLook)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Net = require(ReplicatedStorage.Shared.Net)
local SkewerModel = require(script.Parent.Parent.Ui.SkewerModel)
local FridgeShelves = require(script.Parent.Parent.Ui.FridgeShelves)

local KitchenController = Knit.CreateController({ Name = "KitchenController" })

local player = Players.LocalPlayer
local PAINT_EVERY = 0.1 -- seconds between recolours of a cooking skewer

type Shown = { model: Model, roll: number, paintAt: number }

-- hand frame in camera space: +X runs from the tip to the handle, the prawns' flat side faces the camera
local HAND_X = -Look.HandTipDir.Unit
local HAND_Y = (Vector3.zAxis - HAND_X * HAND_X.Z).Unit
local HAND_CF = CFrame.fromMatrix(Look.HandAt, HAND_X, HAND_Y)

-- distance along a ray to a box, or nil (the skewer's parts are CanQuery off, so no Raycast)
local function rayBox(origin: Vector3, dir: Vector3, cf: CFrame, size: Vector3): number?
	local o, d = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(dir)
	local tmin, tmax = 0, math.huge
	for _, ax in { "X", "Y", "Z" } do
		local h, oa, da = (size :: any)[ax] / 2, (o :: any)[ax], (d :: any)[ax]
		if math.abs(da) < 1e-6 then
			if math.abs(oa) > h then
				return nil
			end
		else
			local t1, t2 = (-h - oa) / da, (h - oa) / da
			if t1 > t2 then
				t1, t2 = t2, t1
			end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then
				return nil
			end
		end
	end
	return tmin
end

local function sidesOf(part: Instance): { number }?
	local a, b = part:GetAttribute("SideA"), part:GetAttribute("SideB")
	if type(a) ~= "number" or type(b) ~= "number" then
		return nil
	end
	local since = part:GetAttribute("Since")
	local down = part:GetAttribute("Down")
	if type(since) == "number" and type(down) == "number" then
		return Grill.advance({ a, b }, down, workspace:GetServerTimeNow() - since, GameConfig.Grill)
	end
	return { a, b }
end

function KitchenController:KnitStart()
	SkewerModel.new():Destroy() -- build the template now: it yields, which a RenderStepped handler must not
	local shown: { [Instance]: Shown } = {}
	local hand: Shown? = nil

	local function drop(key: Instance)
		local s = shown[key]
		if s then
			s.model:Destroy()
			shown[key] = nil
		end
	end

	local function ensure(key: Instance): Shown
		local s = shown[key]
		if not s then
			local m = SkewerModel.new()
			m.Parent = workspace
			s = { model = m, roll = 0, paintAt = 0 }
			shown[key] = s
		end
		return s :: Shown
	end

	local function track(tag: string)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(drop)
	end
	track("GrillSlot")
	track("SkewerBoard")

	-- the grill close-up ----------------------------------------------------------------------------------------
	local zoom: BasePart? = nil
	local saved: { mode: Enum.CameraMode, fov: number }? = nil
	local press: Vector2? = nil
	local shelves: FridgeShelves.Shelves? = nil
	local zoomCF = CFrame.identity -- held every frame: the camera scripts move a Scriptable camera once on a mode change
	local stockConn: RBXScriptConnection? = nil
	local remote = Net.client("Kitchen")
	local glow = Instance.new("Highlight")
	glow.FillColor, glow.OutlineColor = Icons.Glow.Color, Icons.Glow.Color
	glow.FillTransparency, glow.OutlineTransparency = Icons.Glow.Fill, Icons.Glow.Outline
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Enabled = false
	glow.Parent = workspace.CurrentCamera

	local function rootPart(): BasePart?
		local c = player.Character
		return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	end

	-- the close-up camera, held every frame: Roblox's camera scripts can hand the camera back (type and place)
	local function holdCamera()
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = zoomCF
	end

	local function leave()
		if not zoom then
			return
		end
		zoom, press = nil, nil
		glow.Enabled = false
		if shelves then
			FridgeShelves.close(shelves)
			shelves = nil
		end
		if stockConn then
			stockConn:Disconnect()
			stockConn = nil
		end
		-- the body back (CameraController hides the head again on its next frame)
		pcall(RunService.UnbindFromRenderStep, RunService, "FridgeHideBody") -- only bound for the fridge
		for _, b in (player.Character and player.Character:GetDescendants() or {}) do
			if b:IsA("BasePart") or b:IsA("Decal") then
				b.LocalTransparencyModifier = 0
			end
		end
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom
		if saved then
			cam.FieldOfView = saved.fov
		end
		player.CameraMode = if saved then saved.mode else Enum.CameraMode.LockFirstPerson
		saved = nil
		ProximityPromptService.Enabled = true
		local root = rootPart()
		if root then
			root.Anchored = false
		end
	end

	local function enter(slot: BasePart)
		local root = rootPart()
		if zoom or not root then
			return
		end
		zoom = slot
		saved = { mode = player.CameraMode, fov = workspace.CurrentCamera.FieldOfView }
		player.CameraMode = Enum.CameraMode.Classic -- the mouse is free to point at the skewer
		ProximityPromptService.Enabled = false -- clicks belong to the close-up
		root.Anchored = true -- stand still at the station
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = Look.ZoomFov
		local drawn = slot:FindFirstChild("Drawn") :: ObjectValue?
		local fridge = drawn and drawn.Value
		if slot:GetAttribute("Zoom") == "Fridge" and fridge and fridge:IsA("Model") then
			local frame = fridge:GetPivot()
			zoomCF = CFrame.lookAt(frame * Look.FridgeEye, frame * Look.FridgeLook)
			cam.CFrame = zoomCF
			shelves = FridgeShelves.open(slot, fridge)
			-- the eye stands behind the body: hide it after Roblox's own camera shows it again each frame
			RunService:BindToRenderStep("FridgeHideBody", Enum.RenderPriority.Last.Value, function()
				for _, b in (player.Character and player.Character:GetDescendants() or {}) do
					if b:IsA("BasePart") or b:IsA("Decal") then
						b.LocalTransparencyModifier = 1
					end
				end
			end)
			stockConn = slot.AttributeChanged:Connect(
				function() -- an item taken: the shelves follow the stock
					if shelves then
						FridgeShelves.close(shelves)
						shelves = FridgeShelves.open(slot, fridge)
					end
				end
			)
			return
		end
		local top = slot.CFrame * CFrame.new(0, slot.Size.Y / 2, 0)
		local away = root.Position - top.Position
		away = Vector3.new(away.X, 0, away.Z)
		away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
		zoomCF = CFrame.lookAt(
			top.Position + away * Look.ZoomBack + Vector3.yAxis * Look.ZoomUp,
			top.Position + away * 0.3 - Vector3.yAxis * 0.2
		)
		cam.CFrame = zoomCF
	end

	local zoomEvent = Net.client("KitchenZoom")
	if zoomEvent then
		zoomEvent.OnClientEvent:Connect(function(slot: Instance)
			if slot:IsA("BasePart") then
				enter(slot)
			end
		end)
	end

	-- the skewer under a screen point, in the close-up
	local function onSkewer(at: Vector2): boolean
		local s = zoom and shown[zoom]
		if not s then
			return false
		end
		local ray = workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y)
		local cf, size = s.model:GetBoundingBox()
		return rayBox(ray.Origin, ray.Direction * 50, cf, size) ~= nil
	end

	-- the fridge item under a screen point, in the fridge close-up
	local function onItem(at: Vector2): (string?, Model?)
		if not shelves then
			return nil, nil
		end
		local ray = workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y)
		local best, bestT, bestM = nil, math.huge, nil
		local s = shelves :: FridgeShelves.Shelves
		for item, hit in s.hits do
			local t = rayBox(ray.Origin, ray.Direction * 50, hit.cf, hit.size)
			if t and t < bestT then
				best, bestT, bestM = item, t, s.items[item]
			end
		end
		return best, bestM
	end

	local function pointer(io: InputObject): Vector2
		return if io.UserInputType == Enum.UserInputType.Touch
			then Vector2.new(io.Position.X, io.Position.Y)
			else UserInputService:GetMouseLocation()
	end

	local function isPress(io: InputObject): boolean
		return io.UserInputType == Enum.UserInputType.MouseButton1
			or io.UserInputType == Enum.UserInputType.Touch
	end

	UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		if zoom and not processed and isPress(io) then
			local at = pointer(io)
			press = if shelves or onSkewer(at) then at else nil -- the fridge: a miss counts too (it leaves)
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		local slot, from = zoom, press
		if not (slot and from and isPress(io)) then
			return
		end
		press = nil
		if shelves then -- a click on an item takes one; a click that misses every item leaves
			local item = onItem(from)
			if item then
				if remote then
					remote:FireServer(item, slot)
				end
			elseif not onItem(pointer(io)) then
				leave()
			end
			return
		end
		local dragged = (pointer(io) - from).Magnitude > Look.DragPixels
		if remote then
			remote:FireServer(if dragged then "Take" else "Flip", slot)
		end
	end)

	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		if zoom then
			local c = player.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			-- walk to leave; the skewer gone (taken, by us or anyone) ends it too
			local held = player:GetAttribute("HandCount")
			local done = if shelves
				then type(held) == "number" and held >= GameConfig.Tuning.HandCapacity
				else zoom:GetAttribute("SideA") == nil
			if
				(hum and hum.MoveDirection.Magnitude > 0.1)
				or done
				or player:GetAttribute("Carry") ~= nil
			then
				leave()
			elseif shelves then
				holdCamera()
				local item, m = onItem(UserInputService:GetMouseLocation())
				glow.Adornee = m
				glow.Enabled = m ~= nil
				for key, g in (shelves :: FridgeShelves.Shelves).gui do
					g.Enabled = key == item -- the count shows only on the item pointed at
				end
			else
				holdCamera()
				local s = shown[zoom]
				glow.Adornee = s and s.model
				glow.Enabled = s ~= nil
					and (press ~= nil or onSkewer(UserInputService:GetMouseLocation()))
			end
		end
		-- on the grill: lying across the slot, side `Down` on the grate, rolled half a turn when side 2 is down
		for _, part in CollectionService:GetTagged("GrillSlot") do
			local sides = if part:IsA("BasePart")
					and part.CanQuery -- hidden (not unlocked): CanQuery off
				then sidesOf(part)
				else nil
			if not sides then
				drop(part)
				continue
			end
			local p = part :: BasePart
			local s = ensure(p)
			local want = if p:GetAttribute("Down") == 2 then math.pi else 0
			s.roll += (want - s.roll) * math.min(1, dt / Look.FlipSeconds * 4)
			s.model:PivotTo(
				p.CFrame
					* CFrame.new(0, p.Size.Y / 2 + Look.AxisAbove, 0)
					* CFrame.Angles(s.roll, 0, 0)
			)
			if now >= s.paintAt then
				s.paintAt = now + PAINT_EVERY
				SkewerModel.paint(s.model, sides)
			end
		end
		-- loaded on the board: raw, waiting to be picked up
		for _, part in CollectionService:GetTagged("SkewerBoard") do
			if not (part:IsA("BasePart") and part:GetAttribute("Loaded") and part.CanCollide) then
				drop(part)
				continue
			end
			local p = part :: BasePart
			local s = ensure(p)
			s.model:PivotTo(
				p.CFrame * CFrame.new(0, p.Size.Y / 2 + Look.BoardTop + Look.AxisAbove, 0)
			)
			if s.paintAt == 0 then
				s.paintAt = math.huge
				SkewerModel.paint(s.model, { 0, 0 })
			end
		end
		-- in the hand
		local a, b = player:GetAttribute("SkewerA"), player:GetAttribute("SkewerB")
		if
			player:GetAttribute("Carry") == "Skewer"
			and type(a) == "number"
			and type(b) == "number"
		then
			if not hand then
				local m = SkewerModel.new()
				m.Parent = workspace.CurrentCamera
				hand = { model = m, roll = 0, paintAt = 0 }
			end
			local h = hand :: Shown
			h.model:PivotTo(workspace.CurrentCamera.CFrame * HAND_CF)
			if now >= h.paintAt then
				h.paintAt = now + PAINT_EVERY
				SkewerModel.paint(h.model, { a, b })
			end
		elseif hand then
			hand.model:Destroy()
			hand = nil
		end
	end)
end

return KitchenController
