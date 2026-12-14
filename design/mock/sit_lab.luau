--# selene: allow(global_usage)
-- Lab: รับแขก ขั้น 6 "นั่งลง" (design/night-greet.md). Not game code.
-- The player has led a group to a free table and clicked it. Today every guest walks onto its stool and snaps to the
-- seated pose in one frame. This shows three ways of sitting down, on the real shop, a real table, night light B.
-- Every option: a group of 4 stands beside their stools (each one on the side of its stool, facing the table),
-- then sits one after another (Stagger); after that they sit with the normal seated pose of CustomerController.
--   A  hop up: a small crouch, a hop sideways onto the stool, land seated with a squash and a bounce. Quick, game-like.
--   B  pull the stool: reach down, slide the stool back from the table, step in front of it, sit back onto it, then
--      shuffle in to the table with the stool in two small scoots. As in a real shop; the slowest.
--   C  sit down softly and get ready to eat: slide onto the stool lowering slowly (lean forward, hands to the knees,
--      sit up), then rub the hands together and look round the table. Says "we are ready to order".
-- The poses are set by hand on the joints here; whichever is chosen needs an approved picture before a real clip.
-- Run in the Client datamodel (execute_luau) during Play. API:
--   _G.SitLab.build("A"|"B"|"C", opts?)  -- opts: table (real table index, default the real one nearest the door),
--                                         -- group (1-4, default 4), movePlayer (default true)
--   _G.SitLab.play()       -- replay from the start (loops every K.Loop seconds)
--   _G.SitLab.frame(t)     -- freeze at t seconds after the click, for stills
--   _G.SitLab.live()       -- unfreeze
--   _G.SitLab.cam("fp"|"show"|"side"|nil)  -- fp = the leader's eye beside the table, nil gives the camera back
--   _G.SitLab.check(step?) -- box test over the whole sit, every `step` seconds (default 0.05): guests, stools, table
--   _G.SitLab.clear()      -- removes everything, puts back stools, Phase, customers, camera

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = (ReplicatedStorage :: any).Shared
local Look = require(Shared.Config.CustomerLook) :: any
local L = require(Shared.Config.Layout) :: any
local Models = Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local ModelAnimator = require(Models.ModelAnimator) :: any

local S = L.Shop
local FLOOR = S.FloorY
local ENTRY = Vector3.new(S.Entries.Dining[1], FLOOR, S.Entries.Dining[2]) -- top of the front steps
local EYE = 4.7 -- first-person eye above the floor (PROFILE 11/12)
local FOLDER = "Lab_Sit"

local Lab = {}

-- every number the options use, so the lead can tune live: _G.SitLab.K.Hop = 1.2; SitLab.build("A")
local K = {
	Tol = 0.02, -- studs of overlap the box test forgives (touching faces)
	Stagger = 0.22, -- seconds between one guest starting to sit and the next
	Side = 2.45, -- studs beside the stool a guest stands before sitting (body half 1.45 + stool half 0.8 + gap)
	Loop = 4.5, -- seconds before the sit replays
	LeanLift = 1.2, -- studs from the hips to the front or back of the body (seated lean lifts the body this x sin)
	Start = 0.4, -- seconds after the click before the first guest moves
	-- A
	Crouch = 0.14, -- s
	HopTime = 0.36, -- s in the air
	Hop = 1.25, -- studs over the straight line at the top of the hop (a hanging bag clears the stool)
	Squash = 0.14, -- studs the body rebounds up off the stool after landing
	Bounce = 0.32, -- s of the landing bounce
	-- B
	Reach = 0.3, -- s bending to the stool
	Pull = 1.0, -- studs the stool slides back from the table
	PullTime = 0.3,
	StepIn = 0.3, -- s stepping in front of the pulled stool
	SitBack = 0.4, -- s sitting back onto it
	BackHop = 1.0, -- studs of lift at the middle of sitting back
	Scoot = 0.18, -- s per scoot (two of them)
	-- C
	Slide = 0.5, -- s easing over onto the stool (a low, slow arc: no crouch, no squash)
	Arc = 1.3, -- studs over the straight line at the top (legs, basket and bag clear the stool top)
	Settle = 0.4, -- s leaning in with the hands on the knees, then sitting up
	Rub = 0.9, -- s rubbing the hands
	RubRate = 9, -- rubs per second (radians scale)
	Look = 0.7, -- s looking round the table
}
Lab.K = K

local opts = { table = nil :: number?, group = 4, movePlayer = true, kinds = nil :: { string }? }
local calibrate: (g: any) -> () -- defined after the box test it uses
Lab.opts = opts

local KINDS = { "CustStudent", "CustTourist", "CustGranny", "CustOtter" }
local SEATS = { 1, 3, 2, 4 } -- a pair sits facing each other (CustomerService:_seat 1 +z, 2 +x, 3 -z, 4 -x)

local option = "A"
local folder: Folder? = nil
local theTable: any = nil
local guests: { any } = {}
local undo: { any } = {}
local hidden: { Instance } = {}
local liveConn: RBXScriptConnection? = nil
local clock = 0
local frozen: number? = nil
local camBound, camHide = false, false
local savedFov: number? = nil
local phaseSaved, savedPhase = false, nil :: any

-- helpers ------------------------------------------------------------------------------------------------------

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

local function visibleParts(inst: Instance): { BasePart }
	local out = {}
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 0.99 then
			table.insert(out, d)
		end
	end
	return out
end

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- 0 -> 1 over [a, a + d]
local function span(t: number, a: number, d: number): number
	return math.clamp((t - a) / d, 0, 1)
end

local function remember(inst: Instance, prop: string)
	table.insert(undo, { inst, prop, (inst :: any)[prop] })
end

local function lerp(a: number, b: number, x: number): number
	return a + (b - a) * x
end

-- the table ----------------------------------------------------------------------------------------------------

local function findTable(): any
	local root = workspace:FindFirstChild("KruaMap") or workspace
	local best, bestD = nil, math.huge
	for _, d in root:GetDescendants() do
		if d:IsA("Model") and d:GetAttribute("Kind") == "ShopTable" then
			local id = d:GetAttribute("ArrangeId")
			local i = if typeof(id) == "string"
				then tonumber(string.match(id, "^Table(%d+)$"))
				else nil
			if i and (opts.table == nil or opts.table == i) then
				local p = d:GetPivot().Position
				local dist = (Vector3.new(p.X, FLOOR, p.Z) - ENTRY).Magnitude
				if dist < bestD then
					local stools = {}
					for s = 1, 4 do
						local st = root:FindFirstChild(`Table{i}Stool{s}`, true)
						if st and st:IsA("BasePart") then
							stools[s] = st
						end
					end
					best, bestD = { index = i, model = d, stools = stools, cf = d:GetPivot() }, dist
				end
			end
		end
	end
	assert(best, "[SitLab] no real ShopTable in workspace.KruaMap")
	best.centre = Vector3.new(best.cf.X, FLOOR, best.cf.Z)
	return best
end

local function seatCF(centre: Vector3, s: number): CFrame
	local a = (s - 1) * math.pi / 2
	local pos = centre + Vector3.new(math.sin(a), 0, math.cos(a)) * Look.SeatRadius
	return CFrame.lookAt(pos, Vector3.new(centre.X, pos.Y, centre.Z))
end

-- guests -------------------------------------------------------------------------------------------------------

local function guest(kind: string, s: number, order: number)
	local d = require(Models:FindFirstChild(kind .. "Data") :: any) :: any
	local c = require(Models:FindFirstChild(kind .. "Clips") :: any) :: any
	local model = ModelBuild(d, CFrame.new(), kind) :: Model
	model.Name = `Sit_{kind}`
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			-- only Root stays anchored (as in the game): anchored limbs would never show their joint poses
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		end
	end
	model.Parent = folder
	local anim = ModelAnimator.new(model, d, { Bones = c.Bones, Clips = c.Clips })
	local joints = {}
	for _, m in (model:FindFirstChild("Joints") :: Folder):GetChildren() do
		joints[m.Name] = m
	end
	local legY = 1.65
	for _, b in d.Bones do
		if b[1] == "leg.L" then
			legY = b[3].Y
		end
	end
	local seat = seatCF(theTable.centre, s)
	-- every guest stands on the same hand of its stool (each seat faces the table, so that is the same way round):
	-- one guest per corner, and neighbours never stand in each other
	local side = seat.RightVector
	table.insert(guests, {
		model = model,
		anim = anim,
		joints = joints,
		legY = legY,
		seat = seat,
		out = -seat.LookVector, -- away from the table
		side = side,
		stool = theTable.stools[s],
		stoolCF = theTable.stools[s] and theTable.stools[s].CFrame,
		t0 = K.Start + (order - 1) * K.Stagger,
		offset = order * 0.37,
		seatAdj = 0, -- studs the seated pose sits higher than the game's, so the body rests on the stool (calibrate)
		pull = K.Pull, -- B: studs this guest pulls its stool back (more for a long tail; calibrate)
		backReach = 0.75, -- studs the guest reaches behind its feet (tail, bag; calibrate)
		sideDist = K.Side, -- studs beside the stool it stands (more for a basket on that hand; calibrate)
	})
end

-- the pose of one guest at time t (seconds after the click): where it stands, how low, and joint tweaks
type Pose = {
	pos: Vector3, -- feet on the floor plane (y = FLOOR)
	lift: number, -- studs over the floor the model root is put (seated: SeatHeight - legY)
	sit: number, -- 0 standing .. 1 legs fully forward
	lean: number, -- degrees the body leans forward (+) or back (-)
	arms: number, -- degrees both arms swing forward
	fore: number, -- degrees the forearms bend forward
	rub: number, -- degrees the forearms swing in toward each other (hand rub)
	head: number, -- degrees the head turns (yaw)
	stoolOut: number, -- studs the stool is pulled back from its place
}

local function pose(g: any, t: number): Pose
	local seat, out, side = g.seat.Position, g.out, g.side
	local sitLift = Look.SeatHeight - g.legY + g.seatAdj
	local stand = seat + side * g.sideDist
	local p: Pose = {
		pos = stand,
		lift = 0,
		sit = 0,
		lean = 0,
		arms = 0,
		fore = 0,
		rub = 0,
		head = 0,
		stoolOut = 0,
	}
	local u = t - g.t0
	if u <= 0 then
		return p
	end
	if option == "A" then
		local c = span(u, 0, K.Crouch) -- crouch
		local h = span(u, K.Crouch, K.HopTime) -- hop
		local b = span(u, K.Crouch + K.HopTime, K.Bounce) -- land
		local dip = math.sin(c * math.pi) * 0.25 * (1 - h)
		p.pos = stand:Lerp(seat, ease(h))
		p.sit = ease(h)
		p.lift = lerp(0, sitLift, ease(h)) + math.sin(h * math.pi) * K.Hop - dip
		p.lift += math.sin(b * math.pi) * K.Squash -- a small rebound up off the stool (a dip would go into it)
		p.lean = 12 * math.sin(c * math.pi) - 10 * math.sin(b * math.pi)
		p.arms = 40 * math.sin(h * math.pi) + 18 * math.sin(b * math.pi)
	elseif option == "B" then
		local r = span(u, 0, K.Reach)
		local pull = span(u, K.Reach, K.PullTime)
		local stepIn = span(u, K.Reach + K.PullTime, K.StepIn)
		local sitBack = span(u, K.Reach + K.PullTime + K.StepIn, K.SitBack)
		local t4 = K.Reach + K.PullTime + K.StepIn + K.SitBack
		local s1 = span(u, t4 + 0.05, K.Scoot)
		local s2 = span(u, t4 + 0.1 + K.Scoot, K.Scoot)
		local scoot = (ease(s1) + ease(s2)) / 2
		local back = g.pull * (ease(pull) - scoot)
		p.stoolOut = back
		-- in front of the pulled stool: its front edge (half 0.8, plus room for the lean) less how far the guest
		-- reaches behind (tail, bag).
		-- Step toward the table first, then across, so the body never cuts the corner of the stool
		local front = seat + out * (back - 1.15 - g.backReach)
		local inA, inB = ease(math.min(1, stepIn / 0.4)), ease(math.max(0, (stepIn - 0.4) / 0.6))
		local walk = stand:Lerp(stand + out * (back - 1.15 - g.backReach), inA):Lerp(front, inB)
		p.pos = walk:Lerp(seat + out * back, ease(math.max(0, (sitBack - 0.25) / 0.75))) -- rise a little, then go back
		p.sit = ease(sitBack)
		-- a small lift as it goes back, so the skirt, trousers or tail pass over the stool top, not through it
		p.lift = lerp(0, sitLift, ease(sitBack)) + math.sin(sitBack * math.pi) * K.BackHop
		local reachArm = math.sin(math.min(1, r + pull) * math.pi * 0.5)
			* (1 - math.min(1, stepIn * 2.5)) -- up before stepping in
		p.lean = 28 * reachArm
			+ 14 * math.sin(sitBack * math.pi)
			- 6 * math.sin(s1 * math.pi)
			- 6 * math.sin(s2 * math.pi)
		p.arms = 55 * reachArm + 25 * math.sin(sitBack * math.pi)
		p.fore = 20 * reachArm
	else -- C
		local sl = span(u, 0, K.Slide)
		local st = span(u, K.Slide, K.Settle)
		local tr = K.Slide + K.Settle
		local rub = span(u, tr, K.Rub)
		local lk = span(u, tr + K.Rub, K.Look)
		p.pos = stand:Lerp(seat, ease(sl))
		p.sit = ease(sl)
		p.lift = lerp(0, sitLift, ease(sl)) + math.sin(sl * math.pi) * K.Arc
		p.lean = 18 * math.sin(st * math.pi)
		local hands = math.sin(st * math.pi) -- hands to the knees and back
		local rubOn = math.sin(rub * math.pi) -- hands up together in front, then down
		p.arms = 30 * hands + 62 * rubOn
		p.fore = 15 * hands + 55 * rubOn
		p.rub = rubOn * 10 * math.sin((u - tr) * K.RubRate * math.pi)
		p.head = 28 * math.sin(lk * math.pi * 2)
		p.lean -= 6 * rubOn
	end
	return p
end

Lab.pose = pose -- swappable live while tuning: _G.SitLab.pose = function(g, t) ... end

local function apply(g: any, t: number)
	local p = Lab.pose(g, t)
	local gt = t + g.offset

	g.anim:Play("Idle", true, 0)
	g.anim:Step(gt)
	local J = g.joints
	local function tweak(name: string, cf: CFrame)
		local m = J[name]
		if m then
			m.Transform = m.Transform * cf
		end
	end
	local bend = CFrame.Angles(math.rad(Look.LegSitAngle * p.sit), 0, 0)
	for _, n in { "leg.L", "leg.R" } do
		if J[n] then
			J[n].Transform = bend
		end
	end
	tweak("hips", CFrame.Angles(math.rad(-p.lean), 0, 0))
	tweak("arm.L", CFrame.Angles(math.rad(p.arms), 0, math.rad(-p.rub)))
	tweak("arm.R", CFrame.Angles(math.rad(p.arms), 0, math.rad(p.rub)))
	tweak("fore.L", CFrame.Angles(math.rad(p.fore), 0, 0))
	tweak("fore.R", CFrame.Angles(math.rad(p.fore), 0, 0))
	tweak("head", CFrame.Angles(0, math.rad(p.head), 0))
	-- leaning turns the body about the hips, so a seated guest's skirt, trousers or tail would dip into the stool:
	-- lift it by as much as the lean lowers a point a body-depth from the hips
	local lift = p.lift + p.sit * K.LeanLift * math.abs(math.sin(math.rad(p.lean)))
	g.model:PivotTo(CFrame.new(Vector3.new(p.pos.X, FLOOR + lift, p.pos.Z)) * g.seat.Rotation)
	if g.stool then
		g.stool.CFrame = g.stoolCF + g.out * p.stoolOut
	end
end

local function poseAll(t: number)
	for _, g in guests do
		apply(g, t)
	end
end

-- scene --------------------------------------------------------------------------------------------------------

local function setPhase()
	local gs = ReplicatedStorage:FindFirstChild("GameState")
	if not gs then
		warn("[SitLab] no GameState: night light not set")
		return
	end
	if not phaseSaved then
		phaseSaved, savedPhase = true, gs:GetAttribute("Phase")
	end
	gs:SetAttribute("Phase", "Service") -- LightController blends to night light B in 6 s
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

-- the leader stands where the click happens: beside the table, toward the door
local function leaderSpot(): (Vector3, Vector3)
	local c = theTable.centre
	local door = Vector3.new(ENTRY.X, FLOOR, ENTRY.Z) - c
	local back = if door.Magnitude > 0.1 then door.Unit else Vector3.new(0, 0, 1)
	-- between two seats so the leader does not stand where a guest sits
	local r = CFrame.Angles(0, math.rad(45), 0):VectorToWorldSpace(back)
	local best, bestDot = back, -math.huge
	for k = 0, 3 do
		local v = CFrame.Angles(0, k * math.pi / 2, 0):VectorToWorldSpace(r)
		if v:Dot(back) > bestDot then
			best, bestDot = v, v:Dot(back)
		end
	end
	return c + best * 8.5, c
end

local function placePlayer()
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if char and root then
		local hum = char:FindFirstChildOfClass("Humanoid")
		local h = (if hum then hum.HipHeight else 2) + root.Size.Y / 2
		local at, c = leaderSpot()
		at += Vector3.new(0, h + 0.05, 0)
		char:PivotTo(CFrame.lookAt(at, Vector3.new(c.X, at.Y, c.Z)))
	end
end

local function reset()
	if liveConn then
		liveConn:Disconnect()
		liveConn = nil
	end
	for i = #undo, 1, -1 do
		local u = undo[i]
		pcall(function()
			if u[4] then
				u[1]:SetAttribute(u[2], u[3])
			else
				(u[1] :: any)[u[2]] = u[3]
			end
		end)
	end
	for _, f in hidden do
		f.Parent = workspace
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	for _, f in workspace:GetChildren() do
		if f.Name == FOLDER then
			f:Destroy()
		end
	end
	guests, undo, hidden = {}, {}, {}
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
	hideReal()
	theTable = findTable()
	-- the table is taken, as when guests sit in the game: the table cue tucks its stools in once and then leaves
	-- them to the lab (while Free it slides them out every frame)
	local tablePart = (workspace:FindFirstChild("KruaMap") or workspace):FindFirstChild(
		`Table{theTable.index}`,
		true
	)
	if tablePart then
		table.insert(undo, { tablePart, "Free", tablePart:GetAttribute("Free"), true })
		tablePart:SetAttribute("Free", false)
		RunService.Heartbeat:Wait()
	end
	-- the stools are the server's: a client move is rolled back at the next step (AuthorityMode), so the lab moves
	-- its own copies and hides the real ones on this screen
	for s, st in theTable.stools do
		remember(st, "LocalTransparencyModifier")
		st.LocalTransparencyModifier = 1
		local copy = st:Clone()
		copy:ClearAllChildren()
		copy.CanCollide, copy.CanQuery, copy.CanTouch = false, false, false
		copy.Parent = folder
		theTable.stools[s] = copy
	end
	for i = 1, math.clamp(opts.group, 1, 4) do
		guest((opts.kinds or KINDS)[i], SEATS[i], i)
	end
	for _, g in guests do
		calibrate(g)
	end
	if opts.movePlayer then
		placePlayer()
	end
	clock, frozen = 0, nil
	poseAll(0)
	liveConn = RunService.Heartbeat:Connect(function(dt)
		if frozen == nil then
			clock += dt
			if clock > K.Loop then
				clock = 0
			end
		end
		poseAll(frozen or clock)
	end)
	local msg =
		`[SitLab] option {option}, Table{theTable.index} at ({math.floor(theTable.centre.X)}, {math.floor(
			theTable.centre.Z
		)}), {#guests} guests`
	print(msg)
	return msg
end

function Lab.guests(): { any }
	return guests
end

function Lab.play()
	clock, frozen = 0, nil
end

function Lab.frame(t: number)
	frozen = t
	poseAll(t)
end

function Lab.live()
	frozen = nil
end

-- camera -------------------------------------------------------------------------------------------------------

local function views(): { [string]: any }
	local at, c = leaderSpot()
	local dir = (Vector3.new(c.X, 0, c.Z) - Vector3.new(at.X, 0, at.Z)).Unit
	local right = dir:Cross(Vector3.yAxis)
	return {
		fp = {
			from = at + Vector3.new(0, EYE, 0),
			at = c + Vector3.new(0, 1.8, 0),
			fov = 85,
			hide = true,
		},
		show = {
			from = at + Vector3.new(0, 7.5, 0) - dir * 2 + right * 3,
			at = c + Vector3.new(0, 1.2, 0),
			fov = 55,
		},
		side = {
			from = c + right * 13 + Vector3.new(0, 3.2, 0),
			at = c + Vector3.new(0, 1.6, 0),
			fov = 50,
		},
	}
end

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
		RunService:UnbindFromRenderStep("zsitcam")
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
	local v = views()[view]
	assert(v, `[SitLab] no view {view}`)
	camHide = v.hide == true
	cam.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("zsitcam", Enum.RenderPriority.Camera.Value + 5, function()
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

-- penetration of two oriented boxes (separating axis test over the 15 axes): 0 when apart, else the smallest
-- overlap along any axis, which is how far one would have to move to clear the other
local function sat(p: BasePart, q: BasePart): number
	local A, B = p.CFrame, q.CFrame
	local ea, eb = p.Size / 2, q.Size / 2
	local ax = { A.RightVector, A.UpVector, A.LookVector }
	local bx = { B.RightVector, B.UpVector, B.LookVector }
	local axes = { ax[1], ax[2], ax[3], bx[1], bx[2], bx[3] }
	for i = 1, 3 do
		for j = 1, 3 do
			local c = ax[i]:Cross(bx[j])
			if c.Magnitude > 1e-4 then
				table.insert(axes, c.Unit)
			end
		end
	end
	local d = B.Position - A.Position
	local best = math.huge
	for _, n in axes do
		local ra = ea.X * math.abs(ax[1]:Dot(n))
			+ ea.Y * math.abs(ax[2]:Dot(n))
			+ ea.Z * math.abs(ax[3]:Dot(n))
		local rb = eb.X * math.abs(bx[1]:Dot(n))
			+ eb.Y * math.abs(bx[2]:Dot(n))
			+ eb.Z * math.abs(bx[3]:Dot(n))
		local o = ra + rb - math.abs(d:Dot(n))
		if o <= 0 then
			return 0
		end
		best = math.min(best, o)
	end
	return best
end

type Item = { p: BasePart, lo: Vector3, hi: Vector3 }

local function items(parts: { BasePart }): { Item }
	local out = {}
	for _, p in parts do
		local lo, hi = box(p)
		table.insert(out, { p = p, lo = lo, hi = hi })
	end
	return out
end

-- deepest oriented-box overlap between two sets of parts (axis-aligned boxes only pick the pairs to test)
local function deepest(a: { Item }, b: { Item }): (number, string)
	local worst, what = 0, ""
	for _, x in a do
		for _, y in b do
			if depth(x.lo, x.hi, y.lo, y.hi) > K.Tol then
				local d = sat(x.p, y.p)
				if d > worst then
					worst, what = d, `{x.p.Name}/{y.p.Name}`
				end
			end
		end
	end
	return worst, what
end

-- per guest, from its own model: how far it reaches behind (B stands it clear of the pulled stool), how far B must
-- pull the stool for the whole body to fit between stool and table, and how much higher than the game's seated
-- pose it must sit so no part of it goes into the stool top (the game puts the hip joint on the stool, and the
-- skirt, trousers or fur below the hip then sink 0.7-1.1 studs into it)
calibrate = function(g: any)
	-- reach of the standing idle (a few frames, after the physics step so joint poses count), in the guest's own
	-- frame: behind (tail, bag), in front, and toward its stool (basket, bag)
	local front, back, toStool = 0, 0, 0
	local t0 = g.t0
	g.t0 = math.huge -- standing beside the stool through every idle frame tried
	for _, t in { 0, 0.6, 1.2, 1.8 } do
		apply(g, t)
		RunService.Heartbeat:Wait()
		local rest = g.model:GetPivot()
		for _, p in visibleParts(g.model) do
			local h = p.Size / 2
			for _, c in
				{
					Vector3.new(-1, -1, -1),
					Vector3.new(1, 1, 1),
					Vector3.new(-1, 1, -1),
					Vector3.new(1, -1, 1),
				}
			do
				for _, m in { 1, -1 } do
					local w = p.CFrame * (h * c * Vector3.new(1, 1, m))
					local z = rest:PointToObjectSpace(w).Z
					back, front = math.max(back, z), math.max(front, -z)
					toStool = math.max(toStool, (w - rest.Position):Dot(-g.side))
				end
			end
		end
	end
	g.t0 = t0
	g.sideDist = math.max(K.Side, 0.8 + toStool + 0.3) -- air for the idle swing between the frames tried
	g.backReach = back
	-- room between the stool's own spot and the table edge, along this seat's line
	local half = 0
	for _, p in visibleParts(theTable.model) do
		local lo, hi = box(p)
		for _, x in { lo.X, hi.X } do
			for _, z in { lo.Z, hi.Z } do
				half = math.max(
					half,
					math.abs(
						(Vector3.new(x, 0, z) - theTable.centre * Vector3.new(1, 0, 1)):Dot(g.out)
					)
				)
			end
		end
	end
	local gap = Look.SeatRadius - half
	-- the stool's half (0.8) plus the lean room B leaves in front of it (1.15 in all), the body, and a little air
	g.pull = math.max(K.Pull, 1.15 + back + front + 0.4 - gap)
	-- seated height: lowest seat over a few frames of the idle where nothing goes into the stool. Joint poses
	-- (Motor6D.Transform) reach the parts only at the next physics step, so every try waits one Heartbeat
	if g.stool then
		local need = 0
		for _, dt in { 0.05, 0.85, 1.65 } do
			local lo, hi = 0, 2
			for _ = 1, 8 do
				g.seatAdj = (lo + hi) / 2
				apply(g, K.Loop - dt)
				RunService.Heartbeat:Wait()
				if deepest(items(visibleParts(g.model)), items({ g.stool })) > K.Tol then
					lo = g.seatAdj
				else
					hi = g.seatAdj
				end
			end
			need = math.max(need, hi)
		end
		g.seatAdj = need + 0.05
		apply(g, 0)
	end
end

-- every guest against the table, every stool and the other guests, at every `step` seconds of the whole sit.
-- A guest on its own stool is how sitting works: that pair is tested only while the guest is still standing
-- (legs straight), and then it must not touch; strict = true tests it the whole way down as well.
-- Lab.seatSink() reports how the finished seat sits on it.
function Lab.check(step: number?, strict: boolean?): { string }
	local dt = step or 0.05
	local was = frozen
	local tableItems = items(visibleParts(theTable.model))
	-- the rest of the room near the table (counter, bell, walls, posts), less the floor and the real stools
	local scene = {}
	local map = workspace:FindFirstChild("KruaMap") or workspace
	for _, p in visibleParts(map) do
		local lo, hi = box(p)
		local near = (Vector3.new(p.Position.X, FLOOR, p.Position.Z) - theTable.centre).Magnitude
			< 14
		if
			near
			and hi.Y > FLOOR + 0.05
			and not p:IsDescendantOf(theTable.model)
			and not string.find(p.Name, "Stool")
		then
			table.insert(scene, { p = p, lo = lo, hi = hi })
		end
	end
	local worst: { [string]: { any } } = {}
	local function note(key: string, d: number, what: string, t: number)
		if d > K.Tol and d > (worst[key] and worst[key][1] or 0) then
			worst[key] = { d, what, t }
		end
	end
	local t = 0
	while t <= K.Loop do
		frozen = t
		poseAll(t)
		RunService.Heartbeat:Wait() -- joint poses reach the parts only at the physics step
		local gi = {}
		for i, g in guests do
			gi[i] = items(visibleParts(g.model))
		end
		for i, g in guests do
			local standing = Lab.pose(g, t).sit < 0.05
			local td, tw = deepest(gi[i], tableItems)
			note(`{g.model.Name} x table`, td, tw, t)
			for _, o in guests do
				if o.stool and (o ~= g or standing or strict) then
					local d, w = deepest(gi[i], items({ o.stool }))
					note(`{g.model.Name} x {o.stool.Name}`, d, w, t)
				end
			end
			local sd, sw = deepest(gi[i], scene)
			note(`{g.model.Name} x room`, sd, sw, t)
			if g.stool then
				local od, ow = deepest(items({ g.stool }), scene)
				note(`{g.stool.Name} x room`, od, ow, t)
			end
			for j = i + 1, #guests do
				local d, w = deepest(gi[i], gi[j])
				note(`{g.model.Name} x {guests[j].model.Name}`, d, w, t)
			end
		end
		t += dt
	end
	local out = {}
	for key, v in worst do
		table.insert(out, string.format("%.3f  %s  [%s]  (t %.2f)", v[1], key, v[2], v[3]))
	end
	table.sort(out, function(a, b)
		return tonumber(string.match(a, "^%S+")) > tonumber(string.match(b, "^%S+"))
	end)
	print(`[SitLab] check option {option}: {#out} pairs overlap deeper than {K.Tol}`)
	for _, line in out do
		print("  " .. line)
	end
	frozen = was
	poseAll(frozen or clock)
	return out
end

-- the finished seat (end of the loop) against the guest's own stool: how far the seated pose sinks into it
function Lab.seatSink(): { string }
	local was = frozen
	frozen = K.Loop - 0.05
	poseAll(frozen)
	RunService.Heartbeat:Wait()
	local out = {}
	for _, g in guests do
		if g.stool then
			local d, w = deepest(items(visibleParts(g.model)), items({ g.stool }))
			table.insert(out, string.format("%.3f  %s on its stool [%s]", d, g.model.Name, w))
		end
	end
	frozen = was
	poseAll(frozen or clock)
	return out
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

(_G :: any).SitLab = Lab
return Lab
