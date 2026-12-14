--!strict
-- KitchenService - the shared fridge crates, the cooking stations, and what each
-- player holds: either loose ingredients (hand) or finished plates, never both.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Net = require(ReplicatedStorage.Shared.Net)
local World = require(script.Parent.Parent.Lib.World)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local KitchenService = Knit.CreateService({ Name = "KitchenService" })

local FRIDGE_ITEMS = { "Shrimp", "SeaBass", "Squid", "HolyBasil", "Chili", "Lime", "Rice", "Salt" }
local GRILL_MAX = 1 + #C.Shop.Appliances.CharcoalGrillExtra.Tiers

type Slot = {
	station: string,
	id: string, -- ArrangeService item id (Grill1.., Wok)
	part: Part,
	model: Model?, -- the real station model (Layout.Shop.Bodies); the part is then its invisible box
	prompt: ProximityPrompt,
	label: Configuration,
	contents: { string },
	dish: string?,
	readyAt: number?,
	enabled: boolean,
	skewer: Skewer?, -- grilled prawns on this grill slot (design/kitchen-port.md)
}
-- a skewer of prawns: doneness of each side (Core.Grill), which side is on the grate, since when (os.clock)
type Skewer = { sides: { number }, down: number, at: number? }
-- a counter the player arranges, with its model on top (Board, PlateStation)
type Counter = {
	id: string,
	part: Part,
	prompt: ProximityPrompt,
	label: Configuration,
	model: Model,
	loaded: boolean,
}
type Pass = { part: Part, prompt: ProximityPrompt, dish: string?, model: Model?, shown: string? }

local BOX = 3 -- greybox station size, studs

-- a part the player can pick up in arrange mode
local function mark(part: BasePart, id: string)
	part:SetAttribute("ArrangeId", id)
	CollectionService:AddTag(part, "Arrangeable")
end

local show = World.show
local BODIES = L.Shop.Bodies

--- A station drawn with its real model (Layout.Shop.Bodies): the part becomes an invisible box of the model's size that
--- collides and carries the prompt, the model glows for it (PromptController "Drawn"). Returns the model.
local function dress(part: BasePart, station: string, id: string): Model?
	local body = BODIES[station]
	if not body then
		return nil
	end
	part.Size = Vector3.new(body.Size[1], body.Size[2], body.Size[3])
	local m = ModelBuild(
		require(Models:FindFirstChild(body.Model .. "Data") :: any) :: any,
		CFrame.new(),
		body.Model
	) :: Model
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m:SetAttribute("ArrangeId", id) -- the arrange preview copies everything with this id
	local drawn = Instance.new("ObjectValue")
	drawn.Name = "Drawn"
	drawn.Value = m
	drawn.Parent = part
	return m
end

--- Put a station (and its model, if dressed) at a floor spot, or hide it.
local function place(part: BasePart, model: Model?, cf: CFrame?)
	if cf then
		part.CFrame = cf * CFrame.new(0, part.Size.Y / 2, 0)
	end
	show(part, cf ~= nil)
	if model then
		part.Transparency = 1
		if cf then
			model:PivotTo(cf)
		end
		model.Parent = if cf then World.root() else nil
	end
end
local G = C.Grill
local SKEWER_DISH = "GrilledShrimp" -- what a cooked skewer becomes on a plate
local SIGN = Icons.Sign
local FACE = -math.pi / 2 -- signs in the kitchen face +Z, toward the kitchen door

local function nameList(list: { string }): string
	local out = {}
	for _, n in list do
		table.insert(out, Names[n] or n)
	end
	return table.concat(out, " + ")
end

function KitchenService:KnitInit()
	self.Hand = {} :: { [Player]: { string } }
	self.Plates = {} :: { [Player]: { string } }
	self.Slots = {} :: { Slot }
	self.Pass = {} :: { Pass }
	self.Skewers = {} :: { [Player]: Skewer } -- a skewer in the hands
	self.Counters = {} :: { [string]: Counter }
	Players.PlayerRemoving:Connect(function(p)
		self.Hand[p], self.Plates[p], self.Skewers[p] = nil, nil, nil
	end)
end

function KitchenService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Arrange = Knit.GetService("ArrangeService")
	self:_buildFridge()
	self:_buildStations()
	self:_buildCounters()
	self:_buildPass()
	self.Zoom = Net.server("KitchenZoom")
	Net.server("Kitchen").OnServerEvent:Connect(function(p: Player, action: unknown, part: unknown)
		if (action == "Flip" or action == "Take") and typeof(part) == "Instance" then
			self:_grillAction(p, action, part)
		elseif type(action) == "string" and part == self.FridgePart then -- in the fridge close-up: an item's name
			self:_fridgeTake(p, action)
		end
	end)
	if game:GetService("RunService"):IsStudio() then
		self:_devHook()
	end
	self.Arrange.Changed:Connect(function()
		self:RefreshStations()
	end)
	self.Run.FridgeChanged:Connect(function()
		self:_refreshFridge()
	end)
	self.Run.Changed:Connect(function()
		self:RefreshStations()
	end)
	task.spawn(function()
		while true do
			task.wait(C.Tuning.TickSeconds)
			self:_tick()
		end
	end)
end

-- holding -------------------------------------------------------------------

function KitchenService:Hand_(p: Player): { string }
	self.Hand[p] = self.Hand[p] or {}
	return self.Hand[p]
end

function KitchenService:Plates_(p: Player): { string }
	self.Plates[p] = self.Plates[p] or {}
	return self.Plates[p]
end

function KitchenService:PlateCapacity(): number
	return C.UpgradeEffects.TrayPlatesByTier[self.Run:Tier("Tray") + 1] or 1
end

--- Anything in the hands: loose ingredients, plates, or a skewer (they never mix).
function KitchenService:Busy(p: Player): boolean
	return #self:Hand_(p) > 0 or #self:Plates_(p) > 0 or self.Skewers[p] ~= nil
end

function KitchenService:_publishHeld(p: Player)
	local hand, plates = self:Hand_(p), self:Plates_(p)
	local text = ""
	local held = self.Skewers[p]
	p:SetAttribute("Carry", if held then "Skewer" else nil)
	-- the client draws the skewer in the hand coloured by these (KitchenController)
	p:SetAttribute("SkewerA", if held then held.sides[1] else nil)
	p:SetAttribute("SkewerB", if held then held.sides[2] else nil)
	p:SetAttribute("HandCount", if #hand > 0 then #hand else nil) -- the fridge close-up closes when the hands are full
	if self.Skewers[p] then
		text = "ไม้: " .. (Names.Shrimp or "Shrimp")
	elseif #plates > 0 then
		text = "จาน: " .. nameList(plates)
	elseif #hand > 0 then
		text = "ในมือ: " .. nameList(hand)
	end
	p:SetAttribute("Holding", text)
end

--- Serve: take the first plate the group wants. Returns (dish, wasWanted) or nil if no plates.
function KitchenService:TakePlateFor(p: Player, wanted: { string }): (string?, boolean)
	local plates = self:Plates_(p)
	if #plates == 0 then
		return nil, false
	end
	for i, dish in plates do
		if table.find(wanted, dish) then
			table.remove(plates, i)
			self:_publishHeld(p)
			return dish, true
		end
	end
	local wrong = table.remove(plates, 1)
	self:_publishHeld(p)
	return wrong, false
end

--- Every cooked plate not yet served: finished on a station, on the hatch, or carried (kitchen tickets, prompt 33).
function KitchenService:ReadyDishes(): { string }
	local out = {}
	for _, s in self.Slots do
		if s.dish and s.readyAt == nil then
			table.insert(out, s.dish)
		end
	end
	for _, s in self.Pass do
		if s.dish then
			table.insert(out, s.dish)
		end
	end
	for _, plates in self.Plates do
		table.move(plates, 1, #plates, #out + 1, out)
	end
	local skewers = {}
	for _, s in self.Slots do
		table.insert(skewers, s.skewer)
	end
	for _, sk in self.Skewers do
		table.insert(skewers, sk)
	end
	for _, sk in skewers do
		if Grill.state(self:_sides(sk), G) == "cooked" then
			table.insert(out, SKEWER_DISH)
		end
	end
	return out
end

function KitchenService:ClearAll()
	for p in self.Hand do
		self.Hand[p] = {}
		self.Plates[p] = {}
		self.Skewers[p] = nil
		self:_publishHeld(p)
	end
	for _, s in self.Slots do
		s.contents, s.dish, s.readyAt, s.skewer = {}, nil, nil, nil
		self:_publishSlot(s)
	end
	for _, c in self.Counters do
		c.loaded = false
	end
	self:_refreshCounters()
	for _, s in self.Pass do
		s.dish = nil
	end
	self:_refreshPass()
end

-- fridge --------------------------------------------------------------------

--- The real two-door fridge (user 2026-12-15 picked A, design/prompts/37-fridge-pick.md): a click opens the close-up
--- (KitchenController shows what is in stock on its shelves), a click on an item there takes it into the hands.
function KitchenService:_buildFridge()
	local part = World.part("Fridge", Vector3.zero, Vector3.one * BOX, Color3.new(1, 1, 1))
	mark(part, "Fridge")
	part:SetAttribute("Zoom", "Fridge")
	self.FridgePart = part
	self.FridgeModel = dress(part, "Fridge", "Fridge")
	self.FridgePrompt = World.prompt(part, "Take", nil, function(p)
		local hand = self:Hand_(p)
		if #self:Plates_(p) > 0 or self.Skewers[p] or #hand >= C.Tuning.HandCapacity then
			World.toast(p, "No")
			return
		end
		self.Zoom:FireClient(p, part)
	end)
	local trash = World.part("Trash", Vector3.zero, Vector3.one * BOX, Color3.fromRGB(60, 60, 60))
	mark(trash, "Trash")
	self.TrashPart = trash
	self.TrashModel = dress(trash, "Trash", "Trash")
	World.prompt(trash, "Trash", nil, function(p)
		self.Hand[p], self.Plates[p], self.Skewers[p] = {}, {}, nil
		self:_publishHeld(p)
	end)
	self:_refreshFridge()
end

--- Stock on the fridge part (attribute per item) for the close-up; the prompt is off when it is empty.
function KitchenService:_refreshFridge()
	for _, item in FRIDGE_ITEMS do
		local n = self.Run.Run.fridge[item] or 0
		self.FridgePart:SetAttribute(item, if n > 0 then n else nil)
	end
	-- always openable once placed: an empty fridge shows empty shelves (time to buy), not nothing
	self.FridgePrompt.Enabled = self.Arrange:CFrameOf("Fridge") ~= nil
end

function KitchenService:_fridgeTake(p: Player, item: string)
	local root = World.rootPart(p)
	if not (root and table.find(FRIDGE_ITEMS, item)) then
		return
	end
	if (root.Position - self.FridgePart.Position).Magnitude > C.Tuning.PromptDistance + 2 then
		return
	end
	self:_pick(p, item)
end

function KitchenService:_pick(p: Player, item: string)
	local hand = self:Hand_(p)
	if #self:Plates_(p) > 0 or self.Skewers[p] or #hand >= C.Tuning.HandCapacity then
		return
	end
	if self.Run:FridgeTake(item) then
		table.insert(hand, item)
		self:_publishHeld(p)
	end
end

-- stations ------------------------------------------------------------------

function KitchenService:_newSlot(station: string, id: string, color: Color3, idx: number)
	local part = World.part(`{station}_{idx}`, Vector3.zero, Vector3.one * BOX, color)
	mark(part, id)
	local model = dress(part, station, id)
	local slot: Slot = {
		station = station,
		id = id,
		part = part,
		model = model,
		label = World.chalk(
			part,
			Vector3.new(0, part.Size.Y / 2, -SIGN.KitchenBack),
			FACE,
			SIGN.Kitchen
		),
		contents = {},
		enabled = false,
	} :: any
	slot.prompt = World.prompt(part, "Put", station, function(p)
		self:_use(p, slot)
	end)
	if station == "CharcoalGrill" then
		CollectionService:AddTag(part, "GrillSlot") -- KitchenController draws the skewer on it
	end
	table.insert(self.Slots, slot)
end

function KitchenService:_buildStations()
	for i = 1, GRILL_MAX do
		self:_newSlot("CharcoalGrill", `Grill{i}`, Color3.fromRGB(90, 50, 30), i)
	end
	self:_newSlot("Wok", "Wok", Color3.fromRGB(200, 60, 40), 1)
	self:RefreshStations()
end

-- grilled prawns: board -> grill -> plate (design/kitchen-port.md) ---------------------------------------------

--- Doneness of a skewer now (it only cooks while on a grill slot: `at` is set there).
function KitchenService:_sides(sk: Skewer): { number }
	if not sk.at then
		return sk.sides
	end
	return Grill.advance(sk.sides, sk.down, os.clock() - sk.at, G)
end

--- What every client needs to draw and colour the skewer on a grill slot: doneness when last folded, the side on the
--- grate, and since when it cooks (server time), so the colour runs on without more packets.
function KitchenService:_publishSlot(s: Slot)
	local sk = s.skewer
	s.part:SetAttribute("SideA", if sk then sk.sides[1] else nil)
	s.part:SetAttribute("SideB", if sk then sk.sides[2] else nil)
	s.part:SetAttribute("Down", if sk then sk.down else nil)
	s.part:SetAttribute(
		"Since",
		if sk and sk.at then workspace:GetServerTimeNow() - (os.clock() - sk.at) else nil
	)
end

function KitchenService:_buildCounters()
	local size = L.Shop.Sizes
	for _, spec in { { "Board", "BoardData" }, { "PlateStation", "PlateRoundData" } } do
		local id = spec[1]
		local w, d = size[id][1], size[id][2]
		local part =
			World.part(id, Vector3.zero, Vector3.new(w, L.Shop.CounterTop, d), Color3.new(1, 1, 1))
		mark(part, id)
		part:SetAttribute("NoTag", true)
		if id == "Board" then
			CollectionService:AddTag(part, "SkewerBoard") -- KitchenController draws the loaded skewer on it
		end
		local model =
			ModelBuild(require(Models.CounterData) :: any, CFrame.new(), "Counter") :: Model
		local top = ModelBuild(
			require(Models:FindFirstChild(spec[2]) :: any) :: any,
			CFrame.new(),
			id
		) :: Model
		top.Parent = model
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("ArrangeId", id) -- the arrange preview copies everything with this id
		model.Parent = World.root()
		-- the prompt box is invisible: the client glows the counter and what is on it (PromptController "Drawn")
		local drawn = Instance.new("ObjectValue")
		drawn.Name = "Drawn"
		drawn.Value = model
		drawn.Parent = part
		local c: Counter = {
			id = id,
			part = part,
			model = model,
			loaded = false,
			label = World.chalk(
				part,
				Vector3.new(0, L.Shop.CounterTop / 2, -SIGN.KitchenBack),
				FACE,
				SIGN.Kitchen
			),
		} :: any
		c.prompt = World.prompt(part, "Put", "Shrimp", function(p)
			if id == "Board" then
				self:_useBoard(p, c)
			else
				self:_usePlate(p, c)
			end
		end)
		self.Counters[id] = c
	end
	self:_refreshCounters()
end

function KitchenService:_refreshCounters()
	local board, plate = self.Counters.Board, self.Counters.PlateStation
	if board then
		local act = if board.loaded then "Take" else "Put"
		board.part:SetAttribute("Loaded", board.loaded)
		World.setPrompt(board.prompt, act, "Shrimp")
		World.setLabel(board.label, act, "Shrimp")
	end
	if plate then
		World.setPrompt(plate.prompt, "Put", SKEWER_DISH)
		World.setLabel(plate.label, "Put", SKEWER_DISH)
	end
end

--- One shrimp from the fridge is one skewer's worth of prawns (C.Grill.SkewerPrawns); an empty-handed click skewers them.
-- shortcut: the skewer is made on a click, the lab's aim-and-stab minigame comes with the client port (design/kitchen-port.md)
function KitchenService:_useBoard(p: Player, c: Counter)
	local hand = self:Hand_(p)
	local i = table.find(hand, "Shrimp")
	if not c.loaded and i and #self:Plates_(p) == 0 and not self.Skewers[p] then
		table.remove(hand, i)
		c.loaded = true
	elseif c.loaded and not self:Busy(p) then
		c.loaded = false
		self.Skewers[p] = { sides = { 0, 0 }, down = 1 }
	else
		World.toast(p, "No", "Shrimp")
		return
	end
	self:_publishHeld(p)
	self:_refreshCounters()
end

--- A cooked skewer goes onto a plate and the plate into the hands; raw or burnt ones are refused (burnt: the trash).
function KitchenService:_usePlate(p: Player, _c: Counter)
	local sk = self.Skewers[p]
	if not sk then
		World.toast(p, "No", SKEWER_DISH)
		return
	end
	local st = Grill.state(sk.sides, G)
	if st ~= "cooked" then
		World.toast(p, "No", if st == "burnt" then "Trash" else SKEWER_DISH)
		return
	end
	self.Skewers[p] = nil
	table.insert(self:Plates_(p), SKEWER_DISH)
	self:_publishHeld(p)
end

--- In the grill close-up (KitchenController): a tap flips the skewer, dragging it off takes it into the hands.
function KitchenService:_grillAction(p: Player, action: string, part: Instance)
	local s: Slot? = nil
	for _, slot in self.Slots do
		if slot.part == part then
			s = slot
		end
	end
	local root = World.rootPart(p)
	if not (s and s.skewer and s.enabled and root) then
		return
	end
	if (root.Position - s.part.Position).Magnitude > C.Tuning.PromptDistance + 2 then
		return
	end
	local sk = s.skewer :: Skewer
	sk.sides, sk.at = self:_sides(sk), os.clock()
	if action == "Flip" then
		sk.down = 3 - sk.down
	else
		if self:Busy(p) then
			return
		end
		sk.at = nil
		s.skewer, self.Skewers[p] = nil, sk
		self:_publishHeld(p)
	end
	self:_publishSlot(s)
	self:_tick()
end

--- A grill slot with a skewer: hands holding one put it down; empty hands get the close-up (flip / take there).
function KitchenService:_useSkewer(p: Player, s: Slot): boolean
	local held = self.Skewers[p]
	if held then
		if s.skewer or s.dish or #s.contents > 0 then
			World.toast(p, "No", s.station)
			return true
		end
		held.at = os.clock()
		s.skewer, self.Skewers[p] = held, nil
	elseif s.skewer then
		if self:Busy(p) then
			World.toast(p, "No", s.station)
			return true
		end
		self.Zoom:FireClient(p, s.part)
		return true
	elseif s.station == "CharcoalGrill" and table.find(self:Hand_(p), "Shrimp") then
		World.toast(p, "No", "Shrimp") -- prawns are skewered on the board first
		return true
	else
		return false
	end
	self:_publishSlot(s)
	self:_publishHeld(p)
	self:_tick()
	return true
end

--- Studio-only test hook (MCP scripts cannot reach Knit): ServerStorage.DevKitchen:Invoke(cmd, a, b), first player.
--- "stock" item n · "use" Fridge:item | Board | PlateStation | Grill<i> | Pass<i> | Trash (what a click there does)
--- · "flip" / "take" Grill<i> (a tap / a drag in the grill close-up) · "age" seconds (every skewer on a grill cooked
--- that much longer) · "state" -> a line describing hands and stations
function KitchenService:_devHook()
	local dev = Instance.new("BindableFunction")
	dev.Name = "DevKitchen"
	dev.OnInvoke = function(cmd: string, a: any, b: any): string
		local p = Players:GetPlayers()[1]
		if cmd == "stock" then
			self.Run.Run.fridge[a] = (self.Run.Run.fridge[a] or 0) + (b or 1)
			self:_refreshFridge()
		elseif cmd == "use" and p then
			local item = string.match(a, "^Fridge:(.+)")
			local slot = string.match(a, "^Grill(%d+)")
			local pass = string.match(a, "^Pass(%d+)")
			if item then
				self:_pick(p, item)
			elseif slot then
				self:_use(p, self.Slots[tonumber(slot) :: number])
			elseif pass then
				self:_usePass(p, self.Pass[tonumber(pass) :: number])
			elseif a == "Trash" then
				self.Hand[p], self.Plates[p], self.Skewers[p] = {}, {}, nil
				self:_publishHeld(p)
			elseif a == "Board" then
				self:_useBoard(p, self.Counters.Board)
			elseif a == "PlateStation" then
				self:_usePlate(p, self.Counters.PlateStation)
			end
		elseif (cmd == "flip" or cmd == "take") and p then -- what a tap / a drag does in the grill close-up
			local slot = self.Slots[tonumber(string.match(a, "%d+")) :: number]
			if slot then
				self:_grillAction(p, if cmd == "flip" then "Flip" else "Take", slot.part)
			end
		elseif cmd == "age" then
			for _, s in self.Slots do
				if s.skewer and s.skewer.at then
					s.skewer.at -= a
					self:_publishSlot(s)
				end
			end
			self:_tick()
		end
		local out = {}
		if p then
			local sk = self.Skewers[p]
			table.insert(
				out,
				`hand={table.concat(self:Hand_(p), ",")} plates={table.concat(self:Plates_(p), ",")} skewer={if sk
					then string.format("%.2f/%.2f", sk.sides[1], sk.sides[2])
					else "-"} toast={p:GetAttribute("Toast")}`
			)
		end
		table.insert(out, `board={self.Counters.Board.loaded}`)
		for i, s in self.Slots do
			if s.skewer then
				local d = self:_sides(s.skewer)
				table.insert(
					out,
					string.format(
						"grill%d=%.2f/%.2f down%d %s",
						i,
						d[1],
						d[2],
						s.skewer.down,
						s.prompt:GetAttribute("Act")
					)
				)
			end
		end
		for i, s in self.Pass do
			table.insert(out, `pass{i}={s.dish or "-"}`)
		end
		table.insert(out, `ready={table.concat(self:ReadyDishes(), ",")}`)
		return table.concat(out, " | ")
	end
	dev.Parent = game:GetService("ServerStorage")
end

-- pass shelf ------------------------------------------------------------------
-- plates left in the serving hatch for whoever serves (GDD ✅); a prompt from both sides of the wall

function KitchenService:_buildPass()
	local s = L.Shop.Pass
	for i = 1, C.Tuning.PassSlots do
		local pos = Vector3.new(s.x0 + (i - 1) * s.dx, s.y, s.z)
		local part =
			World.part(`Pass_{i}`, pos, Vector3.new(2.6, 0.4, 2), Color3.fromRGB(245, 245, 240))
		part:SetAttribute("NoTag", true) -- the plate model shows what waits here (GDD 4)
		local slot: Pass = { part = part } :: any
		slot.prompt = World.prompt(part, "Put", "Tray", function(p)
			self:_usePass(p, slot)
		end)
		table.insert(self.Pass, slot)
	end
	self:_refreshPass()
end

function KitchenService:_usePass(p: Player, slot: Pass)
	local plates = self:Plates_(p)
	if self.Skewers[p] then
		World.toast(p, "No", "Tray")
		return
	end
	if slot.dish then
		if #self:Hand_(p) > 0 or #plates >= self:PlateCapacity() then
			World.toast(p, "No", "Tray")
			return
		end
		if #plates == 0 then -- empty hands lift the whole tray: every plate waiting on the hatch (kitchen-steps ✅ ถาด)
			for _, other in self.Pass do
				if other.dish and #plates < self:PlateCapacity() then
					table.insert(plates, other.dish :: string)
					other.dish = nil
				end
			end
		else
			table.insert(plates, slot.dish :: string)
			slot.dish = nil
		end
	elseif #plates > 0 then
		slot.dish = table.remove(plates, 1)
	else
		return
	end
	self:_publishHeld(p)
	self:_refreshPass()
end

function KitchenService:_refreshPass()
	for _, s in self.Pass do
		local d = s.dish
		World.setPrompt(s.prompt, if d then "Take" else "Put", d or "Tray")
		-- the plate itself sits on the hatch, no tag (GDD 4); the slot box is only the prompt's anchor
		s.part.Transparency = 1
		s.part.CanCollide = false
		if s.shown ~= d then
			if s.model then
				s.model:Destroy()
				s.model = nil
			end
			local name = if d then Icons.DishModel[d] else nil
			local data = if name then Models:FindFirstChild(name .. "Data") else nil
			if name and data then
				local m: Model = ModelBuild(
					require(data) :: any,
					s.part.CFrame * CFrame.new(0, -s.part.Size.Y / 2, 0),
					name
				)
				m.Parent = s.part
				s.model = m
			end
			s.shown = d
		end
	end
end

--- Put every station where ArrangeService has it; hide the ones the run has not unlocked.
function KitchenService:RefreshStations()
	for _, s in self.Slots do
		local cf = self.Arrange:CFrameOf(s.id)
		local on = cf ~= nil
		s.enabled = on
		place(s.part, s.model, cf)
		s.prompt.Enabled = on
		s.label:SetAttribute("Hidden", not on)
	end
	place(self.FridgePart, self.FridgeModel, self.Arrange:CFrameOf("Fridge"))
	self:_refreshFridge()
	place(self.TrashPart, self.TrashModel, self.Arrange:CFrameOf("Trash"))
	for id, c in self.Counters do
		local cf = self.Arrange:CFrameOf(id)
		if cf then
			c.part.CFrame = cf * CFrame.new(0, L.Shop.CounterTop / 2, 0)
			c.model:PivotTo(cf)
			local top = c.model:FindFirstChild(id) :: Model?
			if top then
				top:PivotTo(cf * CFrame.new(0, L.Shop.CounterTop, 0))
			end
		end
		c.part.Transparency, c.part.CanCollide = 1, cf ~= nil
		c.model.Parent = if cf then World.root() else nil
		c.prompt.Enabled = cf ~= nil
		c.label:SetAttribute("Hidden", cf == nil)
	end
end

function KitchenService:_cookSeconds(dish: string): number
	local faster = C.UpgradeEffects.SharpKnifeCookFasterPerTier * self.Run:Tier("SharpKnife")
	return C.Recipes[dish].CookSeconds * math.max(0.2, 1 - faster)
end

function KitchenService:_use(p: Player, s: Slot)
	if not s.enabled then
		return
	end
	if self:_useSkewer(p, s) then
		return
	end
	local hand, plates = self:Hand_(p), self:Plates_(p)
	if s.dish and s.readyAt == nil then
		-- finished: take the plate
		if #hand > 0 or #plates >= self:PlateCapacity() then
			return
		end
		table.insert(plates, s.dish :: string)
		s.dish, s.contents = nil, {}
	elseif s.dish then
		return -- still cooking
	elseif #hand > 0 then
		local merged = table.clone(s.contents)
		for _, i in hand do
			table.insert(merged, i)
		end
		local known = self.Run.Run.known
		if not Recipes.isPrefix(merged, s.station, known, C.Recipes) then
			World.toast(p, "No", s.station)
			return
		end
		s.contents = merged
		self.Hand[p] = {}
		local dish = Recipes.match(merged, s.station, known, C.Recipes)
		if dish then
			s.dish = dish
			s.readyAt = os.clock() + self:_cookSeconds(dish)
		end
	elseif #s.contents > 0 then
		-- empty hand on a half-filled station: take the ingredients back
		self.Hand[p] = s.contents
		s.contents = {}
	end
	self:_publishHeld(p)
	self:_tick()
end

function KitchenService:_tick()
	local now = os.clock()
	for _, s in self.Slots do
		if s.readyAt and now >= s.readyAt then
			s.readyAt = nil
		end
		local act, item, num: number? = "Put", s.station, nil
		if s.skewer then
			local st = Grill.state(self:_sides(s.skewer), G)
			act, item =
				if st == "raw" then "Wait" elseif st == "cooked" then "Take" else "Trash",
				SKEWER_DISH
		elseif s.dish and s.readyAt then
			act, item, num = "Wait", s.dish, math.ceil(s.readyAt - now)
		elseif s.dish then
			act, item = "Take", s.dish
		end
		World.setLabel(s.label, act, item, num)
		World.setPrompt(s.prompt, act, item, num)
	end
end

return KitchenService
