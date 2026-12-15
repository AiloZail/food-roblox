--!strict
-- KitchenController - draws the prawn skewers and salted fish (design/kitchen-port.md, FOODS): on each grill slot
-- (GrillSlot tag, KitchenService publishes Food/SideA/SideB/Down/Since), and in the local player's hand (Carry = the
-- kind, SkewerA/SkewerB) held diagonally, tip up and left, like the kitchen lab.
-- Colour runs on from the server's numbers through Core.Grill, so cooking needs no packets.
-- Grill close-up (Net KitchenZoom, kitchen-steps ✅): the camera looks down at the slot, the mouse is free, prompts
-- are off; a tap on the food flips it, a drag takes it into the hand (Net Kitchen), walking leaves.
-- Fridge close-up (Zoom = "Fridge" on the part, design/prompts/37-fridge-pick.md A): looking straight in with the
-- doors hidden, the stock on the shelves (Ui/FridgeShelves); a click on an item takes it, until the hands are full;
-- a click outside the items leaves.
-- Board close-up (Zoom = "Board"): what is put on the board (SkewerBoard tag, Food) is prepared by hand there: prawns
-- skewered (Ui/BoardGame), a fish stuffed and salted (Ui/FishGame); a tap on the finished one asks for it (Net Kitchen
-- "Take" with the board), or a squid sliced and its chillies pounded (Ui/SquidGame).
-- The stir-fry goes on from there: the wok on its stove (WokSlot tag, Ui/WokGame), the wok emptied onto a plate (Zoom =
-- "Plate", Ui/PourGame); steamed rice at its cooker (Zoom = "Rice", Ui/RiceGame). These send their own actions.
-- What to do next is marked all the way (Ui/Guide): each game's `guide` in its close-up, the station to walk to otherwise.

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
local Guide = require(script.Parent.Parent.Ui.Guide)
local NextStop = require(script.Parent.Parent.Ui.NextStop)
local BoardGame = require(script.Parent.Parent.Ui.BoardGame)
local HandItems = require(script.Parent.Parent.Ui.HandItems)
local FishModel = require(script.Parent.Parent.Ui.FishModel)
local FishGame = require(script.Parent.Parent.Ui.FishGame)
local PourGame = require(script.Parent.Parent.Ui.PourGame)
local PrepPlate = require(script.Parent.Parent.Ui.PrepPlate)
local RiceGame = require(script.Parent.Parent.Ui.RiceGame)
local SquidGame = require(script.Parent.Parent.Ui.SquidGame)
local WokFood = require(script.Parent.Parent.Ui.WokFood)
local WokGame = require(script.Parent.Parent.Ui.WokGame)

local KitchenController = Knit.CreateController({ Name = "KitchenController" })

local player = Players.LocalPlayer
local PAINT_EVERY = 0.1 -- seconds between recolours of cooking food

type Shown = { kind: string, model: Model, roll: number, paintAt: number }
-- a close-up's game (`mod`: new, down, move, up, step, guide, destroy, maybe focus) and its state. `look`: a station's camera
-- (STATIONS), nil on the board
type Play = { kind: string, mod: any, game: any, look: any? }

-- hand frame in camera space: +X runs from the tip to the handle, the prawns' flat side faces the camera
local HAND_X = -Look.HandTipDir.Unit
local HAND_Y = (Vector3.zAxis - HAND_X * HAND_X.Z).Unit
local FISH_X = Look.Fish.HandHead.Unit
local FISH_Y = (FISH_X * FISH_X.Z - Vector3.zAxis).Unit -- side 1 to the eye

-- what the kitchen service names in Food / Carry: its model, how it cooks, its height above a grill, its
-- frame in the hand
local FOODS: { [string]: any } = {
	Skewer = {
		model = SkewerModel,
		cfg = GameConfig.Grill,
		above = Look.AxisAbove,
		hand = CFrame.fromMatrix(Look.HandAt, HAND_X, HAND_Y),
	},
	Fish = {
		model = FishModel,
		cfg = GameConfig.GrillFish,
		above = Look.Fish.Thick / 2,
		hand = CFrame.fromMatrix(Look.Fish.HandAt, FISH_X, FISH_Y),
	},
}

-- what a board can hold beyond those: prepared there, cooked elsewhere
local BOARD: { [string]: any } = { Skewer = BoardGame, Fish = FishGame, Basil = SquidGame }
-- the other stations' close-ups, by the part's Zoom: the game, its camera
local STATIONS: { [string]: any } = {
	Wok = { mod = WokGame, look = Look.Basil.Wok },
	Plate = { mod = PourGame, look = Look.Basil.Pour },
	Rice = { mod = RiceGame, look = Look.Rice },
}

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
	local food = FOODS[part:GetAttribute("Food") :: string]
	local a, b = part:GetAttribute("SideA"), part:GetAttribute("SideB")
	if not food or type(a) ~= "number" or type(b) ~= "number" then
		return nil
	end
	local since = part:GetAttribute("Since")
	local down = part:GetAttribute("Down")
	if type(since) == "number" and type(down) == "number" then
		return Grill.advance({ a, b }, down, workspace:GetServerTimeNow() - since, food.cfg)
	end
	return { a, b }
end

function KitchenController:KnitStart()
	for _, food in FOODS do -- build the templates now: they take long, and one yields, which RenderStepped must not
		food.model.new():Destroy()
	end
	HandItems.load()
	local shown: { [Instance]: Shown } = {}
	local hand: Shown? = nil
	local prep: PrepPlate.Plate? = nil
	local pan: WokFood.View? = nil
	local holding: any = nil -- what was in the hands when a close-up opened

	local function drop(key: Instance)
		local s = shown[key]
		if s then
			s.model:Destroy()
			shown[key] = nil
		end
	end

	local function ensure(key: Instance, kind: string): Shown
		local s = shown[key]
		if s and s.kind ~= kind then
			drop(key)
			s = nil :: any
		end
		if not s then
			local m = FOODS[kind].model.new()
			m.Parent = workspace
			s = { kind = kind, model = m, roll = 0, paintAt = 0 }
			shown[key] = s
		end
		return s :: Shown
	end

	local function track(tag: string)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(drop)
	end
	track("GrillSlot")
	-- on each board with food put down: its game (FOODS), played in the close-up
	local boards: { [Instance]: Play } = {}
	local function dropBoard(part: Instance)
		local g = boards[part]
		if g then
			g.mod.destroy(g.game)
			boards[part] = nil
		end
	end
	local function setBoard(part: BasePart, toward: Vector3?): Play
		dropBoard(part)
		local kind = part:GetAttribute("Food") :: string
		local mod = BOARD[kind]
		local g: Play = { kind = kind, mod = mod, game = mod.new(part, toward) }
		boards[part] = g
		return g
	end
	CollectionService:GetInstanceRemovedSignal("SkewerBoard"):Connect(dropBoard)
	CollectionService:GetInstanceRemovedSignal("WokSlot"):Connect(dropBoard)

	-- the grill close-up ----------------------------------------------------------------------------------------
	local zoom: BasePart? = nil
	local saved: { mode: Enum.CameraMode, fov: number }? = nil
	local press: Vector2? = nil
	local shelves: FridgeShelves.Shelves? = nil
	local board: Play? = nil -- the board close-up's game
	local sign: Instance? = nil -- the grill's chalkboard, taken away on this client while zoomed: it hid the food
	local zoomCF = CFrame.identity -- held every frame: the camera scripts move a Scriptable camera once on a mode change
	local stockConn: RBXScriptConnection? = nil
	local remote = Net.client("Kitchen")
	local function sender(part: BasePart): (string, number?) -> ()
		return function(action: string, speed: number?)
			if remote then
				remote:FireServer(action, part, speed)
			end
		end
	end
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
		if board and board.mod.focus then
			board.mod.focus(board.game, false)
			board.mod.up(board.game)
		end
		if board and board.look and board.kind ~= "Wok" then -- the wok stays drawn on its stove
			board.mod.destroy(board.game)
		end
		local zoomed = zoom
		zoom, press, board = nil, nil, nil
		glow.Enabled = false
		if sign then
			sign.Parent = zoomed
			sign = nil
		end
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
		local look = cam.CFrame.LookVector * Vector3.new(1, 0, 1)
		if look.Magnitude > 0.1 then -- back to looking level: the walking camera keeps the close-up's tilt otherwise
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + look)
		end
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
		holding = player:GetAttribute("Holding")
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
		sign = slot:FindFirstChild("Sign")
		if sign then
			sign.Parent = nil
		end
		if slot:GetAttribute("Zoom") == "Board" then -- played from the cook's side
			local old = boards[slot]
			-- a half salted fish stays as it was left, unless the cook now stands on the other side
			board = if old
					and old.mod.focus
					and old.game.frame.ZVector:Dot(away) > 0
				then old
				else setBoard(slot, away)
		end
		local station = STATIONS[slot:GetAttribute("Zoom") :: string]
		if station then
			local kind = slot:GetAttribute("Zoom") :: string
			board = if kind == "Wok"
				then boards[slot]
				else {
					kind = kind,
					mod = station.mod,
					game = station.mod.new(slot, away, sender(slot)),
				}
			if board then
				board.look = station.look
				local look = station.look
				local frame = board.game.frame :: CFrame
				zoomCF = CFrame.lookAt(
					frame * Vector3.new(look.ZoomLook.X, look.ZoomUp, look.ZoomBack),
					frame * look.ZoomLook
				)
				cam.CFrame = zoomCF
			end
		end
		if board and board.mod.focus then
			board.mod.focus(board.game, true)
		end
	end

	local zoomEvent = Net.client("KitchenZoom")
	if zoomEvent then
		zoomEvent.OnClientEvent:Connect(function(slot: Instance)
			if slot:IsA("BasePart") then
				enter(slot)
			end
		end)
	end

	-- the food under a screen point, in the close-up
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
			press = if shelves or board or onSkewer(at) then at else nil -- the fridge: a miss counts too (it leaves)
			if board and board.mod.down(board.game, at) == "take" and remote then -- ready: into the hand
				remote:FireServer("Take", zoom)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		local slot, from = zoom, press
		if not (slot and from and isPress(io)) then
			return
		end
		press = nil
		if board then
			board.mod.up(board.game)
			return
		end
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

	-- the marks for what to do now, redrawn every frame
	local function guide()
		Guide.clear()
		if not zoom then
			local to = NextStop.find()
			if to then
				Guide.go(to.Position + Vector3.yAxis * (to.Size.Y / 2 + Look.Guide.Above))
			end
		elseif board then
			board.mod.guide(board.game)
		elseif shelves then
			local want = NextStop.missing()
			local hit = want and shelves.hits[want]
			if hit then
				Guide.tap(hit.cf.Position)
			end
		else
			local s, sides = shown[zoom], sidesOf(zoom)
			if not (s and sides) then
				return
			end
			local cfg = FOODS[s.kind].cfg
			local at = s.model:GetBoundingBox().Position
			if Grill.state(sides, cfg) ~= "raw" then -- cooked, or burnt: off it comes
				local away = (zoomCF.Position - at) * Vector3.new(1, 0, 1)
				Guide.drag(at, at + away.Unit * Look.Guide.Off)
			elseif sides[zoom:GetAttribute("Down") :: number] >= cfg.Cooked then
				Guide.tap(at)
			end
		end
	end

	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		if zoom then
			local c = player.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			-- walk to leave; the food gone (taken, by us or anyone) ends it too
			local held = player:GetAttribute("HandCount")
			local carry = player:GetAttribute("Carry")
			local done = if board and board.look
				then (board.kind == "Wok" and carry == "BasilPan") -- lifted off
					or (board.kind == "Plate" and carry ~= "BasilPan") -- poured
					or (board.kind == "Rice" and player:GetAttribute("Holding") ~= holding) -- scooped
				elseif shelves then type(held) == "number"
					and held >= GameConfig.Tuning.HandCapacity
				elseif board then zoom:GetAttribute("Food") ~= board.kind
				else zoom:GetAttribute("SideA") == nil
			if
				(hum and hum.MoveDirection.Magnitude > 0.1)
				or done
				or (carry ~= nil and not (board and board.look))
			then
				leave()
			elseif board then
				holdCamera()
				board.mod.move(board.game, UserInputService:GetMouseLocation())
				if board.look and board.kind ~= "Wok" then
					board.mod.step(board.game, dt)
				end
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
			local s = ensure(p, p:GetAttribute("Food") :: string)
			local want = if p:GetAttribute("Down") == 2 then math.pi else 0
			s.roll += (want - s.roll) * math.min(1, dt / Look.FlipSeconds * 4)
			s.model:PivotTo(
				p.CFrame
					* CFrame.new(0, p.Size.Y / 2 + FOODS[s.kind].above, 0)
					* CFrame.Angles(s.roll, 0, 0)
			)
			if now >= s.paintAt then
				s.paintAt = now + PAINT_EVERY
				FOODS[s.kind].model.paint(s.model, sides)
			end
		end
		-- food on the board: waiting, or the game being played there
		for _, part in CollectionService:GetTagged("SkewerBoard") do
			local kind = part:GetAttribute("Food")
			if not (part:IsA("BasePart") and BOARD[kind :: string] and part.CanCollide) then
				dropBoard(part)
				continue
			end
			local g = boards[part]
			if not g or g.kind ~= kind then
				g = setBoard(part :: BasePart, nil)
			end
			g.mod.step(g.game, dt)
		end
		for _, part in CollectionService:GetTagged("WokSlot") do
			if not boards[part] and part:IsA("BasePart") then
				boards[part] =
					{ kind = "Wok", mod = WokGame, game = WokGame.new(part, nil, sender(part)) }
			end
			WokGame.step(boards[part].game, dt)
		end
		-- in the hand
		HandItems.step(player:GetAttribute("Hand") :: string?)
		local a, b = player:GetAttribute("SkewerA"), player:GetAttribute("SkewerB")
		local carry = player:GetAttribute("Carry")
		-- the stir-fry: its prep plate, then the wok itself; the close-up draws them where it wants them
		local inGame = board ~= nil and board.look ~= nil
		if carry == "Basil" and not inGame then
			prep = prep or PrepPlate.new(Look.Basil.HandScale)
			local items = string.split((player:GetAttribute("Items") or "") :: string, ",")
			PrepPlate.step(
				prep :: PrepPlate.Plate,
				workspace.CurrentCamera.CFrame * Look.Basil.Prep.HandAt,
				items
			)
		elseif prep then
			PrepPlate.destroy(prep)
			prep = nil
		end
		if carry == "BasilPan" and not inGame then
			if not pan then
				pan = WokFood.new(Look.Basil.HandScale)
			end
			local v = pan :: WokFood.View
			WokFood.set(v, WokFood.read(player))
			v.air = nil
			WokFood.step(
				v,
				workspace.CurrentCamera.CFrame * Look.Basil.PanHand,
				if player:GetAttribute("PanBurnt") then 1 else 0,
				dt
			)
		elseif pan then
			WokFood.destroy(pan)
			pan = nil
		end
		local food = FOODS[carry :: string]
		if food and type(a) == "number" and type(b) == "number" then
			if hand and hand.kind ~= carry then
				hand.model:Destroy()
				hand = nil
			end
			if not hand then
				local m = food.model.new()
				m.Parent = workspace.CurrentCamera
				hand = { kind = carry :: string, model = m, roll = 0, paintAt = 0 }
			end
			local h = hand :: Shown
			h.model:PivotTo(workspace.CurrentCamera.CFrame * food.hand)
			if now >= h.paintAt then
				h.paintAt = now + PAINT_EVERY
				food.model.paint(h.model, { a, b })
			end
		elseif hand then
			hand.model:Destroy()
			hand = nil
		end
		guide()
	end)
end

return KitchenController
