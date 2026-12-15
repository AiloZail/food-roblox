--!strict
-- TableCueController - night-greet step 5, user 2026-12-13 "Mock ค + ข" (design/refs/greet/follow/follow-CB-ingame-th.jpg).
-- While the local player walks a group (Player attribute "Leading" = group size, CustomerService:_markTables), every
-- free table (part tag "DiningTable", attribute Free) breathes a white outline from across the room. Walk up to one
-- and the outline goes, the table is set for the group (plate, spoon-and-fork, glass per guest, dropping onto the
-- cloth with a small bounce) and the stools slide out; in prompt range the usual "click me" glow takes over. The
-- setting stays while that group sits there and goes when the table is free again or the player walks off before
-- seating them. Stools tuck back in when the guests sit (they sit on the stool spots). Cosmetic, this player only.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local TableCueController = Knit.CreateController({ Name = "TableCueController" })

local T = Look.TableCue
local player = Players.LocalPlayer

type Item = {
	model: Model,
	base: CFrame,
	lo: Vector3,
	hi: Vector3,
	at: number,
	shown: boolean,
	last: number?,
}
type Pull = { part: BasePart, base: CFrame, dir: Vector3, sign: number, at: number }
type Cue = {
	part: BasePart,
	glow: Highlight,
	alpha: number,
	items: { Item }?, -- the setting, once the player walked up
	pulls: { Pull },
	tucked: boolean,
}

local cues: { [BasePart]: Cue } = {}
local folder: Folder? = nil
local bounds: { [string]: { Vector3 } } = {}
local templates: { [string]: Model } = {}

-- boxes ------------------------------------------------------------------------------------------------------------

local function box(p: BasePart): (Vector3, Vector3)
	local cf, s = p.CFrame, p.Size
	local r, u, b = cf.RightVector, cf.UpVector, cf.LookVector
	local e = Vector3.new(
		math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(b.X) * s.Z,
		math.abs(r.Y) * s.X + math.abs(u.Y) * s.Y + math.abs(b.Y) * s.Z,
		math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(b.Z) * s.Z
	) / 2
	return cf.Position - e, cf.Position + e
end

local function depth(a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3): number
	return math.min(
		math.min(a1.X, b1.X) - math.max(a0.X, b0.X),
		math.min(a1.Y, b1.Y) - math.max(a0.Y, b0.Y),
		math.min(a1.Z, b1.Z) - math.max(a0.Z, b0.Z)
	)
end

local function visible(inst: Instance): { BasePart }
	local out = {}
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.99 then
			table.insert(out, d)
		end
	end
	return out
end

local function placedBox(cf: CFrame, lo: Vector3, hi: Vector3): (Vector3, Vector3)
	local a, b = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, x in { lo.X, hi.X } do
		for _, y in { lo.Y, hi.Y } do
			for _, z in { lo.Z, hi.Z } do
				local p = cf * Vector3.new(x, y, z)
				a, b = a:Min(p), b:Max(p)
			end
		end
	end
	return a, b
end

-- a static stud model (plate, glass, spoon-and-fork) built at the origin, scaled, anchored; with its local box
local function prop(kind: string, scale: number): (Model, Vector3, Vector3)
	local key = `{kind}@{scale}`
	local t = templates[key]
	if not t then -- built once per kind and scale (hundreds of boxes each), every place is a Clone
		t = ModelBuild(
			require(Models:FindFirstChild(kind .. "Data") :: ModuleScript),
			CFrame.new(),
			kind
		) :: Model
		if scale ~= 1 then
			t:ScaleTo(scale)
		end
		for _, d in t:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow =
					true, false, false, false, false
			end
		end
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, p in visible(t) do
			local a, c = box(p)
			lo, hi = lo:Min(a), hi:Max(c)
		end
		bounds[key] = { lo, hi }
		templates[key] = t -- parent stays nil, never shown
	end
	local b = bounds[key]
	return t:Clone(), b[1], b[2]
end

-- the table ---------------------------------------------------------------------------------------------------------

local function modelOf(part: BasePart): Model?
	local drawn = part:FindFirstChild("Drawn")
	local m = drawn and (drawn :: ObjectValue).Value
	return if m and m:IsA("Model") and m.Parent then m else nil
end

-- the stool box is the seat spot; its red stool model (CustomerService, prompt 34) follows it, feet on the floor
local function placeStool(st: BasePart, cf: CFrame)
	st.CFrame = cf
	local m = st:FindFirstChild("Stool")
	if m and m:IsA("Model") then
		m:PivotTo(cf * CFrame.new(0, -st.Size.Y / 2, 0))
	end
end

local function stoolsOf(part: BasePart): { BasePart }
	local out = {}
	local parent = part.Parent
	for s = 1, 4 do
		local st = parent and parent:FindFirstChild(`{part.Name}Stool{s}`)
		if st and st:IsA("BasePart") then
			out[s] = st
		end
	end
	return out
end

-- sets the table for `size` guests (seat k = guest k, CustomerService:_seat): returns the things, not yet shown
local function setTable(part: BasePart, model: Model, size: number, now: number): { Item }
	local cf = model:GetPivot() -- the table's feet on the floor, turned as arranged
	local parts = visible(model)
	local spot = (cf * CFrame.new(T.ClothSpot[1], 0, T.ClothSpot[2])).Position
	local top = -math.huge
	for _, q in parts do
		local lo, hi = box(q)
		if
			lo.X <= spot.X
			and hi.X >= spot.X
			and lo.Z <= spot.Z
			and hi.Z >= spot.Z
			and hi.Y < cf.Y + 5
		then
			top = math.max(top, hi.Y)
		end
	end
	if top == -math.huge then
		top = cf.Y + T.ClothFallback
	end
	local clutter = {}
	for _, q in parts do
		local lo, hi = box(q)
		if lo.Y > top - 0.05 then
			table.insert(clutter, { lo, hi })
		end
	end
	local items: { Item } = {}
	local placed = {}
	for k = 1, math.min(size, 4) do
		local a = (k - 1) * math.pi / 2
		local d = cf:VectorToObjectSpace(Vector3.new(math.sin(a), 0, math.cos(a)))
		local long = math.abs(d.Z) >= math.abs(d.X)
		local n = if long
			then Vector3.new(0, 0, math.sign(d.Z))
			else Vector3.new(math.sign(d.X), 0, 0)
		local r = (-n):Cross(Vector3.yAxis) -- the diner faces -n
		for j, p in if long then T.Places.Long else T.Places.End do
			local m, lo, hi = prop(p.Kind, p.Scale)
			local at = n * p.N + r * p.R
			local turn = if p.Along
				then CFrame.fromMatrix(Vector3.zero, n, Vector3.yAxis)
				else CFrame.new()
			local where = cf * CFrame.new(at.X, top - cf.Y + T.Gap - lo.Y, at.Z) * turn
			local a0, a1 = placedBox(where, lo, hi)
			local clash = false
			for _, c in clutter do
				clash = clash or depth(a0, a1, c[1], c[2]) > T.Tol
			end
			for _, c in placed do
				clash = clash or depth(a0, a1, c[1], c[2]) > T.Tol
			end
			if clash then -- never into something on the cloth or another place: leave that one thing out
				m:Destroy()
				continue
			end
			table.insert(placed, { a0, a1 })
			m.Name = `{part.Name}Set{k}{p.Kind}`
			m:PivotTo(where)
			m.Parent = nil -- drops in at its time
			table.insert(items, {
				model = m,
				base = where,
				lo = a0,
				hi = a1,
				at = now + (k - 1) * T.SeatStagger + (j - 1) * T.ItemStagger,
				shown = false,
			})
		end
	end
	return items
end

local function drop(u: number): number -- fall, then one small bounce
	if u < T.Fall then
		return T.Drop * (1 - (u / T.Fall) ^ 2)
	elseif u < T.BounceEnd then
		return T.Bounce * math.sin(math.pi * (u - T.Fall) / (T.BounceEnd - T.Fall))
	end
	return 0
end

local function easeOutBack(x: number): number
	x = math.clamp(x, 0, 1)
	local c1 = 1.70158
	return 1 + (c1 + 1) * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function clearSet(c: Cue)
	for _, it in c.items or {} do
		it.model:Destroy()
	end
	c.items = nil
	for _, p in c.pulls do
		if p.part.Parent then
			placeStool(p.part, p.base)
		end
	end
	table.clear(c.pulls)
	c.tucked = false
end

local function cueOf(part: BasePart): Cue
	local c = cues[part]
	if c then
		return c
	end
	local h = Instance.new("Highlight")
	h.Name = `{part.Name}Cue`
	h.FillColor, h.OutlineColor = Icons.Glow.Color, Icons.Glow.Color
	h.DepthMode = Enum.HighlightDepthMode.Occluded
	h.Enabled = false
	h.Parent = folder
	c = { part = part, glow = h, alpha = 0, items = nil, pulls = {}, tucked = false }
	cues[part] = c
	return c
end

local function step(dt: number)
	local now = os.clock()
	local leading = player:GetAttribute("Leading")
	local size = if typeof(leading) == "number" then leading else nil
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	local breath = 0.5 + 0.5 * math.sin(now * 2 * math.pi / T.Breath)
	for _, part in CollectionService:GetTagged("DiningTable") do
		if not part:IsA("BasePart") then
			continue
		end
		local model = modelOf(part)
		local c = cueOf(part)
		local free = part:GetAttribute("Free") == true and model ~= nil
		local dist = math.huge
		if root then
			local v = root.Position - part.Position
			dist = Vector2.new(v.X, v.Z).Magnitude
		end
		-- the setting: on walking up with a group; gone when the table is free with nobody coming, or walked away from
		if size and free and model and not c.items and dist <= T.Near then
			c.items = setTable(part, model, size, now)
			for s, st in stoolsOf(part) do
				if s <= size then
					local a = (s - 1) * math.pi / 2
					table.insert(c.pulls, {
						part = st,
						base = st.CFrame,
						dir = Vector3.new(math.sin(a), 0, math.cos(a)),
						sign = if s % 2 == 0 then 1 else -1,
						at = now + (s - 1) * T.SeatStagger,
					})
				end
			end
		elseif c.items and free and (not size or dist > T.Far) then
			clearSet(c)
		end
		-- the outline: free tables while leading, until this one is set
		local want = if size and free and not c.items then 1 else 0
		c.alpha = math.clamp(c.alpha + (if want > c.alpha then dt else -dt) / T.Fade, 0, 1)
		c.glow.Adornee = model
		c.glow.Enabled = c.alpha > 0 and model ~= nil
		if c.glow.Enabled then
			local fill = T.Fill[1] + (T.Fill[2] - T.Fill[1]) * breath
			local line = T.Outline[1] + (T.Outline[2] - T.Outline[1]) * breath
			c.glow.FillTransparency = 1 - c.alpha * (1 - fill)
			c.glow.OutlineTransparency = 1 - c.alpha * (1 - line)
		end
		-- the things drop in
		for _, it in c.items or {} do
			local u = now - it.at
			local show = u >= 0
			if show ~= it.shown then
				it.shown = show
				it.model.Parent = if show then folder else nil
				it.last = nil
			end
			if show then
				local off = drop(u)
				if off ~= it.last then
					it.last = off
					it.model:PivotTo(it.base + Vector3.new(0, off, 0))
				end
			end
		end
		-- stools slide out for the group, and tuck back in once they sit (they sit on the stool spots)
		if c.items and not free and not c.tucked then
			c.tucked = true
			for _, p in c.pulls do
				if p.part.Parent then
					placeStool(p.part, p.base)
				end
			end
		elseif c.items and free then
			-- written every frame on purpose: the stools are the server's and AuthorityMode rolls a client move back at
			-- the next step, so a stool left alone snaps back to its place
			for _, p in c.pulls do
				local e = easeOutBack((now - p.at) / T.PullTime)
				placeStool(
					p.part,
					CFrame.new(p.base.Position + p.dir * T.PullOut * e)
						* CFrame.Angles(0, math.rad(T.PullYaw * p.sign * e), 0)
						* p.base.Rotation
				)
			end
		end
	end
end

function TableCueController:KnitStart()
	local f = Instance.new("Folder")
	f.Name = "TableCue"
	f.Parent = workspace
	folder = f
	-- a served dish stands where the empty setting was: whatever it would stand in goes
	CollectionService:GetInstanceAddedSignal("TableFood"):Connect(function(food)
		local size = food:GetAttribute("Size")
		if not (food:IsA("Model") and typeof(size) == "Vector3") then
			return
		end
		local half = Vector3.new(size.X / 2, size.Y, size.Z / 2)
		local lo, hi = placedBox(food:GetPivot(), -half, half)
		for _, c in cues do
			local items = c.items or {}
			for i = #items, 1, -1 do
				if depth(items[i].lo, items[i].hi, lo, hi) > 0 then
					items[i].model:Destroy()
					table.remove(items, i)
				end
			end
		end
	end)
	CollectionService:GetInstanceRemovedSignal("DiningTable"):Connect(function(part)
		local c = cues[part :: BasePart]
		if c then
			clearSet(c)
			c.glow:Destroy()
			cues[part :: BasePart] = nil
		end
	end)
	RunService.Heartbeat:Connect(step)
end

return TableCueController
