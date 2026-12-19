--!strict
-- ArrangeService - where each shop item stands (Run.layout: id -> {x, z, quarter turns}).
-- Morning only: a player toggles "จัดร้าน" at the host stand, then moves items through Net "Arrange";
-- every move is re-checked here by Core.Arrange (zone, overlap, walkway). Kitchen and Customer
-- services read positions with :CFrameOf and listen to .Changed. Items unlock with the run
-- (tables by shop level, grills and the wok by upgrades); a new one takes its default spot or the nearest free one.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)
local Unbox = require(ReplicatedStorage.Shared.Core.Unbox)
local Net = require(ReplicatedStorage.Shared.Net)
local Piece = require(script.Parent.Parent.Lib.Piece)
local World = require(script.Parent.Parent.Lib.World)

local ArrangeService = Knit.CreateService({ Name = "ArrangeService" })

local S = L.Shop
local spec = S :: any
local U = C.Unbox
local ucfg = U :: any

function ArrangeService:KnitInit()
	self.Changed = Signal.new()
	self._synced = false
	self._remote = Net.server("Arrange")
	self._done = Net.server("ArrangeDone")
	self._boxes = {} :: { [string]: { model: Model, hit: BasePart, cf: CFrame, scale: number } }
	self._clicks = {} :: { [string]: number }
	self._times = {} :: { [Player]: { number } }
	self._carry = {} :: { [Player]: string } -- ✅ 12: one thing in the hands at a time
	-- other services ask for positions from their KnitStart, which may run before ours; every KnitInit is done by then
	self.Run = Knit.GetService("RunStateService")
end

function ArrangeService:KnitStart()
	local host = World.part("HostStand", World.v(S.Host), World.v(S.HostSize), Color3.new(1, 1, 1))
	host.Transparency, host.CanCollide = 1, false
	host:SetAttribute("ArrangeId", "Host") -- clicking it in arrange mode finishes
	CollectionService:AddTag(host, "Arrangeable")
	local prompt = World.prompt(host, "Arrange", nil, function(p)
		self:_toggle(p)
	end)
	-- the unboxing pile: one ShopBox per item not yet out (shop-unbox.md), morning only
	self._pile = Instance.new("Folder")
	self._pile.Name = "ShopBoxes"
	local function morning()
		prompt.Enabled = self:_morning()
		self._pile.Parent = if self:_morning() then World.root() else nil
	end
	morning()
	self.Run.State:GetAttributeChangedSignal("Phase"):Connect(function()
		morning()
		if not self:_morning() then
			for _, p in Players:GetPlayers() do
				p:SetAttribute("Arranging", nil)
			end
		end
	end)
	self._remote.OnServerEvent:Connect(
		function(p: Player, id: unknown, x: unknown, z: unknown, rot: unknown)
			self:_move(p, id, x, z, rot)
		end
	)
	self._done.OnServerEvent:Connect(function(p: Player)
		if p:GetAttribute("Arranging") then
			self:_toggle(p)
		end
	end)
	Net.server("Unbox").OnServerEvent:Connect(function(p: Player)
		self:_rebox(p)
	end)
	-- ✅ 11: whoever leaves or dies holding something, the game puts it on its own spot
	Players.PlayerRemoving:Connect(function(p)
		self:_putDown(p)
		self._times[p] = nil
	end)
	Players.PlayerAdded:Connect(function(p)
		p.CharacterRemoving:Connect(function()
			self:_putDown(p)
		end)
	end)
	for _, p in Players:GetPlayers() do
		p.CharacterRemoving:Connect(function()
			self:_putDown(p)
		end)
	end
	self.Run.Changed:Connect(function()
		self:Sync()
	end)
	self:Sync()
	self:_drawBoxes()
	if RunService:IsStudio() then
		self:_devHook()
	end
end

function ArrangeService:_morning(): boolean
	local phase = self.Run.State:GetAttribute("Phase")
	return phase == nil or phase == "Morning"
end

function ArrangeService:_toggle(p: Player)
	if not self:_morning() then
		World.toast(p, "No", "Arrange")
		return
	end
	local on = not p:GetAttribute("Arranging")
	p:SetAttribute("Arranging", if on then true else nil)
end

--- Every item currently in the shop.
function ArrangeService:Items(): { Arrange.Item }
	if not self._synced then
		self:Sync()
	end
	return Arrange.fromLayout(self.Run.Run.layout)
end

--- Floor CFrame of an item (turned by its quarter turns), or nil while it is locked.
function ArrangeService:CFrameOf(id: string): CFrame?
	if not self._synced then
		self:Sync()
	end
	local v = self.Run.Run.layout[id]
	if not v then
		return nil
	end
	return CFrame.new(v[1], S.FloorY, v[2]) * CFrame.Angles(0, (v[3] or 0) * math.pi / 2, 0)
end

function ArrangeService:_wanted(): { string }
	local lv = C.ShopLevels[self.Run.Run.shopLevel] or C.ShopLevels[1]
	local ids = {
		"Fridge",
		"Trash",
		"LuckyCat",
		"Board",
		"PlateStation",
		"RiceCooker",
		"DipStation",
		"DipBlender",
	}
	table.move({ "Sink", "PlateShelf", "DirtyRack" }, 1, 3, #ids + 1, ids)
	local rack = self.Run.Run.known.TomYumGoong or self.Run:Tier("WokBurner") > 0
	for i = 1, S.CountersBase + (if rack then 1 else 0) do -- the spice rack brings its own counter
		table.insert(ids, `Counter{i}`)
	end
	for i = 1, lv.Tables do
		table.insert(ids, `Table{i}`)
	end
	table.insert(ids, "Grill1") -- one charcoal grill; its upgrade adds places on it (KitchenService:RefreshStations)
	if self.Run:Tier("WokBurner") > 0 then
		table.insert(ids, "Wok")
	end
	local soup = self.Run.Run.known.TomYumGoong
	if soup then
		table.insert(ids, "Pot")
	end
	if rack then
		table.insert(ids, "SpiceRack")
	end
	for key in C.Decor.Items do
		if self.Run:Tier(key) > 0 then
			table.insert(ids, key)
		end
	end
	return ids
end

--- Add newly unlocked items, drop locked ones. Cheap when nothing changed (runs on every Run.Changed).
function ArrangeService:Sync()
	self._synced = true
	local run = self.Run.Run
	run.layout = run.layout or {}
	local lay = run.layout
	local wanted = self:_wanted()
	local want = {}
	for _, id in wanted do
		want[id] = true
	end
	local changed = false
	for id, v in table.clone(lay) do
		-- gear saved before counter spots stood on the floor ({x, z, rot}): it is boxed again below
		if
			not want[id]
			or not (S.Default[id] or C.Decor.Items[id])
			or (S.Tops[id] and not v[4])
		then
			lay[id] = nil
			changed = true
		end
	end
	changed = Arrange.settle(S.CounterSpots, lay) or changed -- gear on a counter that went is boxed again below
	run.boxed = run.boxed or {}
	local boxed = run.boxed
	for id in table.clone(boxed) do
		if not want[id] or lay[id] then
			boxed[id] = nil
			changed = true
		end
	end
	local held = {}
	for _, id in self._carry do
		held[id] = true
	end
	for _, id in wanted do -- ✅ 1: a new item comes in a box in the pile out front
		local known = S.Default[id] or C.Decor.Items[id]
		if known and not lay[id] and not boxed[id] and not held[id] then
			boxed[id] = {}
			changed = true
		end
	end
	if changed or self.Run.State:GetAttribute("Layout") == nil then
		self:_publish()
	end
end

--- Stand an item on its own spot (its default, else the nearest free one): what the game does with a box nobody
--- opened and with what a leaver held (✅ 5, 11).
function ArrangeService:_place(id: string)
	local lay = self.Run.Run.layout
	local d = S.Default[id] or (if C.Decor.Items[id] then S.DecorStart else nil)
	if lay[id] or not d then
		return
	end
	if S.Tops[id] then
		local spot = Arrange.freeSpot(S.CounterSpots, lay, d[1], d[2])
		if spot then
			lay[id] = spot
		else
			warn(`[Arrange] no free counter spot for {id}`)
		end
		return
	end
	local cand = { id = id, kind = Arrange.kindOf(id), x = d[1], z = d[2], rot = d[3] }
	local items = Arrange.fromLayout(lay)
	if not Arrange.check(spec, items, cand) then
		local x, z = Arrange.findSpot(spec, items, cand)
		if x and z then
			cand.x, cand.z = x, z
		else
			warn(`[Arrange] no free spot for {id}; left on its default`)
		end
	end
	lay[id] = { cand.x, cand.z, cand.rot }
end

function ArrangeService:_publish()
	self.Run.State:SetAttribute("Layout", HttpService:JSONEncode(self.Run.Run.layout))
	self.Run.State:SetAttribute("BoxesLeft", self:EssentialsLeft())
	self.Changed:Fire()
	self:_drawBoxes()
end

--- Essentials not standing in the shop yet (✅ 5, 15): the bell waits for these.
function ArrangeService:EssentialsLeft(): number
	return Unbox.left(ucfg, self.Run.Run.layout)
end

--- End of the morning: the game opens every box left and stands it on its spot (✅ 5).
function ArrangeService:UnboxAll()
	local boxed = self.Run.Run.boxed or {}
	for p, id in table.clone(self._carry) do -- in with the boxes, so the gear waits for the counters
		self._carry[p] = nil
		p:SetAttribute("Carrying", nil)
		boxed[id] = {}
	end
	for _, gear in { false, true } do -- the counters first: the gear stands on them
		for id in table.clone(boxed) do
			if (S.Tops[id] ~= nil) == gear then
				boxed[id] = nil
				self:_place(id)
				boxed[id] = if self.Run.Run.layout[id] then nil else {} -- no room: it waits in its box
			end
		end
	end
	table.clear(self._clicks)
	Arrange.settle(S.CounterSpots, self.Run.Run.layout)
	self:_publish()
end

-- the hands empty: the item in them gets its own spot
function ArrangeService:_putDown(p: Player)
	local id = self._carry[p]
	if not id then
		return
	end
	self._carry[p] = nil
	if p.Parent then
		p:SetAttribute("Carrying", nil)
	end
	self:_place(id)
	if not self.Run.Run.layout[id] then -- gear with no counter out yet: back to the pile
		self.Run.Run.boxed[id] = {}
	end
	self:_publish()
end

-- ✅ 11: cancel = the item goes back into a closed box where its holder stands
function ArrangeService:_rebox(p: Player)
	local id = self._carry[p]
	local root = World.rootPart(p)
	if not id or not root then
		return
	end
	self._carry[p] = nil
	p:SetAttribute("Carrying", nil)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { p.Character :: Instance, self._pile }
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -20, 0), params)
	local at = if hit then hit.Position else root.Position - Vector3.new(0, 3, 0)
	self.Run.Run.boxed[id] = { at.X, at.Y, at.Z }
	self:_publish()
end

-- one box: the ShopBox with its sticker, scaled to the item, and an invisible click box with the prompt
function ArrangeService:_newBox(id: string): Model
	local m = Instance.new("Model")
	m.Name = `Box_{id}`
	Piece.put("ShopBox/root", CFrame.identity, m)
	Piece.put(`ShopBox/i{Unbox.sticker(ucfg, id)}`, CFrame.identity, m)
	local scale = Unbox.scale(ucfg, id)
	m:ScaleTo(scale)
	local cf, size = m:GetBoundingBox()
	local hit = World.part("Hit", cf.Position, size, Color3.new(1, 1, 1))
	hit.Transparency, hit.CanCollide = 1, false
	hit.Parent = m
	m.WorldPivot = CFrame.new(cf.Position.X, cf.Position.Y - size.Y / 2, cf.Position.Z) -- pivot on its bottom
	World.prompt(hit, "Arrange", nil, function(p)
		self:_click(p, id)
	end)
	if table.find(U.Essentials, id) then -- ✅ 15: the must-haves have a gold rim
		local g = U.EssentialGlow
		local h = Instance.new("Highlight")
		h.FillTransparency, h.OutlineTransparency = 1, 0
		h.OutlineColor = Color3.fromRGB(g[1], g[2], g[3])
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = m
	end
	self._boxes[id] = { model = m, hit = hit, cf = CFrame.identity, scale = scale }
	return m
end

-- every box where the run says: the pile ones stacked (Core.Unbox.pile), a put-back one where it was left
function ArrangeService:_drawBoxes()
	if not self._pile then
		return
	end
	local boxed = self.Run.Run.boxed or {}
	for id, b in self._boxes do
		if not boxed[id] then
			b.model:Destroy()
			self._boxes[id] = nil
		end
	end
	local inPile = {}
	for id, v in boxed do
		if #v == 0 then
			table.insert(inPile, id)
		end
	end
	local at = Unbox.pile(ucfg, S.BoxPile, inPile)
	local base = World.v(S.HostPileAt)
	for id, v in boxed do
		local b = self._boxes[id]
		if not b then
			self:_newBox(id).Parent = self._pile
			b = self._boxes[id]
		end
		local p = at[id]
		b.cf = if p
			then CFrame.new(base + Vector3.new(p[1], p[3], p[2])) * CFrame.Angles(
				0,
				math.rad(180 + p[4]),
				0
			)
			else CFrame.new(v[1], v[2], v[3])
		b.model:PivotTo(b.cf)
	end
end

-- a click on a box (✅ 2, 7, 14): anyone may help; the click that opens it puts the item in that player's hands
function ArrangeService:_click(p: Player, id: string)
	local b = self._boxes[id]
	local boxed = self.Run.Run.boxed
	if not b or not boxed or not boxed[id] or not self:_morning() or self._carry[p] then
		World.toast(p, "No")
		return
	end
	self._times[p] = self._times[p] or {}
	if not Unbox.allow(self._times[p], os.clock(), U.MaxClicksPerSecond) then
		return
	end
	local n = (self._clicks[id] or 0) + 1
	local need = Unbox.need(ucfg, id)
	if n < need then
		self._clicks[id] = n
		-- the box jolts and swells a little more with every click
		local m = b.model
		m:ScaleTo(b.scale * (1 + U.Puff * n / need))
		local j = U.ShakeStuds
		m:PivotTo(
			b.cf * CFrame.new((math.random() - 0.5) * 2 * j, 0, (math.random() - 0.5) * 2 * j)
		)
		task.delay(0.06, function()
			if self._boxes[id] == b then
				m:PivotTo(b.cf)
			end
		end)
		return
	end
	self._clicks[id] = nil
	self:_burst(b)
	self._boxes[id] = nil
	boxed[id] = nil
	self._carry[p] = id
	p:SetAttribute("Carrying", id)
	self:_publish()
end

-- shortcut: the box puffs and vanishes in foam and cardboard bits; swap in the torn-box model (refs/shop/74 row 1 c-d) once it is built
function ArrangeService:_burst(b: { model: Model, hit: BasePart, cf: CFrame, scale: number })
	local cf, size = b.model:GetBoundingBox()
	b.model:Destroy()
	local spot = Instance.new("Part")
	spot.Anchored, spot.CanCollide, spot.CanQuery, spot.CanTouch = true, false, false, false
	spot.Transparency = 1
	spot.Size = size
	spot.CFrame = cf
	for _, c in { Color3.fromRGB(250, 250, 245), Color3.fromRGB(196, 150, 96) } do -- foam, cardboard
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		e.Color = ColorSequence.new(c)
		e.LightEmission = 0
		e.Size = NumberSequence.new(0.35)
		e.Speed = NumberRange.new(10, 18)
		e.SpreadAngle = Vector2.new(60, 60)
		e.Acceleration = Vector3.new(0, -workspace.Gravity * 0.15, 0)
		e.Lifetime = NumberRange.new(0.8, 1.4)
		e.Rotation = NumberRange.new(0, 360)
		e.RotSpeed = NumberRange.new(-200, 200)
		e.Enabled = false
		e.EmissionDirection = Enum.NormalId.Top
		e.Parent = spot
	end
	spot.Parent = World.root()
	for _, e in spot:GetChildren() do
		(e :: ParticleEmitter):Emit(30)
	end
	Debris:AddItem(spot, U.BurstSeconds)
end

function ArrangeService:_move(p: Player, id: unknown, x: unknown, z: unknown, rot: unknown)
	if
		typeof(id) ~= "string"
		or typeof(x) ~= "number"
		or typeof(z) ~= "number"
		or typeof(rot) ~= "number"
	then
		return
	end
	if x ~= x or z ~= z or math.abs(x) > 1e4 or math.abs(z) > 1e4 then -- NaN / absurd
		return
	end
	if not self:_morning() then
		return
	end
	local lay = self.Run.Run.layout
	local carried = self._carry[p] == id -- ✅ 3: the item just unboxed, put down from the hands
	if not carried and (not p:GetAttribute("Arranging") or not lay[id]) then
		return
	end
	if S.Tops[id] then -- gear goes into the free counter spot nearest where it was dropped
		local spot = Arrange.freeSpot(S.CounterSpots, lay, x, z, id, S.SpotReach)
		if not spot then
			World.toast(p, "No")
			return
		end
		lay[id] = spot
		self:_dropped(p, carried)
		self:_publish()
		return
	end
	local cand = {
		id = id,
		kind = Arrange.kindOf(id),
		x = Arrange.snap(x, S.Cell),
		z = Arrange.snap(z, S.Cell),
		rot = math.floor(rot) % 4,
	}
	local ok = Arrange.check(spec, Arrange.fromLayout(lay), cand)
	if not ok then
		World.toast(p, "No") -- the red ghost already shows where; the toast says "not here"
		return
	end
	lay[id] = { cand.x, cand.z, cand.rot }
	Arrange.settle(S.CounterSpots, lay) -- a counter carries its gear along
	self:_dropped(p, carried)
	self:_publish()
end

function ArrangeService:_dropped(p: Player, carried: boolean)
	if carried then
		self._carry[p] = nil
		p:SetAttribute("Carrying", nil)
	end
end

-- Studio only: the DevUnbox BindableFunction (execute_luau runs in another VM, it cannot reach Knit):
-- "click" id (a click by the first player, rate limit skipped) · "place" x z rot (put down what they hold) ·
-- "rebox" · "all" (UnboxAll) · "state" -> a line: boxes, clicks, held, essentials left
function ArrangeService:_devHook()
	local dev = Instance.new("BindableFunction")
	dev.Name = "DevUnbox"
	dev.OnInvoke = function(cmd: string, a: any, b: any, c: any): string
		local p = Players:GetPlayers()[1]
		if cmd == "click" and p then
			self._times[p] = {}
			self:_click(p, a)
		elseif cmd == "place" and p and self._carry[p] then
			self:_move(p, self._carry[p], a, b, c or 0)
		elseif cmd == "rebox" and p then
			self:_rebox(p)
		elseif cmd == "all" then
			self:UnboxAll()
		end
		local n, ids = 0, {}
		for id in self.Run.Run.boxed or {} do
			n += 1
			table.insert(ids, id)
		end
		table.sort(ids)
		return `boxes={n} clicks={HttpService:JSONEncode(self._clicks)} held={if p
			then p:GetAttribute("Carrying")
			else nil} left={self:EssentialsLeft()} ids={table.concat(ids, ",")}`
	end
	dev.Parent = ReplicatedStorage
end

return ArrangeService
