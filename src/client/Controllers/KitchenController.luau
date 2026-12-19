--!strict
-- KitchenController - draws the prawn skewers and salted fish (design/kitchen-port.md, FOODS): on each grill slot
-- (GrillSlot tag, KitchenService publishes Food/SideA/SideB/Down/Since). What every player holds in their hands:
-- Ui/HeldView.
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
-- "Plate", Ui/PourGame); steamed rice at its cooker (Zoom = "Rice", Ui/RiceGame); the seafood dip at its blender (Zoom =
-- "Dip", Ui/DipGame). These send their own actions.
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
local HeldView = require(script.Parent.Parent.Ui.HeldView)
local FishModel = require(script.Parent.Parent.Ui.FishModel)
local FishGame = require(script.Parent.Parent.Ui.FishGame)
local DipGame = require(script.Parent.Parent.Ui.DipGame)
local PotGame = require(script.Parent.Parent.Ui.PotGame)
local PourGame = require(script.Parent.Parent.Ui.PourGame)
local PrawnGame = require(script.Parent.Parent.Ui.PrawnGame)
local RiceGame = require(script.Parent.Parent.Ui.RiceGame)
local SquidGame = require(script.Parent.Parent.Ui.SquidGame)
local WashGame = require(script.Parent.Parent.Ui.WashGame)
local WokGame = require(script.Parent.Parent.Ui.WokGame)

local KitchenController = Knit.CreateController({ Name = "KitchenController" })

local player = Players.LocalPlayer
local PAINT_EVERY = 0.1 -- seconds between recolours of cooking food

type Shown = { kind: string, model: Model, roll: number, paintAt: number }
-- a close-up's game (`mod`: new, down, move, up, step, guide, destroy, maybe focus) and its state. `look`: a station's camera
-- (STATIONS), nil on the board
type Play = { kind: string, mod: any, game: any, look: any? }

-- what the kitchen service names in Food: its model, how it cooks, its height above a grill
local FOODS: { [string]: any } = {
	Skewer = {
		model = SkewerModel,
		cfg = GameConfig.Grill,
		above = Look.AxisAbove,
	},
	Fish = {
		model = FishModel,
		cfg = GameConfig.GrillFish,
		above = Look.Fish.Thick / 2,
	},
}

-- what a board can hold beyond those: prepared there, cooked elsewhere
local BOARD: { [string]: any } = { Skewer = BoardGame, Fish = FishGame, TomYum = PrawnGame }
for dish in GameConfig.Wok.Steps do -- every stir-fry: its meat cut, the chillies pounded (Ui/SquidGame, Ui/MeatCuts)
	BOARD[dish] = SquidGame
end
-- the other stations' close-ups, by the part's Zoom: the game, its camera; `tag`: always drawn on its stove, for everyone
local STATIONS: { [string]: any } = {
	Wok = { mod = WokGame, look = Look.Basil.Wok, tag = "WokSlot" },
	Pot = { mod = PotGame, look = Look.TomYum.Pot, tag = "PotSlot" },
	Plate = { mod = PourGame, look = Look.Basil.Pour },
	Rice = { mod = RiceGame, look = Look.Rice },
	Wash = { mod = WashGame, look = Look.Wash },
	Dip = { mod = DipGame, look = Look.Dip },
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
	local held: { [Player]: HeldView.View } = {}
	local function letGo(p: Player)
		if held[p] then
			HeldView.destroy(held[p])
			held[p] = nil
		end
	end
	Players.PlayerRemoving:Connect(letGo)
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
	-- a glowing frame on each free place of the grill, only while the hands hold something to grill on it
	local frames: { [Instance]: BasePart } = {}
	local function freeFrame(slot: Instance, on: boolean): BasePart?
		local f = frames[slot]
		if on and not f then
			f = Instance.new("Part")
			f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch = true, false, false, false
			f.Transparency = 1
			local box = Instance.new("SelectionBox")
			box.Adornee = f
			box.LineThickness = Look.FreeSlot.Line
			box.Color3 = Look.FreeSlot.Color
			box.SurfaceTransparency = 1
			box.Parent = f
			f.Parent = workspace
			frames[slot] = f
		elseif not on and f then
			f:Destroy()
			frames[slot] = nil
			f = nil
		end
		return f
	end
	CollectionService:GetInstanceRemovedSignal("GrillSlot"):Connect(function(slot)
		freeFrame(slot, false)
	end)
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
	CollectionService:GetInstanceRemovedSignal("PotSlot"):Connect(dropBoard)

	-- the grill close-up ----------------------------------------------------------------------------------------
	local zoom: BasePart? = nil
	local saved: { mode: Enum.CameraMode, fov: number }? = nil
	local press: Vector2? = nil
	local pressed: BasePart? = nil -- the place on the grill whose food the press began on
	local shelves: FridgeShelves.Shelves? = nil
	local board: Play? = nil -- the board close-up's game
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
		if board and board.look and not STATIONS[board.kind].tag then
			board.mod.destroy(board.game)
		end
		zoom, press, board = nil, nil, nil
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
		local grill = drawn and drawn.Value
		if slot:HasTag("GrillSlot") and grill and grill:IsA("Model") then -- the whole grate, every place on it
			local cf, size = grill:GetBoundingBox()
			top = CFrame.new(cf.Position + Vector3.yAxis * size.Y / 2)
		end
		local away = root.Position - top.Position
		away = Vector3.new(away.X, 0, away.Z)
		away = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
		zoomCF = CFrame.lookAt(
			top.Position + away * Look.ZoomBack + Vector3.yAxis * Look.ZoomUp,
			top.Position + away * 0.3 - Vector3.yAxis * 0.2
		)
		cam.CFrame = zoomCF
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
			board = if station.tag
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
				if kind == "Wok" then -- the condiment rack beside the stove comes into the picture
					local side = slot:GetAttribute("Rack") :: number?
					frame *= CFrame.new((side or 0) * look.RackLook, 0, 0)
				end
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

	-- the place on the grill whose food is under a screen point, in the close-up (the nearest, where they overlap)
	local function skewerAt(at: Vector2): BasePart?
		if not zoom then
			return nil
		end
		local ray = workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y)
		local best, bestT = nil, math.huge
		for part, s in shown do
			if part == zoom or (zoom:HasTag("GrillSlot") and part:HasTag("GrillSlot")) then
				local cf, size = s.model:GetBoundingBox()
				local t = rayBox(ray.Origin, ray.Direction * 50, cf, size)
				if t and t < bestT then
					best, bestT = part :: BasePart, t
				end
			end
		end
		return best
	end
	-- food on any place of the grill
	local function grillFood(): boolean
		for part in shown do
			if part:HasTag("GrillSlot") then
				return true
			end
		end
		return false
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
			pressed = skewerAt(at)
			press = if shelves or board or pressed then at else nil -- the fridge: a miss counts too (it leaves)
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
			remote:FireServer(if dragged then "Take" else "Flip", pressed or slot)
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
		else -- each food on the grill: what it wants now
			for part, s in shown do
				local sides = part:HasTag("GrillSlot") and sidesOf(part)
				if not sides then
					continue
				end
				local cfg = FOODS[s.kind].cfg
				local at = s.model:GetBoundingBox().Position
				if Grill.state(sides, cfg) ~= "raw" then -- cooked, or burnt: off it comes
					local away = (zoomCF.Position - at) * Vector3.new(1, 0, 1)
					Guide.drag(at, at + away.Unit * Look.Guide.Off)
				elseif sides[part:GetAttribute("Down") :: number] >= cfg.Cooked then
					Guide.tap(at)
				end
			end
		end
	end

	RunService.RenderStepped:Connect(function(dt: number)
		local now = os.clock()
		if zoom then
			local c = player.Character
			local hum = c and c:FindFirstChildOfClass("Humanoid")
			-- walk to leave; the food gone (taken, by us or anyone) ends it too
			local full = player:GetAttribute("HandCount")
			local carry = player:GetAttribute("Carry")
			local done = if board and board.look
				then (board.kind == "Wok" and carry == "BasilPan") -- lifted off
					-- served, or poured away
					or (board.kind == "Pot" and carry == nil and not zoom:GetAttribute("PotStep"))
					or (board.kind == "Pot" and PotGame.fetch(board.game))
					or (board.kind == "Plate" and carry ~= "BasilPan") -- poured
					or (board.kind == "Wash" and zoom:GetAttribute("Dirty") == nil)
					or (board.kind == "Dip" and DipGame.done(board.game)) -- poured into the pot
					or (board.kind == "Rice" and player:GetAttribute("Holding") ~= holding) -- scooped
				elseif shelves then type(full) == "number"
					and full >= GameConfig.Tuning.HandCapacity
				elseif board then zoom:GetAttribute("Food") ~= board.kind
				else not grillFood()
			if
				(hum and hum.MoveDirection.Magnitude > 0.1)
				or ReplicatedStorage.GameState:GetAttribute("Lost")
				or done
				or (carry ~= nil and not (board and board.look))
			then
				leave()
			elseif board then
				holdCamera()
				board.mod.move(board.game, UserInputService:GetMouseLocation())
				if board.look and not STATIONS[board.kind].tag then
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
				local on = if press then pressed else skewerAt(UserInputService:GetMouseLocation())
				local s = on and shown[on]
				glow.Adornee = s and s.model
				glow.Enabled = s ~= nil
			end
		end
		-- on the grill: lying across the slot, side `Down` on the grate, rolled half a turn when side 2 is down
		local carrying = FOODS[player:GetAttribute("Carry") :: string] ~= nil
		local fade = Look.FreeSlot.Fade
			* (0.5 + 0.5 * math.sin(now * Look.FreeSlot.Pulse * 2 * math.pi))
		for _, part in CollectionService:GetTagged("GrillSlot") do
			local open = part:IsA("BasePart") and part.CanQuery -- hidden (not unlocked): CanQuery off
			local sides = if open then sidesOf(part) else nil
			local free = freeFrame(part, carrying and open and sides == nil)
			if free then
				local p = part :: BasePart
				free.CFrame = p.CFrame * CFrame.new(0, p.Size.Y / 2 + Look.FreeSlot.Above, 0)
				free.Size = Vector3.new(
					p.Size.X - Look.FreeSlot.Inset * 2,
					0.02,
					p.Size.Z - Look.FreeSlot.Inset * 2
				)
				local box = free:FindFirstChildOfClass("SelectionBox") :: SelectionBox
				box.Transparency = fade
			end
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
		for kind, st in STATIONS do
			for _, part in if st.tag then CollectionService:GetTagged(st.tag) else {} do
				if not boards[part] then
					local game_ = st.mod.new(part, nil, sender(part :: BasePart))
					boards[part] = { kind = kind, mod = st.mod, game = game_ }
				end
				st.mod.step(boards[part].game, dt)
			end
		end
		-- in the hands, everyone's
		local inGame = board ~= nil and board.look ~= nil
		for _, p in Players:GetPlayers() do
			local c = p.Character
			local root = c and c:FindFirstChild("HumanoidRootPart")
			local v = held[p]
			if p == player or (root and root:IsA("BasePart")) then
				if not v then
					v = HeldView.new()
					held[p] = v
				end
				local other = if p == player then nil else root :: BasePart
				HeldView.step(v, p, other, p == player and inGame, dt)
			elseif v then
				letGo(p)
			end
		end
		guide()
	end)
end

return KitchenController
