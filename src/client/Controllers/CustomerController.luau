--!strict
-- CustomerController - draws the customers. CustomerService owns where each guest is (an invisible anchor tagged
-- "Customer" with attributes Kind, Mood, Table, Seated, Leaving); this builds the guest's stud model locally, walks it
-- to the anchor round the tables (Core.Arrange walk grid, Walk), sits it on the stool and plays the mood clip (Happy, Bored, Angry, Eat).
-- Cosmetic only: nothing here replicates or decides anything.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)
local Arrange = require(ReplicatedStorage.Shared.Core.Arrange)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local ModelAnimator = require(Models.ModelAnimator) :: any

local CustomerController = Knit.CreateController({ Name = "CustomerController" })

type Guest = {
	anchor: BasePart,
	model: Model,
	anim: any,
	legs: { Motor6D },
	legY: number, -- hip pivot height above the feet
	pos: Vector3,
	rot: CFrame,
	path: { Vector3 },
	clip: string?,
	done: boolean,
}

local templates: { [string]: { model: Model, data: any, clips: any } } = {}
local guests: { [BasePart]: Guest } = {}
local folder: Folder

local spec = L.Shop :: any
local ENTRY = L.Shop.Entries.Dining -- top of the front steps
local FLOOR = L.Shop.FloorY

-- the shop items as the server last published them
local function shopItems(): { Arrange.Item }
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	local raw = gs and gs:GetAttribute("Layout")
	if typeof(raw) ~= "string" then
		return {}
	end
	local ok, map = pcall(HttpService.JSONDecode, HttpService, raw)
	return if ok and type(map) == "table" then Arrange.fromLayout(map) else {}
end

local function template(kind: string)
	local t = templates[kind]
	if not t then
		local data = require(Models:FindFirstChild(kind .. "Data") :: ModuleScript) :: any
		local clips = require(Models:FindFirstChild(kind .. "Clips") :: ModuleScript) :: any
		t = { model = ModelBuild(data, CFrame.new(), kind), data = data, clips = clips }
		templates[kind] = t
	end
	return t
end

-- in the dining room the route goes round the tables; outside it the guest walks straight, via the front steps
local function replan(g: Guest)
	local target = g.anchor.Position
	local fromIn = Arrange.inZone(spec, "Dining", g.pos.X, g.pos.Z)
	local toIn = Arrange.inZone(spec, "Dining", target.X, target.Z)
	local path = {}
	local function route(fx: number, fz: number, tx: number, tz: number)
		local r = Arrange.path(spec, shopItems(), "Dining", fx, fz, tx, tz)
		for i = 1, #r - 1, 2 do
			table.insert(path, Vector3.new(r[i], FLOOR, r[i + 1]))
		end
	end
	if fromIn and toIn then
		route(g.pos.X, g.pos.Z, target.X, target.Z)
	elseif toIn then
		table.insert(path, Vector3.new(ENTRY[1], FLOOR, ENTRY[2] + Look.StepsOut))
		route(ENTRY[1], ENTRY[2], target.X, target.Z)
	elseif fromIn then
		route(g.pos.X, g.pos.Z, ENTRY[1], ENTRY[2])
		table.insert(path, Vector3.new(ENTRY[1], target.Y, ENTRY[2] + Look.StepsOut))
	end
	table.insert(path, target)
	g.path = path
end

local function play(g: Guest, clip: string)
	if g.clip ~= clip then
		g.clip = clip
		g.anim:Play(clip, true, 0.2)
	end
end

local function add(anchor: Instance)
	if not anchor:IsA("BasePart") or guests[anchor] then
		return
	end
	local kind = anchor:GetAttribute("Kind")
	if typeof(kind) ~= "string" or not Models:FindFirstChild(kind .. "Data") then
		warn(`[Customers] unknown kind {kind}`)
		return
	end
	local t = template(kind)
	local model = t.model:Clone()
	local start = anchor.CFrame
	model:PivotTo(start)
	model.Parent = folder
	local legs = {}
	for _, m in (model:FindFirstChild("Joints") :: Folder):GetChildren() do
		if string.sub(m.Name, 1, 4) == "leg." then
			table.insert(legs, m :: Motor6D)
		end
	end
	local legY = 0
	for _, b in t.data.Bones do
		if string.sub(b[1], 1, 4) == "leg." then
			legY = b[3].Y
		end
	end
	local g: Guest = {
		anchor = anchor,
		model = model,
		anim = ModelAnimator.new(model, t.data, t.clips),
		legs = legs,
		legY = legY,
		pos = start.Position,
		rot = start.Rotation,
		path = {},
		done = false,
	}
	guests[anchor] = g
	-- the order/patience label rides on the model, not the anchor
	local bb = anchor:FindFirstChildOfClass("BillboardGui")
	if bb then
		bb.Adornee = model.PrimaryPart
	end
	replan(g)
	anchor:GetPropertyChangedSignal("CFrame"):Connect(function()
		replan(g)
	end)
	anchor:GetAttributeChangedSignal("Leaving"):Connect(function()
		replan(g)
	end)
end

local function remove(anchor: Instance)
	local g = guests[anchor :: BasePart]
	if g then
		guests[anchor :: BasePart] = nil
		g.model:Destroy()
	end
end

local function step(g: Guest, dt: number)
	local a = g.anchor
	local seated = false
	local nextPoint = g.path[1]
	if nextPoint then
		local d = nextPoint - g.pos
		local move = Look.WalkSpeed * dt
		if d.Magnitude <= move then
			g.pos = nextPoint
			table.remove(g.path, 1)
		else
			g.pos += d.Unit * move
			local flat = Vector3.new(d.X, 0, d.Z)
			if flat.Magnitude > 1e-3 then -- a straight up/down step has no facing (lookAt would give NaN)
				local face = CFrame.lookAt(Vector3.zero, flat) -- models face -Z, like lookAt
				g.rot = g.rot:Lerp(face, math.min(1, dt * Look.TurnSpeed))
			end
		end
		play(g, "Walk")
	elseif a:GetAttribute("Leaving") then
		g.done = true -- out of the door: gone until the server drops the anchor
		g.model.Parent = nil
		return
	else
		g.rot = g.rot:Lerp(a.CFrame.Rotation, math.min(1, dt * Look.TurnSpeed))
		local mood = a:GetAttribute("Mood")
		play(g, if typeof(mood) == "string" then mood else "Happy")
		seated = a:GetAttribute("Seated") == true
	end
	g.anim:Step(dt)
	local lift = 0
	if seated then
		-- hips onto the stool, legs forward (clips keep the upper body: wave, lean, fist, eat)
		lift = Look.SeatHeight - g.legY
		local bend = CFrame.Angles(math.rad(Look.LegSitAngle), 0, 0)
		for _, m in g.legs do
			m.Transform = bend
		end
	end
	g.model:PivotTo(CFrame.new(g.pos + Vector3.new(0, lift, 0)) * g.rot)
end

function CustomerController:KnitStart()
	folder = Instance.new("Folder")
	folder.Name = "Customers"
	folder.Parent = workspace
	CollectionService:GetInstanceAddedSignal("Customer"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Customer"):Connect(remove)
	for _, a in CollectionService:GetTagged("Customer") do
		add(a)
	end
	RunService.Heartbeat:Connect(function(dt)
		for _, g in guests do
			if not g.done then
				step(g, dt)
			end
		end
	end)
end

return CustomerController
