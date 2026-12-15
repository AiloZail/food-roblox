--!strict
-- DayCycleService - the day: Morning -> (Dive, paused) -> Service -> Close, the day counter,
-- the ready bell, card offers every N days, franchise after the last day, Game Over.
--
-- Debug: set ReplicatedStorage.GameState attribute DebugSkip = true to end the
-- current phase now (used to play-test a whole day quickly).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local World = require(script.Parent.Parent.Lib.World)

local DayCycleService = Knit.CreateService({ Name = "DayCycleService" })

function DayCycleService:KnitInit()
	self.Phase = "Morning"
	self.Begun = false
	self.Ready = {} :: { [Player]: boolean }
	self.Choice = nil :: string?
	self.Offer = {} :: { string }
	self._chooseCard = Net.server("ChooseCard")
	self._franchise = Net.server("Franchise")
end

function DayCycleService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Dive = Knit.GetService("DiveService")
	self.Customers = Knit.GetService("CustomerService")
	self.Kitchen = Knit.GetService("KitchenService")
	self.Market = Knit.GetService("MarketService")
	self.Progress = Knit.GetService("ProgressService")
	self.State = self.Run.State :: Folder

	local bell = World.part(
		"ReadyBell",
		World.v(L.ReadyBell),
		Vector3.new(2, 4, 2),
		Color3.fromRGB(255, 215, 0)
	)
	self.BellPrompt = World.prompt(bell, "Ready", "DoorBell", function(p)
		if self.Phase == "Morning" then
			self.Ready[p] = not self.Ready[p]
			self:_publishReady()
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		self.Ready[p] = nil
	end)

	self._chooseCard.OnServerEvent:Connect(function(_p: Player, name: unknown)
		if type(name) == "string" and self.Choice == nil and table.find(self.Offer, name) then
			self.Choice = name
		end
	end)
	self._franchise.OnServerEvent:Connect(function(_p: Player, yes: unknown)
		if
			type(yes) == "boolean"
			and self.Choice == nil
			and self.State:GetAttribute("FranchiseOffer")
		then
			self.Choice = if yes then "franchise" else "continue"
		end
	end)

	task.spawn(function()
		self:_waitForFirstPlayer()
		while true do
			local ok, err = pcall(self._day, self)
			if not ok then
				warn(`[Day] day loop error: {err}`)
				task.wait(2)
			end
		end
	end)
end

function DayCycleService:IsFreshRun(): boolean
	return not self.Begun
end

function DayCycleService:_waitForFirstPlayer()
	while #Players:GetPlayers() == 0 do
		task.wait(0.5)
	end
	-- give the profile a moment to load so a saved run can be resumed
	local t0 = os.clock()
	while os.clock() - t0 < 10 do
		local p = Players:GetPlayers()[1]
		if p and self.Progress.Profiles[p] then
			break
		end
		task.wait(0.25)
	end
end

function DayCycleService:_publishReady()
	local n = 0
	for _, p in Players:GetPlayers() do
		if self.Ready[p] then
			n += 1
		end
	end
	self.State:SetAttribute("ReadyCount", n)
	self.State:SetAttribute("PlayerCount", #Players:GetPlayers())
	return n
end

function DayCycleService:_setPhase(phase: string, seconds: number?)
	self.Phase = phase
	self.State:SetAttribute("Phase", phase)
	self.State:SetAttribute(
		"PhaseEndsAt",
		if seconds then workspace:GetServerTimeNow() + seconds else 0
	)
	self.State:SetAttribute("DebugSkip", false)
	self.BellPrompt.Enabled = phase == "Morning"
	self.Market:Refresh()
	print(`[Day] day {self.Run.Run.day} -> {phase}`)
end

--- Wait for `seconds`, or until `done()` is true, or a debug skip. The kitchen lab (Studio, KitchenService:_lab) stops it.
function DayCycleService:_wait(seconds: number, done: (() -> boolean)?)
	local t0 = os.clock()
	while os.clock() - t0 < seconds or self.State:GetAttribute("Lab") do
		task.wait(C.Tuning.TickSeconds)
		if self.State:GetAttribute("DebugSkip") or (done and done()) then
			break
		end
	end
	self.State:SetAttribute("DebugSkip", false)
end

function DayCycleService:_teleportAll(pos: Vector3)
	for _, p in Players:GetPlayers() do
		World.teleport(p, pos)
	end
end

function DayCycleService:_day()
	local run = self.Run.Run
	-- MORNING
	self.Ready = {}
	self:_publishReady()
	self.State:SetAttribute("Summary", "")
	self.Customers:MakeForecast()
	self.Begun = true
	local morning = C.Phases.MorningMaxSeconds + self.Run:CardSum("MorningSecondsDelta")
	self:_setPhase("Morning", morning)
	self:_wait(morning, function()
		local n = self:_publishReady()
		return n > 0 and n >= #Players:GetPlayers()
	end)

	-- DIVE
	if C.Phases.DiveSeconds > 0 then
		self:_setPhase("Dive", C.Phases.DiveSeconds)
		self.Dive:Begin()
		self:_wait(C.Phases.DiveSeconds)
		self.Dive:Finish()
		self:_teleportAll(World.v(L.Spawn))
	end

	-- SERVICE
	self:_setPhase("Service", C.Phases.ServiceSeconds)
	self.Customers:RunService(C.Phases.ServiceSeconds, function()
		return self.State:GetAttribute("DebugSkip") == true
	end)

	-- CLOSE
	self:_setPhase("Close", nil)
	self.Kitchen:ClearAll()
	local summary, lost = self.Run:CloseDay()
	self.State:SetAttribute("Summary", summary)
	if lost then
		print("[Day] GAME OVER")
		self:_wait(C.Tuning.SummarySeconds)
		self.Progress:ClearRunSaves()
		self.Run:Reset()
		self.Kitchen:RefreshStations()
		self.Customers:RefreshTables()
		return
	end

	if run.day % C.Run.CardEveryDays == 0 then
		self:_offerCards()
	end
	local franchise = false
	if run.day >= C.Run.DaysPerRun then
		franchise = self:_offerFranchise()
	end
	local served, critic = run.served, run.criticServed == true
	if franchise then
		local keep = table.move(
			run.cards,
			math.max(1, #run.cards - C.Run.FranchiseKeepCards + 1),
			#run.cards,
			1,
			{}
		)
		self.Run:Reset(keep, run.franchises + 1)
	else
		run.day += 1
		self.Run:Publish()
	end
	local xp = self.Progress:DayEnded(served, critic, self.Run.Run.franchises, self.Run:Snapshot())
	self.State:SetAttribute(
		"Summary",
		summary
			.. `\nXP เชฟ +{xp}`
			.. (if franchise then "\nเปิดสาขาใหม่!" else "")
	)
	self.Kitchen:RefreshStations()
	self.Customers:RefreshTables()
	self:_wait(C.Tuning.SummarySeconds)
end

function DayCycleService:_offerCards()
	local run = self.Run.Run
	self.Offer = Economy.offer(run.cards, C.Cards, C.Recipes, World.rng())
	if #self.Offer == 0 then
		return
	end
	self.Choice = nil
	self.State:SetAttribute("CardOffer", table.concat(self.Offer, ","))
	self:_wait(C.Tuning.CardChoiceSeconds, function()
		return self.Choice ~= nil
	end)
	local pick = self.Choice or self.Offer[1]
	self.State:SetAttribute("CardOffer", "")
	self.Offer = {}
	self.Choice = nil
	table.insert(run.cards, pick)
	if C.Recipes[pick] then
		run.known[pick] = true
	end
	print(`[Day] card chosen: {pick}`)
	World.toast(self.State, "Ready", if C.Recipes[pick] then pick else nil)
	self.Run:Publish()
end

function DayCycleService:_offerFranchise(): boolean
	self.Choice = nil
	self.State:SetAttribute("FranchiseOffer", true)
	self:_wait(C.Tuning.CardChoiceSeconds, function()
		return self.Choice ~= nil
	end)
	local yes = self.Choice == "franchise"
	self.State:SetAttribute("FranchiseOffer", false)
	self.Choice = nil
	return yes
end

return DayCycleService
