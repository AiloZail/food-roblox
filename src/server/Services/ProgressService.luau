--!strict
-- ProgressService - what survives a Game Over: the ingredient collection book and
-- settings (no chef level or XP: a run ends and nothing else carries over, user
-- 2026-12-17). Also holds the end-of-day run save so leaving mid-run is not a loss. DataStore failures warn and fail inert (Studio without
-- API access still plays).

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HttpService = game:GetService("HttpService")
local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local Settings = require(ReplicatedStorage.Shared.Core.Settings)
local SettingsCfg = require(ReplicatedStorage.Shared.Config.Settings)
local World = require(script.Parent.Parent.Lib.World)

local ProgressService = Knit.CreateService({ Name = "ProgressService" })

local STORE_NAME = "KruaRimLe_v1"

type Profile = {
	book: { [string]: boolean },
	run: any?,
	settings: { [string]: any },
}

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
	-- settings from the client: cleaned here (trust boundary) and kept in the profile, which saves on leave or at day end,
	-- so a burst of changes costs no DataStore writes (the client also waits Config.Settings.SaveDelay before sending)
	Net.server("Settings").OnServerEvent:Connect(function(p: Player, raw: unknown)
		local prof = self.Profiles[p]
		if prof then
			prof.settings = Settings.sanitize(raw, SettingsCfg)
		end
	end)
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
	local prof: Profile = { book = {}, settings = Settings.sanitize(nil, SettingsCfg) }
	if self.Store then
		local ok, data = pcall(self.Store.GetAsync, self.Store, `p{p.UserId}`)
		if ok and type(data) == "table" then
			-- old saves may still hold level/xp: read nothing from them
			prof.book = if type(data.book) == "table" then data.book else {}
			prof.run = data.run
			prof.settings = Settings.sanitize(data.settings, SettingsCfg)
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
	p:SetAttribute("Settings", HttpService:JSONEncode(prof.settings)) -- SettingsController reads it once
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

--- End of a survived day: the run saved at the start of the next day.
function ProgressService:DayEnded(runSave: any)
	for p, prof in self.Profiles do
		prof.run = runSave
		task.spawn(self._save, self, p)
	end
end

function ProgressService:ClearRunSaves()
	for p, prof in self.Profiles do
		prof.run = nil
		task.spawn(self._save, self, p)
	end
end

return ProgressService
