--!strict
-- RunStateService - the run: money, stars, shop level, owned appliances and
-- upgrades, known recipes, held cards, the shared fridge, and today's quota.
-- Everything a client displays is mirrored onto ReplicatedStorage.GameState attributes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Stars = require(ReplicatedStorage.Shared.Core.Stars)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)

local RunStateService = Knit.CreateService({ Name = "RunStateService" })

export type Run = {
	day: number,
	stars: number,
	money: number,
	shopLevel: number,
	owned: { [string]: number }, -- appliance or dive upgrade -> tier bought
	known: { [string]: boolean }, -- recipes
	cards: { string },
	fridge: { [string]: number }, -- in the kitchen
	store: { [string]: number }, -- in the storeroom (StoreService)
	franchises: number,
	layout: { [string]: { number } }, -- shop item id -> {x, z, quarter turns} (ArrangeService)
	-- today only
	served: number,
	walkouts: number,
	forecastCustomers: number,
	quota: number,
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
		stars = C.Stars.Start,
		money = C.Run.StartMoney,
		shopLevel = 1,
		owned = owned,
		known = known,
		cards = keepCards or {},
		fridge = {},
		store = {},
		franchises = franchises or 0,
		layout = {},
		served = 0,
		walkouts = 0,
		forecastCustomers = 0,
		quota = 0,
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

function RunStateService:AddStars(delta: number, why: string)
	self.Run.stars = Stars.apply(self.Run.stars, delta, self.Run.day, C.Stars)
	print(`[Run] stars {delta >= 0 and "+" or ""}{delta} ({why}) -> {self.Run.stars}`)
	self:Publish()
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

function RunStateService:StartDay(forecastCustomers: number)
	local r = self.Run
	r.served, r.walkouts, r.earnedToday, r.criticServed = 0, 0, 0, nil
	r.forecastCustomers = forecastCustomers
	r.quota = Stars.quotaRequired(forecastCustomers, r.day, C.QuotaServedFraction)
	self:Publish()
end

--- Close the day: apply quota stars, report. Returns the summary and whether the run is lost.
function RunStateService:CloseDay(): (string, boolean)
	local r = self.Run
	local delta = Stars.closeDelta(r.served, r.quota, r.walkouts, C.Stars)
	self:AddStars(delta, "close")
	local lost = Stars.isGameOver(r.stars, r.day, C.Stars)
	local lines = {
		`วันที่ {r.day} จบแล้ว`,
		`เสิร์ฟ {r.served}/{r.quota} จาน {r.served >= r.quota and "(ถึงโควตา)" or "(ไม่ถึงโควตา)"}`,
		`ลูกค้าเดินออก {r.walkouts} กลุ่ม`,
		`ดาว {delta >= 0 and "+" or ""}{delta} → {r.stars}`,
		`รายได้วันนี้ ฿{r.earnedToday}`,
	}
	if lost then
		table.insert(
			lines,
			"GAME OVER: ดาวติดลบ ร้านปิดกิจการ"
		)
	end
	return table.concat(lines, "\n"), lost
end

function RunStateService:Publish()
	local r = self.Run
	local gs = self.State :: Folder
	gs:SetAttribute("Day", r.day)
	gs:SetAttribute("Stars", r.stars)
	gs:SetAttribute("Money", r.money)
	gs:SetAttribute("ShopLevel", r.shopLevel)
	gs:SetAttribute("Served", r.served)
	gs:SetAttribute("Quota", r.quota)
	gs:SetAttribute("Walkouts", r.walkouts)
	local cardNames = {}
	for _, c in r.cards do
		table.insert(cardNames, Names[c] or c)
	end
	gs:SetAttribute("Cards", table.concat(cardNames, ", "))
	self.Changed:Fire()
end

return RunStateService
