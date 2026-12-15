--!strict
-- MarketService - the market stall (every ingredient) and the morning shop catalogue
-- (appliances, dive upgrades, shop level). Every purchase is checked against money
-- and phase on the server; the prompts are only the request.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local World = require(script.Parent.Parent.Lib.World)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local MarketService = Knit.CreateService({ Name = "MarketService" })

type Offer = { key: string, tiers: { number }, prompt: ProximityPrompt, sign: Configuration }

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

function MarketService:_price(base: number): number
	return math.ceil(base * self.Run:CardMul("MarketPriceMul"))
end

function MarketService:_buildMarket()
	local m = L.Market
	local i = 0
	self.MarketPrompts = {}
	self.MarketSigns = {} :: { [string]: Configuration }
	local items = {}
	for item in C.Market do
		table.insert(items, item)
	end
	table.sort(items)
	for _, item in items do
		local price = C.Market[item]
		local part = World.part(
			`Market_{item}`,
			Vector3.new(m.x, m.y, m.z0 + i * m.dz),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(250, 200, 90)
		)
		local S = Icons.Sign -- the chalkboard stands in front of the box, facing +X, the road
		self.MarketSigns[item] = World.chalk(part, Vector3.new(S.StallFront, -1.5, 0), 0, S.Stall)
		self.MarketPrompts[item] = World.prompt(part, "Buy", item, function(p)
			if self.Day.Phase ~= "Morning" then
				World.toast(p, "No", item)
				return
			end
			local cost = self:_price(price)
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
	local keys = {}
	for k, v in C.Shop.Appliances do
		table.insert(keys, { k, v.Tiers })
	end
	for k, v in if C.Phases.DiveSeconds > 0 then C.Shop.DiveUpgrades else {} do
		table.insert(keys, { k, v.Tiers })
	end
	table.sort(keys, function(a, b)
		return a[1] < b[1]
	end)
	table.insert(keys, { "ShopLevel", C.Shop.ShopLevelCost })
	local s = L.ShopRow
	for i, kt in keys do
		local key, tiers = kt[1], kt[2]
		local part = World.part(
			`Shop_{key}`,
			Vector3.new(s.x0 + (i - 1) * s.dx, s.y, s.z),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(120, 200, 230)
		)
		-- faces +Z, where players walk up from the restaurant
		local offer: Offer = {
			key = key,
			tiers = tiers,
			sign = World.chalk(
				part,
				Vector3.new(0, -1.5, Icons.Sign.StallFront),
				-math.pi / 2,
				Icons.Sign.Stall
			),
		} :: any
		offer.prompt = World.prompt(part, "Buy", key, function(p)
			self:_buy(p, offer)
		end)
		table.insert(self.Offers, offer)
	end
end

--- Tier owned for a catalogue key. Shop level counts from 1, so level 1 = tier 1 owned.
function MarketService:_owned(key: string): number
	return if key == "ShopLevel" then self.Run.Run.shopLevel else self.Run:Tier(key)
end

function MarketService:_buy(p: Player, offer: Offer)
	if self.Day.Phase ~= "Morning" then
		World.toast(p, "No", offer.key)
		return
	end
	local cost = Economy.nextCost(offer.tiers, self:_owned(offer.key))
	if cost == nil then
		return
	end
	if not self.Run:Spend(cost) then
		World.toast(p, "No", "Coin")
		return
	end
	if offer.key == "ShopLevel" then
		self.Run.Run.shopLevel += 1
	else
		self.Run.Run.owned[offer.key] = self:_owned(offer.key) + 1
	end
	print(`[Shop] {p.Name} bought {offer.key} for {cost}`)
	self.Run:Publish()
	self.Kitchen:RefreshStations()
	self.Customers:RefreshTables()
end

function MarketService:_refresh()
	local morning = self.Day.Phase == "Morning"
	for _, o in self.Offers do
		local cost = Economy.nextCost(o.tiers, self:_owned(o.key))
		World.setPrompt(o.prompt, "Buy", o.key, cost)
		World.setLabel(o.sign, nil, o.key, cost)
		o.prompt.Enabled = morning and cost ~= nil
	end
	for item, prompt in self.MarketPrompts do
		prompt.Enabled = morning
		World.setPrompt(prompt, "Buy", item, self:_price(C.Market[item]))
		World.setLabel(self.MarketSigns[item], nil, item, self:_price(C.Market[item]))
	end
end

function MarketService:Refresh()
	self:_refresh()
end

return MarketService
