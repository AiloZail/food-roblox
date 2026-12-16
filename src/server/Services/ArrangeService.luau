--!strict
-- ArrangeService - where each shop item stands (Run.layout: id -> {x, z, quarter turns}).
-- Morning only: a player toggles "จัดร้าน" at the host stand, then moves items through Net "Arrange";
-- every move is re-checked here by Core.Arrange (zone, overlap, walkway). Kitchen and Customer
-- services read positions with :CFrameOf and listen to .Changed. Items unlock with the run
-- (tables by shop level, grills and the wok by upgrades); a new one takes its default spot or the nearest free one.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)
local Net = require(ReplicatedStorage.Shared.Net)
local World = require(script.Parent.Parent.Lib.World)

local ArrangeService = Knit.CreateService({ Name = "ArrangeService" })

local S = L.Shop
local spec = S :: any

function ArrangeService:KnitInit()
	self.Changed = Signal.new()
	self._synced = false
	self._remote = Net.server("Arrange")
	self._done = Net.server("ArrangeDone")
	-- other services ask for positions from their KnitStart, which may run before ours; every KnitInit is done by then
	self.Run = Knit.GetService("RunStateService")
end

function ArrangeService:KnitStart()
	local host = World.part("HostStand", World.v(S.Host), World.v(S.HostSize), Color3.new(1, 1, 1))
	host.Transparency, host.CanCollide = 1, false
	host:SetAttribute("ArrangeId", "Host") -- clicking it in arrange mode finishes
	CollectionService:AddTag(host, "Arrangeable")
	local arrange = World.prompt(host, "Arrange", nil, function(p)
		self:_toggle(p)
	end)
	-- only in the morning: at night it sat next to a table and Roblox showed its E button instead of the table's
	arrange.Enabled = self:_morning()
	self.Run.State:GetAttributeChangedSignal("Phase"):Connect(function()
		arrange.Enabled = self:_morning()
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
	self.Run.Changed:Connect(function()
		self:Sync()
	end)
	self:Sync()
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
	local ids = { "Fridge", "Trash", "LuckyCat", "Board", "PlateStation", "RiceCooker" }
	table.move({ "Sink", "PlateShelf", "DirtyRack" }, 1, 3, #ids + 1, ids)
	for i = 1, lv.Tables do
		table.insert(ids, `Table{i}`)
	end
	for i = 1, C.Tuning.GrillSlotsBase + self.Run:Tier("CharcoalGrillExtra") do
		table.insert(ids, `Grill{i}`)
	end
	if self.Run:Tier("WokBurner") > 0 then
		table.insert(ids, "Wok")
	end
	local soup = self.Run.Run.known.TomYumGoong
	if soup then
		table.insert(ids, "Pot")
	end
	if soup or self.Run:Tier("WokBurner") > 0 then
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
	for id in table.clone(lay) do
		if not want[id] or not (S.Default[id] or C.Decor.Items[id]) then
			lay[id] = nil
			changed = true
		end
	end
	for _, id in wanted do
		local d = S.Default[id] or (if C.Decor.Items[id] then S.DecorStart else nil)
		if lay[id] or not d then
			continue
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
		changed = true
	end
	if changed or self.Run.State:GetAttribute("Layout") == nil then
		self:_publish()
	end
end

function ArrangeService:_publish()
	self.Run.State:SetAttribute("Layout", HttpService:JSONEncode(self.Run.Run.layout))
	self.Changed:Fire()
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
	if not p:GetAttribute("Arranging") or not self:_morning() then
		return
	end
	local lay = self.Run.Run.layout
	if not lay[id] then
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
	self:_publish()
end

return ArrangeService
