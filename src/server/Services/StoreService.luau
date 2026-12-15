--!strict
-- StoreService - the storeroom behind the kitchen (GDD 12): what is bought in the morning lies here. A click on a container
-- puts a handful into the basket a player carries (attribute Load); the kitchen's fridge empties the basket.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Store = require(ReplicatedStorage.Shared.Core.Store)
local Storeroom = require(script.Parent.Parent.Lib.Storeroom)
local World = require(script.Parent.Parent.Lib.World)

local StoreService = Knit.CreateService({ Name = "StoreService" })

function StoreService:KnitInit()
	self.Loads = {} :: { [Player]: Store.Load }
	self.Prompts = {} :: { [string]: ProximityPrompt }
	Players.PlayerRemoving:Connect(function(p)
		self:PutBack(p)
		self.Loads[p] = nil
	end)
end

function StoreService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Kitchen = Knit.GetService("KitchenService")
	self.Homes = Knit.GetService("WorldService").StoreHomes or {}
	for item, home in self.Homes do
		home.part:SetAttribute("Item", item)
		CollectionService:AddTag(home.part, "StoreHome") -- Ui/NextStop points here
		self.Prompts[item] = World.prompt(home.part, "Take", item, function(p)
			self:Use(p, item)
		end)
	end
	self.Run.StoreChanged:Connect(function()
		self:_refresh()
	end)
	self:_refresh()
end

function StoreService:_refresh()
	for item, home in self.Homes do
		local n = self.Run.Run.store[item] or 0
		home.part:SetAttribute("Stock", n)
		World.setPrompt(self.Prompts[item], "Take", item, n)
		Storeroom.show(home, n)
	end
end

function StoreService:Load(p: Player): Store.Load
	self.Loads[p] = self.Loads[p] or {}
	return self.Loads[p]
end

function StoreService:Carrying(p: Player): boolean
	return Store.total(self:Load(p)) > 0
end

--- A click on a container: a handful into the basket. With nothing left to take, or no room, what the basket has of it
--- goes back.
function StoreService:Use(p: Player, item: string)
	local load = self:Load(p)
	if not self:Carrying(p) and not self.Kitchen:FreeHands(p) then
		World.toast(p, "No", item) -- plates or food in the hands
		return
	end
	local n = Store.grab(
		self.Run.Run.store[item] or 0,
		load,
		C.Storeroom.PerClick,
		C.Storeroom.BasketHolds
	)
	if n == 0 and not load[item] then
		World.toast(p, "No", item)
		return
	end
	if n == 0 then
		n = -load[item]
	end
	load[item] = (load[item] or 0) + n
	if load[item] == 0 then
		load[item] = nil
	end
	self.Run:StoreAdd(item, -n)
	p:SetAttribute("Load", Store.pack(load))
end

--- The basket emptied into the kitchen (the fridge).
function StoreService:Unload(p: Player)
	for item, n in self:Load(p) do
		self.Run:FridgeAdd(item, n)
	end
	self.Loads[p] = {}
	p:SetAttribute("Load", nil)
end

--- The basket back into the storeroom: the day is over, its carrier left, or it went over the bin.
function StoreService:PutBack(p: Player)
	for item, n in self:Load(p) do
		self.Run:StoreAdd(item, n)
	end
	self.Loads[p] = {}
	p:SetAttribute("Load", nil)
end

return StoreService
