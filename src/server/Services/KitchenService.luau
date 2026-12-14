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
	prompt: ProximityPrompt,
	label: Configuration,
	contents: { string },
	dish: string?,
	readyAt: number?,
	enabled: boolean,
}
type Pass = { part: Part, prompt: ProximityPrompt, dish: string?, model: Model?, shown: string? }

local BOX = 3 -- greybox station size, studs

-- a part the player can pick up in arrange mode
local function mark(part: BasePart, id: string)
	part:SetAttribute("ArrangeId", id)
	CollectionService:AddTag(part, "Arrangeable")
end

local show = World.show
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
	self.Crates = {} :: { [string]: ProximityPrompt }
	self.CrateParts = {} :: { BasePart }
	self.CrateSigns = {} :: { [string]: Configuration }
	self.Pass = {} :: { Pass }
	Players.PlayerRemoving:Connect(function(p)
		self.Hand[p], self.Plates[p] = nil, nil
	end)
end

function KitchenService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Arrange = Knit.GetService("ArrangeService")
	self:_buildFridge()
	self:_buildStations()
	self:_buildPass()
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

function KitchenService:_publishHeld(p: Player)
	local hand, plates = self:Hand_(p), self:Plates_(p)
	local text = ""
	if #plates > 0 then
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
	return out
end

function KitchenService:ClearAll()
	for p in self.Hand do
		self.Hand[p] = {}
		self.Plates[p] = {}
		self:_publishHeld(p)
	end
	for _, s in self.Slots do
		s.contents, s.dish, s.readyAt = {}, nil, nil
	end
	for _, s in self.Pass do
		s.dish = nil
	end
	self:_refreshPass()
end

-- fridge --------------------------------------------------------------------

function KitchenService:_buildFridge()
	for _, item in FRIDGE_ITEMS do
		local crate = World.part(
			`Fridge_{item}`,
			Vector3.zero,
			Vector3.one * BOX,
			Color3.fromRGB(180, 220, 255)
		)
		mark(crate, "Fridge")
		table.insert(self.CrateParts, crate)
		local backRow = #self.CrateParts <= 4 -- crates 1-4 stand at the back (RefreshStations)
		self.CrateSigns[item] = World.chalk(
			crate,
			Vector3.new(0, BOX / 2, -SIGN.KitchenBack),
			FACE,
			SIGN.Kitchen,
			if backRow then SIGN.FridgeBackRowStand else nil
		)
		self.Crates[item] = World.prompt(crate, "Take", item, function(p)
			self:_pick(p, item)
		end)
	end
	local trash = World.part("Trash", Vector3.zero, Vector3.one * BOX, Color3.fromRGB(60, 60, 60))
	mark(trash, "Trash")
	self.TrashPart = trash
	World.prompt(trash, "Trash", nil, function(p)
		self.Hand[p], self.Plates[p] = {}, {}
		self:_publishHeld(p)
	end)
	self:_refreshFridge()
end

function KitchenService:_refreshFridge()
	for item, prompt in self.Crates do
		local n = self.Run.Run.fridge[item] or 0
		World.setPrompt(prompt, "Take", item, n)
		World.setLabel(self.CrateSigns[item], nil, item, n)
		prompt.Enabled = n > 0
	end
end

function KitchenService:_pick(p: Player, item: string)
	local hand = self:Hand_(p)
	if #self:Plates_(p) > 0 or #hand >= C.Tuning.HandCapacity then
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
	local slot: Slot = {
		station = station,
		id = id,
		part = part,
		label = World.chalk(part, Vector3.new(0, BOX / 2, -SIGN.KitchenBack), FACE, SIGN.Kitchen),
		contents = {},
		enabled = false,
	} :: any
	slot.prompt = World.prompt(part, "Put", station, function(p)
		self:_use(p, slot)
	end)
	table.insert(self.Slots, slot)
end

function KitchenService:_buildStations()
	for i = 1, GRILL_MAX do
		self:_newSlot("CharcoalGrill", `Grill{i}`, Color3.fromRGB(90, 50, 30), i)
	end
	self:_newSlot("Wok", "Wok", Color3.fromRGB(200, 60, 40), 1)
	self:RefreshStations()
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
	if slot.dish then
		if #self:Hand_(p) > 0 or #plates >= self:PlateCapacity() then
			World.toast(p, "No", "Tray")
			return
		end
		table.insert(plates, slot.dish :: string)
		slot.dish = nil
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
	local up = CFrame.new(0, BOX / 2, 0)
	for _, s in self.Slots do
		local cf = self.Arrange:CFrameOf(s.id)
		local on = cf ~= nil
		s.enabled = on
		if cf then
			s.part.CFrame = cf * up
		end
		show(s.part, on)
		s.prompt.Enabled = on
		s.label:SetAttribute("Hidden", not on)
	end
	local fridge = self.Arrange:CFrameOf("Fridge")
	local gap = L.Shop.FridgeGap
	for i, crate in self.CrateParts do -- a 4 x 2 block of crates
		if fridge then
			local col, row = (i - 1) % 4, (i - 1) // 4
			crate.CFrame = fridge * CFrame.new((col - 1.5) * gap, BOX / 2, (row - 0.5) * gap)
		end
		show(crate, fridge ~= nil)
	end
	local trash = self.Arrange:CFrameOf("Trash")
	if trash then
		self.TrashPart.CFrame = trash * up
	end
	show(self.TrashPart, trash ~= nil)
end

function KitchenService:_cookSeconds(dish: string): number
	local faster = C.UpgradeEffects.SharpKnifeCookFasterPerTier * self.Run:Tier("SharpKnife")
	return C.Recipes[dish].CookSeconds * math.max(0.2, 1 - faster)
end

function KitchenService:_use(p: Player, s: Slot)
	if not s.enabled then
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
		if s.dish and s.readyAt then
			act, item, num = "Wait", s.dish, math.ceil(s.readyAt - now)
		elseif s.dish then
			act, item = "Take", s.dish
		end
		World.setLabel(s.label, act, item, num)
		World.setPrompt(s.prompt, act, item, num)
	end
end

return KitchenService
