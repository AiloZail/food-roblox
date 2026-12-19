--!strict
-- RunStateService - the run: money, walkouts, shop level, owned appliances and
-- upgrades, known recipes, held cards, the shared fridge.
-- Everything a client displays is mirrored onto ReplicatedStorage.GameState attributes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local Strikes = require(ReplicatedStorage.Shared.Core.Strikes)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)

local RunStateService = Knit.CreateService({ Name = "RunStateService" })

export type Run = {
	day: number,
	money: number,
	shopLevel: number,
	owned: { [string]: number }, -- appliance, dive upgrade or decoration -> tier bought (a decoration has one)
	known: { [string]: boolean }, -- recipes
	cards: { string },
	fridge: { [string]: number }, -- in the kitchen
	store: { [string]: number }, -- in the storeroom (StoreService)
	seller: { [string]: number }, -- equipment cards picked, how many times each
	stall: { string }, -- on the equipment stall today
	promo: { { any } }, -- per stall slot today: {deal, fake price multiplier} (GameConfig.Promo, MarketService)
	franchises: number,
	layout: { [string]: { number } }, -- shop item id -> {x, z, quarter turns} (ArrangeService)
	boxed: { [string]: { number } }, -- shop item id still in its box -> {} in the pile, or {x, y, z} where it was put back
	-- today only
	served: number,
	walkouts: number, -- over the whole run, the practice day left out (Core.Strikes)
	earnedToday: number,
	criticServed: boolean?,
}

local function fresh(keepCards: { string }?, franchises: number?): Run
	local known = {}
	for _, r in C.StarterKit.Recipes do
		known[r] = true
	end
	local owned = {}
	for _, a in C.StarterKit.Appliances do
		owned[a] = 1
	end
	local run: Run = {
		day = 1,
		money = C.Run.StartMoney,
		shopLevel = 1,
		owned = owned,
		known = known,
		cards = keepCards or {},
		fridge = {},
		store = {},
		seller = {},
		stall = {},
		promo = {},
		franchises = franchises or 0,
		layout = {},
		boxed = {},
		served = 0,
		walkouts = 0,
		earnedToday = 0,
	}
	-- kept menu cards still teach their recipe
	for _, c in run.cards do
		if C.Recipes[c] then
			run.known[c] = true
		end
	end
	return run
end

function RunStateService:KnitInit()
	self.Changed = Signal.new()
	self.FridgeChanged = Signal.new()
	self.StoreChanged = Signal.new()
	local gs = Instance.new("Folder")
	gs.Name = "GameState"
	gs.Parent = ReplicatedStorage
	self.State = gs
	self.Run = fresh()
end

function RunStateService:KnitStart()
	self:Publish()
end

function RunStateService:Reset(keepCards: { string }?, franchises: number?)
	self.Run = fresh(keepCards, franchises)
	self.FridgeChanged:Fire()
	self.StoreChanged:Fire()
	self.Changed:Fire()
	self:Publish()
end

function RunStateService:Snapshot(): Run
	return table.clone(self.Run)
end

function RunStateService:Restore(run: any)
	if type(run) ~= "table" or type(run.day) ~= "number" then
		return
	end
	local base = fresh()
	for k, v in run do
		(base :: any)[k] = v
	end
	self.Run = base
	self.FridgeChanged:Fire()
	self.StoreChanged:Fire()
	self.Changed:Fire()
	self:Publish()
end

function RunStateService:Tier(key: string): number
	return self.Run.owned[key] or 0
end

function RunStateService:CardMul(key: string): number
	return Economy.cardMul(self.Run.cards, C.Cards.Event, key)
end

function RunStateService:CardSum(key: string): number
	return Economy.cardSum(self.Run.cards, C.Cards.Event, key)
end

function RunStateService:Spend(amount: number): boolean
	if amount < 0 or self.Run.money < amount then
		return false
	end
	self.Run.money -= amount
	self:Publish()
	return true
end

function RunStateService:Earn(amount: number)
	self.Run.money += amount
	self.Run.earnedToday += amount
	self:Publish()
end

--- A group ran out of patience and left.
function RunStateService:Walkout()
	self.Run.walkouts = Strikes.add(self.Run.walkouts, self.Run.day, C.Lose)
	self:Publish()
end

--- A card made up with guests who left.
function RunStateService:Forgive(n: number)
	self.Run.walkouts = math.max(0, self.Run.walkouts - n)
	self:Publish()
end

--- Too many walkouts: the run is over there and then.
function RunStateService:Struck(): boolean
	return Strikes.lost(self.Run.walkouts, C.Lose)
end

function RunStateService:FridgeAdd(item: string, n: number)
	self.Run.fridge[item] = (self.Run.fridge[item] or 0) + n
	self.FridgeChanged:Fire()
end

function RunStateService:StoreAdd(item: string, n: number)
	self.Run.store[item] = (self.Run.store[item] or 0) + n
	self.StoreChanged:Fire()
end

function RunStateService:FridgeTake(item: string): boolean
	local have = self.Run.fridge[item] or 0
	if have <= 0 then
		return false
	end
	self.Run.fridge[item] = have - 1
	self.FridgeChanged:Fire()
	return true
end

function RunStateService:StartDay()
	local r = self.Run
	r.served, r.earnedToday, r.criticServed = 0, 0, nil
	self:Publish()
end

--- What the market asks for one of `item` today.
function RunStateService:MarketPrice(item: string): number
	return math.ceil((C.Market :: any)[item] * self:CardMul("MarketPriceMul"))
end

--- No money and nothing left to cook one dish with. Call it with the hands and baskets emptied (KitchenService:ClearAll).
function RunStateService:Broke(): boolean
	local r = self.Run
	local stock = table.clone(r.store)
	for item, n in r.fridge do
		stock[item] = (stock[item] or 0) + n
	end
	local menu = Recipes.menu(r.known, r.owned, C.Recipes)
	return Recipes.cheapest(menu, C.Recipes, stock, function(item)
		return self:MarketPrice(item)
	end) > r.money
end

--- Close the day: report. Returns the summary and whether the run is lost.
function RunStateService:CloseDay(): (string, string?)
	local r = self.Run
	local lost = Strikes.cause(r.walkouts, self:Broke(), C.Lose)
	local lines = {
		`วันที่ {r.day} จบแล้ว`,
		`เสิร์ฟ {r.served} จาน`,
		`ลูกค้าเดินออก {r.walkouts}/{C.Lose.Walkouts} กลุ่ม`,
		`รายได้วันนี้ ฿{r.earnedToday}`,
	}
	if lost then
		table.insert(
			lines,
			if lost == "Money"
				then "GAME OVER: เงินหมด ร้านปิดกิจการ"
				else "GAME OVER: ลูกค้าเดินออกครบ ร้านปิดกิจการ"
		)
	end
	return table.concat(lines, "\n"), lost
end

function RunStateService:Publish()
	local r = self.Run
	local gs = self.State :: Folder
	gs:SetAttribute("Day", r.day)
	gs:SetAttribute("Money", r.money)
	gs:SetAttribute("ShopLevel", r.shopLevel)
	gs:SetAttribute("Served", r.served)
	gs:SetAttribute("Walkouts", r.walkouts)
	local cardNames = {}
	for _, c in r.cards do
		table.insert(cardNames, Names[c] or c)
	end
	gs:SetAttribute("Cards", table.concat(cardNames, ", "))
	local known = {}
	for dish in r.known do
		table.insert(known, dish)
	end
	table.sort(known)
	gs:SetAttribute("Known", table.concat(known, ",")) -- recipes, for what the board asks for (Ui/NextStop)
	self.Changed:Fire()
end

return RunStateService
