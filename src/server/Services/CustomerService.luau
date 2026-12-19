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
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Forecast = require(ReplicatedStorage.Shared.Core.Forecast)
local Economy = require(ReplicatedStorage.Shared.Core.Economy)
local Huddle = require(ReplicatedStorage.Shared.Core.Huddle)
local Plates = require(ReplicatedStorage.Shared.Core.Plates)
local Recipes = require(ReplicatedStorage.Shared.Core.Recipes)
local Tickets = require(ReplicatedStorage.Shared.Core.Tickets)
local Wok = require(ReplicatedStorage.Shared.Core.Wok)
local Net = require(ReplicatedStorage.Shared.Net)
local World = require(script.Parent.Parent.Lib.World)

local CustomerService = Knit.CreateService({ Name = "CustomerService" })

type Stage = "WaitTable" | "Browse" | "WaitOrder" | "WaitFood" | "Eating"
type Group = {
	size: number,
	orders: { string },
	stage: Stage,
	patience: number,
	patienceMax: number,
	eatUntil: number,
	browseUntil: number, -- os.clock() when a seated group has chosen and asks to order (stage Browse)
	seatedBy: Player?, -- the player who sat them down (their screen reports when everyone is on a stool)
	bill: number,
	tableIndex: number?,
	leader: Player?, -- the player walking this group to a table (stage WaitTable)
	leadUntil: number, -- os.clock() when a led group gives up and walks out (C.Customers.LeadSeconds)
	trail: { Vector3 }, -- the leader's footsteps, newest first; the group walks single file along it
	wants: { { string } }, -- guest index -> what that guest ordered and has not been served yet
	dishLabels: { [string]: Configuration }, -- each guest's own menu pictures while waiting for food, by "guest:nth"
	ticket: Configuration?, -- the table's order ticket in the kitchen (prompt 33), from ordering until all served
	ticketDishes: { string },
	food: { Model }, -- what has been served, standing on the table; each is one plate
	greet: ProximityPrompt?,
	model: Model?,
	guests: { BasePart },
	label: Configuration?,
	seed: number, -- fixes the group's loose huddle in the queue (Core.Huddle)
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
	dirty: { Model }, -- plates the last group left: nobody sits here until they are taken (GDD 6)
	stools: { Part },
	stoolModels: { Model }, -- the look of each stool, parented under its box while the table is open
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
	self._tickets = 0 -- order count tonight: a ticket's place in the kitchen queue
	-- kitchen order tickets (prompt 33): one Configuration per ordered table, drawn by TicketController
	self.TicketFolder = Instance.new("Folder")
	self.TicketFolder.Name = "OrderTickets"
	self.TicketFolder.Parent = ReplicatedStorage
	self._arrived = Net.server("GuestArrived") -- bell + lucky cat on every client (GreetController)
	-- the seater's CustomerController: every guest of table i is down on its stool, menu time starts now
	Net.server("GuestsSat").OnServerEvent:Connect(function(p: Player, i: unknown)
		local t = if typeof(i) == "number" then self.Tables[i] else nil
		local g = t and t.group
		if g and g.stage == "Browse" and g.seatedBy == p then
			g.browseUntil = math.min(g.browseUntil, os.clock() + C.Customers.Browse.Seconds)
		end
	end)
end

function CustomerService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	if game:GetService("RunService"):IsStudio() then
		-- Studio-only test hook (in-game captures through the Studio MCP, whose scripts cannot reach Knit):
		-- ServerStorage.DevCustomers:Invoke(size, patienceFraction, orders, wants?) spawns a waiting group
		local dev = Instance.new("BindableFunction")
		dev.Name = "DevCustomers"
		dev.OnInvoke = function(size: number, frac: number, orders: { string }, wants: any)
			self:_spawn({ size = size, orders = orders, wants = wants }, math.huge)
			local g = self.Active[#self.Active]
			g.patience = g.patienceMax * frac
			self:_refreshLabel(g)
			-- outside the evening nothing ticks: run the same tick so patience, following and the lead limit work
			if not self._devTicking then
				self._devTicking = true
				task.spawn(function()
					while #self.Active > 0 do
						local dt = task.wait(C.Tuning.TickSeconds)
						if not self._serving then
							self:_tick(dt)
						end
					end
					self._devTicking = false
				end)
			end
			return #self.Active
		end
		dev.Parent = game:GetService("ServerStorage")
		-- ServerStorage.DevSeat:Invoke(tableIndex): the first player greets the newest waiting group and seats it there
		local seat = Instance.new("BindableFunction")
		seat.Name = "DevSeat"
		seat.OnInvoke = function(i: number)
			local p = Players:GetPlayers()[1]
			local g = self.Active[#self.Active]
			if not (p and g and self.Tables[i]) then
				return false
			end
			self:_greet(p, g)
			self:_seatAt(p, i, self.Tables[i])
			return g.tableIndex == i
		end
		seat.Parent = game:GetService("ServerStorage")
		-- ServerStorage.DevUseTable:Invoke(tableIndex, dish?, lost?): the first player presses E at that table (take the
		-- order, or serve); with dish, a cooked plate of it goes into their hands first (MCP key presses do not reach
		-- prompts); tableIndex 0 only hands over the plate
		local use = Instance.new("BindableFunction")
		use.Name = "DevUseTable"
		use.OnInvoke = function(i: number, dish: string?, lost: number?)
			local p = Players:GetPlayers()[1]
			if not (p and (i == 0 or self.Tables[i])) then
				return false
			end
			if dish then
				table.insert(self.Kitchen:Plates_(p), { dish = dish, lost = lost or 0 })
			end
			if i ~= 0 then
				self:_useTable(p, self.Tables[i])
			end
			return true
		end
		use.Parent = game:GetService("ServerStorage")
	end
	self.Kitchen = Knit.GetService("KitchenService")
	self.Arrange = Knit.GetService("ArrangeService")
	local tableData = require(Models.ShopTableData) :: any
	local stoolData = require(Models.StoolData) :: any
	for i = 1, MAX_TABLES do
		local id = `Table{i}`
		local part = World.part(id, Vector3.zero, TABLE_BOX, Color3.fromRGB(190, 140, 90))
		part.Transparency = 1 -- the ShopTable model is the look
		part:SetAttribute("ArrangeId", id)
		CollectionService:AddTag(part, "Arrangeable")
		CollectionService:AddTag(part, "DiningTable") -- TableCueController: free tables glow for the leader, then get set
		local model = ModelBuild(tableData, CFrame.new(), "ShopTable") :: Model
		model:ScaleTo(L.Shop.TableScale)
		model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
		model:SetAttribute("Kind", "ShopTable")
		model:SetAttribute("Clip", "Flutter")
		model:SetAttribute("ArrangeId", id) -- the arrange preview copies everything with this id
		CollectionService:AddTag(model, "Animated")
		-- the prompt part is invisible: the client glows the table model instead (PromptController "Drawn")
		local drawn = Instance.new("ObjectValue")
		drawn.Name = "Drawn"
		drawn.Value = model
		drawn.Parent = part
		local t: Table = {
			id = id,
			part = part,
			model = model,
			open = false,
			dirty = {},
			stools = {},
			stoolModels = {},
		} :: any
		for s = 1, 4 do
			local stool = World.part(
				`Table{i}Stool{s}`,
				Vector3.zero,
				Look.StoolSize,
				Color3.fromRGB(230, 70, 60)
			)
			stool.CanCollide = false
			stool.Transparency = 1 -- the box is the seat spot; the red plastic stool (prompt 34, user chose A) is the look
			stool:SetAttribute("ArrangeId", id)
			-- feet on the floor under the box: TableCueController moves box and model together
			local m =
				ModelBuild(stoolData, CFrame.new(0, -Look.StoolSize.Y / 2, 0), "Stool") :: Model
			table.insert(t.stoolModels, m)
			table.insert(t.stools, stool)
		end
		-- no paper tag on the table (user 2026-12-13 "ลบป้ายโต๊ะด้วย"): the table just glows when it can be used
		part:SetAttribute("NoTag", true)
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
	-- an invisible marker where the queue forms (user 2026-12-13 "ลบประตูออกไปก่อน")
	self.Door.CanCollide, self.Door.CanQuery, self.Door.Transparency = false, false, 1
	local board = World.part(
		"ForecastBoard",
		World.v(L.ForecastBoard),
		World.v(L.ForecastBoardSize),
		Icons.Sign.ChalkBlack
	)
	board.CFrame *= CFrame.Angles(0, -math.pi / 2, 0) -- its face (-Z) to the kitchen
	World.chalkboard(board, Icons.Sign.ChalkBlack) -- GDD 4: tonight's menu on a black chalkboard in the kitchen
	World.menuDress(board)
	self.Board = board
	self.BoardRows = {} :: { Configuration }
	self:RefreshTables()
	self.Arrange.Changed:Connect(function()
		self:RefreshTables()
	end)
end

--- Who can see what: each table part says whether it is free (open, nobody at it), and each player whether they are
--- walking a group and how big it is. TableCueController reads these for the free-table cue (night-greet step 5).
function CustomerService:_markTables()
	for _, t in self.Tables do
		t.part:SetAttribute("Free", t.open and t.group == nil and #t.dirty == 0)
	end
	for _, p in Players:GetPlayers() do
		local g = self:_ledBy(p)
		p:SetAttribute("Leading", if g then g.size else nil)
	end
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
				t.stoolModels[s]:PivotTo(stool.CFrame * CFrame.new(0, -Look.StoolSize.Y / 2, 0))
			end
		end
		t.model.Parent = if t.open then World.root() else nil
		t.part.CanCollide, t.part.CanQuery = t.open, t.open
		if not t.open then
			t.prompt.Enabled = false
		end
		for s, m in t.stoolModels do
			m.Parent = if t.open then t.stools[s] else nil
		end
	end
	self:_markTables()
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
	local groups = Forecast.groups(
		count,
		maxSize,
		self.Run:CardSum("GroupSizeBonus"),
		menu,
		C.Recipes,
		rng
	) :: any
	for _, g in groups do
		Plates.fit(g, self.Kitchen:PlateTotal(), C.Recipes)
	end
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
	for _, r in self.BoardRows do
		r:Destroy()
	end
	-- tonight's menu only: no counts, no guests (user 2026-12-11: numbers on the board looked messy)
	self.BoardRows = {}
	for i, dish in menu do
		local h = World.chalkRow(self.Board, i, #menu)
		World.setLabel(h, nil, dish)
		table.insert(self.BoardRows, h)
	end
	self.Run.State:SetAttribute("Forecast", text)
	self.Run:StartDay()
	print(`[Customers] forecast day {day}: {#groups} groups`)
end

-- service (evening) -------------------------------------------------------------

function CustomerService:_patienceFor(stage: Stage, critic: boolean, orders: { string }): number
	local p = Forecast.patience(
		self.Run.Run.day,
		C.Customers,
		C.Endless,
		C.Run.DaysPerRun,
		if stage == "WaitFood" then orders else nil,
		C.Recipes
	)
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
	g.patienceMax = self:_patienceFor(stage, g.critic, g.orders)
	g.patience = g.patienceMax
end

function CustomerService:_spawn(spec: any, index: number)
	local wants = {}
	for i, dish in spec.orders do -- the critic and the test hook order one dish each
		wants[i] = { dish }
	end
	for i, list in spec.wants or {} do
		wants[i] = table.clone(list)
	end
	local g: Group = {
		size = spec.size,
		orders = table.clone(spec.orders),
		wants = wants, -- guest i still waits for wants[i]: a dish, perhaps with rice (Forecast)
		dishLabels = {},
		food = {},
		critic = spec.critic == true,
		infinite = index <= self.Run:CardSum("InfinitePatienceGroups"),
		leadUntil = 0,
		trail = {},
		bill = 0,
		eatUntil = 0,
		browseUntil = 0,
		seed = math.random(1, 2 ^ 30),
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
	-- no paper tag on the greet prompt (user 2026-12-13 "ลบป้ายรูปภาพไป"): the lead guest just glows
	g.guests[1]:SetAttribute("NoTag", true)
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
	self._arrived:FireAllClients()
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

-- each guest's model kind, for Core.Huddle's reaches
local function kindsOf(o: Group): { string }
	local kinds = {}
	for k, a in o.guests do
		kinds[k] = a:GetAttribute("Kind") :: string
	end
	return kinds
end

function CustomerService:_place(g: Group)
	if g.leader then
		return -- following: _follow moves them
	end
	-- studs from the door to this group's centre: each waiting group stands its own depth behind the one ahead,
	-- reaches included, so no two groups' guests touch (user 2026-12-13 "texture ซ้อน")
	local along, prevRear = Look.QueueStart, nil :: number?
	for _, o in self.Active do
		if not o.tableIndex and not o.leader then
			local kinds = kindsOf(o)
			local front, rear = Huddle.depth(
				Huddle.spots(o.size, o.seed, Look.Huddle :: any, kinds),
				kinds,
				Look.Huddle :: any
			)
			if prevRear then
				along += prevRear + Look.QueueGroupClear + front
			end
			prevRear = rear
		end
		if o == g then
			break
		end
	end
	local spots = Huddle.spots(g.size, g.seed, Look.Huddle :: any, kindsOf(g))
	for i, a in g.guests do
		if g.tableIndex then
			a.CFrame = self:_seat(self.Tables[g.tableIndex].part, i)
			a:SetAttribute("Table", g.tableIndex)
			a:SetAttribute("Seated", i <= 4)
		else
			-- queue straight out from the steps, one loose huddle per group (Core.Huddle), guests turned
			-- part-way toward their friends; the front group has waited longest
			local spot = spots[i]
			local fwd, side = -Vector3.zAxis, Vector3.xAxis -- toward the door, across the queue
			local centre = self:_doorFloor() + Vector3.new(0, 0, along)
			local pos = centre + side * spot.side + fwd * spot.fwd
			a.CFrame =
				CFrame.lookAt(pos, pos + fwd * math.cos(spot.yaw) + side * math.sin(spot.yaw))
		end
	end
end

function CustomerService:_leave(g: Group, mood: string?)
	local i = table.find(self.Active, g)
	if i then
		table.remove(self.Active, i)
	end
	for _, m in g.food do -- each dish leaves its plate where it stood
		local dish = Plates.dirty(m:GetAttribute("Dish") :: string)
		local left = self.Kitchen:DishModel(dish) :: Model
		left:SetAttribute("Dish", dish)
		left:ScaleTo(Look.TableFood.DirtyScale)
		left:PivotTo(m:GetPivot())
		left.Parent = World.root()
		table.insert(self.Tables[g.tableIndex :: number].dirty, left)
		m:Destroy()
	end
	table.clear(g.food)
	if g.tableIndex then
		self.Tables[g.tableIndex].group = nil
	end
	if g.label then
		g.label:Destroy()
	end
	if g.ticket then
		g.ticket:Destroy()
		g.ticket = nil
	end
	for _, d in g.dishLabels do
		d:Destroy()
	end
	table.clear(g.dishLabels)
	if g.greet then
		g.greet.Enabled = false
	end
	g.leader = nil
	-- walk off to the side of the queue, then go: from the line along their own row, from the shop along the row just
	-- past the steps (CustomerLook.Exit), so nobody walks through a waiting group
	local door = self:_doorFloor()
	local away = Vector3.new(math.sign(Look.Exit.Side), 0, 0)
	local row = door.Z + Look.Exit.Out
	-- guests in the line slide off together: the whole huddle moves sideways until its outermost guest stands at
	-- Exit.Side, so every two keep the distance they stood apart and never cross on the way
	local edge = nil :: number?
	for _, a in g.guests do
		if a.Position.Z >= row then
			local x = a.Position.X * away.X
			edge = if edge then math.max(edge, x) else x
		end
	end
	local slide = if edge
		then math.max((door.X + Look.Exit.Side) * away.X - edge, Look.Exit.MinWalk)
		else 0
	for k, a in g.guests do
		local fromShop = a.Position.Z < row
		local pos = if fromShop
			then Vector3.new(door.X + Look.Exit.Side + away.X * (k - 1) * Look.Exit.Spread, 0, row)
			else Vector3.new(a.Position.X + away.X * slide, 0, a.Position.Z)
		-- Leaving before the move: the client takes the slide from the spot it was walking to (see replan)
		a:SetAttribute("Seated", false)
		a:SetAttribute("Leaving", true)
		a:SetAttribute("Mood", mood or "Happy")
		a.CFrame = CFrame.lookAt(pos, pos + away)
	end
	local model = g.model
	if model then
		task.delay(Look.LeaveSeconds, function()
			model:Destroy()
		end)
	end
	if not self._holdPlace then
		self:_placeLine()
	end
	self:_offerTables()
end

--- Plates on tables: under food, or left behind (KitchenService counts them).
function CustomerService:PlatesOut(): number
	local n = 0
	for _, g in self.Active do
		n += #g.food
	end
	for _, t in self.Tables do
		n += #t.dirty
	end
	return n
end

--- The last `n` of the plates left on a table, taken off it.
function CustomerService:_clear(t: Table, n: number)
	for _ = 1, n do
		(table.remove(t.dirty) :: Model):Destroy()
	end
end

--- The day is over: nothing stays on the tables.
function CustomerService:ClearDirty()
	for _, t in self.Tables do
		self:_clear(t, #t.dirty)
	end
	self:_offerTables()
end

--- A table nobody sits at: its dirty plates to take, or, empty, a seat while someone is leading a group (the callback
--- checks who).
function CustomerService:_offerTables()
	local leading = false
	for _, g in self.Active do
		leading = leading or g.leader ~= nil
	end
	for _, t in self.Tables do
		if t.group == nil then
			local dirty = #t.dirty > 0
			t.prompt.Enabled = t.open and (dirty or leading)
			World.setPrompt(t.prompt, if dirty then "Take" else "Seat", "Table")
		end
	end
	self:_markTables()
end

function CustomerService:_placeLine()
	for _, other in self.Active do
		if not other.tableIndex then
			self:_place(other)
		end
	end
end

function CustomerService:_walkout(g: Group)
	self.Run:Walkout()
	print(`[Customers] a group of {g.size} walked out at {g.stage}`)
	self:_leave(g, "Angry")
end

function CustomerService:_pay(g: Group)
	local mul = C.RewardMultiplier[math.clamp(self.Players, 1, #C.RewardMultiplier)]
	mul *= self.Run:CardMul("MoneyMul") * self.Run:CardMul("HotDishMoneyMul")
	self.Run:Earn(math.floor(g.bill * mul + 0.5))
	if g.critic then
		self.Run.Run.criticServed = true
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
	g.leader = p
	-- a time limit on walking them round (user 2026-12-13 "ระวังแบบพวกพาลูกค้าเดินไปมั่วๆทำให้มีเวลาจำกัด")
	g.leadUntil = os.clock() + C.Customers.LeadSeconds
	g.trail = {}
	-- each guest greets the player before following (night-greet step 4, CustomerController plays the wai by mood)
	local at = workspace:GetServerTimeNow()
	for _, a in g.guests do
		a:SetAttribute("GreetedBy", p.UserId)
		a:SetAttribute("GreetedAt", at)
	end
	(g.greet :: ProximityPrompt).Enabled = false
	World.toast(p, "Seat", "Table")
	self:_follow(g)
	self:_markTables()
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
	-- the leader's feet, so followers stand on the shop deck, not at sand level under it
	local hum = (p.Character :: Model):FindFirstChildOfClass("Humanoid")
	local feetY = hrp.Position.Y - hrp.Size.Y / 2 - (if hum then hum.HipHeight else 0)
	local base = Vector3.new(hrp.Position.X, feetY, hrp.Position.Z)
	local trail = g.trail
	local need = Look.FollowGap + g.size * Look.FollowSpacing + 2
	if #trail == 0 then
		-- start with a straight line from the player back toward the group, so nobody shares a spot
		local toward = g.guests[1].Position - base
		toward = Vector3.new(toward.X, 0, toward.Z)
		toward = if toward.Magnitude > 1e-3 then toward.Unit else Vector3.zAxis
		trail[1] = base + toward * need
	end
	if (base - trail[1]).Magnitude >= Look.TrailStep then
		table.insert(trail, 1, base)
	end
	-- the point `d` studs back along the trail from the player; past its end, straight on from the last segment
	local function along(d: number): (Vector3, Vector3)
		local from = base
		for _, q in trail do
			local seg = (q - from).Magnitude
			if seg > 1e-3 then
				if d <= seg then
					return from:Lerp(q, d / seg), from
				end
				d -= seg
			end
			from = q
		end
		local last = trail[#trail - 1] or base
		local dir = from - last
		dir = if dir.Magnitude > 1e-3 then dir.Unit else Vector3.zAxis
		return from + dir * d, from
	end
	-- drop footsteps nobody needs any more
	local total, prev = 0, base
	for i, q in trail do
		total += (q - prev).Magnitude
		prev = q
		if total > need + 4 and i < #trail then
			for _ = i + 1, #trail do
				table.remove(trail)
			end
			break
		end
	end
	-- every guest of the other groups (waiting, seated, led by someone else) keeps its ground too
	local placed: { { at: Vector3, reach: number } } = {}
	for _, o in self.Active do
		if o ~= g then
			for _, b in o.guests do
				table.insert(
					placed,
					{ at = b.Position, reach = Look.Huddle.Radius[b:GetAttribute("Kind")] or 0 }
				)
			end
		end
	end
	local back = 0 -- how far the guests ahead had to move back: the next one starts behind them
	for i, a in g.guests do
		local reach = Look.WalkRadius[a:GetAttribute("Kind")] or 0
		local d = Look.FollowGap + (i - 1) * Look.FollowSpacing + back
		local pos, ahead = along(d)
		local moved = 0
		while moved < Look.FollowClearMax do
			local clear = true
			for _, q in placed do
				local v = pos - q.at
				if Vector2.new(v.X, v.Z).Magnitude < reach + q.reach then
					clear = false
					break
				end
			end
			if clear then
				break
			end
			moved += Look.FollowClearStep
			pos, ahead = along(d + moved)
		end
		back += moved
		-- no replication for small shuffles, unless where they stand now is too close to someone placed already
		local stay = (a.Position - pos).Magnitude <= Look.FollowStep
		if stay then
			for _, q in placed do
				local v = a.Position - q.at
				if Vector2.new(v.X, v.Z).Magnitude < reach + q.reach then
					stay = false
					break
				end
			end
		end
		if not stay then
			local face = Vector3.new(ahead.X, pos.Y, ahead.Z)
			a.CFrame = if (face - pos).Magnitude > 1e-3
				then CFrame.lookAt(pos, face)
				else CFrame.new(pos) * a.CFrame.Rotation
		end
		table.insert(placed, { at = a.Position, reach = reach })
	end
end

function CustomerService:_seatAt(p: Player, i: number, t: Table)
	local g = self:_ledBy(p)
	if not g then
		World.toast(p, "Wait", "Guest")
		return
	end
	if not t.open or t.group or #t.dirty > 0 then
		return
	end
	-- the bar the group showed while following: the table's bar refills from it once everyone sits (night-greet
	-- step 6, option A chosen 2026-12-14)
	local from = self:_barOf(g)
	t.group = g
	g.tableIndex = i
	g.leader = nil
	-- at the table the group's card (ask for the menu, then the patience bar) sits over the middle of the table
	-- (user 2026-12-13 "icon มันขึ้นแค่คนเดียวให้มันขึ้นกลางโต๊ะ")
	if g.label then
		g.label:Destroy()
	end
	g.label = World.label(t.part, Look.TableLabelHeight)
	g.label:SetAttribute("BarFrom", from)
	g.label:SetAttribute(
		"BarFromColor",
		MOOD_COLORS[if from > Look.MoodHappy then 1 elseif from > Look.MoodBored then 2 else 3]
	)
	-- they sit, then look at the menu a while before asking to order (user 2026-12-14 "ให้นั่งไปสักแป๊บ
	-- เหมือนเลือกเมนูก่อนค่อยขออีกที"): the clock starts when the seater's screen says all are down on their stools
	-- (GuestsSat); MaxWait is the fallback if it never does
	self:_setStage(g, "Browse")
	g.seatedBy = p
	g.browseUntil = os.clock() + C.Customers.Browse.MaxWait
	self:_place(g)
	self:_refreshLabel(g)
	self:_markTables()
end

--- Guest k's dish onto the cloth in front of them, for everyone to see; it stays until the group leaves.
function CustomerService:_setDown(g: Group, t: Table, k: number, dish: string, dip: boolean?)
	local F = Look.TableFood
	local corner = F.Corner[k]
	local m: Model? = if corner then self.Kitchen:DishModel(dish) else nil
	if not m then
		return
	end
	if dip then
		self.Kitchen:AddDip(m)
	end
	m:ScaleTo(F.Scale[dish] or 1)
	local x = if C.Recipes[dish].Side then F.RiceX else F.X
	m:PivotTo(
		t.model:GetPivot()
			* CFrame.new(corner[1] * x, F.Y, corner[2] * F.Z)
			* CFrame.Angles(0, math.rad(F.Turn[dish] or 0), 0)
	)
	m:SetAttribute("Dish", dish)
	m:SetAttribute("Size", m:GetExtentsSize())
	CollectionService:AddTag(m, "TableFood") -- TableCueController takes the empty setting under it away
	m.Parent = World.root()
	table.insert(g.food, m)
end

function CustomerService:_useTable(p: Player, t: Table)
	local g = t.group
	if not g and #t.dirty > 0 then
		local list = {}
		for _, m in t.dirty do
			table.insert(list, m:GetAttribute("Dish"))
		end
		self:_clear(t, self.Kitchen:TakeDirty(p, list))
		self:_offerTables()
		return
	end
	if not g then
		self:_seatAt(p, table.find(self.Tables, t) :: number, t)
		return
	end
	if g.stage == "WaitOrder" then
		self:_setStage(g, "WaitFood")
		self._tickets += 1
		local tk = Instance.new("Configuration")
		tk.Name = `Ticket{self._tickets}`
		tk:SetAttribute("Seq", self._tickets)
		tk:SetAttribute("Table", g.tableIndex)
		g.ticketDishes = table.clone(g.orders)
		tk:SetAttribute("Dishes", table.concat(g.ticketDishes, ","))
		g.ticket = tk
		self:_refreshTickets()
		tk.Parent = self.TicketFolder
	elseif g.stage == "WaitFood" then
		local left = g.patience / g.patienceMax
		local dish, wanted, lost, dip = self.Kitchen:TakePlateFor(p, g.orders)
		if not dish then
			World.toast(p, "No", "Tray")
			return
		end
		if not wanted then
			g.patience -= g.patienceMax * C.Customers.WrongDish
			World.toast(p, "No", dish)
			return
		end
		table.remove(g.orders, table.find(g.orders, dish) :: number)
		for k, want in g.wants do
			local i = table.find(want, dish)
			if i then
				table.remove(want, i)
				self:_setDown(g, t, k, dish, dip)
				break
			end
		end
		-- food lost out of the wok (kitchen-steps ✅): paid less, and the guest may mind
		local price = Wok.pay(C.Recipes[dish].Price, lost) + if dip then C.Dip.Pay else 0
		if Wok.upset(lost, math.random()) then
			g.patience -= g.patienceMax * C.Customers.ShortPlate
			World.toast(p, "No", dish)
		end
		local D = C.Decor
		local luxury = Economy.luxury(self.Run.Run.owned, D.Items, D.TipPerPiece, D.TipMax) -- decorations (GDD 12)
		g.bill += price + Forecast.tip(price, left, C.Customers.MaxTipFraction) * self.Run:CardMul(
			"TipMul"
		) * (1 + luxury)
		if not C.Recipes[dish].Side then -- guests, not their rice
			self.Run.Run.served += 1
		end
		self.Run:Publish()
		if #g.orders == 0 then
			g.stage = "Eating"
			g.eatUntil = os.clock() + C.Tuning.EatSeconds
			if g.ticket then
				g.ticket:Destroy() -- all served: the ticket falls off the rope (TicketController)
				g.ticket = nil
			end
		end
	end
	self:_refreshLabel(g)
end

--- Each ticket's dish states and bar; cooked plates go to the oldest tickets first (Core.Tickets).
function CustomerService:_refreshTickets()
	local list = {}
	for _, g in self.Active do
		if g.ticket then
			table.insert(list, g)
		end
	end
	table.sort(list, function(a, b)
		return (a.ticket :: Configuration):GetAttribute("Seq")
			< (b.ticket :: Configuration):GetAttribute("Seq")
	end)
	local ready = self.Kitchen:ReadyDishes()
	for _, g in list do
		local t = g.ticket :: Configuration
		local frac = self:_barOf(g)
		t:SetAttribute("State", Tickets.state(g.ticketDishes, g.orders, ready))
		t:SetAttribute("Bar", frac)
		t:SetAttribute(
			"BarColor",
			MOOD_COLORS[if g.infinite or frac > Look.MoodHappy
				then 1
				elseif frac > Look.MoodBored then 2
				else 3]
		)
	end
end

--- The fraction the group's bar shows: patience, or while led whichever runs out first, patience or the lead time.
function CustomerService:_barOf(g: Group): number
	local frac = g.patience / g.patienceMax
	if g.leader and not g.infinite then
		frac = math.min(frac, math.max(0, g.leadUntil - os.clock()) / C.Customers.LeadSeconds)
	end
	return frac
end

function CustomerService:_refreshLabel(g: Group)
	local label = g.label :: Configuration
	local frac = self:_barOf(g)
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
	-- waiting in the queue: no picture, only the patience bar (user 2026-12-13 "เราไม่เอารูปด้านบนได้ไหมอะ ... ให้มันเป็นหลอดๆ")
	-- and none while following the player to a table either ("ลบป้ายรูปภาพไป")
	local queued = g.stage == "WaitTable"
	if g.stage == "WaitOrder" then
		act = "Order"
	end
	if g.critic and act == nil and g.stage ~= "WaitFood" then
		item = "Critic"
	end
	-- once they have ordered, each guest shows their own dish over their head ("พอบอกเมนูจะให้ขึ้นแบบเป็นรายบุคคล");
	-- the table keeps only the patience bar
	for k, a in g.guests do
		for n = 1, 2 do -- a dish, and the rice that goes with it on a card above
			local want = if g.stage == "WaitFood" and g.wants[k] then g.wants[k][n] else nil
			local key = `{k}:{n}`
			local d = g.dishLabels[key]
			if want and not d then
				d = World.label(a, Look.LabelHeight + (n - 1) * Look.LabelStack)
				g.dishLabels[key] = d
			elseif not want and d then
				d:Destroy()
				g.dishLabels[key] = nil
			end
			if want and d then
				World.setLabel(d, nil, want, nil)
			end
		end
	end
	World.setLabel(label, act, item, num)
	label:SetAttribute(
		"BarOnly",
		(queued or g.stage == "Browse" or g.stage == "WaitFood") and item == nil
	)
	label:SetAttribute("Bar", if g.stage == "Eating" then nil else frac)
	label:SetAttribute("BarColor", MOOD_COLORS[m])
	if g.tableIndex then
		local t = self.Tables[g.tableIndex]
		t.prompt.Enabled = g.stage == "WaitOrder" or g.stage == "WaitFood"
		World.setPrompt(t.prompt, if g.stage == "WaitOrder" then "Order" else "Put", "Table")
	end
end

function CustomerService:_tick(dt: number)
	for _, g in self.Active do
		if g.leader then
			self:_follow(g)
		end
	end
	-- groups that go this tick all go from where they stand: the line moves up once, after the last of them (moved
	-- up after each one, the next group to go was sent to the front first and walked out through everyone)
	self._holdPlace = true
	local gone = #self.Active
	for _, g in table.clone(self.Active) do
		if g.stage == "Eating" then
			if os.clock() >= g.eatUntil then
				self:_pay(g)
				continue
			end
		elseif g.stage == "Browse" then
			-- choosing from the menu costs no patience; done, they ask to order with a full bar
			if os.clock() >= g.browseUntil then
				self:_setStage(g, "WaitOrder")
			end
		elseif g.leader and not g.infinite and os.clock() >= g.leadUntil then
			self:_walkout(g) -- led round too long
			continue
		elseif not g.infinite then
			g.patience -= dt
			if g.patience <= 0 then
				self:_walkout(g)
				continue
			end
		end
		self:_refreshLabel(g)
	end
	self._holdPlace = false
	self:_refreshTickets()
	if #self.Active ~= gone then
		self:_placeLine()
	end
	self:_offerTables()
end

--- Runs the evening. Yields until every group has arrived and left.
--- `shouldStop()` lets the day cycle end it early (debug skip).
function CustomerService:RunService(serviceSeconds: number, shouldStop: () -> boolean)
	local specs = self.Tonight
	local window = serviceSeconds * C.Tuning.ServiceSpawnFraction
	local gap = if #specs > 1 then window / (#specs - 1) else 0
	local start = os.clock()
	local nextIndex = 1
	self._serving = true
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
	self._serving = false
	for _, g in table.clone(self.Active) do
		self:_leave(g)
	end
end

return CustomerService
