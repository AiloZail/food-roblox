--# selene: allow(global_usage)
-- Lab: รับแขก ขั้น 5 "เดินตาม + โต๊ะว่างเด่น" (design/night-greet.md). Not game code.
-- The player has taken a group and walks into the dining room at night; the group follows. From first person the
-- player must see at a glance which tables are free AND have enough seats for the group, while other groups sit and
-- eat, with no words and no floating UI. Three looks on the real shop, real tables, real night light (option B):
--   A  pendant lamp over every table: tables in use keep a soft light; free tables are dark until you lead a group
--      in, then the lamps over the free tables that seat the group flick on (nearest first) and pool warm light on
--      the cloth. A table too small stays dark. (HangingLamp, approved model from W-street-restaurant.)
--   B  the table gets set for you: on every free table that fits, one place per guest pops on (plate + glass +
--      spoon-and-fork, glass + spoon-and-fork at the ends) and that many stools slide out from the table, so the
--      table also says "for how many". Too small: nothing set. (PlateRound, WaterGlass, Cutlery, approved Q set.)
--   C  the game's own "you can use this" glow (Icons.Glow, the white Highlight the prompt already uses), soft and
--      breathing, on every free table that fits; the table you walk up to still gets the normal strong glow.
-- Every option: tables in use have guests sitting and eating (RicePlate + glass), the group follows the player in
-- single file at the top of the front steps, looking round the shop (HappyLook / HappyPoint / HappyChat).
-- Tables: the real ShopTable models (workspace.KruaMap, attribute Kind = "ShopTable", ArrangeId "TableN") where
-- they are; tables still locked at this shop level are added as lab copies at their Layout spot
-- (GameState.Layout, else Layout.Shop.Default), skipped if that spot overlaps a real table.
-- Run in the Client datamodel (execute_luau) during Play. API:
--   _G.FollowLab.build("A"|"B"|"C"|"CB", opts?)  -- CB: C glow from the door, B settings on opts.near when you reach it; cam("near")
--    -- opts: group (1-6, default 3), tables (default 8),
--                                           -- occupied {indices} (default {1,4,5,8}), small {indices} = 2-seat
--                                           -- tables (default {6}), real (keep real customers, default false),
--                                           -- movePlayer (stand the character at the top of the steps, default true)
--   _G.FollowLab.group(n) / .occupy({..}) / .small({..})  -- change one thing and rebuild the current option
--   _G.FollowLab.lead()        -- replay the moment the group comes in (cue off -> on), then it stays on
--   _G.FollowLab.frame(t)      -- freeze at t seconds after the lead starts (t < 0 = before), for stills
--   _G.FollowLab.live()        -- unfreeze
--   _G.FollowLab.cam("show"|"back"|"fp"|"fpR"|nil) -- hold the camera (fp = first person from the top of the steps,
--                                                 -- left half of the room; fpR = right half), nil gives it back
--   _G.FollowLab.check()       -- box test: every lab part against the shop/tables and each other; prints hits
--   _G.FollowLab.clear()       -- removes everything, puts back stools, Phase, customers, camera

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = (ReplicatedStorage :: any).Shared
local Look = require(Shared.Config.CustomerLook) :: any
local L = require(Shared.Config.Layout) :: any
local Icons = require(Shared.Config.Icons) :: any
local Models = Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local ModelAnimator = require(Models.ModelAnimator) :: any

local S = L.Shop
local FLOOR = S.FloorY
local ENTRY = Vector3.new(S.Entries.Dining[1], FLOOR, S.Entries.Dining[2]) -- top of the front steps
local EYE = 4.7 -- first-person eye above the floor (PROFILE 11/12)
local FOLDER = "Lab_Follow"
-- the Shop5FullK ceiling boards are at y 18.77 over every default table spot (checked from the model data);
-- used only when no ceiling part is found above a lamp
local CEILING_FALLBACK = FLOOR + 16
local CLOTH_FALLBACK = 3.93 -- ShopTable top 0.72 m x 4.5 x TableScale 1.2 + cloth, studs above the floor

local Lab = {}

-- every number a look uses, so the lead can tune live: _G.FollowLab.K.Spot.Brightness = 3; FollowLab.build("A")
local K = {
	Tol = 0.02, -- studs of overlap the box test forgives (touching faces)
	Gap = 0.02, -- studs between the cloth and anything set on it (no flicker)
	Stagger = 0.15, -- seconds between one fitting table's cue and the next (nearest to the player first)
	-- A: pendant lamp
	LampRoot = 6.9, -- model root above the floor: bulb bottom at floor + 8.0 (3.3 over the eye), shade clear of heads
	LampBusy = 0.55, -- light level over a table in use (1 = a free table that fits)
	Spot = { Brightness = 2.6, Range = 12, Angle = 100 }, -- the pool on the cloth
	Halo = { Brightness = 0.9, Range = 6 }, -- the glow round the shade
	LampColor = Color3.fromRGB(255, 205, 130), -- same warm as Layout.Shop.Lamp
	BulbOff = Color3.fromRGB(150, 145, 132),
	-- B: place settings
	SeatStagger = 0.1, -- seconds between one place and the next on the same table
	PlateScale = 0.75, -- PlateRound 1.56 -> 1.17 studs: fits the long side clear of the condiment caddy
	GlassScale = 0.9,
	CutleryScale = 0.55,
	RiceScale = 0.75,
	PullOut = 0.9, -- studs a stool slides out from the table
	PullYaw = 18, -- degrees it turns as it slides
	-- C: glow
	Fill = { 0.94, 0.84 }, -- Highlight fill transparency, breathing between these
	Outline = { 0.55, 0.2 },
	Breath = 1.6, -- seconds per breath
	-- CB: glow from the door (C), the table you walk up to gets set (B) and its glow fades
	NearAt = 2.5, -- seconds after the cue that the player reaches the chosen table (mock: a fixed time)
	NearFade = 0.4, -- seconds the glow of the chosen table takes to fade once it is set
	NearBack = 7, -- studs the "near" view stands back from the chosen table, toward the door
}
Lab.K = K

local opts = {
	group = 3,
	tables = 8,
	occupied = { 1, 4, 5, 8 },
	small = { 6 },
	real = false,
	movePlayer = true,
	near = 2, -- CB: the fitting table the player walks up to (Table2 = the real table nearest the door)
}
Lab.opts = opts

-- the following group: no two hat wearers (Tourist, Otter: 4.5-stud brims) next to each other in the file
local FOLLOW_KINDS =
	{ "CustStudent", "CustTourist", "CustGranny", "CustOtter", "CustMonkey", "CustFisher" }
local FOLLOW_CLIPS =
	{ "HappyLook", "HappyPoint", "HappyLook", "HappyChat", "HappyLook", "HappyPoint" }
local BUSY_SIZES = { 2, 4, 3, 2, 4, 3, 2, 4, 3, 2 } -- guests at each table in use, in order
local SEAT_ORDER = { 1, 3, 2, 4 } -- a pair sits facing each other (game: CustomerService:_seat 1 +z, 2 +x, 3 -z, 4 -x)
local SMALL_SEATS = { 1, 3 }

local option = "A"
local folder: Folder? = nil
local tables: { any } = {}
local lamps: { any } = {}
local items: { any } = {} -- B: things that pop onto the table
local pulls: { any } = {} -- B: stools that slide out
local glows: { any } = {} -- C
local guests: { any } = {}
local undo: { any } = {} -- { inst, prop, value } put back by clear
local hidden: { Instance } = {}
local live: RBXScriptConnection? = nil
local clock, gtime = 5, 0
local frozen: number? = nil
local camBound = false
local camHide = false
local savedFov: number? = nil
local phaseSaved, savedPhase = false, nil :: any
local boundsCache: { [string]: { Vector3 } } = {}

-- boxes --------------------------------------------------------------------------------------------------------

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

-- smallest overlap of two boxes over the three axes: > 0 means they go into each other by that much
local function depth(a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3): number
	return math.min(
		math.min(a1.X, b1.X) - math.max(a0.X, b0.X),
		math.min(a1.Y, b1.Y) - math.max(a0.Y, b0.Y),
		math.min(a1.Z, b1.Z) - math.max(a0.Z, b0.Z)
	)
end

local function visibleParts(inst: Instance): { BasePart }
	local out = {}
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.99 then
			table.insert(out, d)
		end
	end
	return out
end

local function boundsOf(parts: { BasePart }): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in parts do
		local a, b = box(p)
		lo, hi = lo:Min(a), hi:Max(b)
	end
	return lo, hi
end

-- world box of a local box [lo, hi] placed at cf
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

-- every visible map part in and around the dining room (shop, tables, stools, lanterns, posts)
local REGION0 = Vector3.new(-100, FLOOR - 1, -34)
local REGION1 = Vector3.new(-8, 30, 40)
local function worldParts(): { any }
	local out = {}
	local root = workspace:FindFirstChild("KruaMap")
	if not root then
		return out
	end
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.99 then
			local lo, hi = box(d)
			if depth(lo, hi, REGION0, REGION1) > 0 then
				table.insert(out, { p = d, lo = lo, hi = hi })
			end
		end
	end
	return out
end

local function ceilingAt(world: { any }, x: number, z: number): number
	local best = math.huge
	for _, w in world do
		if
			w.lo.Y > FLOOR + 12 -- ceiling boards and beams; the shop lanterns hang lower (y 11.4-13.2)
			and w.lo.Y < best
			and w.lo.X <= x
			and w.hi.X >= x
			and w.lo.Z <= z
			and w.hi.Z >= z
		then
			best = w.lo.Y
		end
	end
	return if best < math.huge then best else CEILING_FALLBACK
end

local function ground(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local skip = {}
	for _, inst in { folder, workspace:FindFirstChild("Customers"), Players.LocalPlayer.Character } do
		if inst then
			table.insert(skip, inst)
		end
	end
	params.FilterDescendantsInstances = skip
	local hit = workspace:Raycast(Vector3.new(x, 40, z), Vector3.new(0, -80, 0), params)
	return if hit then hit.Position.Y else 0
end

-- small helpers ------------------------------------------------------------------------------------------------

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

local function easeOutBack(x: number): number
	x = math.clamp(x, 0, 1)
	local c1 = 1.70158
	return 1 + (c1 + 1) * (x - 1) ^ 3 + c1 * (x - 1) ^ 2
end

local function remember(inst: Instance, prop: string)
	table.insert(undo, { inst, prop, (inst :: any)[prop] })
end

local function has(list: { number }, v: number): boolean
	return table.find(list, v) ~= nil
end

local function seatCF(centre: Vector3, s: number): CFrame
	local a = (s - 1) * math.pi / 2
	local pos = centre + Vector3.new(math.sin(a), 0, math.cos(a)) * Look.SeatRadius
	return CFrame.lookAt(pos, Vector3.new(centre.X, pos.Y, centre.Z))
end

local function data(kind: string): any
	local m = Models:FindFirstChild(kind .. "Data")
	assert(m, `[FollowLab] no model {kind}Data`)
	return require(m) :: any
end

local function freeze(m: Model)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false
		end
	end
end

-- a static stud model (plate, glass, table) built at the origin, scaled, anchored; returns its local box
local function prop(kind: string, scale: number): (Model, Vector3, Vector3)
	local m = ModelBuild(data(kind), CFrame.new(), kind) :: Model
	if scale ~= 1 then
		m:ScaleTo(scale)
	end
	freeze(m)
	local key = `{kind}@{scale}`
	local b = boundsCache[key]
	if not b then
		local lo, hi = boundsOf(visibleParts(m))
		b = { lo, hi }
		boundsCache[key] = b
	end
	return m, b[1], b[2]
end

-- tables -------------------------------------------------------------------------------------------------------

local function layoutMap(): { [string]: any }
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	local raw = gs and gs:GetAttribute("Layout")
	if typeof(raw) == "string" then
		local ok, map = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(map) == "table" then
			return map
		end
	end
	return {}
end

local function realTables(): { [number]: any }
	local out = {}
	local root = workspace:FindFirstChild("KruaMap") or workspace
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Kind") == "ShopTable" then
			local id = d:GetAttribute("ArrangeId")
			local i = if typeof(id) == "string"
				then tonumber(string.match(id, "^Table(%d+)$"))
				else nil
			if i then
				local stools = {}
				for s = 1, 4 do
					local st = root:FindFirstChild(`Table{i}Stool{s}`, true)
					if st and st:IsA("BasePart") then
						stools[s] = st
					end
				end
				out[i] = { model = d, stools = stools }
			end
		end
	end
	return out
end

local function realSeated(): { [number]: boolean }
	local out = {}
	for _, a in CollectionService:GetTagged("Customer") do
		local t = a:GetAttribute("Table")
		if typeof(t) == "number" and a:GetAttribute("Seated") == true then
			out[t] = true
		end
	end
	return out
end

local function stoolPart(name: string, seat: CFrame, parent: Instance): Part
	-- the same plain red stool the game puts at every seat (CustomerService:KnitStart)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Look.StoolSize
	p.Color = Color3.fromRGB(230, 70, 60)
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = CFrame.new(seat.Position + Vector3.new(0, Look.SeatHeight - Look.StoolSize.Y / 2, 0))
	p.Parent = parent
	return p
end

local function collectTables()
	local f = folder :: Folder
	local real = realTables()
	local seatedReal = if opts.real then realSeated() else {}
	local lay = layoutMap()
	local size = S.Sizes.Table
	tables = {}
	local count = opts.tables
	for i in real do -- a real table past `tables` is still in the room: it joins in
		count = math.max(count, i)
	end
	for i = 1, count do
		local t: any = { index = i, stools = {}, placed = {} }
		local r = real[i]
		if r then
			t.model, t.real, t.stools = r.model, true, r.stools
			t.cf = r.model:GetPivot()
		else
			local spot = lay[`Table{i}`] or S.Default[`Table{i}`]
			if not spot then
				continue
			end
			local clash = false
			for _, o in tables do
				if
					math.abs(o.cf.X - spot[1]) < size[1]
					and math.abs(o.cf.Z - spot[2]) < size[2]
				then
					clash = true
				end
			end
			for _, o in real do
				local p = o.model:GetPivot()
				if math.abs(p.X - spot[1]) < size[1] and math.abs(p.Z - spot[2]) < size[2] then
					clash = true
				end
			end
			if clash then
				warn(`[FollowLab] Table{i}: its Layout spot overlaps a real table, left out`)
				continue
			end
			t.cf = CFrame.new(spot[1], FLOOR, spot[2])
				* CFrame.Angles(0, (spot[3] or 0) * math.pi / 2, 0)
			local m = prop("ShopTable", S.TableScale)
			m.Name = `LabTable{i}`
			m:PivotTo(t.cf)
			m.Parent = f
			t.model, t.real = m, false
		end
		t.centre = Vector3.new(t.cf.X, FLOOR, t.cf.Z)
		t.seats = if has(opts.small, i) then SMALL_SEATS else SEAT_ORDER
		for s = 1, 4 do
			local seat = seatCF(t.centre, s)
			local used = table.find(t.seats, s) ~= nil
			if t.real then
				local st = t.stools[s]
				if st and not used then -- a 2-seat table: the end stools go away (lab only)
					remember(st, "Transparency")
					st.Transparency = 1
					t.stools[s] = nil
				end
			elseif used then
				t.stools[s] = stoolPart(`Table{i}Stool{s}`, seat, f)
			end
		end
		t.busy = has(opts.occupied, i) or seatedReal[i] == true
		t.state = if t.busy then "busy" elseif #t.seats >= opts.group then "fit" else "small"
		table.insert(tables, t)
	end
	-- fitting tables light up nearest first
	local fit = {}
	for _, t in tables do
		if t.state == "fit" then
			table.insert(fit, t)
		end
	end
	table.sort(fit, function(a, b)
		return (a.centre - ENTRY).Magnitude < (b.centre - ENTRY).Magnitude
	end)
	for rank, t in fit do
		t.delay = (rank - 1) * K.Stagger
	end
end

-- the cloth height and the things already standing on it (condiment caddy, tissue, chopstick cup)
local function readTop(t: any)
	local parts = visibleParts(t.model)
	local p = (t.cf * CFrame.new(0.9, 0, 1.0)).Position -- a bare spot on the cloth
	local top = -math.huge
	for _, q in parts do
		local lo, hi = box(q)
		if
			lo.X <= p.X
			and hi.X >= p.X
			and lo.Z <= p.Z
			and hi.Z >= p.Z
			and hi.Y < t.cf.Y + 5
			and hi.Y > top
		then
			top = hi.Y
		end
	end
	if top == -math.huge then
		top = t.cf.Y + CLOTH_FALLBACK
	end
	t.clothTop = top
	t.clutter = {}
	for _, q in parts do
		local lo, hi = box(q)
		if lo.Y > top - 0.05 then
			table.insert(t.clutter, { lo, hi })
		end
	end
end

-- the places at seat s on table t, in the table's own frame: { kind, scale, position, axis }
-- long side (local +-z): plate in front, glass to the diner's right, spoon-and-fork to the left
-- end (local +-x, 0.6 studs of bare cloth past the chopstick cup): glass and spoon-and-fork only
local function places(t: any, s: number, eating: boolean): { any }
	local a = (s - 1) * math.pi / 2
	local d = t.cf:VectorToObjectSpace(Vector3.new(math.sin(a), 0, math.cos(a)))
	local long = math.abs(d.Z) >= math.abs(d.X)
	local n = if long then Vector3.new(0, 0, math.sign(d.Z)) else Vector3.new(math.sign(d.X), 0, 0)
	local r = (-n):Cross(Vector3.yAxis) -- the diner faces -n
	local out = {}
	if long then
		if eating then
			table.insert(out, { "RicePlate", K.RiceScale, n * 1.0 - r * 0.25, nil })
		else
			table.insert(out, { "PlateRound", K.PlateScale, n * 1.0 - r * 0.25, nil })
			table.insert(out, { "Cutlery", K.CutleryScale, n * 0.95 - r * 1.35, n })
		end
		table.insert(out, { "WaterGlass", K.GlassScale, n * 1.05 + r * 0.8, nil })
	else
		table.insert(out, { "WaterGlass", K.GlassScale, n * 2.1 + r * 0.6, nil })
		if not eating then
			table.insert(out, { "Cutlery", K.CutleryScale, n * 2.08 - r * 0.6, n })
		end
	end
	return out
end

-- puts one thing on the cloth; nil (and a warning) if it would go into something already there
local function placeOn(
	t: any,
	kind: string,
	scale: number,
	at: Vector3,
	axis: Vector3?
): (Model?, CFrame?)
	local m, lo, hi = prop(kind, scale)
	local turn = if axis then CFrame.fromMatrix(Vector3.zero, axis, Vector3.yAxis) else CFrame.new()
	local cf = t.cf * CFrame.new(at.X, t.clothTop - t.cf.Y + K.Gap - lo.Y, at.Z) * turn
	local a, b = placedBox(cf, lo, hi)
	for _, c in t.clutter do
		if depth(a, b, c[1], c[2]) > K.Tol then
			warn(
				`[FollowLab] Table{t.index}: {kind} would go into the table's own things, left out`
			)
			m:Destroy()
			return nil, nil
		end
	end
	for _, c in t.placed do
		if depth(a, b, c[1], c[2]) > K.Tol then
			warn(`[FollowLab] Table{t.index}: {kind} would go into another place setting, left out`)
			m:Destroy()
			return nil, nil
		end
	end
	table.insert(t.placed, { a, b })
	m:PivotTo(cf)
	return m, cf
end

-- guests -------------------------------------------------------------------------------------------------------

local function clipOr(anim: any, names: { string }): string
	for _, n in names do
		if anim.Clips[n] then
			return n
		end
	end
	return "Idle"
end

local function guest(
	kind: string,
	pos: Vector3,
	rot: CFrame,
	seated: boolean,
	clips: { string },
	offset: number
)
	local d = data(kind)
	local cm = Models:FindFirstChild(kind .. "Clips")
	local c = require(cm :: any) :: any
	local all = table.clone(c.Clips)
	local w = Models:FindFirstChild(kind .. "Wait")
	if w then
		for name, clip in (require(w :: any) :: any).Clips do
			all[name] = clip
		end
	end
	local model = ModelBuild(d, CFrame.new(), kind) :: Model
	model.Name = if seated then `Seated_{kind}` else `Follow_{kind}`
	model.Parent = folder
	local anim = ModelAnimator.new(model, d, { Bones = c.Bones, Clips = all })
	local legs, legY = {}, 0
	for _, m in (model:FindFirstChild("Joints") :: Folder):GetChildren() do
		if string.sub(m.Name, 1, 4) == "leg." then
			table.insert(legs, m)
		end
	end
	for _, b in d.Bones do
		if string.sub(b[1], 1, 4) == "leg." then
			legY = b[3].Y
		end
	end
	table.insert(guests, {
		model = model,
		anim = anim,
		pos = pos,
		rot = rot,
		seated = seated,
		legs = legs,
		legY = legY,
		clip = clipOr(anim, clips),
		offset = offset,
	})
end

local function poseGuest(g: any, gt: number)
	g.anim:Play(g.clip, true, 0)
	g.anim:Step(gt + g.offset)
	local lift = 0
	if g.seated then -- as CustomerController: hips onto the stool, legs forward
		lift = Look.SeatHeight - g.legY
		local bend = CFrame.Angles(math.rad(Look.LegSitAngle), 0, 0)
		for _, m in g.legs do
			m.Transform = bend
		end
	end
	g.model:PivotTo(CFrame.new(g.pos + Vector3.new(0, lift, 0)) * g.rot)
end

-- tables in use: guests eating on their stools, rice plates and glasses in front of them
local function dressBusy()
	local rng = Random.new(5)
	local n = 0
	for _, t in tables do
		if t.state ~= "busy" then
			continue
		end
		if t.real and opts.real and realSeated()[t.index] then
			continue -- real guests already sit here
		end
		n += 1
		local count = math.min(#t.seats, BUSY_SIZES[(n - 1) % #BUSY_SIZES + 1])
		for k = 1, count do
			local s = t.seats[k]
			local seat = seatCF(t.centre, s)
			local kind = Look.Kinds[rng:NextInteger(1, #Look.Kinds)]
			guest(
				kind,
				seat.Position,
				seat.Rotation,
				true,
				{ "Eat", "HappyRest" },
				rng:NextNumber(0, 3)
			)
			for _, p in places(t, s, true) do
				local m = placeOn(t, p[1], p[2], p[3], p[4])
				if m then
					m.Parent = folder
				end
			end
		end
	end
end

-- the group following the player in single file down the front steps (Look.FollowGap / FollowSpacing)
local function buildFollowers()
	local rng = Random.new(11)
	for k = 1, opts.group do
		local back = Look.FollowGap + (k - 1) * Look.FollowSpacing
		local x = ENTRY.X + (if k % 2 == 0 then 0.5 else -0.4)
		local z = ENTRY.Z + back
		local pos = Vector3.new(x, ground(x, z), z)
		local rot = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
			* CFrame.Angles(0, math.rad(rng:NextNumber(-25, 25)), 0)
		local kind = FOLLOW_KINDS[(k - 1) % #FOLLOW_KINDS + 1]
		guest(
			kind,
			pos,
			rot,
			false,
			{ FOLLOW_CLIPS[(k - 1) % #FOLLOW_CLIPS + 1], "HappyRest" },
			rng:NextNumber(0, 2)
		)
	end
end

-- A: pendant lamps ---------------------------------------------------------------------------------------------

local LAMP_SPOTS =
	{ -- table-local x, z tried in turn until the lamp's column up to the ceiling is clear
		Vector3.new(0, 0, 0),
		Vector3.new(1.2, 0, 0),
		Vector3.new(-1.2, 0, 0),
		Vector3.new(0, 0, 1.2),
		Vector3.new(0, 0, -1.2),
		Vector3.new(2, 0, 0.8),
		Vector3.new(-2, 0, -0.8),
	}

local function buildLamps(world: { any })
	local d = data("HangingLamp")
	local clips = require(Models.HangingLampClips :: any) :: any
	for _, t in tables do
		local m = ModelBuild(d, CFrame.new(), "HangingLamp") :: Model
		local lo, hi = boundsOf(visibleParts(m))
		local y = FLOOR + K.LampRoot
		local at, ceil
		for _, off in LAMP_SPOTS do
			local p = (t.cf * CFrame.new(off)).Position
			local c = ceilingAt(world, p.X, p.Z)
			local a = Vector3.new(p.X + lo.X, y + lo.Y, p.Z + lo.Z)
			local b = Vector3.new(p.X + hi.X, c - 0.03, p.Z + hi.Z)
			local blocked = false
			for _, w in world do
				if depth(a, b, w.lo, w.hi) > K.Tol then
					blocked = true
					break
				end
			end
			if not blocked then
				at, ceil = p, c
				break
			end
		end
		if not at then
			warn(`[FollowLab] Table{t.index}: no clear spot over the table for a lamp, left out`)
			m:Destroy()
			continue
		end
		m.Name = `Lamp{t.index}`
		m:PivotTo(CFrame.new(at.X, y, at.Z))
		-- cord from the top of the chain to the ceiling
		local top = y + hi.Y
		local cord = Instance.new("Part")
		cord.Name = "Cord"
		cord.Size = Vector3.new(0.1, math.max(0.1, ceil - top), 0.1)
		cord.CFrame = CFrame.new(at.X, (top + ceil) / 2, at.Z)
		cord.Color = Color3.fromRGB(35, 33, 36)
		cord.Material = Enum.Material.SmoothPlastic
		cord.Anchored, cord.CanCollide, cord.CanQuery, cord.CanTouch = true, false, false, false
		cord.Parent = m
		-- light source in the bulb: a pool down onto the cloth + a soft halo round the shade
		local src = Instance.new("Part")
		src.Name = "LightSource"
		src.Size = Vector3.one * 0.2
		src.Transparency = 1
		src.CFrame = CFrame.new(at.X, y + lo.Y + 0.15, at.Z)
		src.Anchored, src.CanCollide, src.CanQuery, src.CanTouch = true, false, false, false
		src.Parent = m
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Bottom
		spot.Color, spot.Range, spot.Angle, spot.Shadows =
			K.LampColor, K.Spot.Range, K.Spot.Angle, false
		spot.Parent = src
		local halo = Instance.new("PointLight")
		halo.Color, halo.Range, halo.Shadows = K.LampColor, K.Halo.Range, false
		halo.Parent = src
		local bulbs = {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and (p.Name == "LB" or p.Name == "LT") then
				table.insert(bulbs, { part = p, color = p.Color })
			end
		end
		m.Parent = folder
		table.insert(lamps, {
			table = t,
			model = m,
			anim = ModelAnimator.new(m, d, clips),
			spot = spot,
			halo = halo,
			bulbs = bulbs,
			on = nil :: boolean?,
			offset = (t.index * 1.37) % 5,
		})
	end
end

local function lampLevel(t: any, time: number): number
	if t.state == "busy" then
		return K.LampBusy
	elseif t.state ~= "fit" or time < t.delay then
		return 0
	end
	local u = time - t.delay -- flick, off, flick, then on with a small overshoot
	if u < 0.05 then
		return 1
	elseif u < 0.13 then
		return 0
	elseif u < 0.18 then
		return 0.7
	elseif u < 0.28 then
		return 0.05
	end
	return 1 + 0.35 * math.exp(-(u - 0.28) * 5)
end

local function poseLamp(l: any, time: number, gt: number)
	local level = lampLevel(l.table, time)
	l.spot.Brightness = K.Spot.Brightness * level
	l.halo.Brightness = K.Halo.Brightness * level
	l.spot.Enabled, l.halo.Enabled = level > 0.01, level > 0.01
	local on = level > 0.3
	if on ~= l.on then
		l.on = on
		for _, b in l.bulbs do
			b.part.Material = if on then Enum.Material.Neon else Enum.Material.SmoothPlastic
			b.part.Color = if on then b.color else K.BulbOff
		end
	end
	l.anim:Play("Idle", true, 0)
	l.anim:Step(gt + l.offset)
end

-- B: the table is set ------------------------------------------------------------------------------------------

local function buildSettings(only: number?, extra: number?)
	for _, t in tables do
		if t.state ~= "fit" or (only and t.index ~= only) then
			continue
		end
		for k = 1, opts.group do
			local s = t.seats[k]
			local delay = t.delay + (extra or 0) + (k - 1) * K.SeatStagger
			local st = t.stools[s]
			if st then
				local a = (s - 1) * math.pi / 2
				if t.real then
					remember(st, "CFrame")
				end
				table.insert(pulls, {
					part = st,
					base = st.CFrame,
					dir = Vector3.new(math.sin(a), 0, math.cos(a)),
					sign = if k % 2 == 0 then 1 else -1,
					delay = delay,
				})
			end
			for j, p in places(t, s, false) do
				local m, cf = placeOn(t, p[1], p[2], p[3], p[4])
				if m then
					m.Parent = nil -- pops in at its time
					table.insert(items, {
						model = m,
						base = cf,
						delay = delay + 0.1 + (j - 1) * 0.06,
						shown = false,
					})
				end
			end
		end
	end
end

local function drop(u: number): number -- fall from 1.2 studs, one small bounce
	if u < 0.16 then
		return 1.2 * (1 - (u / 0.16) ^ 2)
	elseif u < 0.28 then
		return 0.14 * math.sin(math.pi * (u - 0.16) / 0.12)
	end
	return 0
end

local function poseSettings(time: number)
	for _, it in items do
		local u = time - it.delay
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
	for _, p in pulls do
		local e = easeOutBack((time - p.delay) / 0.25)
		p.part.CFrame = CFrame.new(p.base.Position + p.dir * K.PullOut * e)
			* CFrame.Angles(0, math.rad(K.PullYaw * p.sign * e), 0)
			* p.base.Rotation
	end
end

-- C: glow ------------------------------------------------------------------------------------------------------

local function buildGlows()
	local G = Icons.Glow
	for _, t in tables do
		if t.state == "fit" then
			local h = Instance.new("Highlight")
			h.Name = `Glow{t.index}`
			h.Adornee = t.model
			h.FillColor, h.OutlineColor = G.Color, G.Color
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Enabled = false
			h.Parent = folder
			table.insert(glows, { h = h, table = t })
		end
	end
end

local function poseGlows(time: number, gt: number)
	local b = 0.5 + 0.5 * math.sin(gt * 2 * math.pi / K.Breath)
	for _, g in glows do
		local a = ease((time - g.table.delay) / 0.4)
		if g.fadeAt then
			a *= 1 - ease((time - g.fadeAt) / K.NearFade)
		end
		g.h.Enabled = a > 0
		local fill = K.Fill[1] + (K.Fill[2] - K.Fill[1]) * b
		local line = K.Outline[1] + (K.Outline[2] - K.Outline[1]) * b
		g.h.FillTransparency = 1 - a * (1 - fill)
		g.h.OutlineTransparency = 1 - a * (1 - line)
	end
end

-- run ----------------------------------------------------------------------------------------------------------

local function poseAll(time: number, gt: number)
	for _, l in lamps do
		poseLamp(l, time, gt)
	end
	poseSettings(time)
	poseGlows(time, gt)
	for _, g in guests do
		poseGuest(g, gt)
	end
end

local function setPhase()
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	if not gs then
		warn("[FollowLab] no GameState: night light not set")
		return
	end
	if not phaseSaved then
		phaseSaved, savedPhase = true, gs:GetAttribute("Phase")
	end
	gs:SetAttribute("Phase", "Service") -- LightController blends to the night look (Atmosphere.Night, option B) in 6 s
end

local function hideReal()
	for _, name in { "Customers", "MoodMarks" } do
		local f = workspace:FindFirstChild(name)
		if f then
			table.insert(hidden, f)
			f.Parent = nil
		end
	end
end

local function placePlayer()
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if char and root then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local h = (if hum then hum.HipHeight else 2) + root.Size.Y / 2
		local at = ENTRY + Vector3.new(0, h + 0.05, 0)
		char:PivotTo(CFrame.lookAt(at, at + Vector3.new(0, 0, -1)))
	end
end

local function reset()
	if live then
		live:Disconnect()
		live = nil
	end
	for i = #undo, 1, -1 do
		local u = undo[i]
		pcall(function()
			(u[1] :: any)[u[2]] = u[3]
		end)
	end
	for _, f in hidden do
		f.Parent = workspace
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, f in workspace:GetChildren() do -- left by an earlier load of this script
		if f.Name == FOLDER then
			f:Destroy()
		end
	end
	tables, lamps, items, pulls, glows, guests, undo, hidden = {}, {}, {}, {}, {}, {}, {}, {}
end

function Lab.build(opt: string?, o: { [string]: any }?)
	reset()
	option = string.upper(opt or option)
	for k, v in o or {} do
		(opts :: any)[k] = v
	end
	local f = Instance.new("Folder")
	f.Name = FOLDER
	f.Parent = workspace
	folder = f
	setPhase()
	if not opts.real then
		hideReal()
	end
	if opts.movePlayer then
		placePlayer()
	end
	local world = worldParts()
	collectTables()
	RunService.Heartbeat:Wait() -- the lab tables settle before the cloth is measured
	for _, t in tables do
		readTop(t)
	end
	dressBusy()
	if option == "A" then
		buildLamps(world)
	elseif option == "B" then
		buildSettings()
	elseif option == "C" then
		buildGlows()
	elseif option == "CB" then
		buildGlows()
		local near
		for _, t in tables do
			if t.index == opts.near and t.state == "fit" then
				near = t
			end
		end
		if near then
			buildSettings(near.index, K.NearAt)
			for _, g in glows do
				if g.table == near then
					g.fadeAt = near.delay + K.NearAt + 0.3 -- the settings land, then the glow goes
				end
			end
			local c = near.centre
			local door = Vector3.new(ENTRY.X, c.Y, ENTRY.Z) - c
			local back = if door.Magnitude > 0.1 then door.Unit else Vector3.new(0, 0, 1)
			Lab.Views.near = {
				from = Vector3.new(c.X, FLOOR + EYE, c.Z) + back * K.NearBack,
				at = Vector3.new(c.X, FLOOR + 2.6, c.Z),
				fov = 85,
				hide = true,
			}
		else
			warn(`[FollowLab] CB: Table{opts.near} is not a free table that fits`)
		end
	end
	buildFollowers()
	clock, frozen = 5, nil
	poseAll(clock, gtime)
	live = RunService.Heartbeat:Connect(function(dt)
		if frozen == nil then
			clock += dt
			gtime += dt
		end
		local ft = frozen
		poseAll(if ft ~= nil then ft else clock, if ft ~= nil then ft + 10 else gtime)
	end)
	local lines = {}
	for _, t in tables do
		table.insert(
			lines,
			string.format(
				"Table%d %s (%.0f, %.0f) seats %d %s",
				t.index,
				if t.real then "real" else "lab",
				t.centre.X,
				t.centre.Z,
				#t.seats,
				t.state
			)
		)
	end
	print(`[FollowLab] option {option}, group of {opts.group}:\n  ` .. table.concat(lines, "\n  "))
	return lines
end

function Lab.group(n: number)
	return Lab.build(option, { group = n })
end

function Lab.occupy(list: { number })
	return Lab.build(option, { occupied = list })
end

function Lab.small(list: { number })
	return Lab.build(option, { small = list })
end

function Lab.lead()
	clock, frozen = -0.8, nil
end

function Lab.frame(t: number)
	frozen = t
	poseAll(t, t + 10)
end

function Lab.live()
	frozen = nil
end

-- camera -------------------------------------------------------------------------------------------------------

local EYE_AT = ENTRY + Vector3.new(0, EYE, -0.6)
Lab.Views = {
	-- raised, from the front right corner under the ceiling, over the whole room and the entrance
	show = {
		from = Vector3.new(-19, FLOOR + 12.5, 26.5),
		at = Vector3.new(-62, FLOOR + 0.5, 0),
		fov = 60,
	},
	-- raised, from the back left corner toward the entrance (see the group come in)
	back = {
		from = Vector3.new(-90, FLOOR + 12, -24),
		at = Vector3.new(-48, FLOOR + 1, 22),
		fov = 60,
	},
	-- first person at the top of the front steps (FOV 85 like the game camera, PROFILE 11/12)
	fp = { from = EYE_AT, at = Vector3.new(-72, FLOOR + 3.4, 4), fov = 85, hide = true },
	fpR = { from = EYE_AT, at = Vector3.new(-38, FLOOR + 3.4, 4), fov = 85, hide = true },
}

local function charAlpha(v: number)
	local char = Players.LocalPlayer.Character
	if char then
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") or d:IsA("Decal") then
				(d :: any).LocalTransparencyModifier = v
			end
		end
	end
end

function Lab.cam(view: string?)
	if camBound then
		RunService:UnbindFromRenderStep("zfollowcam")
		camBound = false
	end
	if camHide then
		charAlpha(0)
		camHide = false
	end
	local cam = workspace.CurrentCamera
	if not view then
		cam.CameraType = Enum.CameraType.Custom
		if savedFov then
			cam.FieldOfView = savedFov
			savedFov = nil
		end
		return
	end
	savedFov = savedFov or cam.FieldOfView
	local v = Lab.Views[view]
	assert(v, `[FollowLab] no view {view}`)
	camHide = v.hide == true
	cam.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("zfollowcam", Enum.RenderPriority.Camera.Value + 5, function()
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = v.fov
		cam.CFrame = CFrame.lookAt(v.from, v.at)
		if v.hide then
			charAlpha(1)
		end
	end)
	camBound = true
end

-- box test -----------------------------------------------------------------------------------------------------

-- every lab model (and every stool the lab moved) against the map parts around the dining room and against the
-- other lab models; a seated guest touching a stool is how sitting works and is not reported
function Lab.check(): { string }
	local f = folder
	if not f then
		return {}
	end
	local world = worldParts()
	local groups = {}
	for _, c in f:GetChildren() do
		local parts = if c:IsA("BasePart") then { c :: BasePart } else visibleParts(c)
		if #parts > 0 then
			local lo, hi = boundsOf(parts)
			table.insert(groups, { name = c.Name, parts = parts, lo = lo, hi = hi })
		end
	end
	for _, p in pulls do
		if p.part.Parent ~= f then -- a real stool the lab slid out
			local lo, hi = box(p.part)
			table.insert(
				groups,
				{ name = p.part.Name, parts = { p.part }, lo = lo, hi = hi, real = p.part }
			)
		end
	end
	local hits = {}
	local function skip(a: string, b: string): boolean
		local seat = string.find(a, "^Seated_") or string.find(b, "^Seated_")
		local stool = string.find(a, "Stool") or string.find(b, "Stool")
		return seat ~= nil and stool ~= nil
	end
	local function partHit(parts: { BasePart }, lo: Vector3, hi: Vector3): number
		local worst = 0
		for _, p in parts do
			local a, b = box(p)
			worst = math.max(worst, depth(a, b, lo, hi))
		end
		return worst
	end
	for _, g in groups do
		for _, w in world do
			if
				w.p ~= g.real
				and depth(g.lo, g.hi, w.lo, w.hi) > K.Tol
				and not skip(g.name, w.p.Name)
			then
				local d = partHit(g.parts, w.lo, w.hi)
				if d > K.Tol then
					table.insert(hits, { d, `{g.name} x {w.p:GetFullName()}` })
				end
			end
		end
	end
	for i = 1, #groups do
		for j = i + 1, #groups do
			local a, b = groups[i], groups[j]
			if depth(a.lo, a.hi, b.lo, b.hi) > K.Tol and not skip(a.name, b.name) then
				local worst = 0
				for _, p in b.parts do
					local lo, hi = box(p)
					worst = math.max(worst, partHit(a.parts, lo, hi))
				end
				if worst > K.Tol then
					table.insert(hits, { worst, `{a.name} x {b.name}` })
				end
			end
		end
	end
	table.sort(hits, function(x, y)
		return x[1] > y[1]
	end)
	local out = {}
	for i, h in hits do
		if i > 25 then
			break
		end
		table.insert(out, string.format("%.3f  %s", h[1], h[2]))
	end
	print(`[FollowLab] check: {#hits} overlaps deeper than {K.Tol} studs`)
	for _, line in out do
		print("  " .. line)
	end
	return out
end

function Lab.stop()
	if live then
		live:Disconnect()
		live = nil
	end
end

function Lab.clear()
	reset()
	Lab.cam(nil)
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	if gs and phaseSaved then
		gs:SetAttribute("Phase", savedPhase)
		phaseSaved, savedPhase = false, nil
	end
end
(_G :: any).FollowLab = Lab
return Lab
