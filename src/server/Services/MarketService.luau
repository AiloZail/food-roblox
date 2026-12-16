--!strict
-- MarketService - the market stall (the ingredients of every known recipe) and the equipment stall
-- (what the seller brought today, GDD 9). Every purchase is checked against money
-- and phase on the server; the prompts are only the request.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local Cards = require(ReplicatedStorage.Shared.Core.Cards)
local CardFacts = require(ReplicatedStorage.Shared.Core.CardFacts)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local World = require(script.Parent.Parent.Lib.World)
local Piece = require(script.Parent.Parent.Lib.Piece)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local MarketService = Knit.CreateService({ Name = "MarketService" })

type Offer = {
	part: BasePart,
	prompt: ProximityPrompt,
	sign: Configuration,
	key: string?,
	goods: Model?,
}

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

-- something for sale standing with its feet at `at`, turned by `turn`: its long side along the row, scaled to fit
-- w x d studs (at most max times its size)
local function stand(m: Model, at: Vector3, turn: CFrame, w: number, d: number, max: number)
	local _, size = m:GetBoundingBox()
	if size.Z > size.X then
		m:PivotTo(CFrame.Angles(0, math.pi / 2, 0) * m:GetPivot())
		size = Vector3.new(size.Z, size.Y, size.X)
	end
	m:ScaleTo(m:GetScale() * math.min(max, w / size.X, d / size.Z))
	local box, scaled = m:GetBoundingBox()
	local feet = CFrame.new(box.X, box.Y - scaled.Y / 2, box.Z)
	m:PivotTo(CFrame.new(at) * turn * feet:Inverse() * m:GetPivot())
end

function MarketService:_buildMarket()
	local m = L.Market
	local i = 0
	self.MarketPrompts = {} :: { [string]: ProximityPrompt }
	self.MarketParts = {} :: { [string]: BasePart }
	self.MarketSigns = {} :: { [string]: Configuration }
	self.MarketGoods = {} :: { [string]: Model }
	local items = {}
	for item in C.Market do
		table.insert(items, item)
	end
	table.sort(items)
	-- the stall's middle under the middle of the row; its front (model -Z) turned to +X
	local face = CFrame.Angles(0, -math.pi / 2, 0)
	ModelBuild(
		require(Models:FindFirstChild("FreshMarketData") :: ModuleScript),
		CFrame.new(m.x, m.Ground, m.z0 + (#items - 1) * m.dz / 2) * face,
		"FreshMarket"
	).Parent =
		World.root()
	for _, item in items do
		local z = m.z0 + (#items - 1 - i) * m.dz -- the stall's seafood table is its z0 end
		local top = m.Ground + (if i < m.Veg then m.Top else m.SeaTop)
		-- invisible box round the goods: pointing at it glows them (PromptController "Drawn")
		local part = World.part(
			`Market_{item}`,
			Vector3.new(m.x + m.GoodsAt[1], top + 1.5, z + m.GoodsAt[2]),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(250, 200, 90)
		)
		part:SetAttribute("Bare", true)
		self.MarketParts[item] = part
		local goods = Piece.put(Icons.ItemModel[item], CFrame.identity, World.root())
		stand(
			goods,
			Vector3.new(part.Position.X, top, part.Position.Z),
			face,
			m.GoodsW,
			m.GoodsD,
			m.GoodsMax
		)
		self.MarketGoods[item] = goods
		local drawn = Instance.new("ObjectValue")
		drawn.Name, drawn.Value, drawn.Parent = "Drawn", goods, part
		-- the card stands on the counter's front edge, facing +X, the road
		local foot = Vector3.new(m.CardAt[1] - m.GoodsAt[1], -1.5, m.CardAt[2] - m.GoodsAt[2])
		self.MarketSigns[item] = World.priceCard(part, foot, 0)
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
	local n = C.Shop.StallSlots
	-- the long cart: its middle under the middle of the row, its front (LookVector) facing +Z like the slots
	local cart = ModelBuild(
		require(Models:FindFirstChild("LongCartData") :: ModuleScript),
		CFrame.new(s.x0 + (n - 1) * s.dx / 2, s.y - s.CartDown, s.z) * CFrame.Angles(0, math.pi, 0),
		"LongCart"
	) :: Model
	cart.Parent = World.root()
	local bump = World.part(
		"CartBump",
		cart:GetPivot().Position + World.v(s.CartBumpAt),
		World.v(s.CartBump),
		Color3.new()
	)
	bump.Transparency, bump.CanTouch = 1, false -- prompts need no sight; clicks skip invisible parts (PromptController)
	for i = 1, n do
		local part = World.part(
			`Shop_{i}`,
			Vector3.new(s.x0 + (i - 1) * s.dx, s.y, s.z),
			Vector3.new(3, 3, 3),
			Color3.fromRGB(120, 200, 230)
		)
		part:SetAttribute("Bare", true)
		-- faces +Z, where players walk up from the restaurant
		local foot = World.v(s.CardFoot)
		self.Offers[i] = {
			part = part,
			sign = World.priceCard(part, foot, -math.pi / 2),
			prompt = World.prompt(part, "Buy", nil, function(p)
				self:_buy(p, i)
			end),
		}
	end
end

-- the model of what slot o sells, standing on the cart behind its card (Icons.OfferModel); nothing when unbuilt
function MarketService:_goods(o: Offer, key: string?)
	if key == o.key then
		return
	end
	o.key = key
	if o.goods then
		o.goods:Destroy()
		o.goods = nil
	end
	-- the slot's part is invisible: pointing at it glows the goods, or the price card while it has no model
	-- (PromptController "Drawn", user 2026-12-16 "highlight ของที่ชี้ ... ทุกชิ้น")
	local drawn = o.part:FindFirstChild("Drawn") :: ObjectValue?
	if not drawn then
		drawn = Instance.new("ObjectValue")
		drawn.Name = "Drawn"
		drawn.Parent = o.part
	end
	(drawn :: ObjectValue).Value = o.part:FindFirstChild("Sign")
	local name = key and (Icons.OfferModel[key] or key)
	local data = name and Models:FindFirstChild(name .. "Data")
	if not data then
		return
	end
	local s = L.ShopRow
	local m = ModelBuild(require(data :: ModuleScript), CFrame.new(), name) :: Model
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		end
	end
	-- its feet on the deck, turned to face +Z like the card
	local deck = o.part.Position + Vector3.new(s.GoodsAt[1], s.CardFoot[2], s.GoodsAt[2])
	stand(m, deck, CFrame.Angles(0, math.pi, 0), s.GoodsW, s.GoodsD, s.GoodsMax)
	m.Parent = World.root()
	o.goods = m
	drawn.Value = m
end

-- what stall slot i holds today, equipment or a decoration
function MarketService:_offer(i: number): string?
	return self.Run.Run.stall[i]
end

-- what slot i asks today under its deal (GameConfig.Promo), nil when it holds nothing to buy
function MarketService:_price(i: number): number?
	local key = self:_offer(i)
	local base = if key then self:NextCost(key) else nil
	local deal = self.Run.Run.promo[i]
	if base == nil or not deal then
		return base
	end
	return Economy.promoPrice(base, deal[1], deal[2], C.Promo)
end

--- The price of the next tier of a piece of equipment, nil when there is none. Shop level counts from 1 = the first tier owned.
function MarketService:NextCost(key: string): number?
	if key == "ShopLevel" then
		return Economy.nextCost(C.Shop.ShopLevelCost, self.Run.Run.shopLevel)
	end
	local decor = C.Decor.Items[key]
	if decor then
		return Economy.nextCost({ decor.Price }, self.Run:Tier(key))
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
	-- one pool: picked equipment (a card picked twice comes twice as often) and every decoration not owned, each as
	-- rare as its price says (GameConfig.Shop.Rarity)
	local R = C.Shop.Rarity
	for key, n in pool do
		pool[key] = n * Cards.rarity(self:NextCost(key) :: number, R)
	end
	-- shortcut: every piece is on sale from the start; Lv chef should choose which (GDD 12) once ChefUnlocks has code
	for key, item in C.Decor.Items do
		if self.Run:Tier(key) == 0 then
			pool[key] = Cards.rarity(item.Price, R)
		end
	end
	run.stall = Cards.draw(pool, C.Shop.StallSlots, World.rng())
	local rng, P = World.rng(), C.Promo
	run.promo = {}
	for i = 1, C.Shop.StallSlots do
		run.promo[i] =
			{ Cards.draw(P.Weights, 1, rng)[1] or "None", P.FakeMuls[rng(1, #P.FakeMuls)] }
	end
	self:_refresh()
end

function MarketService:_buy(p: Player, i: number)
	local key = self:_offer(i)
	if not key then
		return
	end
	if self.Day.Phase ~= "Morning" then
		World.toast(p, "No", key)
		return
	end
	local cost = self:_price(i)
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
	local deal = self.Run.Run.promo[i]
	self.Run.Run.promo[i] = { "None", 1 } -- a deal is for one buy, not the next tier too
	print(`[Shop] {p.Name} bought {key} for {cost} ({deal and deal[1] or "None"})`)
	if deal and deal[1] == "Gift" then
		self:_gift(p)
	end
	self.Run:Publish()
	self.Kitchen:RefreshStations()
	self.Customers:RefreshTables()
end

-- buy one, get one: a decoration the run does not have yet, free (nothing when all are owned)
function MarketService:_gift(p: Player)
	local left = {}
	for key in C.Decor.Items do
		if self.Run:Tier(key) == 0 then
			left[key] = 1
		end
	end
	local key = Cards.draw(left, 1, World.rng())[1]
	if key then
		self.Run.Run.owned[key] = 1
		print(`[Shop] {p.Name} got {key} free`)
		self.Run:Publish()
	end
end

function MarketService:_refresh()
	local morning = self.Day.Phase == "Morning"
	for i, o in self.Offers do
		local key = self:_offer(i)
		local cost = self:_price(i)
		local deal = self.Run.Run.promo[i]
		local kind = deal and deal[1]
		-- a fake sale wears the same tag as a real one; only the price tells (GameConfig.Promo)
		local shown = if kind == "Sale" or kind == "Fake"
			then "Sale"
			elseif kind == "Gift" then "Gift"
			else nil
		World.setDeal(o.sign, if cost then shown else nil)
		World.show(o.part, cost ~= nil)
		World.setPrompt(o.prompt, "Buy", key, cost)
		-- what one more does, for the big card a click or Q opens (PromptController, prompt 58)
		local tier = if key == "ShopLevel" then self.Run.Run.shopLevel else self.Run:Tier(key or "")
		o.prompt:SetAttribute(
			"Facts",
			if cost and key then HttpService:JSONEncode(CardFacts.stall(key, tier, C)) else nil
		)
		World.setLabel(o.sign, nil, key, cost)
		o.prompt.Enabled = morning and cost ~= nil
		self:_goods(o, if cost then key else nil)
	end
	local goods = Recipes.goods(self.Run.Run.known, C.Recipes)
	for item, prompt in self.MarketPrompts do
		local sold = goods[item] == true
		World.show(self.MarketParts[item], sold)
		self.MarketGoods[item].Parent = if sold then World.root() else nil -- only what can be bought stands on the stall
		prompt.Enabled = morning and sold
		World.setPrompt(prompt, "Buy", item, self.Run:MarketPrice(item))
		World.setLabel(self.MarketSigns[item], nil, item, self.Run:MarketPrice(item))
	end
end

function MarketService:Refresh()
	self:_refresh()
end

return MarketService
