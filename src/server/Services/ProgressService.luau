--!strict
-- ProgressService - what survives a Game Over: chef XP and level, unlocks, the
-- ingredient collection book. Also holds the end-of-day run save so leaving
-- mid-run is not a loss. DataStore failures warn and fail inert (Studio without
-- API access still plays).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local World = require(script.Parent.Parent.Lib.World)

local ProgressService = Knit.CreateService({ Name = "ProgressService" })

local STORE_NAME = "KruaRimLe_v1"

type Profile = { level: number, xp: number, book: { [string]: boolean }, run: any? }

function ProgressService:KnitInit()
	self.Profiles = {} :: { [Player]: Profile }
	self.NoSave = {} :: { [Player]: boolean }
	local ok, store = pcall(DataStoreService.GetDataStore, DataStoreService, STORE_NAME)
	self.Store = if ok then store else nil
	if not ok then
		warn(`[Progress] DataStore unavailable: {store}`)
	end
end

function ProgressService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Day = Knit.GetService("DayCycleService")
	Players.PlayerAdded:Connect(function(p)
		self:_load(p)
	end)
	for _, p in Players:GetPlayers() do
		task.spawn(self._load, self, p)
	end
	Players.PlayerRemoving:Connect(function(p)
		self:_save(p)
		self.Profiles[p] = nil
		self.NoSave[p] = nil
	end)
	game:BindToClose(function()
		for _, p in Players:GetPlayers() do
			self:_save(p)
		end
	end)
end

function ProgressService:_load(p: Player)
	local prof: Profile = { level = 1, xp = 0, book = {} }
	if self.Store then
		local ok, data = pcall(self.Store.GetAsync, self.Store, `p{p.UserId}`)
		if ok and type(data) == "table" then
			prof.level = tonumber(data.level) or 1
			prof.xp = tonumber(data.xp) or 0
			prof.book = if type(data.book) == "table" then data.book else {}
			prof.run = data.run
		elseif not ok then
			-- never save defaults over a profile we could not read: this session plays unsaved
			warn(`[Progress] load {p.Name} failed, saving off this session: {data}`)
			self.NoSave[p] = true
		end
	end
	if not p.Parent then
		self.NoSave[p] = nil -- left while loading
		return
	end
	self.Profiles[p] = prof
	self:_publish(p)
	-- the first player into a fresh server resumes their saved run (start of that day)
	if prof.run and self.Day:IsFreshRun() then
		print(`[Progress] resuming saved run day {prof.run.day} for {p.Name}`)
		self.Run:Restore(prof.run)
	end
end

function ProgressService:_save(p: Player)
	local prof = self.Profiles[p]
	if not prof or not self.Store or self.NoSave[p] then
		return
	end
	local ok, err = pcall(self.Store.SetAsync, self.Store, `p{p.UserId}`, prof)
	if not ok then
		warn(`[Progress] save {p.Name} failed: {err}`)
	end
end

function ProgressService:_publish(p: Player)
	local prof = self.Profiles[p]
	if not prof then
		return
	end
	local n = 0
	for _ in prof.book do
		n += 1
	end
	p:SetAttribute("ChefLevel", prof.level)
	p:SetAttribute("ChefXp", prof.xp)
	p:SetAttribute("ChefXpNext", C.ChefXp.XpToNextLevelPerLevel * prof.level)
	p:SetAttribute("BookCount", n)
end

--- First catch or harvest of an ingredient goes in the book.
function ProgressService:Collect(p: Player, item: string)
	local prof = self.Profiles[p]
	if prof and not prof.book[item] then
		prof.book[item] = true
		World.toast(p, "Ready", item)
		self:_publish(p)
	end
end

--- End of a survived day: XP for everyone, and the run saved at the start of the next day.
function ProgressService:DayEnded(
	served: number,
	criticServed: boolean,
	franchises: number,
	runSave: any
)
	local xp = C.ChefXp.PerDaySurvived + C.ChefXp.PerDishServed * served
	if franchises > 0 then
		xp *= C.ChefXp.FranchiseXpMultiplier
	end
	if criticServed then
		xp *= C.ChefXp.CriticXpMultiplier
	end
	xp = math.floor(xp)
	for p, prof in self.Profiles do
		local before = prof.level
		prof.level, prof.xp = Economy.addXp(
			prof.level,
			prof.xp,
			xp,
			C.ChefXp.XpToNextLevelPerLevel,
			C.ChefXp.MaxLevel
		)
		prof.run = runSave
		if prof.level > before then
			World.toast(p, "Ready", nil, prof.level)
		end
		self:_publish(p)
		task.spawn(self._save, self, p)
	end
	return xp
end

function ProgressService:ClearRunSaves()
	for p, prof in self.Profiles do
		prof.run = nil
		task.spawn(self._save, self, p)
	end
end

return ProgressService
