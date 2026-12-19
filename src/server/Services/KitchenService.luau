--!strict
-- KitchenService - the shared fridge crates, the cooking stations, and what each
-- player holds: loose ingredients (hand), finished plates, or one thing being cooked (Skewers); they never mix.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local Rack = require(ReplicatedStorage.Shared.Core.Rack)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)
local Plates = require(ReplicatedStorage.Shared.Core.Plates)
local Pot = require(ReplicatedStorage.Shared.Core.Pot)
local Store = require(ReplicatedStorage.Shared.Core.Store)
local Wok = require(ReplicatedStorage.Shared.Core.Wok)
local Net = require(ReplicatedStorage.Shared.Net)
local World = require(script.Parent.Parent.Lib.World)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local KitchenService = Knit.CreateService({ Name = "KitchenService" })

local FRIDGE_ITEMS = {}
for item in C.Market do
	table.insert(FRIDGE_ITEMS, item)
end
local EXTRAS: { [string]: boolean } = {} -- the board takes these from the kitchen stock by itself
for _, r in C.Recipes :: any do
	for _, item in r.Extras or {} do
		EXTRAS[item] = true
	end
end
local GRILL_MAX = C.Tuning.GrillSlotsBase + #C.Shop.Appliances.CharcoalGrillExtra.Tiers

type Slot = {
	station: string,
	id: string, -- ArrangeService item id (Grill1.., Wok)
	part: Part,
	model: Model?, -- the real station model (Layout.Shop.Bodies); the part is then its invisible box
	prompt: ProximityPrompt,
	enabled: boolean,
	skewer: Skewer?, -- the food on this grill slot (design/kitchen-port.md)
	pan: Wok.Pan?, -- the wok: what is in it (nil = empty), and since when it was last tossed (os.clock)
	pot: Pot.Pot?, -- the soup pot: how far it is (nil = clean water); `at` = its last step
	at: number?,
	away: Player?, -- the wok is off the stove, in this player's hands
	grate: number?, -- a place on the one charcoal grill (Grill1, kitchen-steps ✅ แบบ B): its number across the grate
}
-- what the board hands out (KINDS): a skewer of prawns or a salted fish. Doneness of each side (Core.Grill), which side
-- is on the grate, since when (os.clock). The stir-fry: `items` still on the prep plate, or `pan` = the wok itself
type Skewer = {
	kind: string,
	sides: { number },
	down: number,
	at: number?,
	items: { string }?,
	pan: Wok.Pan?,
}
-- a plate in the hands: with food on it, or dirty (Core.Plates); both may share the tray
type Plate = { dish: string, lost: number, dip: boolean? } -- lost: share of the food that flew out of the wok (paid less); dip: a cup of seafood dip beside it
-- a counter the player arranges, with its model on top (Board, PlateStation)
type Counter = {
	id: string,
	part: Part,
	prompt: ProximityPrompt,
	model: Model,
	food: string?, -- the board: what lies on it (KINDS)
	pile: Model?, -- the clean shelf and the dirty rack: their plates, and what is drawn now
	piled: string?,
}
type Pass = { part: Part, prompt: ProximityPrompt, plate: Plate?, model: Model?, shown: string? }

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

--- The lowest point of a model's visible parts.
-- shortcut: takes each part as upright (true of the voxel props); turn parts' extents into world space if one tilts
local function visibleBottom(m: Model): number
	local lo = math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			lo = math.min(lo, p.Position.Y - p.Size.Y / 2)
		end
	end
	return lo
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
-- foods prepared on the board: what goes on it (the first is its picture), how it cooks on the grill (nil: in the wok),
-- what it is on a plate
-- `prep`: what the board puts on its plate for the stove (C.Wok.Steps, C.Pot.Steps names)
local KINDS: {
	[string]: { needs: { string }, dish: string, cfg: Grill.Cfg?, prep: { string }? },
} =
	{
		Skewer = { needs = { "Shrimp" }, dish = "GrilledShrimp", cfg = C.Grill },
		Fish = { needs = { "SeaBass", "Salt" }, dish = "SaltCrustedSeaBass", cfg = C.GrillFish },
		TomYum = {
			needs = { "Shrimp", "Lime", "Chili" },
			dish = "TomYumGoong",
			prep = { "Heads", "Herbs", "Paste", "Mushroom", "Prawn", "Milk", "Lime" },
		},
	}
-- the stir-fries (C.Wok.Steps): one kind per dish, named as it; the board cuts the meat ("Meat") and pounds the paste
for dish in C.Wok.Steps do
	KINDS[dish] = {
		needs = (C.Recipes :: any)[dish].Ingredients,
		dish = dish,
		prep = { "Paste", "Meat", "Basil" },
	}
end
local NEEDS: { [string]: { string } } = {}
for kind, k in KINDS do
	NEEDS[kind] = k.needs
end
local RICE = "SteamedRice"
local NO_PLATES = "PlateSet" -- the picture on the toast when the clean ones are out
local PLATE_PICTURE = KINDS.Skewer.dish -- what the plate counter's prompt shows

local function near(p: Player, part: BasePart): boolean
	local root = World.rootPart(p)
	return root ~= nil and (root.Position - part.Position).Magnitude <= C.Tuning.PromptDistance + 2
end

local function dishes(plates: { Plate }): { string }
	local out = {}
	for _, plate in plates do
		table.insert(out, plate.dish)
	end
	return out
end

-- where the first plate with food on it is
local function firstFood(plates: { Plate }): number?
	for i, plate in plates do
		if not Plates.isDirty(plate.dish) then
			return i
		end
	end
	return nil
end

-- every part on one bone of a built model shown or hidden (the pot's sauce and ladle, the blender's jar fill)
local function showBone(m: Model, bone: string, on: boolean)
	for _, d in m:GetDescendants() do
		local w = d:IsA("BasePart") and d:FindFirstChildOfClass("Weld")
		if w and w.Part0 and w.Part0.Name == "B_" .. bone then
			local base = d:GetAttribute("ShownT")
			if base == nil then
				base = (d :: BasePart).Transparency
				d:SetAttribute("ShownT", base)
			end
			(d :: BasePart).Transparency = if on then base else 1
		end
	end
end

local function nameList(list: { string }): string
	local out = {}
	for _, n in list do
		table.insert(out, Names[n] or n)
	end
	return table.concat(out, " + ")
end

function KitchenService:KnitInit()
	self.Hand = {} :: { [Player]: { string } }
	self.Plates = {} :: { [Player]: { Plate } }
	self.Slots = {} :: { Slot }
	self.Pass = {} :: { Pass }
	self.Skewers = {} :: { [Player]: Skewer } -- what is being cooked, in the hands
	self.DishModels = {} :: { [string]: Model } -- built once, cloned onto the hatch and the tables
	self.Counters = {} :: { [string]: Counter }
	self.Benches = {} :: { [string]: { part: Part, model: Model } } -- bare counters (_buildCounters)
	self.Pile = {} :: { string } -- dirty plates put down to be washed, the last on top
	self.Dip = { left = 0, opened = {} :: { [Player]: number } } -- cups left in the pot, when each cook opened the blender
	Players.PlayerRemoving:Connect(function(p)
		self:_drop(p)
		self.Hand[p], self.Plates[p] = nil, nil
		self.Dip.opened[p] = nil
	end)
end

function KitchenService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Arrange = Knit.GetService("ArrangeService")
	self.Store = Knit.GetService("StoreService")
	self.Customers = Knit.GetService("CustomerService")
	self:_buildFridge()
	self:_buildStations()
	self:_buildCounters()
	self:_buildPass()
	self.Zoom = Net.server("KitchenZoom")
	Net.server("Kitchen").OnServerEvent
		:Connect(function(p: Player, action: unknown, part: unknown, speed: unknown)
			local c = self.Counters
			local wok, pot = self:_slotOf("Wok"), self:_slotOf("Pot")
			if action == "Take" and part == c.Board.part then -- the board close-up: prepared
				self:_boardTake(p)
			elseif action == "Take" and part == c.PlateStation.part then -- the wok emptied onto a plate
				self:_pour(p)
			elseif action == "Take" and part == c.RiceCooker.part then
				self:_riceTake(p)
			elseif action == "Take" and c.DipBlender and part == c.DipBlender.part then -- blended and poured (Ui/DipGame)
				self:_dipTake(p)
			elseif action == "Take" and part == c.Sink.part then -- one plate rubbed clean
				self:_washed(p)
			elseif wok and part == wok.part and type(action) == "string" then
				self:_wokAction(p, wok, action, speed)
			elseif pot and part == pot.part and type(action) == "string" then
				self:_potAction(p, pot, action)
			elseif (action == "Flip" or action == "Take") and typeof(part) == "Instance" then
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

function KitchenService:Plates_(p: Player): { Plate }
	self.Plates[p] = self.Plates[p] or {}
	return self.Plates[p]
end

function KitchenService:PlateCapacity(): number
	return C.Tuning.TrayPlates
end

--- Throw away what is being cooked in the hands; the wok goes back on its stove, empty.
function KitchenService:_drop(p: Player)
	self.Skewers[p] = nil
	p:SetAttribute("Bottle", nil)
	for _, s in self.Slots do
		if s.away == p then
			s.away, s.pan, s.at = nil, nil, nil
			self:_publishSlot(s)
		end
	end
end

--- Anything in the hands: loose ingredients, plates, something being cooked, or the storeroom basket (they never mix).
function KitchenService:Busy(p: Player): boolean
	return #self:Hand_(p) > 0
		or #self:Plates_(p) > 0
		or self.Skewers[p] ~= nil
		or self.Store:Carrying(p)
end

--- Hands for a close-up: loose ingredients picked by mistake go back into the fridge (user 2026-12-15 "ทำไม่ได้อะ": a second
--- fish in the hands locked the board, and nothing on screen shows them). False when plates or food are held.
function KitchenService:FreeHands(p: Player): boolean
	if #self:Plates_(p) > 0 or self.Skewers[p] or self.Store:Carrying(p) then
		return false
	end
	local hand = self:Hand_(p)
	if #hand > 0 then
		self.Hand[p] = {}
		for _, item in hand do
			self.Run:FridgeAdd(item, 1)
		end
		self:_publishHeld(p)
	end
	return true
end

function KitchenService:_publishHeld(p: Player)
	local hand, plates = self:Hand_(p), self:Plates_(p)
	local text = ""
	local held = self.Skewers[p]
	p:SetAttribute("Carry", if held then (if held.pan then "BasilPan" else held.kind) else nil)
	p:SetAttribute("Items", if held and held.items then table.concat(held.items, ",") else nil)
	self:_publishPan(p, held and held.pan)
	-- the client draws the food in the hand coloured by these (KitchenController)
	p:SetAttribute("SkewerA", if held then held.sides[1] else nil)
	p:SetAttribute("SkewerB", if held then held.sides[2] else nil)
	p:SetAttribute("HandCount", if #hand > 0 then #hand else nil) -- the fridge close-up closes when the hands are full
	p:SetAttribute("Hand", if #hand > 0 then table.concat(hand, ",") else nil)
	p:SetAttribute("Plates", if #plates > 0 then table.concat(dishes(plates), ",") else nil)
	local dips = {}
	for _, plate in plates do
		table.insert(dips, if plate.dip then "1" else "0")
	end
	p:SetAttribute("Dips", if table.find(dips, "1") then table.concat(dips, ",") else nil) -- Ui/HeldView draws the cups
	if not firstFood(plates) then
		p:SetAttribute("Fresh", nil)
	end
	if held then
		text = "ทำอยู่: " .. Names[KINDS[held.kind].dish]
	elseif #plates > 0 then
		text = "จาน: " .. nameList(dishes(plates))
	elseif #hand > 0 then
		text = "ในมือ: " .. nameList(hand)
	end
	p:SetAttribute("Holding", text)
end

--- What is in the wok, for the clients to draw (on the stove or in the hands).
function KitchenService:_publishPan(on: Instance, pan: Wok.Pan?)
	on:SetAttribute("PanDish", if pan then pan.dish else nil)
	on:SetAttribute("PanStep", if pan then pan.step else nil)
	on:SetAttribute("PanTossed", if pan then pan.tossed else nil)
	on:SetAttribute("PanLost", if pan then pan.lost else nil)
	on:SetAttribute("PanBurnt", if pan and pan.burnt then true else nil)
end

--- Serve: take the first plate the group wants. Returns (dish, wasWanted, share of it lost, with its dip) or nil if no
--- plates.
function KitchenService:TakePlateFor(
	p: Player,
	wanted: { string }
): (string?, boolean, number, boolean)
	local plates = self:Plates_(p)
	local at = firstFood(plates)
	if not at then
		return nil, false, 0, false
	end
	for i, plate in plates do
		if table.find(wanted, plate.dish) then
			at = i
			break
		end
	end
	local plate = table.remove(plates, at) :: Plate
	self:_publishHeld(p)
	return plate.dish, table.find(wanted, plate.dish) ~= nil, plate.lost, plate.dip == true
end

--- Every cooked plate not yet served: finished on a station, on the hatch, or carried (kitchen tickets, prompt 33).
function KitchenService:ReadyDishes(): { string }
	local out = {}
	for _, s in self.Pass do
		if s.plate then
			table.insert(out, s.plate.dish)
		end
	end
	for _, plates in self.Plates do
		for _, plate in plates do
			if not Plates.isDirty(plate.dish) then
				table.insert(out, plate.dish)
			end
		end
	end
	local skewers = {}
	for _, s in self.Slots do
		table.insert(skewers, s.skewer)
		if s.pan and Wok.state(s.pan, C.Wok) == "done" then
			table.insert(out, s.pan.dish)
		elseif s.pot and Pot.state(s.pot, C.Pot) == "done" then
			table.insert(out, KINDS.TomYum.dish)
		end
	end
	for _, sk in self.Skewers do
		table.insert(skewers, sk)
	end
	for _, sk in skewers do
		local kind = KINDS[sk.kind]
		local done = if sk.pan
			then Wok.state(sk.pan, C.Wok) == "done"
			else kind.cfg ~= nil and Grill.state(self:_sides(sk), kind.cfg) == "cooked"
		if done then
			table.insert(out, kind.dish)
		end
	end
	return out
end

function KitchenService:ClearAll()
	for _, p in Players:GetPlayers() do
		self.Store:PutBack(p)
	end
	for p in self.Hand do
		for _, item in self.Hand[p] do -- paid for: back into the fridge
			self.Run:FridgeAdd(item, 1)
		end
		self.Hand[p] = {}
		self.Plates[p] = {}
		self.Skewers[p] = nil
		self:_publishHeld(p)
	end
	for _, s in self.Slots do
		s.skewer, s.pan, s.pot, s.at, s.away = nil, nil, nil, nil, nil
		self:_publishSlot(s)
	end
	for _, c in self.Counters do
		c.food = nil
	end
	self:_refreshCounters()
	for _, s in self.Pass do
		s.plate = nil
	end
	self:_refreshPass()
	self.Pile = {} -- washed up overnight (draft)
	self.Dip.left = 0 -- fresh dip every day (draft)
	self:_refreshDip()
	self.Customers:ClearDirty()
	self:_refreshPlates()
end

-- plates (Core.Plates, GDD 6) ------------------------------------------------

function KitchenService:PlateTotal(): number
	return Plates.total(self.Run:Tier("PlateSet"), C.Plates.PerSet)
end

--- Clean plates on the shelf: all that are nowhere else.
function KitchenService:CleanPlates(): number
	local out = #self.Pile + self.Customers:PlatesOut()
	for _, s in self.Pass do
		out += if s.plate then 1 else 0
	end
	for _, plates in self.Plates do
		out += #plates
	end
	return Plates.clean(self:PlateTotal(), out)
end

--- Is there a clean plate to serve on? Says so when there is none.
function KitchenService:_plateFor(p: Player): boolean
	if self:CleanPlates() > 0 then
		return true
	end
	World.toast(p, "No", NO_PLATES)
	return false
end

--- Dirty plates into the hands, from the end of `list`, as many as the tray still holds. Returns how many.
function KitchenService:TakeDirty(p: Player, list: { string }): number
	local plates = self:Plates_(p)
	local n = math.min(#list, self:PlateCapacity() - #plates)
	if n <= 0 or (#plates == 0 and not self:FreeHands(p)) then
		World.toast(p, "No", "Tray")
		return 0
	end
	for i = #list, #list - n + 1, -1 do
		table.insert(plates, { dish = list[i], lost = 0 })
	end
	self:_publishHeld(p)
	self:_refreshPlates()
	return n
end

--- The dirty plates in the hands onto the pile to be washed; food stays on the tray.
function KitchenService:_dropDirty(p: Player): boolean
	local plates = self:Plates_(p)
	local before = #self.Pile
	for i = #plates, 1, -1 do
		if Plates.isDirty(plates[i].dish) then
			table.insert(self.Pile, (table.remove(plates, i) :: Plate).dish)
		end
	end
	if #self.Pile == before then
		return false
	end
	self:_publishHeld(p)
	self:_refreshPlates()
	return true
end

--- The sink takes what the hands bring and washes the whole pile, plate by plate, in its close-up (Ui/WashGame). Food in
--- the hands does not matter: with every plate dirty, a cook holding cooked food could do nothing else.
function KitchenService:_useSink(p: Player, c: Counter)
	self:_dropDirty(p)
	if #self.Pile > 0 then
		self.Zoom:FireClient(p, c.part)
	else
		World.toast(p, "No", NO_PLATES)
	end
end

-- shortcut: the client says when a plate is clean, as in the other close-ups; a cheat could only wash faster
function KitchenService:_washed(p: Player)
	if #self.Pile > 0 and near(p, self.Counters.Sink.part) then
		table.remove(self.Pile)
		self:_refreshPlates()
	end
end

--- The plates on the shelf and in the basin, and for the clients how many are clean and what waits at the sink (the last
--- one is next; nil = none).
function KitchenService:_refreshPlates()
	local P = Look.PlatePile
	local clean = self:CleanPlates()
	local waiting = table.concat(self.Pile, ",")
	local shelf, rack = {}, {}
	for i = 0, clean - 1 do
		local col = P.Columns[math.min(i // C.Plates.PerSet + 1, #P.Columns)]
		table.insert(shelf, {
			dish = "CleanPlate",
			at = CFrame.new(col) * CFrame.new(0, i % C.Plates.PerSet * P.Thick, 0),
		})
	end
	-- shortcut: the basin shows the last few put in; more than that only wait their turn
	for i, at in P.Basin do
		local dish = self.Pile[math.max(0, #self.Pile - #P.Basin) + i]
		if dish then
			table.insert(rack, { dish = dish, at = at, scale = P.DirtyScale })
		end
	end
	for id, now in
		{
			PlateShelf = { key = tostring(clean), plates = shelf },
			DirtyRack = { key = waiting, plates = rack },
		}
	do
		local c = self.Counters[id]
		if c.piled == now.key then
			continue
		end
		c.piled = now.key
		if c.pile then
			c.pile:Destroy()
		end
		local pile = Instance.new("Model")
		for _, plate in now.plates do
			local m = self:DishModel(plate.dish) :: Model
			m:ScaleTo(plate.scale or 1)
			m:PivotTo(c.model:GetPivot() * plate.at)
			m.Parent = pile
		end
		pile.Parent = c.model
		c.pile = pile
	end
	self.Counters.PlateShelf.part:SetAttribute("Clean", clean)
	self.Counters.Sink.part:SetAttribute("Dirty", if #self.Pile > 0 then waiting else nil)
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
		if self.Store:Carrying(p) then
			self.Store:Unload(p)
			return
		end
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
		self:_useTrash(p)
	end)
	self:_refreshFridge()
end

function KitchenService:_useTrash(p: Player)
	self:_drop(p)
	self.Store:PutBack(p) -- the basket is never thrown away
	self.Hand[p] = {}
	for _, plate in self:Plates_(p) do -- only the food goes
		plate.dish, plate.lost = Plates.dirty(plate.dish), 0
	end
	self:_publishHeld(p)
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
	if table.find(FRIDGE_ITEMS, item) and not EXTRAS[item] and near(p, self.FridgePart) then
		self:_pick(p, item)
	end
end

function KitchenService:_pick(p: Player, item: string)
	local hand = self:Hand_(p)
	local full = #self:Plates_(p) > 0 or self.Skewers[p] or #hand >= C.Tuning.HandCapacity
	if full or self.Store:Carrying(p) then
		return
	end
	if self.Run:FridgeTake(item) then
		if self.Run.State:GetAttribute("Lab") then
			self.Run:FridgeAdd(item, 1)
		end
		table.insert(hand, item)
		self:_publishHeld(p)
	end
end

-- stations ------------------------------------------------------------------

function KitchenService:_newSlot(station: string, id: string, color: Color3, idx: number)
	local part = World.part(`{station}_{idx}`, Vector3.zero, Vector3.one * BOX, color)
	local grill = station == "CharcoalGrill"
	mark(part, if grill then "Grill1" else id) -- every place on the grate picks up the one grill
	part:SetAttribute("NoTag", true) -- no picture on it (user 2026-12-16): its look waits for a new design
	local model = if grill and idx > 1
		then nil
		else dress(part, station, if grill then "Grill1" else id)
	local slot: Slot = {
		station = station,
		id = id,
		part = part,
		model = model,
		enabled = false,
		grate = if grill then idx else nil,
	} :: any
	slot.prompt = World.prompt(part, "Put", station, function(p)
		self:_use(p, slot)
	end)
	if grill then
		if idx > 1 then -- the grill model glows for every place on it (PromptController "Drawn")
			part:SetAttribute("Bare", true) -- no model of its own: World.show must keep it unseen
			local drawn = Instance.new("ObjectValue")
			drawn.Name = "Drawn"
			drawn.Value = self.Slots[1].model
			drawn.Parent = part
		end
		CollectionService:AddTag(part, "GrillSlot") -- KitchenController draws the food on it
	else
		-- and the wok (Ui/WokGame) or the pot (Ui/PotGame) with what is in it: tags WokSlot, PotSlot
		CollectionService:AddTag(part, station .. "Slot")
		part:SetAttribute("Zoom", station)
		for _, b in if model then model:GetChildren() else {} do -- that wok, not the one the stove was drawn with
			local w = b:FindFirstChildOfClass("Weld")
			if w and w.Part0 and w.Part0.Name == "B_wok" then
				b:Destroy()
			end
		end
	end
	table.insert(self.Slots, slot)
end

function KitchenService:_buildStations()
	for i = 1, GRILL_MAX do
		self:_newSlot("CharcoalGrill", `Grill{i}`, Color3.fromRGB(90, 50, 30), i)
	end
	self:_newSlot("Wok", "Wok", Color3.fromRGB(200, 60, 40), 1)
	self:_newSlot("Pot", "Pot", Color3.fromRGB(200, 60, 40), 1)
	self:RefreshStations()
end

-- prawns and salted fish: board -> grill -> plate (design/kitchen-port.md) --------------------------------------------

--- Doneness of a skewer / fish now (it only cooks while on a grill slot: `at` is set there).
function KitchenService:_sides(sk: Skewer): { number }
	local cfg = KINDS[sk.kind].cfg
	if not (sk.at and cfg) then
		return sk.sides
	end
	return Grill.advance(sk.sides, sk.down, os.clock() - sk.at, cfg)
end

--- What every client needs to draw and colour the food on a grill slot: its kind, doneness when last folded, the side on the
--- grate, and since when it cooks (server time), so the colour runs on without more packets.
function KitchenService:_publishSlot(s: Slot)
	local sk = s.skewer
	s.part:SetAttribute("Food", if sk then sk.kind else nil)
	s.part:SetAttribute("SideA", if sk then sk.sides[1] else nil)
	s.part:SetAttribute("SideB", if sk then sk.sides[2] else nil)
	s.part:SetAttribute("Down", if sk then sk.down else nil)
	local at = if sk then sk.at else s.at
	s.part:SetAttribute(
		"Since",
		if at then workspace:GetServerTimeNow() - (os.clock() - at) else nil
	)
	self:_publishPan(s.part, s.pan)
	s.part:SetAttribute("Away", if s.away then true else nil)
	s.part:SetAttribute("PotStep", if s.pot then s.pot.step else nil)
	s.part:SetAttribute("PotRuined", if s.pot and s.pot.ruined then true else nil)
end

function KitchenService:_buildCounters()
	local size = L.Shop.Sizes
	-- bare counters (GDD ✅ "ช่องวางบนโต๊ะ"): an invisible box that collides and is picked up in arrange mode, a hair under
	-- the top so the gear standing in a spot is what a click from above finds
	for i = 1, L.Shop.CountersBase + 1 do
		local id = `Counter{i}`
		local w, d = size.Counter[1], size.Counter[2]
		local part = World.part(
			id,
			Vector3.zero,
			Vector3.new(w, L.Shop.CounterTop - 0.05, d),
			Color3.new(1, 1, 1)
		)
		mark(part, id)
		part:SetAttribute("NoTag", true)
		local model = ModelBuild(require(Models.CounterData) :: any, CFrame.new(), "Counter")
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("ArrangeId", id)
		self.Benches[id] = { part = part, model = model }
	end
	for _, spec in
		{
			{ "Board", "BoardData" },
			{ "PlateStation", "PlateRoundData" },
			{ "RiceCooker", "RiceCookerData" },
			{ "DipStation", "DipPotData" },
			{ "DipBlender", "DipBlenderData" },
			{ "SpiceRack", "SpiceRackData" },
			{ "Sink", "SinkData" },
			{ "PlateShelf", "" }, -- stands on the floor, no counter under it
			{ "DirtyRack", "" },
		}
	do
		local id = spec[1]
		local w, d = size[id][1], size[id][2]
		local part =
			World.part(id, Vector3.zero, Vector3.new(w, L.Shop.CounterTop, d), Color3.new(1, 1, 1))
		mark(part, id)
		part:SetAttribute("NoTag", true)
		if id == "Board" then
			CollectionService:AddTag(part, "SkewerBoard") -- KitchenController draws the food on it
			part:SetAttribute("Zoom", "Board") -- an empty-handed click opens the close-up
		elseif id == "RiceCooker" then
			part:SetAttribute("Zoom", "Rice")
		elseif id == "PlateStation" then
			part:SetAttribute("Zoom", "Plate")
		elseif id == "Sink" then
			part:SetAttribute("Zoom", "Wash")
		elseif id == "DipBlender" then
			part:SetAttribute("Zoom", "Dip") -- opened by _useBlender only while the pot is empty (Ui/DipGame)
		end
		local model: Model, top: Model
		if spec[2] == "" then
			model = ModelBuild(
				require(Models:FindFirstChild(id .. "Data") :: any) :: any,
				CFrame.new(),
				"Counter"
			)
		else
			-- the gear in a counter spot stands alone (Tops); the sink keeps its own counter under it
			model = if L.Shop.Tops[id]
				then Instance.new("Model")
				else ModelBuild(require(Models.CounterData) :: any, CFrame.new(), "Counter")
			top =
				ModelBuild(require(Models:FindFirstChild(spec[2]) :: any) :: any, CFrame.new(), id)
			top.Parent = model
		end
		if id == "DipStation" or id == "DipBlender" then -- they play their clips on the clients (PropController), Clip set by _refreshDip
			top:SetAttribute("Kind", if id == "DipStation" then "DipPot" else "DipBlender")
			CollectionService:AddTag(top, "Animated")
		end
		if id == "SpiceRack" then -- the client draws the sauce bottle: it leaves the shelf (Ui/WokGame)
			CollectionService:AddTag(top, "SpiceRack")
			for _, b in top:GetChildren() do
				local weld = b:FindFirstChildOfClass("Weld")
				if weld and weld.Part0 and weld.Part0.Name == "B_oyster" then
					b:Destroy()
				end
			end
		end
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
			model = model, -- no chalk sign: it stood in front of the close-up (user 2026-12-15 "เอารูปออกไป")
		} :: any
		c.prompt = World.prompt(part, "Put", "Shrimp", function(p)
			if id == "Board" then
				self:_useBoard(p, c)
			elseif id == "RiceCooker" then
				self:_useRice(p, c)
			elseif id == "SpiceRack" then
				self:_useRack(p, c)
			elseif id == "Sink" then
				self:_useSink(p, c)
			elseif id == "DirtyRack" then
				if not self:_dropDirty(p) then
					World.toast(p, "No", NO_PLATES)
				end
			elseif id == "PlateStation" then
				self:_usePlate(p, c)
			elseif id == "DipStation" then
				self:_useDip(p)
			elseif id == "DipBlender" then
				self:_useBlender(p)
			end
		end)
		self.Counters[id] = c
	end
	-- the close-up pours into the pot wherever it stands (Ui/DipGame)
	local pot = Instance.new("ObjectValue")
	pot.Name = "Pot"
	pot.Value = self.Counters.DipStation.model:FindFirstChild("DipStation")
	pot.Parent = self.Counters.DipBlender.part
	self:_refreshCounters()
end

function KitchenService:_refreshCounters()
	local board, plate, rice =
		self.Counters.Board, self.Counters.PlateStation, self.Counters.RiceCooker
	if board then
		local food = board.food
		board.part:SetAttribute("Food", food)
		World.setPrompt(
			board.prompt,
			if food then "Take" else "Put",
			KINDS[food or "Skewer"].needs[1]
		)
	end
	if plate then
		World.setPrompt(plate.prompt, "Put", PLATE_PICTURE)
	end
	if rice then
		World.setPrompt(rice.prompt, "Take", RICE)
	end
	if self.Counters.SpiceRack then
		World.setPrompt(self.Counters.SpiceRack.prompt, "Take", "Sauce")
	end
	self:_refreshDip()
	self:_refreshPlates()
end

-- the seafood dip (prompt 79, C.Dip): with the pot empty, empty hands open the blender's close-up (Ui/DipGame, the steps
-- and the lid popping all there); its "Take" fills the pot. A plate held at the pot gets a cup ladled beside it ---------------------------------

function KitchenService:_refreshDip(scoop: boolean?)
	local c, b = self.Counters.DipStation, self.Counters.DipBlender
	if not (c and b) then
		return
	end
	local d = self.Dip
	local pot, blender =
		c.model:FindFirstChild("DipStation") :: Model, b.model:FindFirstChild("DipBlender") :: Model
	showBone(blender, "fill", false)
	local full = d.left > 0
	pot:SetAttribute("Clip", if not full then "Idle" elseif scoop then "Scoop" else "Open")
	showBone(pot, "sauce", full)
	showBone(pot, "ladle", full) -- the lid closes over it: its handle would stick through
	-- a full pot ladles onto a held dish; an empty one is filled at the blender
	local on = self.Arrange:CFrameOf("DipStation") ~= nil
	c.prompt.Enabled = on and full
	b.prompt.Enabled = on and not full
	World.setPrompt(c.prompt, "Put", C.Dip.Dishes[1], d.left)
	World.setPrompt(b.prompt, "Put", "Chili")
	if scoop then
		task.delay(C.Dip.ScoopSeconds, function()
			if pot:GetAttribute("Clip") == "Scoop" then
				self:_refreshDip()
			end
		end)
	end
end

function KitchenService:_useDip(p: Player)
	local d, D = self.Dip, C.Dip
	if d.left > 0 then
		for _, plate in self:Plates_(p) do
			if not plate.dip and table.find(D.Dishes, plate.dish) then
				plate.dip = true
				d.left -= 1
				self:_publishHeld(p)
				self:_refreshDip(true)
				return
			end
		end
		World.toast(p, "No", D.Dishes[1])
	else
		self:_useBlender(p)
	end
end

function KitchenService:_useBlender(p: Player)
	local d = self.Dip
	if d.left > 0 then
		self:_useDip(p) -- the pot is full: what was meant is a cup for the held dish
	elseif self:FreeHands(p) then
		d.opened[p] = os.clock()
		self.Zoom:FireClient(p, self.Counters.DipBlender.part)
	else
		World.toast(p, "No", "Tray")
	end
end

function KitchenService:_dipTake(p: Player)
	local d, at = self.Dip, self.Dip.opened[p]
	d.opened[p] = nil
	-- the close-up ran its steps (no sooner than a quick cook could), at this counter, into an empty pot
	if
		at
		and os.clock() - at >= C.Dip.MinSeconds
		and d.left == 0
		and near(p, self.Counters.DipBlender.part)
	then
		d.left = C.Dip.Batch
		self:_refreshDip()
	end
end

--- A cup of seafood dip set beside a dish model (the hatch, the table).
function KitchenService:AddDip(m: Model)
	if not self.DishModels.SeafoodDipCup then
		self.DishModels.SeafoodDipCup =
			ModelBuild(require(Models.SeafoodDipCupData) :: any, CFrame.new(), "SeafoodDipCup")
	end
	local cup = self.DishModels.SeafoodDipCup:Clone()
	local box, size = m:GetBoundingBox()
	local want = m:GetPivot() * Look.Dip.Cup
	cup:PivotTo(want)
	local cb, cs = cup:GetBoundingBox() -- pivots are not at the bottom: the cup's bottom level with the dish's, lifted
	cup:PivotTo(
		cup:GetPivot()
			+ Vector3.new(0, (box.Y - size.Y / 2) - (cb.Y - cs.Y / 2) + Look.Dip.Cup.Y, 0)
	)
	cup.Parent = m
end

--- One shrimp from the fridge is one skewer's worth of prawns (C.Grill.SkewerPrawns), a fish goes down with its salt; an
--- empty-handed click opens the board close-up, where the player skewers the prawns (Ui/BoardGame) or stuffs and salts the
--- fish (Ui/FishGame) and the client asks for the result (_boardTake).
function KitchenService:_useBoard(p: Player, c: Counter)
	if c.food then
		if self:FreeHands(p) then
			self.Zoom:FireClient(p, c.part)
		else
			World.toast(p, "No", KINDS[c.food].needs[1])
		end
		return
	end
	local hand = self:Hand_(p)
	local needs = table.clone(NEEDS)
	local pot = self:_slotOf("Pot")
	if not (pot and pot.enabled) then
		needs.TomYum = nil -- no pot in this kitchen yet
	end
	for kind, k in KINDS do
		if not self.Run.Run.known[k.dish] then -- the shop has not got this recipe yet: never asked for
			needs[kind] = nil
		end
	end
	local kind, missing = Recipes.nearest(hand, needs)
	if not kind or missing then -- nothing for any dish in the hands: show the fridge
		World.toast(p, "No", missing or "FridgeByStove")
		return
	end
	local extras = (C.Recipes :: any)[KINDS[kind].dish].Extras
	local lacking = Store.lacking(extras, self.Run.Run.fridge)
	if lacking then
		World.toast(p, "No", lacking)
		return
	end
	for _, item in if self.Run.State:GetAttribute("Lab") then {} else extras or {} do
		self.Run:FridgeTake(item)
	end
	for _, item in KINDS[kind].needs do
		table.remove(hand, table.find(hand, item))
	end
	c.food = kind
	self:_publishHeld(p)
	self:_refreshCounters()
end

--- The board close-up's last tap: the prawns on their stick, or the salted fish, go into the hand.
-- shortcut: the client says when it is ready; it can only turn what already lies on the board into its own food
function KitchenService:_boardTake(p: Player)
	local c = self.Counters.Board
	if not c.food or self:Busy(p) or not near(p, c.part) then
		return
	end
	self.Skewers[p] = {
		kind = c.food :: string,
		sides = { 0, 0 },
		down = 1,
		items = if KINDS[c.food :: string].prep
			then table.clone(KINDS[c.food :: string].prep :: { string })
			else nil,
	}
	c.food = nil
	self:_publishHeld(p)
	self:_refreshCounters()
end

--- A cooked skewer or fish goes onto a plate and the plate into the hands; raw or burnt ones are refused (burnt: the trash).
--- A wok of finished food opens the close-up, where the player pours it (Ui/PourGame) and the client says so (_pour).
function KitchenService:_usePlate(p: Player, c: Counter)
	local sk = self.Skewers[p]
	if not sk then
		World.toast(p, "No", PLATE_PICTURE)
		return
	end
	local kind = KINDS[sk.kind]
	if sk.pan then
		if Wok.state(sk.pan, C.Wok) == "done" then
			if self:_plateFor(p) then
				self.Zoom:FireClient(p, c.part)
			end
		else
			World.toast(p, "No", "Trash")
		end
		return
	end
	local st = if kind.cfg then Grill.state(sk.sides, kind.cfg) else "raw"
	if st ~= "cooked" then
		World.toast(p, "No", if st == "burnt" then "Trash" else kind.dish)
		return
	end
	if not self:_plateFor(p) then
		return
	end
	self.Skewers[p] = nil
	table.insert(self:Plates_(p), { dish = kind.dish, lost = 0 })
	p:SetAttribute("Fresh", true) -- plated by this player: the client shows the way to the hatch (Ui/NextStop)
	self:_publishHeld(p)
end

function KitchenService:_pour(p: Player)
	local sk = self.Skewers[p]
	if not (sk and sk.pan and near(p, self.Counters.PlateStation.part)) then
		return
	end
	if Wok.state(sk.pan, C.Wok) ~= "done" or not self:_plateFor(p) then
		return
	end
	local plate = { dish = KINDS[sk.kind].dish, lost = sk.pan.lost }
	self:_drop(p)
	table.insert(self:Plates_(p), plate)
	p:SetAttribute("Fresh", true)
	self:_publishHeld(p)
	self:_tick()
end

-- steamed rice: scooped at the cooker onto its own plate (kitchen-steps ✅ ข้าวสวย), one portion of the rice in stock ------

function KitchenService:_useRice(p: Player, c: Counter)
	if #self:Plates_(p) >= self:PlateCapacity() or self.Skewers[p] or self.Store:Carrying(p) then
		World.toast(p, "No", "Tray")
	elseif (self.Run.Run.fridge.Rice or 0) <= 0 then
		World.toast(p, "No", "Rice")
	elseif self:_plateFor(p) then
		self:FreeHands(p) -- loose ingredients go back; plates stay, the rice goes on the tray with them
		self.Zoom:FireClient(p, c.part)
	end
end

function KitchenService:_riceTake(p: Player)
	local full = #self:Plates_(p) >= self:PlateCapacity() or #self:Hand_(p) > 0 or self.Skewers[p]
	if
		full
		or self.Store:Carrying(p)
		or not near(p, self.Counters.RiceCooker.part)
		or not self:_plateFor(p)
		or not self.Run:FridgeTake("Rice")
	then
		return
	end
	if self.Run.State:GetAttribute("Lab") then
		self.Run:FridgeAdd("Rice", 1)
	end
	table.insert(self:Plates_(p), { dish = RICE, lost = 0 })
	p:SetAttribute("Fresh", true)
	self:_publishHeld(p)
end

-- the stir-fry wok (Core.Wok) -----------------------------------------------------------------------------------------

function KitchenService:_slotOf(station: string): Slot?
	for _, s in self.Slots do
		if s.station == station then
			return s
		end
	end
	return nil
end

--- The wok in the hands goes back on its stove; the prep plate, or a wok with food in it, opens the close-up (Ui/WokGame).
function KitchenService:_useWok(p: Player, s: Slot)
	local held = self.Skewers[p]
	if held and held.pan and s.away == p then
		s.pan, s.at, s.away = held.pan, os.clock(), nil
		self.Skewers[p] = nil
		self:_publishHeld(p)
		self:_publishSlot(s)
		self:_tick()
	elseif s.away or (held and (not held.items or not C.Wok.Steps[held.kind])) then
		World.toast(p, "No", "Wok")
	elseif held or (s.pan and self:FreeHands(p)) then
		self.Zoom:FireClient(p, s.part)
	else
		World.toast(p, "No", "HolyBasil") -- every stir-fry needs it
	end
end

--- A click takes the bottle along (also with full hands), another puts it back: fish sauce ("Fish") with the soup's plate in
--- the hands, else the oyster sauce (true) when the rack stands away from the wok.
function KitchenService:_useRack(p: Player, c: Counter)
	local held = self.Skewers[p]
	local want: any = if held and held.kind == "TomYum" then "Fish" else true
	local wok = self:_slotOf("Wok")
	if not near(p, c.part) or (want == true and wok and wok.part:GetAttribute("Rack")) then
		return -- the oyster sauce is poured straight off the rack when it stands by the wok
	end
	p:SetAttribute("Bottle", if p:GetAttribute("Bottle") == want then nil else want)
end

--- In the wok close-up: an ingredient's name puts it in (Sauce from the bottle, the rest off the prep plate), "Toss" with
--- how fast the handle was flicked, "Take" lifts the wok off.
function KitchenService:_wokAction(p: Player, s: Slot, action: string, speed: unknown)
	if not s.enabled or s.away or not near(p, s.part) then
		return
	end
	local held = self.Skewers[p]
	if held and not C.Wok.Steps[held.kind] then
		return
	end
	if held and s.pan and s.pan.dish ~= held.kind then
		return -- another dish is in the wok: finish it first
	end
	if not (s.pan or held) then
		return -- an empty wok and empty hands: nothing to do, and no dish to name it by
	end
	local pan = s.pan or Wok.empty((held :: any).kind)
	if action == "Take" then
		if not s.pan or Wok.next(pan, C.Wok) ~= nil then
			return
		end
		if held and held.items and Wok.state(pan, C.Wok) ~= "done" then
			self.Skewers[p] = nil -- spoilt: the rest of its prep goes to the trash with it
		end
		if self:Busy(p) then
			return
		end
		self.Skewers[p] = { kind = pan.dish, sides = { 0, 0 }, down = 1, pan = pan }
		s.pan, s.at, s.away = nil, nil, p
		self:_publishHeld(p)
	elseif action == "Toss" then
		-- shortcut: the client times its own flick; a cheat could only send a perfect one
		if type(speed) ~= "number" or speed ~= speed or not (s.pan and s.at) then
			return
		end
		if os.clock() - s.at < C.Wok.TossSeconds * 0.8 and pan.tossed > 0 then
			return
		end
		local after = Wok.toss(pan, speed, C.Wok)
		if after == pan then
			return -- too soft: nothing turned, it goes on burning
		end
		s.pan, s.at = after, os.clock()
	else
		local i = held and held.items and table.find(held.items, action)
		local reach = s.part:GetAttribute("Rack") ~= nil
		if action == "Sauce" then
			if not (reach or p:GetAttribute("Bottle") == true) then
				return
			end
		elseif not i then
			return
		end
		local after = Wok.add(pan, action, C.Wok)
		if not after then
			return
		end
		s.pan, s.at = after, os.clock()
		if action == "Sauce" then
			p:SetAttribute("Bottle", nil)
		end
		if held and held.items and i then
			table.remove(held.items, i)
			if #held.items == 0 then
				self.Skewers[p] = nil
			end
			self:_publishHeld(p)
		end
	end
	self:_publishSlot(s)
	self:_tick()
end

-- the soup pot (Core.Pot) ----------------------------------------------------------------------------------------------

--- Its prep plate, or a pot with something in it, opens the close-up (Ui/PotGame).
function KitchenService:_usePot(p: Player, s: Slot)
	local held = self.Skewers[p]
	if s.pot and Pot.state(s.pot, C.Pot) == "done" and not self:_plateFor(p) then
		return
	end
	if (held and held.kind == "TomYum") or (not held and s.pot and self:FreeHands(p)) then
		self.Zoom:FireClient(p, s.part)
	else
		World.toast(p, "No", KINDS.TomYum.needs[1])
	end
end

--- In the pot close-up: a step of C.Pot.Steps (off the prep plate, the fish sauce bottle, the ladle or the gas knob), "Take"
--- = ladled into its hot pot, "Dump" = a pot that boiled over is poured away, with the rest of its prep.
function KitchenService:_potAction(p: Player, s: Slot, action: string)
	if not s.enabled or not near(p, s.part) then
		return
	end
	local held = self.Skewers[p]
	local pot = s.pot or { step = 0, ruined = false }
	if action == "Dump" then
		if not pot.ruined then
			return
		end
		s.pot, s.at = nil, nil
		if held and held.kind == "TomYum" then
			self.Skewers[p] = nil
			p:SetAttribute("Bottle", nil)
			self:_publishHeld(p)
		end
	elseif action == "Take" then
		if Pot.state(pot, C.Pot) ~= "done" or self:Busy(p) or not self:_plateFor(p) then
			return
		end
		s.pot, s.at = nil, nil
		table.insert(self:Plates_(p), { dish = KINDS.TomYum.dish, lost = 0 })
		p:SetAttribute("Fresh", true)
		self:_publishHeld(p)
	else
		local items = if held and held.kind == "TomYum" then held.items else nil
		local i = items and table.find(items, action)
		if action == "Fish" then
			if p:GetAttribute("Bottle") ~= "Fish" then
				return
			end
		elseif action ~= "Scoop" and action ~= "Off" and not i then
			return
		end
		local after = Pot.add(pot, action, if s.at then os.clock() - s.at else 0, C.Pot)
		if not after then
			return
		end
		s.pot, s.at = after, os.clock()
		if action == "Fish" then
			p:SetAttribute("Bottle", nil)
		end
		if items and i then
			table.remove(items, i)
			if #items == 0 then
				self.Skewers[p] = nil
			end
			self:_publishHeld(p)
		end
	end
	self:_publishSlot(s)
	self:_tick()
end

--- In the grill close-up (KitchenController): a tap flips the food, dragging it off takes it into the hands.
function KitchenService:_grillAction(p: Player, action: string, part: Instance)
	local s: Slot? = nil
	for _, slot in self.Slots do
		if slot.part == part then
			s = slot
		end
	end
	if not (s and s.skewer and s.enabled and near(p, s.part)) then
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

--- A grill slot: hands holding something grilled put it down; empty hands on food get the close-up (flip / take there).
function KitchenService:_useGrill(p: Player, s: Slot)
	local held = self.Skewers[p]
	local free, food = nil, nil -- the places on the grill: an empty one, one with food (the one clicked first)
	for _, o in self.Slots do
		if o.grate and o.enabled then
			free = if o.skewer then free else free or o
			food = if o.skewer and (o == s or not food) then o else food
		end
	end
	if held then
		free = if s.skewer then free else s
		if not free or not KINDS[held.kind].cfg then
			World.toast(p, "No", s.station)
			return
		end
		s = free :: Slot
		held.at = os.clock()
		s.skewer, self.Skewers[p] = held, nil
		self:_publishSlot(s)
		self:_publishHeld(p)
		self:_tick()
	elseif food then -- the close-up shows the whole grate: any food on it is flipped or taken there
		if self:FreeHands(p) then
			self.Zoom:FireClient(p, (food :: Slot).part)
		else
			World.toast(p, "No", s.station)
		end
	elseif #self:Hand_(p) > 0 then
		World.toast(p, "No", self:Hand_(p)[1]) -- everything grilled is prepared on the board first
	end
end

--- `n` more of everything in the fridge and the storeroom (tests).
function KitchenService:_stock(n: number)
	for _, item in FRIDGE_ITEMS do
		self.Run:FridgeAdd(item, n)
		self.Run:StoreAdd(item, n)
	end
end

--- Studio only: the real kitchen as a lab for every dish (user 2026-12-15 "ทำ lab ในห้องครัวที่เอาไว้ทำทุกเมนู"): every recipe
--- and station, a fridge that never runs out (_pick), clean stations, the day's clock stopped in the morning and the dive
--- (DayCycleService:_wait, GameState.Lab). It lasts until Play stops.
function KitchenService:_lab(p: Player)
	local run, gs = self.Run.Run, self.Run.State
	if not gs:GetAttribute("Lab") then
		gs:SetAttribute("Lab", true)
		gs:SetAttribute("PhaseEndsAt", 0)
		self:_stock(5)
	end
	for dish, r in C.Recipes do
		run.known[dish] = true
		if r.RequiresAppliance then
			run.owned[r.RequiresAppliance] = math.max(run.owned[r.RequiresAppliance] or 0, 1)
		end
	end
	self:ClearAll()
	self.Run:Publish() -- the new stations take their spots
	World.teleport(p, World.v(L.Shop.Lab))
end

--- Studio-only test hook (MCP scripts cannot reach Knit): ServerStorage.DevKitchen:Invoke(cmd, a, b), first player.
--- "stock" item n · "use" Fridge:item | Store:item | Fridge (the basket) | Board | PlateStation | RiceCooker | DipStation | SpiceRack | Sink | DirtyRack | Wok | Pot | Grill<i> | Pass<i> | Trash (what a click
--- there does) · "wok" action speed (the wok close-up: Paste, Meat, Sauce, Basil, Toss, Take) · "pour" · "rice"
--- · "wash" (one plate rubbed clean) · "pot" action (the pot close-up: a C.Pot.Steps name, Take, Dump)
--- · "stab" (the board close-up done: its food into the hand) · "flip" / "take" Grill<i> (a tap / a drag in the grill close-up) · "age" seconds (every skewer on a grill cooked
--- that much longer) · "tier" key n (an upgrade owned at that tier) · "lab" (the kitchen lab, _lab) · "state" -> a line describing hands and stations
function KitchenService:_devHook()
	local dev = Instance.new("BindableFunction")
	dev.Name = "DevKitchen"
	Net.server("Dev").OnServerEvent
		:Connect(function(p: Player, action: unknown) -- DevLabController keys
			if action == "Stock" then -- a fridge to test with
				self:_stock(5)
			elseif action == "Lab" then
				self:_lab(p)
			elseif action == "Clear" then -- start the board over: nothing on it, nothing in the hands
				self.Counters.Board.food = nil
				self:_drop(p)
				table.clear(self:Hand_(p))
				self:_publishHeld(p)
				self:_refreshCounters()
			end
		end)
	dev.OnInvoke = function(cmd: string, a: any, b: any): string
		local p = Players:GetPlayers()[1]
		if cmd == "stock" then
			self.Run.Run.fridge[a] = (self.Run.Run.fridge[a] or 0) + (b or 1)
			self:_refreshFridge()
		elseif cmd == "use" and p then
			local item = string.match(a, "^Fridge:(.+)")
			local slot = string.match(a, "^Grill(%d+)")
			local pass = string.match(a, "^Pass(%d+)")
			local stored = string.match(a, "^Store:(.+)")
			if item then
				self:_pick(p, item)
			elseif stored then
				self.Store:Use(p, stored)
			elseif a == "Fridge" then -- a full basket into it
				self.Store:Unload(p)
			elseif slot then
				self:_use(p, self.Slots[tonumber(slot) :: number])
			elseif pass then
				self:_usePass(p, self.Pass[tonumber(pass) :: number])
			elseif a == "Trash" then
				self:_useTrash(p)
			elseif a == "Wok" then
				self:_useWok(p, self:_slotOf("Wok") :: Slot)
			elseif a == "Pot" then
				self:_usePot(p, self:_slotOf("Pot") :: Slot)
			elseif a == "RiceCooker" then
				self:_useRice(p, self.Counters.RiceCooker)
			elseif a == "SpiceRack" then
				self:_useRack(p, self.Counters.SpiceRack)
			elseif a == "Sink" then
				self:_useSink(p, self.Counters.Sink)
			elseif a == "DirtyRack" then
				self:_dropDirty(p)
			elseif a == "Board" then
				self:_useBoard(p, self.Counters.Board)
			elseif a == "PlateStation" then
				self:_usePlate(p, self.Counters.PlateStation)
			elseif a == "DipStation" then
				self:_useDip(p)
			elseif a == "DipBlender" then
				self:_useBlender(p)
			end
		elseif cmd == "stab" and p then -- the board close-up done: its food into the hand
			self:_boardTake(p)
		elseif (cmd == "flip" or cmd == "take") and p then -- what a tap / a drag does in the grill close-up
			local slot = self.Slots[tonumber(string.match(a, "%d+")) :: number]
			if slot then
				self:_grillAction(p, if cmd == "flip" then "Flip" else "Take", slot.part)
			end
		elseif cmd == "wok" and p then
			self:_wokAction(p, self:_slotOf("Wok") :: Slot, a, b)
		elseif cmd == "pot" and p then
			self:_potAction(p, self:_slotOf("Pot") :: Slot, a)
		elseif cmd == "pour" and p then
			self:_pour(p)
		elseif cmd == "wash" and p then
			self:_washed(p)
		elseif cmd == "rice" and p then
			self:_riceTake(p)
		elseif cmd == "tier" then -- an upgrade bought at tier b (no money, no stall)
			self.Run.Run.owned[a] = b
			self.Run:Publish()
			self:RefreshStations()
		elseif cmd == "lab" and p then
			self:_lab(p)
		elseif cmd == "age" then
			for _, s in self.Slots do
				if s.skewer and s.skewer.at then
					s.skewer.at -= a
					self:_publishSlot(s)
				elseif s.at then
					s.at -= a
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
				`hand={table.concat(self:Hand_(p), ",")} plates={table.concat(
					dishes(self:Plates_(p)),
					","
				)} held={if sk
					then string.format("%s %.2f/%.2f", sk.kind, sk.sides[1], sk.sides[2])
					else "-"} items={p:GetAttribute("Items")} toast={p:GetAttribute("Toast")}`
			)
		end
		local soup = self:_slotOf("Pot")
		if soup and soup.pot then
			local t = os.clock() - soup.at
			table.insert(
				out,
				`pot={soup.pot.step} {Pot.state(soup.pot, C.Pot)} next={Pot.next(soup.pot, t, C.Pot)}`
			)
		end
		local wok = self:_slotOf("Wok")
		local held = p and self.Skewers[p]
		local pan = (wok and wok.pan) or (held and held.pan)
		if pan then
			table.insert(
				out,
				string.format(
					"wok=%d tossed=%d lost=%.2f %s next=%s%s",
					pan.step,
					pan.tossed,
					pan.lost,
					Wok.state(pan, C.Wok),
					tostring(Wok.next(pan, C.Wok)),
					if wok and wok.away then " in hand" else ""
				)
			)
		end
		table.insert(out, `board={self.Counters.Board.food or "-"}`)
		for i, s in self.Slots do
			if s.skewer then
				local d = self:_sides(s.skewer)
				table.insert(
					out,
					string.format(
						"grill%d=%s %.2f/%.2f down%d %s",
						i,
						s.skewer.kind,
						d[1],
						d[2],
						s.skewer.down,
						s.prompt:GetAttribute("Act")
					)
				)
			end
		end
		for i, s in self.Pass do
			table.insert(out, `pass{i}={if s.plate then s.plate.dish else "-"}`)
		end
		table.insert(
			out,
			`clean={self:CleanPlates()}/{self:PlateTotal()} pile={table.concat(self.Pile, ",")}`
		)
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
		local pos = Vector3.new(s.x, s.y, s.z0 + (i - 1) * s.dz)
		local part =
			World.part(`Pass_{i}`, pos, Vector3.new(2, 0.4, 2.6), Color3.fromRGB(245, 245, 240))
		part:SetAttribute("NoTag", true) -- the plate model shows what waits here (GDD 4)
		CollectionService:AddTag(part, "PassSlot")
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
	if slot.plate then
		if #self:Hand_(p) > 0 or self.Store:Carrying(p) or #plates >= self:PlateCapacity() then
			World.toast(p, "No", "Tray")
			return
		end
		if #plates == 0 then -- empty hands lift the whole tray: every plate waiting on the hatch (kitchen-steps ✅ ถาด)
			for _, other in self.Pass do
				if other.plate and #plates < self:PlateCapacity() then
					table.insert(plates, other.plate :: Plate)
					other.plate = nil
				end
			end
		else
			table.insert(plates, slot.plate :: Plate)
			slot.plate = nil
		end
	elseif #plates > 0 then
		local i = firstFood(plates)
		if not i then
			World.toast(p, "No", "Tray") -- dirty plates go to the wash, not onto the hatch
			return
		end
		slot.plate = table.remove(plates, i)
	else
		return
	end
	self:_publishHeld(p)
	self:_refreshPass()
end

--- A fresh copy of a dish's model (nil: it has none).
function KitchenService:DishModel(dish: string): Model?
	local name = Icons.DishModel[dish]
	local data = if name then Models:FindFirstChild(Icons.built(name) .. "Data") else nil
	if not (name and data) then
		return nil
	end
	if not self.DishModels[name] then
		self.DishModels[name] = ModelBuild(require(data) :: any, CFrame.new(), name)
	end
	return self.DishModels[name]:Clone()
end

function KitchenService:_refreshPass()
	for _, s in self.Pass do
		local d = if s.plate then s.plate.dish else nil
		World.setPrompt(s.prompt, if d then "Take" else "Put", d or "Tray")
		local key = if d and (s.plate :: Plate).dip then d .. "+Dip" else d
		-- the plate itself sits on the hatch, no tag (GDD 4); the slot box is only the prompt's anchor
		s.part.Transparency = 1
		s.part.CanCollide = false
		s.part:SetAttribute("Full", if d then true else nil)
		if s.shown ~= key then
			if s.model then
				s.model:Destroy()
				s.model = nil
			end
			local m = if d then self:DishModel(d) else nil
			if m then
				if key ~= d then
					self:AddDip(m)
				end
				m:PivotTo(s.part.CFrame * CFrame.new(0, -s.part.Size.Y / 2, 0))
				m.Parent = s.part
				s.model = m
			end
			s.shown = key
		end
	end
end

--- Put every station where ArrangeService has it; hide the ones the run has not unlocked.
function KitchenService:RefreshStations()
	local grate = C.Tuning.GrillSlotsBase + self.Run:Tier("CharcoalGrillExtra")
	local body = BODIES.CharcoalGrill.Size
	for _, s in self.Slots do
		local cf = self.Arrange:CFrameOf(if s.grate then "Grill1" else s.id)
		if s.grate and s.grate > grate then
			cf = nil
		end
		local on = cf ~= nil
		s.enabled = on
		place(s.part, s.model, cf)
		s.prompt.Enabled = on
		if s.grate and cf then -- strips across the grate, shared out evenly; the food lies front to back on each
			local w = body[1] / grate
			s.part.Size = Vector3.new(body[3], body[2], w)
			s.part.CFrame = cf
				* CFrame.new(-body[1] / 2 + w * (s.grate - 0.5), body[2] / 2, 0)
				* CFrame.Angles(0, math.pi / 2, 0)
		end
	end
	place(self.FridgePart, self.FridgeModel, self.Arrange:CFrameOf("Fridge"))
	self:_refreshFridge()
	place(self.TrashPart, self.TrashModel, self.Arrange:CFrameOf("Trash"))
	for id, b in self.Benches do
		local cf = self.Arrange:CFrameOf(id)
		b.part.Transparency, b.part.CanCollide = 1, cf ~= nil
		if cf then
			b.part.CFrame = cf * CFrame.new(0, b.part.Size.Y / 2, 0)
			b.model:PivotTo(cf)
		end
		b.model.Parent = if cf then World.root() else nil
	end
	local inReach = false
	for id, c in self.Counters do
		local cf = self.Arrange:CFrameOf(id)
		if id == "Board" then -- the sharp knife upgrade: an easier cut (Ui/SquidGame)
			c.part:SetAttribute(
				"KnifeFaster",
				C.UpgradeEffects.SharpKnifeCookFasterPerTier * self.Run:Tier("SharpKnife")
			)
		end
		local slide, back = 0, 0
		if id == "SpiceRack" then
			local lay = self.Run.Run.layout
			local side: number? = nil
			if cf then
				slide, side = Rack.place(lay.SpiceRack, lay.Wok, L.Shop.Rack)
				back = L.Shop.Rack.Back
			end
			local stove = self:_slotOf("Wok")
			if stove then
				stove.part:SetAttribute("Rack", side) -- in reach from the wok, and on which side of the cook
			end
			inReach = side ~= nil
		end
		local onTop = L.Shop.Tops[id] ~= nil
		if cf then
			c.part.CFrame = cf * CFrame.new(0, L.Shop.CounterTop / 2, 0)
			if not onTop then
				c.model:PivotTo(cf)
			end
			local top = c.model:FindFirstChild(id) :: Model?
			if top then
				top:PivotTo(cf * CFrame.new(slide, L.Shop.CounterTop, back))
			end
			if top and (id == "DipStation" or id == "DipBlender") then
				local want = cf
					* CFrame.new(0, L.Shop.CounterTop, 0)
					* (if id == "DipStation" then Look.Dip.Pot else Look.Dip.Blender).Rotation
				top:PivotTo(want)
				-- their pivots are not at the bottom, and the pot's invisible root box hangs 1.2 under its body: stand what
				-- shows on the counter top
				top:PivotTo(top:GetPivot() + Vector3.new(0, want.Y - visibleBottom(top), 0))
			end
		end
		-- gear in a counter spot does not collide: the counter under it does
		c.part.Transparency, c.part.CanCollide = 1, cf ~= nil and not onTop
		c.model.Parent = if cf then World.root() else nil
		-- in the wok's reach there is nothing to fetch, but the fish sauce for the pot
		local idle = id == "SpiceRack" and inReach and not self.Arrange:CFrameOf("Pot")
		-- nothing to do at the shelf: plates come off it and go back by themselves (draft)
		c.prompt.Enabled = cf ~= nil and not idle and id ~= "PlateShelf"
	end
	self:_refreshDip() -- one of the pot and the blender at a time
	self:_besideBlender()
end

--- The dip close-up pours into the pot beside the blender (Ui/DipGame). Tell it the blender's neighbouring spot on its
--- counter and what stands there: when that is not the pot, the close-up shows a pot of its own there instead.
function KitchenService:_besideBlender()
	local b, lay = self.Counters.DipBlender, self.Run.Run.layout
	local v = lay and lay.DipBlender
	local counter = v and v[4] and lay[`Counter{v[4]}`]
	local spots = L.Shop.CounterSpots
	if not (b and v and counter) then
		return
	end
	local s = if v[5] == 1 then 2 else 1
	local x, z = Arrange.spot(spots, counter, s)
	local there: Instance? = nil
	for id, w in lay do
		if w[4] == v[4] and w[5] == s and self.Counters[id] then
			there = self.Counters[id].model
		end
	end
	b.part:SetAttribute("Beside", Vector3.new(x, L.Shop.FloorY + L.Shop.CounterTop, z))
	-- its counter's middle: the close-up's row of ingredients stays on the counter top (it may run over the next spot)
	b.part:SetAttribute(
		"Mid",
		Vector3.new(counter[1], L.Shop.FloorY + L.Shop.CounterTop, counter[2])
	)
	local val = b.part:FindFirstChild("BesideModel") :: ObjectValue? or Instance.new("ObjectValue")
	val.Name = "BesideModel"
	val.Value = there
	val.Parent = b.part
end

function KitchenService:_use(p: Player, s: Slot)
	if not s.enabled then
		return
	end
	if s.station == "Wok" then
		self:_useWok(p, s)
	elseif s.station == "Pot" then
		self:_usePot(p, s)
	else
		self:_useGrill(p, s)
	end
end

function KitchenService:_tick()
	self:_refreshPlates()
	for _, s in self.Slots do
		local act, item = "Put", s.station
		if s.skewer then
			local kind = KINDS[s.skewer.kind]
			local st = Grill.state(self:_sides(s.skewer), kind.cfg :: Grill.Cfg)
			act, item =
				if st == "raw" then "Wait" elseif st == "cooked" then "Take" else "Trash", kind.dish
		elseif s.pan then
			if not s.pan.burnt and Wok.burn(os.clock() - s.at :: number, C.Wok) >= 1 then
				s.pan.burnt = true
				self:_publishSlot(s)
			end
			local st = Wok.state(s.pan, C.Wok)
			act, item =
				if st == "cooking" then "Wait" elseif st == "done" then "Take" else "Trash",
				s.pan.dish
		elseif s.pot then
			if not s.pot.ruined and Pot.foam(s.pot, os.clock() - s.at :: number, C.Pot) >= 1 then
				s.pot = { step = s.pot.step, ruined = true }
				self:_publishSlot(s)
			end
			local st = Pot.state(s.pot, C.Pot)
			act, item =
				if st == "cooking" then "Wait" elseif st == "done" then "Take" else "Trash",
				KINDS.TomYum.dish
		end
		World.setPrompt(s.prompt, act, item)
	end
end

return KitchenService
