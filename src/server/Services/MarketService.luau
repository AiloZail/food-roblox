--!strict
-- MarketService - the market stall (rice, salt) and the morning shop catalogue
-- (appliances, dive upgrades, shop level). Every purchase is checked against money
-- and phase on the server; the prompts are only the request.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local World = require(script.Parent.Parent.Lib.World)

local MarketService = Knit.CreateService({ Name = "MarketService" })

type Offer = { key: string, tiers: { number }, prompt: ProximityPrompt, label: TextLabel }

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
	for item, price in C.Market do
		local part = World.part(
			`Market_{item}`,
			Vector3.new(m.x, m.y, m.z0 + i * m.dz),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(250, 200, 90)
		)
		World.label(part, `ตลาด: {Names[item]}`, 3)
		self.MarketPrompts[item] = World.prompt(part, "ซื้อ", "", function(p)
			local cost = self:_price(price)
			if not self.Run:Spend(cost) then
				p:SetAttribute("Toast", "เงินไม่พอ")
				return
			end
			local n = 1
			if item == "Rice" then
				n = C.UpgradeEffects.RicePortionsByTier[self.Run:Tier("RiceCookerBig") + 1] or 1
			end
			self.Run:FridgeAdd(item, n)
		end)
		i += 1
	end
end

function MarketService:_buildShop()
	local keys = {}
	for k, v in C.Shop.Appliances do
		table.insert(keys, { k, v.Tiers })
	end
	for k, v in C.Shop.DiveUpgrades do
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
		local offer: Offer = { key = key, tiers = tiers, label = World.label(part, "", 3) } :: any
		offer.prompt = World.prompt(part, "ซื้อ", Names[key], function(p)
			self:_buy(p, offer)
		end)
		table.insert(self.Offers, offer)
	end
	local board = World.part(
		"ShopBoard",
		Vector3.new(s.x0 + #keys * s.dx / 2, 7, s.z - 2),
		Vector3.new(20, 3, 1),
		Color3.fromRGB(80, 60, 40)
	)
	World.label(
		board,
		"ร้านค้าตอนเช้า (เปิดเฉพาะตอนเช้า)",
		0
	)
end

--- Tier owned for a catalogue key. Shop level counts from 1, so level 1 = tier 1 owned.
function MarketService:_owned(key: string): number
	return if key == "ShopLevel" then self.Run.Run.shopLevel else self.Run:Tier(key)
end

function MarketService:_buy(p: Player, offer: Offer)
	if self.Day.Phase ~= "Morning" then
		p:SetAttribute(
			"Toast",
			"ร้านค้าเปิดเฉพาะตอนเช้า"
		)
		return
	end
	local cost = Economy.nextCost(offer.tiers, self:_owned(offer.key))
	if cost == nil then
		return
	end
	if not self.Run:Spend(cost) then
		p:SetAttribute("Toast", "เงินไม่พอ")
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
		local name = Names[o.key] or o.key
		o.label.Text = if cost
			then `{name} ฿{cost}`
			else `{name} (สูงสุดแล้ว)`
		o.prompt.Enabled = morning and cost ~= nil
	end
	for item, prompt in self.MarketPrompts do
		prompt.ObjectText = `{Names[item]} ฿{self:_price(C.Market[item])}`
	end
end

function MarketService:Refresh()
	self:_refresh()
end

return MarketService
