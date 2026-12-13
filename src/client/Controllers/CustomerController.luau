--!strict
-- CustomerController - draws the customers. CustomerService owns where each guest is (an invisible anchor tagged
-- "Customer" with attributes Kind, Mood, Table, Seated, Leaving); this builds the guest's stud model locally, walks it
-- to the anchor round the tables (Core.Arrange walk grid, Walk), sits it on the stool and plays the mood: a calm rest
-- clip and random acts per mood (CustomerLook.MoodActs), each guest on its own clock, with mood puffs over the head.
-- Cosmetic only: nothing here replicates or decides anything.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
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
	goal: Vector3?, -- the spot the last replan walked to
	rng: Random,
	mood: string?, -- the mood whose rest/act cycle is running (nil = start it fresh)
	resting: boolean,
	nextAt: number, -- os.clock() when the current rest or act ends
	lastAct: string?,
	fx: ParticleEmitter?,
	mark: Mark?, -- the cartoon mood mark beside the head (CustomerLook.MoodMarks)
	baseSpeed: number, -- this guest's clip speed when not hurrying
	lift: number, -- studs the model sits above g.pos this frame (seated guests sink onto the stool)
	greetStart: number?, -- os.clock() when this guest's greeting starts (taken by the player: Look.Greet)
	greetUntil: number?, -- os.clock() when it ends and the guest walks after the player
	greetFace: CFrame?, -- facing toward the player who took the group
	greetClip: string?, -- the mood's greeting clip, nil = only turn to the player
	greeting: boolean?, -- the clip has started
}

type Mark = {
	mood: string,
	folder: Folder,
	parts: { BasePart },
	offsets: { Vector3 }, -- each block's centre in the mark's frame at scale 1
	sizes: { Vector3 },
	base: { number }, -- each block's own transparency
	phase: number,
}

local templates: { [string]: { model: Model, data: any, clips: any } } = {}
local marksFolder: Folder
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
		local wait = Models:FindFirstChild(kind .. "Wait") -- the waiting acts, in their own module (size cap)
		if wait then
			local all = table.clone(clips.Clips)
			for name, clip in (require(wait :: ModuleScript) :: any).Clips do
				all[name] = clip
			end
			clips = { Bones = clips.Bones, Clips = all }
		end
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
	local was = g.goal or target
	g.goal = target
	if g.anchor:GetAttribute("Leaving") and not fromIn and not toIn then
		-- out of the line: the server moves the spot sideways by the group's slide; walk that slide along the row
		-- this guest is on now (still walking up the line, its spot was ahead of it), then go
		g.path = { Vector3.new(g.pos.X + target.X - was.X, target.Y, g.pos.Z) }
		return
	end
	if fromIn and toIn then
		route(g.pos.X, g.pos.Z, target.X, target.Z)
	elseif toIn then
		-- via the foot of the steps, unless already on them: the route is replanned every time a led group's spot
		-- moves, and sending someone halfway up back down each time left them stuck at the door (user 2026-12-13)
		local onSteps = Vector2.new(g.pos.X - ENTRY[1], g.pos.Z - ENTRY[2]).Magnitude
			<= Look.StepsOut + 0.5
		if not onSteps then
			table.insert(path, Vector3.new(ENTRY[1], FLOOR, ENTRY[2] + Look.StepsOut))
		end
		route(ENTRY[1], ENTRY[2], target.X, target.Z)
	elseif fromIn then
		route(g.pos.X, g.pos.Z, ENTRY[1], ENTRY[2])
		local foot = ENTRY[2] + Look.StepsOut
		table.insert(path, Vector3.new(ENTRY[1], target.Y, foot))
		-- then straight out from the steps to the target's row, and only then sideways (leaving guests skirt the queue)
		if target.Z > foot + 0.5 and math.abs(target.X - ENTRY[1]) > 0.5 then
			table.insert(path, Vector3.new(ENTRY[1], target.Y, target.Z))
		end
	end
	table.insert(path, target)
	g.path = path
end

local function play(g: Guest, clip: string, fade: number?)
	if g.clip ~= clip and g.anim.Clips[clip] then
		g.clip = clip
		return g.anim:Play(clip, true, fade or 0.2)
	end
	return 0
end

-- mood puffs over the head: one emitter per guest, restyled when the mood changes
local function setFx(g: Guest, mood: string?)
	local e = g.fx
	if not e then
		return
	end
	local fx = mood and Look.MoodFx[mood]
	if not fx then
		e.Rate = 0
		return
	end
	e.Texture = fx.Texture
	e.Color = ColorSequence.new(fx.Colors[1], fx.Colors[2])
	e.Size = NumberSequence.new(fx.Size[1], fx.Size[2])
	e.Transparency = NumberSequence.new(fx.Transparency[1], fx.Transparency[2])
	e.Lifetime = NumberRange.new(fx.Life[1], fx.Life[2])
	e.Speed = NumberRange.new(fx.Speed[1], fx.Speed[2])
	e.SpreadAngle = Vector2.new(fx.Spread, fx.Spread)
	e.Rate = fx.Rate
end

local function burst(g: Guest, mood: string, act: string)
	local fx = Look.MoodFx[mood]
	if g.fx and fx and fx.BurstOn[act] then
		g.fx:Emit(fx.Burst)
	end
end

local function between(g: Guest, range: { number }): number
	return g.rng:NextNumber(range[1], range[2])
end

-- ---------- cartoon mood marks (block style B, approved 2026-12-13) ----------
local M = Look.MoodMarks

local function dropMark(g: Guest)
	if g.mark then
		g.mark.folder:Destroy()
		g.mark = nil
	end
end

-- builds the mark for `mood` from its pixel rows: a fill block per cell with a bigger dark block behind it
local function setMark(g: Guest, mood: string?)
	if g.mark and g.mark.mood == mood then
		return
	end
	dropMark(g)
	local rows = mood and M.Pixels[mood]
	if not rows then
		return
	end
	local ink = M.Colors[mood :: string]
	local f = Instance.new("Folder")
	f.Name = mood :: string
	local mark: Mark = {
		mood = mood :: string,
		folder = f,
		parts = {},
		offsets = {},
		sizes = {},
		base = {},
		phase = g.rng:NextNumber(0, 10),
	}
	local w = #rows[1]
	local function block(off: Vector3, size: Vector3, color: Color3)
		local p = Instance.new("Part")
		p.Size = size
		p.Color = color
		p.Material = Enum.Material.SmoothPlastic
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
			true, false, false, false, false
		p.Parent = f
		table.insert(mark.parts, p)
		table.insert(mark.offsets, off)
		table.insert(mark.sizes, size)
		table.insert(mark.base, 0)
	end
	for r, line in rows do
		for c = 1, w do
			local ch = string.sub(line, c, c)
			if ch ~= "." then
				local x, y = (c - (w + 1) / 2) * M.Cell, ((#rows + 1) / 2 - r) * M.Cell
				-- the fill faces the camera on -Z; the outline sits behind it on +Z
				block(
					Vector3.new(x, y, M.EdgeBack),
					Vector3.new(M.Cell + M.Edge, M.Cell + M.Edge, M.EdgeDepth),
					ink[2]
				)
				block(
					Vector3.new(x, y, 0),
					Vector3.new(M.Cell, M.Cell, M.Depth),
					if ch == "o" then M.Highlight else ink[1]
				)
			end
		end
	end
	f.Parent = marksFolder
	g.mark = mark
end

-- moves the mark for time `t`: always turned to the camera, beside the head, with its mood's motion
local function poseMark(g: Guest, t: number, cam: Vector3)
	local mark = g.mark
	if not mark then
		return
	end
	local feet = g.pos + Vector3.new(0, g.lift, 0)
	local flat = Vector3.new(cam.X - feet.X, 0, cam.Z - feet.Z)
	if flat.Magnitude > M.MaxDistance or flat.Magnitude < 1e-3 then
		mark.folder.Parent = nil
		return
	end
	mark.folder.Parent = marksFolder
	local spot = M.Spot[mark.mood]
	local cf = CFrame.lookAt(feet, feet + flat)
		* CFrame.new(spot.X, spot.Y, 0)
		* CFrame.Angles(0, 0, math.rad(M.Tilt))
	local u = t + mark.phase
	local sc, fade = 1, 0
	if mark.mood == "Angry" then
		local A = M.Angry
		local c = u % A.Beat
		local beat = if c < A.BeatLength
			then math.abs(math.sin(c / A.BeatLength * 2 * math.pi))
			else 0
		sc = 1 + A.Pop * beat
		cf = cf
			* CFrame.new(A.Shake * beat * math.sin(u * A.ShakeHz), 0, 0)
			* CFrame.Angles(0, 0, math.rad(A.Tilt * beat))
	elseif mark.mood == "Bored" then
		local B = M.Bored
		local c = (u % B.Cycle) / B.Cycle
		sc = 0.4 + 0.6 * math.clamp(c / B.Grow, 0, 1)
		cf = cf * CFrame.new(0, -B.Fall * math.max(0, c - 0.2) ^ 1.6, 0)
		fade = math.clamp((c - B.FadeFrom) / (1 - B.FadeFrom), 0, 1)
	else
		local H = M.Happy
		sc = 0.85 + H.Twinkle * math.abs(math.sin(u * H.TwinkleHz))
		cf = cf
			* CFrame.new(0, H.Bob * math.sin(u * H.BobHz), 0)
			* CFrame.Angles(0, 0, math.rad(H.Spin * math.sin(u * H.SpinHz)))
	end
	local cfs = table.create(#mark.parts)
	for i, p in mark.parts do
		p.Size = mark.sizes[i] * sc
		cfs[i] = cf * CFrame.new(mark.offsets[i] * sc)
		if mark.mood == "Bored" then
			p.Transparency = mark.base[i] + (1 - mark.base[i]) * fade
		end
	end
	workspace:BulkMoveTo(mark.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

-- room for a big act: an act that swings past this kind's reach (Look.Huddle.ActReach) plays only when every other
-- guest stands clear of that swing, so no arm, stick or tail goes through a neighbour (user 2026-12-13
-- "ห้ามเมื่อมีคนใกล้"); acts that stay inside the kind's Radius always have room
local function roomFor(g: Guest, act: string): boolean
	local H = Look.Huddle
	local kind = g.model.Name
	local reach = (H.ActReach[kind] or {})[act]
	if not reach then
		return true
	end
	for _, o in guests do
		if o ~= g and not o.done then
			local d = o.pos - g.pos
			if Vector2.new(d.X, d.Z).Magnitude < reach + (H.Radius[o.model.Name] or 0) then
				return false
			end
		end
	end
	return true
end

-- the waiting cycle: rest -> a random act (never the same twice running) -> rest -> ...
local function moodStep(g: Guest, mood: string, seated: boolean)
	local set = Look.MoodActs[mood]
	setMark(g, mood)
	if not set then
		play(g, mood) -- Eat, or any mood without acts
		setFx(g, nil)
		g.mood = nil
		return
	end
	local now = os.clock()
	if g.mood ~= mood then
		local from = g.mood
		g.mood = mood
		setFx(g, mood)
		if set.Enter and from == "Happy" and roomFor(g, set.Enter) then
			g.resting, g.lastAct = false, set.Enter
			g.nextAt = now + play(g, set.Enter, Look.ActFade) / g.anim.Speed
			burst(g, mood, set.Enter)
		else
			g.resting = true
			play(g, set.Rest, Look.ActFade)
			g.nextAt = now + g.rng:NextNumber(0, Look.RestSeconds[2]) -- a random first pause: guests never start together
		end
	elseif now >= g.nextAt then
		if g.resting then
			local pool = {}
			for _, a in set.Acts do
				if a ~= g.lastAct and not (seated and Look.StandOnlyActs[a]) and roomFor(g, a) then
					table.insert(pool, a)
				end
			end
			if #pool == 0 then
				g.nextAt = now + between(g, Look.RestSeconds)
				return
			end
			local act = pool[g.rng:NextInteger(1, #pool)]
			g.resting, g.lastAct = false, act
			local loops = g.rng:NextInteger(Look.ActLoops[1], Look.ActLoops[2])
			g.nextAt = now + loops * play(g, act, Look.ActFade) / g.anim.Speed
			burst(g, mood, act)
		else
			g.resting = true
			play(g, set.Rest, Look.ActFade)
			g.nextAt = now + between(g, Look.RestSeconds)
		end
	end
end

-- the player took this guest's group: turn to them, wait for this guest's turn (Guest1 first), greet in the current
-- mood (Look.Greet.Clips), then walk after them; the server has already moved the anchor, the walk just waits
local function startGreet(g: Guest)
	local by = g.anchor:GetAttribute("GreetedBy")
	local player = typeof(by) == "number" and Players:GetPlayerByUserId(by)
	local root = player
		and player.Character
		and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return
	end
	local flat = Vector3.new(root.Position.X - g.pos.X, 0, root.Position.Z - g.pos.Z)
	if flat.Magnitude < 1e-3 then
		return
	end
	local G = Look.Greet
	local index = tonumber(string.match(g.anchor.Name, "%d+")) or 1
	local mood = g.anchor:GetAttribute("Mood")
	local clip = G.Clips[if typeof(mood) == "string" then mood else "Happy"]
	if clip and not g.anim.Clips[clip] then
		clip = nil
	end
	local now = os.clock()
	g.greetFace = CFrame.lookAt(Vector3.zero, flat) -- models face -Z, like lookAt
	g.greetClip = clip
	g.greeting = false
	g.greetStart = now + (index - 1) * G.Stagger
	local seconds = if clip
		then g.anim.Clips[clip].Length / g.anim.Fps / g.baseSpeed
		else G.TurnOnly
	g.greetUntil = g.greetStart + seconds
end

-- one frame of the greeting; false once it is over
local function greetStep(g: Guest): boolean
	local now = os.clock()
	if not g.greetUntil or now >= g.greetUntil then
		if g.greetUntil then
			g.greetUntil, g.greetStart, g.greetClip = nil, nil, nil
			g.mood = nil -- the waiting cycle (or the walk) picks up from here
		end
		return false
	end
	if g.greetClip and not g.greeting and now >= (g.greetStart :: number) then
		g.greeting = true
		g.anim.Speed = g.baseSpeed
		g.clip = g.greetClip
		g.anim:Play(g.greetClip, false, Look.Greet.Fade)
	end
	return true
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
		rng = Random.new(),
		resting = true,
		nextAt = 0,
		lift = 0,
		baseSpeed = 1,
	}
	g.anim.Speed = 1 + g.rng:NextNumber(-Look.SpeedJitter, Look.SpeedJitter)
	g.baseSpeed = g.anim.Speed
	local head = model:FindFirstChild("B_head") :: BasePart?
	if head then
		local at = Instance.new("Attachment")
		at.Name = "MoodFx"
		at.Position = Vector3.new(0, Look.FxHeight, 0)
		at.Parent = head
		local e = Instance.new("ParticleEmitter")
		e.Rate = 0
		e.LightInfluence = 0
		e.Rotation = NumberRange.new(0, 360)
		e.Parent = at
		g.fx = e
	end
	guests[anchor] = g
	-- lets PromptController glow this model when the guest's prompt is shown (local only, never replicated)
	local drawn = Instance.new("ObjectValue")
	drawn.Name = "Drawn"
	drawn.Value = model
	drawn.Parent = anchor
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
	anchor:GetAttributeChangedSignal("GreetedAt"):Connect(function()
		startGreet(g)
	end)
end

local function remove(anchor: Instance)
	local g = guests[anchor :: BasePart]
	if g then
		guests[anchor :: BasePart] = nil
		g.model:Destroy()
		dropMark(g)
	end
end

local function step(g: Guest, dt: number)
	local a = g.anchor
	local seated = false
	local nextPoint = g.path[1]
	if greetStep(g) then
		-- greeting the player who took the group: stand, face them, wai; the walk after them waits
		g.rot = g.rot:Lerp(g.greetFace :: CFrame, math.min(1, dt * Look.TurnSpeed))
	elseif nextPoint then
		local d = nextPoint - g.pos
		local left = (nextPoint - g.pos).Magnitude
		for i = 2, #g.path do
			left += (g.path[i] - g.path[i - 1]).Magnitude
		end
		local speed = if left > Look.CatchUpDistance then Look.CatchUpSpeed else Look.WalkSpeed
		g.anim.Speed = g.baseSpeed * speed / Look.WalkSpeed -- the walk cycle keeps up with the feet
		local move = speed * dt
		-- a corner on the way only has to be passed near, not hit: several guests heading for the same corner
		-- (the foot of the front steps) pushed each other off it and stood there jittering forever (2026-12-13)
		local final = #g.path == 1
		if d.Magnitude <= move or (not final and d.Magnitude <= Look.CornerRadius) then
			if final then
				g.pos = nextPoint
			end
			table.remove(g.path, 1)
		else
			g.pos += d.Unit * move
			local flat = Vector3.new(d.X, 0, d.Z)
			if flat.Magnitude > 1e-3 then -- a straight up/down step has no facing (lookAt would give NaN)
				local face = CFrame.lookAt(Vector3.zero, flat) -- models face -Z, like lookAt
				g.rot = g.rot:Lerp(face, math.min(1, dt * Look.TurnSpeed))
			end
		end
		-- keep walkers from passing through anyone (user 2026-12-13 "มันซ้อนกันละ", "แก้ต่อ"): two walkers are pushed
		-- apart half each to their two WalkRadius; a guest standing in the line is walked round, the walker taking the
		-- whole step aside (seated guests are left to the dining route, which keeps to the aisles between the tables)
		local reach = Look.WalkRadius[g.model.Name] or 0
		for _, o in guests do
			local walking = o.path[1] ~= nil and not o.greetUntil -- mid-wai they stand still, path or not
			if
				o ~= g
				and not o.done
				and o.model.Parent
				and (walking or not o.anchor:GetAttribute("Seated"))
			then
				local other = if walking
					then Look.WalkRadius[o.model.Name]
					else Look.Huddle.Radius[o.model.Name]
				local away = g.pos - o.pos
				away = Vector3.new(away.X, 0, away.Z)
				local gap = away.Magnitude
				-- never kept farther from them than this walk's own end is, so a walker can always arrive, yet never
				-- cuts closer past them than it will stand (a follower's spot can sit just inside the full distance)
				local goal = (g.path[#g.path] or g.pos) - o.pos -- the path is empty on the step it arrives
				local need = math.min(reach + (other or 0), Vector2.new(goal.X, goal.Z).Magnitude)
				if gap < need then
					local dir = if gap > 1e-3
						then away / gap
						else Vector3.new(g.rng:NextNumber(-1, 1), 0, 1).Unit
					g.pos += dir * (need - gap) * (if walking then 0.5 else 1) -- a pair of walkers: half each
					local head = Vector3.new(d.X, 0, d.Z)
					if not walking and head.Magnitude > 1e-3 then
						-- someone standing right in the way: step round them on the side this walker is already on
						-- (pushed straight back it would stand in front of them forever)
						local side = head.Unit:Cross(Vector3.yAxis)
						g.pos += side * (if dir:Dot(side) < 0 then -move else move)
					end
				end
			end
		end
		play(g, "Walk")
		if g.mood then -- arriving restarts the waiting cycle
			g.mood = nil
			setFx(g, nil)
		end
	elseif a:GetAttribute("Leaving") then
		g.anim.Speed = g.baseSpeed
		g.done = true -- out of the door: gone until the server drops the anchor
		g.model.Parent = nil
		dropMark(g)
		return
	else
		g.anim.Speed = g.baseSpeed
		g.rot = g.rot:Lerp(a.CFrame.Rotation, math.min(1, dt * Look.TurnSpeed))
		local mood = a:GetAttribute("Mood")
		seated = a:GetAttribute("Seated") == true
		moodStep(g, if typeof(mood) == "string" then mood else "Happy", seated)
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
	g.lift = lift
	g.model:PivotTo(CFrame.new(g.pos + Vector3.new(0, lift, 0)) * g.rot)
end

function CustomerController:KnitStart()
	folder = Instance.new("Folder")
	folder.Name = "Customers"
	folder.Parent = workspace
	marksFolder = Instance.new("Folder")
	marksFolder.Name = "MoodMarks"
	marksFolder.Parent = workspace
	CollectionService:GetInstanceAddedSignal("Customer"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Customer"):Connect(remove)
	for _, a in CollectionService:GetTagged("Customer") do
		add(a)
	end
	RunService.Heartbeat:Connect(function(dt)
		local t, cam = os.clock(), workspace.CurrentCamera.CFrame.Position
		for _, g in guests do
			if not g.done then
				step(g, dt)
				poseMark(g, t, cam)
			end
		end
	end)
end

return CustomerController
