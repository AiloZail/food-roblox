--!strict
-- MarketService - the market stall (the ingredients of every known recipe) and the equipment stall
-- (what the seller brought today, GDD 9). Every purchase is checked against money
-- and phase on the server; the prompts are only the request.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local Cards = require(ReplicatedStorage.Shared.Core.Cards)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local World = require(script.Parent.Parent.Lib.World)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local MarketService = Knit.CreateService({ Name = "MarketService" })

type Offer = { part: BasePart, prompt: ProximityPrompt, sign: Configuration }

function MarketService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Day = Knit.GetService("DayCycleService")
	self.Kitchen = Knit.GetService("KitchenService")
	self.Customers = Knit.GetService("CustomerService")
	self.Offers = {} :: { Offer }
	self:_buildMarket()
	self:_buildShop()
	self.Run.Changed:Connect(function()
		self:_refresh()
	end)
	self:_refresh()
end

function MarketService:_buildMarket()
	local m = L.Market
	local i = 0
	self.MarketPrompts = {} :: { [string]: ProximityPrompt }
	self.MarketParts = {} :: { [string]: BasePart }
	self.MarketSigns = {} :: { [string]: Configuration }
	local items = {}
	for item in C.Market do
		table.insert(items, item)
	end
	table.sort(items)
	for _, item in items do
		local part = World.part(
			`Market_{item}`,
			Vector3.new(m.x, m.y, m.z0 + i * m.dz),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(250, 200, 90)
		)
		self.MarketParts[item] = part
		local S = Icons.Sign -- the chalkboard stands in front of the box, facing +X, the road
		self.MarketSigns[item] = World.chalk(part, Vector3.new(S.StallFront, -1.5, 0), 0, S.Stall)
		self.MarketPrompts[item] = World.prompt(part, "Buy", item, function(p)
			if self.Day.Phase ~= "Morning" then
				World.toast(p, "No", item)
				return
			end
			local cost = self.Run:MarketPrice(item)
			if not self.Run:Spend(cost) then
				World.toast(p, "No", "Coin")
				return
			end
			local n = 1
			if item == "Rice" then
				n = C.UpgradeEffects.RicePortionsByTier[self.Run:Tier("RiceCookerBig") + 1] or 1
			end
			self.Run:StoreAdd(item, n)
		end)
		i += 1
	end
end

function MarketService:_buildShop()
	local s = L.ShopRow
	for i = 1, C.Shop.StallSlots do
		local part = World.part(
			`Shop_{i}`,
			Vector3.new(s.x0 + (i - 1) * s.dx, s.y, s.z),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(120, 200, 230)
		)
		-- faces +Z, where players walk up from the restaurant
		local foot = Vector3.new(0, -1.5, Icons.Sign.StallFront)
		self.Offers[i] = {
			part = part,
			sign = World.chalk(part, foot, -math.pi / 2, Icons.Sign.Stall),
			prompt = World.prompt(part, "Buy", nil, function(p)
				self:_buy(p, self.Run.Run.stall[i])
			end),
		}
	end
end

--- The price of the next tier of a piece of equipment, nil when there is none. Shop level counts from 1 = the first tier owned.
function MarketService:NextCost(key: string): number?
	if key == "ShopLevel" then
		return Economy.nextCost(C.Shop.ShopLevelCost, self.Run.Run.shopLevel)
	end
	return Economy.nextCost((C.Shop.Appliances :: any)[key].Tiers, self.Run:Tier(key))
end

--- A new morning: the seller brings other things (GDD 9).
function MarketService:Restock()
	local run = self.Run.Run
	local picked = table.clone(run.seller)
	picked.PlateSet = math.max(picked.PlateSet or 0, 1) -- plates are always worth bringing
	local pool = Cards.seller(picked, run.known, C.Recipes, function(key)
		return self:NextCost(key) ~= nil
	end)
	run.stall = Cards.draw(pool, C.Shop.StallSlots, World.rng())
	self:_refresh()
end

function MarketService:_buy(p: Player, key: string?)
	if not key then
		return
	end
	if self.Day.Phase ~= "Morning" then
		World.toast(p, "No", key)
		return
	end
	local cost = self:NextCost(key)
	if cost == nil then
		return
	end
	if not self.Run:Spend(cost) then
		World.toast(p, "No", "Coin")
		return
	end
	if key == "ShopLevel" then
		self.Run.Run.shopLevel += 1
	else
		self.Run.Run.owned[key] = self.Run:Tier(key) + 1
	end
	print(`[Shop] {p.Name} bought {key} for {cost}`)
	self.Run:Publish()
	self.Kitchen:RefreshStations()
	self.Customers:RefreshTables()
end

function MarketService:_refresh()
	local morning = self.Day.Phase == "Morning"
	for i, o in self.Offers do
		local key = self.Run.Run.stall[i]
		local cost = if key then self:NextCost(key) else nil
		World.show(o.part, cost ~= nil)
		World.setPrompt(o.prompt, "Buy", key, cost)
		World.setLabel(o.sign, nil, key, cost)
		o.prompt.Enabled = morning and cost ~= nil
	end
	local goods = Recipes.goods(self.Run.Run.known, C.Recipes)
	for item, prompt in self.MarketPrompts do
		local sold = goods[item] == true
		World.show(self.MarketParts[item], sold)
		prompt.Enabled = morning and sold
		World.setPrompt(prompt, "Buy", item, self.Run:MarketPrice(item))
		World.setLabel(self.MarketSigns[item], nil, item, self.Run:MarketPrice(item))
	end
end

function MarketService:Refresh()
	self:_refresh()
end

return MarketService
