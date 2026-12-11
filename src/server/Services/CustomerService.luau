--!strict
-- CustomerService - tonight's forecast, customer groups, seating, orders, one
-- shared patience bar per group across three waits (table, order, food), payment.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Forecast = require(ReplicatedStorage.Shared.Core.Forecast)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local World = require(script.Parent.Parent.Lib.World)

local CustomerService = Knit.CreateService({ Name = "CustomerService" })

type Stage = "WaitTable" | "WaitOrder" | "WaitFood" | "Eating"
type Group = {
	size: number,
	orders: { string },
	stage: Stage,
	patience: number,
	patienceMax: number,
	eatUntil: number,
	bill: number,
	tableIndex: number?,
	leader: Player?, -- the player walking this group to a table (stage WaitTable)
	greet: ProximityPrompt?,
	model: Model?,
	guests: { BasePart },
	label: Configuration?,
	critic: boolean,
	infinite: boolean,
}
type Table = {
	id: string, -- ArrangeService item id
	part: Part, -- invisible box the prompt and seats hang off
	model: Model, -- ShopTable stud model
	prompt: ProximityPrompt,
	open: boolean,
	group: Group?,
	stools: { Part },
}

local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local TABLE_BOX = Vector3.new(6, 3, 6)
local MAX_TABLES = C.ShopLevels[#C.ShopLevels].Tables

local MOOD_COLORS = {
	Color3.fromRGB(120, 230, 120),
	Color3.fromRGB(255, 210, 80),
	Color3.fromRGB(255, 90, 80),
}

function CustomerService:KnitInit()
	self.Tonight = {} :: { Forecast.Group & { critic: boolean? } }
	self.Active = {} :: { Group }
	self.Tables = {} :: { Table }
	self.Players = 1
end

function CustomerService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Kitchen = Knit.GetService("KitchenService")
	self.Arrange = Knit.GetService("ArrangeService")
	local tableData = require(Models.ShopTableData) :: any
	for i = 1, MAX_TABLES do
		local id = `Table{i}`
		local part = World.part(id, Vector3.zero, TABLE_BOX, Color3.fromRGB(190, 140, 90))
		part.Transparency = 1 -- the ShopTable model is the look
		part:SetAttribute("ArrangeId", id)
		CollectionService:AddTag(part, "Arrangeable")
		local model = ModelBuild(tableData, CFrame.new(), "ShopTable") :: Model
		model:ScaleTo(L.Shop.TableScale)
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("Kind", "ShopTable")
		model:SetAttribute("Clip", "Flutter")
		model:SetAttribute("ArrangeId", id) -- the arrange preview copies everything with this id
		CollectionService:AddTag(model, "Animated")
		local t: Table = { id = id, part = part, model = model, open = false, stools = {} } :: any
		for s = 1, 4 do
			local stool = World.part(
				`Table{i}Stool{s}`,
				Vector3.zero,
				Look.StoolSize,
				Color3.fromRGB(230, 70, 60)
			)
			stool.CanCollide = false
			stool:SetAttribute("ArrangeId", id)
			table.insert(t.stools, stool)
		end
		t.prompt = World.prompt(part, "Order", "Table", function(p)
			self:_useTable(p, t)
		end)
		table.insert(self.Tables, t)
	end
	self.Door = World.part(
		"Door",
		World.v(L.CustomerDoor),
		Vector3.new(8, 6, 1),
		Color3.fromRGB(120, 80, 50)
	)
	self.Door.CanCollide = false -- a marker where the queue forms; people walk through it
	local board = World.part(
		"ForecastBoard",
		World.v(L.ForecastBoard),
		Vector3.new(14, 9, 1),
		Color3.fromRGB(30, 60, 40)
	)
	self.Board = board
	self.BoardRows = {} :: { Configuration }
	self:RefreshTables()
	self.Arrange.Changed:Connect(function()
		self:RefreshTables()
	end)
end

--- Tables stand where ArrangeService has them; locked ones are hidden.
function CustomerService:RefreshTables()
	for _, t in self.Tables do
		local cf = self.Arrange:CFrameOf(t.id)
		t.open = cf ~= nil
		if cf then
			t.part.CFrame = cf * CFrame.new(0, TABLE_BOX.Y / 2, 0)
			t.model:PivotTo(cf)
			for s, stool in t.stools do
				local seat = self:_seat(t.part, s)
				stool.CFrame = CFrame.new(
					seat.Position + Vector3.new(0, Look.SeatHeight - Look.StoolSize.Y / 2, 0)
				)
			end
		end
		t.model.Parent = if t.open then World.root() else nil
		t.part.CanCollide, t.part.CanQuery = t.open, t.open
		if not t.open then
			t.prompt.Enabled = false
		end
		for _, s in t.stools do
			s.Transparency = if t.open then 0 else 1
		end
	end
end

-- forecast (morning) ------------------------------------------------------------

function CustomerService:MakeForecast()
	local run = self.Run.Run
	local day = run.day
	self.Players = math.max(1, #Players:GetPlayers())
	local rng = World.rng()
	local menu = Recipes.menu(run.known, run.owned, C.Recipes)
	local count = Forecast.groupCount(day, self.Players, C.Customers, C.Endless, C.Run.DaysPerRun)
	count = math.max(1, math.floor(count * self.Run:CardMul("CustomerMul") + 0.5))
	local maxSize = Forecast.maxGroupSize(day, C.Customers.GroupSizeMaxByDay)
	local groups =
		Forecast.groups(count, maxSize, self.Run:CardSum("GroupSizeBonus"), menu, rng) :: any
	if day == C.Critic.Day then
		local best, bestPrice = menu[1], -1
		for _, dish in menu do
			if C.Recipes[dish].Price > bestPrice then
				best, bestPrice = dish, C.Recipes[dish].Price
			end
		end
		table.insert(groups, rng(1, #groups + 1), { size = 1, orders = { best }, critic = true })
	end
	self.Tonight = groups
	local board = Forecast.board(groups, C.Customers.ForecastVariancePerDish, rng)
	local lines = {
		`พยากรณ์คืนนี้ (วันที่ {day})`,
		`ลูกค้า {#groups} กลุ่ม ({Forecast.customers(groups)} คน)`,
	}
	for _, dish in menu do
		table.insert(lines, `{Names[dish]}: ~{board[dish] or 0} จาน`)
	end
	if day == C.Critic.Day then
		table.insert(lines, "นักวิจารณ์จะมาคืนนี้!")
	end
	local text = table.concat(lines, "\n")
	-- the board shows pictures and counts only (GDD 4): guests, then each dish tonight, then the critic
	for _, r in self.BoardRows do
		r:Destroy()
	end
	local rows = { { "Guest", #groups } }
	for _, dish in menu do
		table.insert(rows, { dish, board[dish] or 0 })
	end
	if day == C.Critic.Day then
		table.insert(rows, { "Critic", 1 })
	end
	self.BoardRows = {}
	for i, r in rows do
		local slot = self.Board.Size.X / #rows
		local studs = math.min(
			Look.BoardCardStuds,
			slot * Look.BoardCardGap * Icons.Tag.Studs.Y / Icons.Tag.Studs.X
		)
		local h = World.label(self.Board, -studs / 2)
		h:SetAttribute("Studs", studs)
		h:SetAttribute("Side", (i - (#rows + 1) / 2) * slot)
		World.setLabel(h, nil, r[1], r[2])
		table.insert(self.BoardRows, h)
	end
	self.Run.State:SetAttribute("Forecast", text)
	self.Run:StartDay(Forecast.customers(groups))
	print(`[Customers] forecast day {day}: {#groups} groups, quota {self.Run.Run.quota}`)
end

-- service (evening) -------------------------------------------------------------

function CustomerService:_patienceFor(stage: Stage, critic: boolean): number
	local p =
		Forecast.patience(self.Players, self.Run.Run.day, C.Customers, C.Endless, C.Run.DaysPerRun)
	p *= self.Run:CardMul("PatienceMul")
	if critic then
		p *= C.Critic.PatienceMul
	end
	if stage == "WaitTable" then
		p += C.UpgradeEffects.DoorBellSecondsPerTier * self.Run:Tier("DoorBell")
	end
	return p
end

function CustomerService:_setStage(g: Group, stage: Stage)
	g.stage = stage
	g.patienceMax = self:_patienceFor(stage, g.critic)
	g.patience = g.patienceMax
end

function CustomerService:_spawn(spec: any, index: number)
	local g: Group = {
		size = spec.size,
		orders = table.clone(spec.orders),
		critic = spec.critic == true,
		infinite = index <= self.Run:CardSum("InfinitePatienceGroups"),
		bill = 0,
		eatUntil = 0,
	} :: any
	self:_setStage(g, "WaitTable")
	-- each guest is an invisible anchor at the guest's feet; CustomerController draws, walks and animates the
	-- model (attribute Kind) towards it, so the server only decides where guests are and how they feel
	local model = Instance.new("Model")
	model.Name = "CustomerGroup"
	g.guests = {}
	for i = 1, g.size do
		local a = World.part(`Guest{i}`, Vector3.zero, Vector3.one, Color3.new(), model)
		a.Transparency = 1
		a.CanCollide, a.CanQuery, a.CanTouch = false, false, false
		a:SetAttribute("Kind", Look.Kinds[math.random(#Look.Kinds)])
		a:SetAttribute("Mood", "Happy")
		CollectionService:AddTag(a, "Customer")
		table.insert(g.guests, a)
	end
	model.PrimaryPart = g.guests[1]
	g.model = model
	g.label = World.label(g.guests[1], Look.LabelHeight)
	-- the player greets the group at the door; it then follows them until they pick a table
	local head = Instance.new("Attachment")
	head.Position = Vector3.new(0, Look.PromptHeight, 0)
	head.Parent = g.guests[1]
	local greet = World.prompt(g.guests[1], "Seat", "Guest", function(p)
		self:_greet(p, g)
	end)
	greet.Parent = head
	g.greet = greet
	table.insert(self.Active, g)
	self:_place(g)
	model.Parent = World.root()
end

--- Feet CFrame of seat `s` at a table: one per side, facing the centre; guests past 4 stand in an outer ring.
function CustomerService:_seat(part: BasePart, s: number): CFrame
	local c = part.Position - Vector3.new(0, part.Size.Y / 2, 0)
	local a = (s - 1) * math.pi / 2 + (if s > 4 then math.pi / 4 else 0)
	local r = Look.SeatRadius * (if s > 4 then 1.6 else 1)
	local pos = c + Vector3.new(math.sin(a), 0, math.cos(a)) * r
	return CFrame.lookAt(pos, Vector3.new(c.X, pos.Y, c.Z))
end

function CustomerService:_doorFloor(): Vector3
	local d = World.v(L.CustomerDoor)
	return Vector3.new(d.X, 0, d.Z)
end

function CustomerService:_place(g: Group)
	if g.leader then
		return -- following: _follow moves them
	end
	local q = 0
	for _, o in self.Active do
		if not o.tableIndex and not o.leader then
			q += 1
		end
		if o == g then
			break
		end
	end
	for i, a in g.guests do
		if g.tableIndex then
			a.CFrame = self:_seat(self.Tables[g.tableIndex].part, i)
			a:SetAttribute("Table", g.tableIndex)
			a:SetAttribute("Seated", i <= 4)
		else
			-- queue outside the door, one row per group, facing in
			local x = (i - 1 - (g.size - 1) / 2) * Look.QueueSpacing
			local pos = self:_doorFloor() + Vector3.new(x, 0, 4 + (q - 1) * Look.QueueSpacing)
			a.CFrame = CFrame.lookAt(pos, pos - Vector3.zAxis)
		end
	end
end

function CustomerService:_leave(g: Group, mood: string?)
	local i = table.find(self.Active, g)
	if i then
		table.remove(self.Active, i)
	end
	if g.tableIndex then
		self.Tables[g.tableIndex].group = nil
	end
	if g.label then
		g.label:Destroy()
	end
	if g.greet then
		g.greet.Enabled = false
	end
	g.leader = nil
	-- walk out through the door, then go
	for k, a in g.guests do
		local pos = self:_doorFloor() + Vector3.new((k - 1) * Look.QueueSpacing, 0, 6)
		a.CFrame = CFrame.lookAt(pos, pos + Vector3.zAxis)
		a:SetAttribute("Seated", false)
		a:SetAttribute("Leaving", true)
		a:SetAttribute("Mood", mood or "Happy")
	end
	local model = g.model
	if model then
		task.delay(Look.LeaveSeconds, function()
			model:Destroy()
		end)
	end
	for _, other in self.Active do
		if not other.tableIndex then
			self:_place(other)
		end
	end
end

function CustomerService:_walkout(g: Group)
	local run = self.Run.Run
	run.walkouts += 1
	self.Run:AddStars(if g.critic then C.Stars.CriticMissed else C.Stars.Walkout, "walkout")
	print(`[Customers] a group of {g.size} walked out at {g.stage}`)
	self:_leave(g, "Angry")
end

function CustomerService:_pay(g: Group)
	local mul = C.RewardMultiplier[math.clamp(self.Players, 1, #C.RewardMultiplier)]
	mul *= self.Run:CardMul("MoneyMul") * self.Run:CardMul("HotDishMoneyMul")
	self.Run:Earn(math.floor(g.bill * mul + 0.5))
	if g.critic then
		self.Run.Run.criticServed = true
		self.Run:AddStars(C.Stars.CriticServed, "critic served")
	end
	self:_leave(g)
end

function CustomerService:_ledBy(p: Player): Group?
	for _, g in self.Active do
		if g.leader == p then
			return g
		end
	end
	return nil
end

function CustomerService:_greet(p: Player, g: Group)
	if g.stage ~= "WaitTable" or g.leader or g.tableIndex or not table.find(self.Active, g) then
		return
	end
	if self:_ledBy(p) then
		World.toast(p, "No", "Guest")
		return
	end
	g.leader = p;
	(g.greet :: ProximityPrompt).Enabled = false
	World.toast(p, "Seat", "Table")
	self:_follow(g)
	for _, o in self.Active do -- the queue closes up behind them
		if not o.tableIndex then
			self:_place(o)
		end
	end
end

--- Line the led group up behind its leader; back to the queue if the leader is gone.
function CustomerService:_follow(g: Group)
	local p = g.leader :: Player
	local hrp = p.Parent and World.rootPart(p)
	if not hrp then
		g.leader = nil;
		(g.greet :: ProximityPrompt).Enabled = true
		self:_place(g)
		return
	end
	local back = Vector3.new(-hrp.CFrame.LookVector.X, 0, -hrp.CFrame.LookVector.Z)
	back = if back.Magnitude > 1e-3 then back.Unit else Vector3.zAxis
	local side = Vector3.new(-back.Z, 0, back.X)
	-- the leader's feet, so followers stand on the shop deck, not at sand level under it
	local hum = (p.Character :: Model):FindFirstChildOfClass("Humanoid")
	local feetY = hrp.Position.Y - hrp.Size.Y / 2 - (if hum then hum.HipHeight else 0)
	local base = Vector3.new(hrp.Position.X, feetY, hrp.Position.Z)
	for i, a in g.guests do
		local row, col = (i - 1) // 2, (i - 1) % 2
		local pos = base
			+ back * (Look.FollowGap + row * Look.QueueSpacing)
			+ side * ((col - 0.5) * Look.QueueSpacing * (if g.size == 1 then 0 else 1))
		if (a.Position - pos).Magnitude > Look.FollowStep then -- no replication for small shuffles
			a.CFrame = CFrame.lookAt(pos, base)
		end
	end
end

function CustomerService:_seatAt(p: Player, i: number, t: Table)
	local g = self:_ledBy(p)
	if not g then
		World.toast(p, "Wait", "Guest")
		return
	end
	if not t.open or t.group then
		return
	end
	t.group = g
	g.tableIndex = i
	g.leader = nil
	self:_setStage(g, "WaitOrder")
	self:_place(g)
	self:_refreshLabel(g)
end

function CustomerService:_useTable(p: Player, t: Table)
	local g = t.group
	if not g then
		self:_seatAt(p, table.find(self.Tables, t) :: number, t)
		return
	end
	if g.stage == "WaitOrder" then
		self:_setStage(g, "WaitFood")
	elseif g.stage == "WaitFood" then
		local left = g.patience / g.patienceMax
		local dish, wanted = self.Kitchen:TakePlateFor(p, g.orders)
		if not dish then
			World.toast(p, "No", "Tray")
			return
		end
		if not wanted then
			self.Run:AddStars(C.Stars.WrongDish, "wrong dish")
			World.toast(p, "No", dish)
			return
		end
		table.remove(g.orders, table.find(g.orders, dish) :: number)
		local price = C.Recipes[dish].Price
		g.bill += price + Forecast.tip(price, left, C.Customers.MaxTipFraction) * self.Run:CardMul(
			"TipMul"
		)
		self.Run.Run.served += 1
		local reviewer = self.Run:CardSum("FastServeStars")
		if reviewer ~= 0 then
			if left >= C.Tuning.FastServePatienceFraction then
				self.Run:AddStars(reviewer, "fast serve")
			else
				self.Run:AddStars(self.Run:CardSum("SlowServeStars"), "slow serve")
			end
		end
		self.Run:Publish()
		if #g.orders == 0 then
			g.stage = "Eating"
			g.eatUntil = os.clock() + C.Tuning.EatSeconds
		end
	end
	self:_refreshLabel(g)
end

function CustomerService:_refreshLabel(g: Group)
	local label = g.label :: Configuration
	local frac = g.patience / g.patienceMax
	-- mood shows as text colour (green, yellow, red) and as the guests' face and clip (regulars stay happy)
	local m = if g.infinite
			or g.stage == "Eating"
			or frac > Look.MoodHappy
		then 1
		elseif frac > Look.MoodBored then 2
		else 3
	local mood = if g.stage == "Eating" then "Eat" else ({ "Happy", "Bored", "Angry" })[m]
	for _, a in g.guests do
		a:SetAttribute("Mood", mood)
	end
	-- what the group wants as a picture, patience as a coloured bar under it (GDD 4: no words)
	local act, item, num = nil, nil, nil
	if g.stage == "WaitTable" then
		act, item = if g.leader then "Seat" else "Wait", "Guest"
	elseif g.stage == "WaitOrder" then
		act = "Order"
	elseif g.stage == "WaitFood" then
		item, num = g.orders[1], if #g.orders > 1 then #g.orders else nil
	end
	if g.critic and item == nil then
		item = "Critic"
	end
	World.setLabel(label, act, item, num)
	label:SetAttribute("Bar", if g.stage == "Eating" then nil else frac)
	label:SetAttribute("BarColor", MOOD_COLORS[m])
	if g.tableIndex then
		local t = self.Tables[g.tableIndex]
		t.prompt.Enabled = g.stage == "WaitOrder" or g.stage == "WaitFood"
		World.setPrompt(t.prompt, if g.stage == "WaitOrder" then "Order" else "Put", "Table")
	end
end

function CustomerService:_tick(dt: number)
	local leading = false
	for _, g in self.Active do
		if g.leader then
			self:_follow(g)
			leading = leading or g.leader ~= nil
		end
	end
	for _, g in table.clone(self.Active) do
		if g.stage == "Eating" then
			if os.clock() >= g.eatUntil then
				self:_pay(g)
				continue
			end
		elseif not g.infinite then
			g.patience -= dt
			if g.patience <= 0 then
				self:_walkout(g)
				continue
			end
		end
		self:_refreshLabel(g)
	end
	-- an empty open table offers a seat while someone is leading a group (the callback checks who)
	for _, t in self.Tables do
		if t.group == nil then
			t.prompt.Enabled = leading and t.open
			World.setPrompt(t.prompt, "Seat", "Table")
		end
	end
end

--- Runs the evening. Yields until every group has arrived and left.
--- `shouldStop()` lets the day cycle end it early (debug skip).
function CustomerService:RunService(serviceSeconds: number, shouldStop: () -> boolean)
	local specs = self.Tonight
	local window = serviceSeconds * C.Tuning.ServiceSpawnFraction
	local gap = if #specs > 1 then window / (#specs - 1) else 0
	local start = os.clock()
	local nextIndex = 1
	while true do
		local dt = task.wait(C.Tuning.TickSeconds)
		local elapsed = os.clock() - start
		while nextIndex <= #specs and elapsed >= (nextIndex - 1) * gap do
			self:_spawn(specs[nextIndex], nextIndex)
			nextIndex += 1
		end
		self:_tick(dt)
		if shouldStop() or (nextIndex > #specs and #self.Active == 0) then
			break
		end
	end
	for _, g in table.clone(self.Active) do
		self:_leave(g)
	end
end

return CustomerService
