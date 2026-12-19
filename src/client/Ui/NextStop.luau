--!strict
-- Which station the food in the player's hands goes to next, for the arrow over it (Ui/Guide). Nil with nothing to do.
-- Reads what the server publishes on the player and the stations (KitchenService); changes nothing.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Pot = require(ReplicatedStorage.Shared.Core.Pot)
local Store = require(ReplicatedStorage.Shared.Core.Store)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local Wok = require(ReplicatedStorage.Shared.Core.Wok)
local PotGame = require(script.Parent.PotGame)
local WokFood = require(script.Parent.WokFood)
local player = game:GetService("Players").LocalPlayer

local NextStop = {}

local NEEDS: { [string]: { string } } = {} -- the dishes prepared on the board
for dish, r in C.Recipes :: any do
	if not r.Side then
		NEEDS[dish] = r.Ingredients
	end
end

local function station(id: string): BasePart?
	for _, p in CollectionService:GetTagged("Arrangeable") do
		if p:IsA("BasePart") and p:GetAttribute("ArrangeId") == id then
			return p
		end
	end
	return nil
end

-- where cooked food goes: onto a plate, or to the sink when every plate is dirty
local function plating(): BasePart?
	local shelf, sink = station("PlateShelf"), station("Sink")
	if shelf and sink and shelf:GetAttribute("Clean") == 0 and sink:GetAttribute("Dirty") then
		return sink
	end
	return station("PlateStation")
end

local function first(tag: string, busy: string?): BasePart?
	for _, p in CollectionService:GetTagged(tag) do
		if p:IsA("BasePart") and p.CanQuery and not (busy and p:GetAttribute(busy)) then
			return p
		end
	end
	return nil
end

--- The ingredient still missing for the dish the hands are closest to.
function NextStop.missing(): string?
	local hand = player:GetAttribute("Hand")
	if type(hand) ~= "string" then
		return nil
	end
	local needs = table.clone(NEEDS)
	if not first("PotSlot") then -- no pot in this kitchen yet
		needs.TomYumGoong = nil
	end
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	local known = string.split((gs and gs:GetAttribute("Known") or "") :: string, ",")
	for dish in needs do
		if not table.find(known, dish) then -- the shop has no such recipe yet (KitchenService:_useBoard)
			needs[dish] = nil
		end
	end
	local dish, lack = Recipes.nearest(string.split(hand, ","), needs)
	if dish and not lack then -- what the board takes by itself has to be in the kitchen too
		local fridge = station("Fridge")
		lack = Store.lacking(
			(C.Recipes :: any)[dish].Extras,
			if fridge then fridge:GetAttributes() :: any else {}
		)
	end
	return lack
end

function NextStop.find(): BasePart?
	local carry = player:GetAttribute("Carry")
	if player:GetAttribute("Load") then -- the basket from the storeroom
		return station("Fridge")
	elseif carry and C.Wok.Steps[carry] then -- a stir-fry's prep plate
		local stove = first("WokSlot", "Away")
		if stove and not stove:GetAttribute("Rack") and player:GetAttribute("Bottle") ~= true then
			return station("SpiceRack") -- out of the wok's reach: fetch the sauce first
		end
		return stove
	elseif carry == "TomYum" then
		local stove = first("PotSlot")
		if stove and player:GetAttribute("Bottle") ~= "Fish" then
			if Pot.next(PotGame.read(stove), math.huge, C.Pot) == "Fish" then
				return station("SpiceRack")
			end
		end
		return stove
	elseif carry == "BasilPan" then
		local spoilt = player:GetAttribute("PanBurnt")
			or ((player:GetAttribute("PanLost") or 0) :: number) >= C.Wok.RedoAt
		return if spoilt then station("Trash") else plating()
	elseif carry then
		local sides = { player:GetAttribute("SkewerA"), player:GetAttribute("SkewerB") } :: { any }
		if #sides < 2 then
			return nil
		end
		local st = Grill.state(sides, if carry == "Fish" then C.GrillFish else C.Grill)
		if st == "raw" then
			return first("GrillSlot", "Food")
		end
		return if st == "burnt" then station("Trash") else plating()
	elseif player:GetAttribute("Fresh") then -- a dish just plated
		return first("PassSlot", "Full")
	elseif string.find((player:GetAttribute("Plates") or "") :: string, "Dirty") then
		return station("DirtyRack")
	elseif player:GetAttribute("Hand") then
		local lack = NextStop.missing()
		local fridge = station("Fridge")
		if lack and fridge and not fridge:GetAttribute(lack) then -- out of it in the kitchen: the storeroom
			for _, p in CollectionService:GetTagged("StoreHome") do
				if p:GetAttribute("Item") == lack and (p:GetAttribute("Stock") or 0) > 0 then
					return p :: BasePart
				end
			end
		end
		return if lack then fridge else station("Board")
	end
	for _, p in CollectionService:GetTagged("WokSlot") do -- left half done on the stove
		if p:IsA("BasePart") and p:GetAttribute("PanStep") then
			local pan = WokFood.read(p)
			local dry = pan and Wok.next(pan, C.Wok) == "Sauce"
			if dry and not p:GetAttribute("Rack") and player:GetAttribute("Bottle") ~= true then
				return station("SpiceRack")
			end
			return p
		end
	end
	for _, p in CollectionService:GetTagged("PotSlot") do
		if p:IsA("BasePart") and p:GetAttribute("PotStep") then
			return p
		end
	end
	local board = station("Board")
	if board and board:GetAttribute("Food") then
		return board
	end
	local next = plating() -- nothing on the go: the sink, once the clean plates are out
	return if next and next:GetAttribute("Dirty") then next else nil
end

return NextStop
