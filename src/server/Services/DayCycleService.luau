--!strict
-- DayCycleService - the day: Morning -> (Dive, paused) -> Service -> Close, the day counter,
-- the start lobby (LobbyService), the ready bell, card offers every N days, franchise after the last day, Game Over.
--
-- Debug: set ReplicatedStorage.GameState attribute DebugSkip = true to end the
-- current phase now (used to play-test a whole day quickly).

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local LC = require(ReplicatedStorage.Shared.Config.Lobby)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local CardFacts = require(ReplicatedStorage.Shared.Core.CardFacts)
local Cards = require(ReplicatedStorage.Shared.Core.Cards)
local WoodCards = require(script.Parent.Parent.Lib.WoodCards)
local Piece = require(script.Parent.Parent.Lib.Piece)
local World = require(script.Parent.Parent.Lib.World)

local DayCycleService = Knit.CreateService({ Name = "DayCycleService" })

function DayCycleService:KnitInit()
	self.Phase = "Morning"
	self.Begun = false
	self.Ready = {} :: { [Player]: boolean }
	self.Again = {} :: { [Player]: boolean } -- pressed play again on the losing scene
	self.Read = nil :: { [Player]: boolean }? -- ticked the day's receipt, while it is up
	self.Choice = nil :: string?
	self._franchise = Net.server("Franchise")
	self.Vote = nil :: ((Player, string) -> ())? -- set while cards are out
end

function DayCycleService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Dive = Knit.GetService("DiveService")
	self.Customers = Knit.GetService("CustomerService")
	self.Kitchen = Knit.GetService("KitchenService")
	self.Market = Knit.GetService("MarketService")
	self.Progress = Knit.GetService("ProgressService")
	self.Lobby = Knit.GetService("LobbyService")
	self.Arrange = Knit.GetService("ArrangeService")
	self.State = self.Run.State :: Folder

	local bell = World.part(
		"ReadyBell",
		World.v(L.ReadyBell),
		Vector3.new(2, 4, 2),
		Color3.fromRGB(255, 215, 0)
	)
	self.BellPrompt = World.prompt(bell, "Ready", "DoorBell", function(p)
		if self.Phase == "Morning" and self.Arrange:EssentialsLeft() > 0 then -- ✅ 5: the must-haves first
			World.toast(p, "No")
		elseif self.Phase == "Morning" then
			self.Ready[p] = not self.Ready[p]
			self:_publishReady()
		end
	end)
	self:_bellBoxes(bell)
	Players.PlayerRemoving:Connect(function(p)
		self.Ready[p] = nil
		self.Again[p] = nil
	end)
	Net.server("PlayAgain").OnServerEvent:Connect(function(p: Player)
		if self.State:GetAttribute("Lost") then
			self.Again[p] = true
		end
	end)

	local tokens = WoodCards.walkouts()
	local function count()
		tokens(self.Run.Run.walkouts)
	end
	self.Run.Changed:Connect(count)
	count()
	Net.server("ChooseCard").OnServerEvent:Connect(function(p: Player, name: unknown)
		if self.Vote and type(name) == "string" then
			self.Vote(p, name)
		end
	end)
	Net.server("ReceiptDone").OnServerEvent:Connect(function(p: Player)
		if self.Read then
			self.Read[p] = true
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
		self:_lobby()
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

--- The lobby until the host's go, then Phase "Departing" until the truck cutscene sets
--- GameState.RideDone = true (CutsceneService contract) or RideMaxSeconds pass, then day 1.
function DayCycleService:_lobby()
	self.State:SetAttribute("RideDone", nil)
	self:_setPhase("Lobby", nil)
	self.Lobby:Wait()
	self:_setPhase("Departing", LC.RideMaxSeconds)
	self:_wait(LC.RideMaxSeconds, function()
		return self.State:GetAttribute("RideDone") == true
	end)
end

-- ✅ 15: on the bell, a little box and the number of must-have boxes still closed; gone once they are all out
function DayCycleService:_bellBoxes(bell: BasePart)
	local top = bell.CFrame * CFrame.new(0, bell.Size.Y / 2 + 0.1, 0)
	local box = Piece.put("ShopBox/root", top, workspace, 0.35)
	local tag = Instance.new("BillboardGui")
	tag.Size = UDim2.fromScale(2.2, 2.2)
	tag.StudsOffsetWorldSpace = Vector3.new(0, 1.9, 0)
	tag.Adornee = box.PrimaryPart or box:FindFirstChildWhichIsA("BasePart", true)
	local num = Instance.new("TextLabel")
	num.Size = UDim2.fromScale(1, 1)
	num.BackgroundTransparency = 1
	num.Font = Enum.Font.FredokaOne
	num.TextScaled = true
	num.TextColor3 = Color3.new(1, 1, 1)
	num.TextStrokeTransparency = 0
	num.Parent = tag
	tag.Parent = box
	local function show()
		local n = self.State:GetAttribute("BoxesLeft") or 0
		num.Text = tostring(n)
		box.Parent = if n > 0 and self.Phase == "Morning" then World.root() else nil
	end
	self.State:GetAttributeChangedSignal("BoxesLeft"):Connect(show)
	self.State:GetAttributeChangedSignal("Phase"):Connect(show)
	show()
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
	self.Market:Restock()
	self.Begun = true
	local morning = C.Phases.MorningMaxSeconds + self.Run:CardSum("MorningSecondsDelta")
	local first = run.day == 1 -- ✅ 6: the first morning (unboxing) has no clock; it ends when everyone is ready
	self:_setPhase("Morning", if first then nil else morning)
	self:_wait(if first then math.huge else morning, function()
		local n = self:_publishReady()
		return n > 0 and n >= #Players:GetPlayers() and self.Arrange:EssentialsLeft() == 0
	end)
	self.Arrange:UnboxAll() -- ✅ 5: the boxes nobody opened stand on their spots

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
		return self.State:GetAttribute("DebugSkip") == true or self.Run:Struck()
	end)

	-- CLOSE
	self:_setPhase("Close", nil)
	self.Kitchen:ClearAll()
	local summary, lost = self.Run:CloseDay()
	self.State:SetAttribute("Summary", summary)
	if lost then
		print(`[Day] GAME OVER: {lost}`)
		self.Progress:ClearRunSaves() -- before the scene: leaving during it must not bring the run back
		self.Again = {}
		self.State:SetAttribute("Lost", lost) -- the clients play LoseScene
		self:_wait(C.Tuning.LoseSeconds, function()
			for _, p in Players:GetPlayers() do
				if not self.Again[p] then
					return false
				end
			end
			return true
		end)
		self.State:SetAttribute("Lost", nil)
		self:_teleportAll(World.v(L.Spawn))
		task.wait(C.Tuning.TickSeconds) -- the clients put their shop back before it changes
		self.Run:Reset()
		self.Kitchen:RefreshStations()
		self.Customers:RefreshTables()
		self:_lobby() -- inside the pcall: a lobby error starts the next day rather than stopping the loop
		return
	end

	-- the receipt's facts, before a new branch resets the run (prompt 59, version 3)
	local receipt =
		{ day = run.day, served = run.served, walkouts = run.walkouts, earned = run.earnedToday }
	if run.day % C.Run.CardEveryDays == 0 then
		for _, round in C.Cards.Rounds do
			self:_offerCards(round)
		end
		self.State:SetAttribute("CardOffer", nil)
	end
	local franchise = false
	if run.day >= C.Run.DaysPerRun then
		franchise = self:_offerFranchise()
	end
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
	self.Progress:DayEnded(self.Run:Snapshot())
	receipt.money, receipt.maxWalkouts = self.Run.Run.money, C.Lose.Walkouts
	self.Kitchen:RefreshStations()
	self.Customers:RefreshTables()
	-- up until everyone ticks it, or the time runs out
	self.Read = {}
	self.State:SetAttribute("Receipt", HttpService:JSONEncode(receipt))
	self:_wait(C.Tuning.SummarySeconds, function()
		for _, p in Players:GetPlayers() do
			if not (self.Read :: any)[p] then
				return false
			end
		end
		return true
	end)
	self.Read = nil
	self.State:SetAttribute("Receipt", nil)
end

--- One round of cards on the screen (GDD 9): everyone votes, it ends when all have or time is up.
function DayCycleService:_offerCards(round: string)
	local run = self.Run.Run
	local pool
	if round == "Special" then
		pool = Cards.special(C.Cards.Event, run.cards, run.walkouts, C.Recipes)
	elseif round == "Menu" then
		pool = Cards.menu(C.Cards.Menu, run.known, C.Recipes)
	else
		pool = {}
		for _, key in C.Cards.Equipment do
			if self.Market:NextCost(key) then
				pool[key] = 1
			end
		end
	end
	local offer = Cards.draw(pool, C.Cards.Shown, World.rng())
	if #offer == 0 then
		return
	end
	local fee = if round == "Equipment" then C.Cards.EquipmentFee else nil
	local seconds = C.Tuning.CardChoiceSeconds
	local votes: { [Player]: string } = {}
	local order: { Player } = {} -- who voted first is shown first
	local facts = {}
	for _, name in offer do
		if round == "Special" then
			facts[name] = CardFacts.event((C.Cards.Event :: any)[name])
		elseif round == "Equipment" then
			local tier = if name == "ShopLevel" then run.shopLevel else self.Run:Tier(name)
			facts[name] = CardFacts.equipment(name, tier, self.Market:NextCost(name), C)
		else
			local recipe = (C.Recipes :: any)[name]
			local need = recipe.RequiresAppliance
			local stove = if need and self.Run:Tier(need) == 0
				then self.Market:NextCost(need)
				else nil
			facts[name] = CardFacts.dish(recipe, stove)
		end
	end
	local show = {
		facts = facts,
		round = round,
		names = offer,
		fee = fee,
		seconds = seconds,
		endsAt = workspace:GetServerTimeNow() + seconds,
		votes = {} :: { { u: number, n: string } },
		pick = nil :: string?,
	}
	-- the card screen (CardController) draws from this one attribute, so a late joiner sees it too
	local function publish()
		show.votes = {}
		for _, p in order do
			if votes[p] then
				table.insert(show.votes, { u = p.UserId, n = votes[p] })
			end
		end
		self.State:SetAttribute("CardOffer", HttpService:JSONEncode(show))
	end
	publish()
	self.Vote = function(p: Player, name: string)
		local known = table.find(offer, name) or (fee and name == "Skip")
		if not known or (fee and name ~= "Skip" and run.money < fee) then
			return
		end
		if not table.find(order, p) then
			table.insert(order, p)
		end
		votes[p] = name -- a new click moves the vote
		publish()
	end
	self:_wait(seconds, function()
		local all = true
		for p in votes do
			if not p.Parent then
				votes[p] = nil
			end
		end
		for _, p in Players:GetPlayers() do
			all = all and votes[p] ~= nil
		end
		return all and next(votes) ~= nil
	end)
	self.Vote = nil
	local cast = {}
	for _, name in votes do
		table.insert(cast, name)
	end
	-- nobody voted: never spend their money
	local pick = Cards.winner(cast, World.rng())
		or (if fee then "Skip" else Cards.winner(offer, World.rng()) :: string)
	show.pick = pick
	publish()
	task.wait(C.Cards.ResultSeconds) -- the winning card is shown to all
	if fee and pick ~= "Skip" and not self.Run:Spend(fee) then
		pick = "Skip"
	end
	print(`[Day] {round} card: {pick}`)
	if pick == "Skip" then
		return
	elseif round == "Equipment" then
		run.seller[pick] = (run.seller[pick] or 0) + 1
	elseif round == "Special" and C.Cards.Event[pick].Forgive then
		self.Run:Forgive(C.Cards.Event[pick].Forgive)
	else
		table.insert(run.cards, pick)
		if round == "Menu" then
			run.known[pick] = true
		end
	end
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
