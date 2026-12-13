-- Greet lab, step 1 "guests arrive and wait at the shop" (design/night-greet.md, prompts/21-greet-arrival.md). Not game code.
-- A rough in-game mock of options A/B/C so the user judges in the real game, not from a drawing (game-design step 3).
-- Uses only approved stud models (user rule 2026-12-12: no plain stand-in parts) and the real customer pipeline:
-- each guest is an invisible anchor tagged "Customer" (attributes Kind, Mood, Seated) that CustomerController draws,
-- and each group carries the real picture card + patience bar (World.label, drawn by PromptController).
-- Run on the SERVER during Play, nothing is saved into the place:
--   _G.GreetLab.build("A" | "B" | "C")   -- clears the last option, then builds this one in workspace.Lab_Greet
--   _G.GreetLab.clear()
--   _G.GreetLab.shots("A")                -- camera spots for screen_capture { {name, camPos, lookAt}, ... }

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = (ReplicatedStorage :: any).Shared
local Look = require(Shared.Config.CustomerLook)
local L = require(Shared.Config.Layout)
local ModelBuild = require(Shared.Models.ModelBuild) :: any
local World = require((ServerScriptService :: any).Server.Lib.World)

-- shop front (Layout): door at L.CustomerDoor, front faces +z, steps come down StepsOut studs; ground y = 0
local DOOR = Vector3.new(L.CustomerDoor[1], 0, L.CustomerDoor[3])
local FOOT = DOOR + Vector3.new(0, 0, Look.StepsOut + 2) -- just past the foot of the front steps
local MOODS =
	{ -- same three as CustomerService (Look.MoodHappy / MoodBored), bar colours copied from it
		Happy = { bar = 0.85, color = Color3.fromRGB(120, 230, 120) },
		Bored = { bar = 0.35, color = Color3.fromRGB(255, 210, 80) },
		Angry = { bar = 0.12, color = Color3.fromRGB(255, 90, 80) },
		Walk = { bar = 1, color = Color3.fromRGB(120, 230, 120) },
	}
-- a fixed mix of people and animals so every option shows the same guests
local MIX = {
	{ "CustTourist", "CustOtter", "CustStudent" },
	{ "CustGranny", "CustTurtle" },
	{ "CustFisher", "CustMonkey", "CustGull", "CustStudent" },
	{ "CustOtter", "CustTourist" },
}

local Lab = {}
local LOOSE = true -- loose huddles (see group); false = the old tidy 2-wide grid
-- huddle shapes per group size: (side, forward) in units of QueueSpacing, forward = toward the door
local HUDDLE = {
	[1] = { Vector2.new(0, 0) },
	[2] = { Vector2.new(-0.5, 0.05), Vector2.new(0.45, -0.3) },
	[3] = { Vector2.new(-0.55, 0), Vector2.new(0.5, 0.15), Vector2.new(0.05, -0.85) },
	[4] = {
		Vector2.new(-0.6, 0),
		Vector2.new(0.45, 0.2),
		Vector2.new(-0.3, -0.95),
		Vector2.new(0.7, -0.75),
	},
}
local root: Folder?
-- how a waiting group shows its mood (user 2026-12-13: "เราไม่เอารูปด้านบนได้ไหมอะ ... อยากได้แบบระดับอารมณ์ด้วยอะ
-- ไม่อยากให้มีรูป"): "card" = the game's picture card + bar (the old way) · "bar" = only a small coloured bar over the
-- group, no picture · "ring" = a glowing ring on the ground round the group · "fx" = nothing floating, the guests
-- themselves give off puffs (sparkles happy, sighs bored, red steam angry). Faces and clips show the mood in all.
local SHOW = "card"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local HEAD = 5.6 -- studs above the feet, just over a guest's head

local function folder(): Folder
	if not root or not root.Parent then
		local f = Instance.new("Folder")
		f.Name = "Lab_Greet"
		f.Parent = workspace
		root = f
	end
	return root :: Folder
end

function Lab.clear()
	if root then
		root:Destroy()
		root = nil
	end
	for _, f in workspace:GetChildren() do -- left by an earlier load of this script (each load has its own `root`)
		if f.Name == "Lab_Greet" then
			f:Destroy()
		end
	end
end

-- one guest anchor at feet position `pos`, facing `look` (a world point at any height)
local function guest(
	pos: Vector3,
	look: Vector3,
	kind: string,
	mood: string,
	seated: boolean?
): Part
	local a = World.part("Guest", pos, Vector3.one, Color3.new(), folder())
	a.Transparency = 1
	a.CanCollide, a.CanQuery, a.CanTouch = false, false, false
	a.CFrame = CFrame.lookAt(pos, Vector3.new(look.X, pos.Y, look.Z))
	a:SetAttribute("Kind", kind)
	a:SetAttribute("Mood", mood)
	a:SetAttribute("Seated", seated == true)
	CollectionService:AddTag(a, "Customer")
	return a
end

-- the no-picture mood signs; returns a stand-in for the card so callers that set Num do not fail
local function moodShow(guests: { Part }, mood: string): Configuration
	local m = MOODS[mood]
	local mid = Vector3.zero
	for _, a in guests do
		mid += a.Position
	end
	mid /= #guests
	if SHOW == "bar" and mood ~= "Walk" then
		local hold = World.part(
			"MoodBar",
			mid + Vector3.new(0, HEAD + 1.2, 0),
			Vector3.one * 0.2,
			Color3.new(),
			folder()
		)
		hold.Transparency = 1
		hold.CanCollide, hold.CanQuery, hold.CanTouch = false, false, false
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromScale(3.4, 0.5) -- studs
		gui.LightInfluence = 0
		gui.MaxDistance = 140
		gui.Parent = hold
		local back = Instance.new("Frame")
		back.Size = UDim2.fromScale(1, 1)
		back.BackgroundColor3 = Color3.fromRGB(34, 30, 36)
		back.Parent = gui
		Instance.new("UICorner", back).CornerRadius = UDim.new(1, 0)
		local stroke = Instance.new("UIStroke", back)
		stroke.Thickness = 2
		stroke.Color = Color3.new(0, 0, 0)
		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(m.bar, 1)
		fill.BackgroundColor3 = m.color
		fill.Parent = back
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
	elseif SHOW == "ring" and mood ~= "Walk" then
		local r = 0
		for _, a in guests do
			r = math.max(
				r,
				(Vector3.new(a.Position.X, 0, a.Position.Z) - Vector3.new(mid.X, 0, mid.Z)).Magnitude
			)
		end
		local d = 2 * r + 3.5
		local ring = World.part(
			"MoodRing",
			Vector3.new(mid.X, 0.06, mid.Z),
			Vector3.new(0.12, d, d),
			m.color,
			folder()
		)
		ring.Shape = Enum.PartType.Cylinder
		ring.CFrame = CFrame.new(mid.X, 0.06, mid.Z) * CFrame.Angles(0, 0, math.rad(90))
		ring.Material = Enum.Material.Neon
		ring.Transparency = 0.35
		ring.CanCollide, ring.CanQuery, ring.CanTouch = false, false, false
	elseif SHOW == "fx" then
		for _, a in guests do
			local at = Instance.new("Attachment")
			at.Position = Vector3.new(0, HEAD, 0)
			at.Parent = a
			local e = Instance.new("ParticleEmitter")
			e.LightInfluence = 0
			e.Rotation = NumberRange.new(0, 360)
			if mood == "Angry" then -- red steam out of the head, fast and often
				e.Texture = SMOKE
				e.Color =
					ColorSequence.new(Color3.fromRGB(255, 80, 60), Color3.fromRGB(255, 235, 230))
				e.Size = NumberSequence.new(0.5, 1.6)
				e.Transparency = NumberSequence.new(0.1, 1)
				e.Rate, e.Lifetime, e.Speed = 7, NumberRange.new(0.6, 0.9), NumberRange.new(4, 6)
				e.SpreadAngle = Vector2.new(25, 25)
			elseif mood == "Bored" then -- a slow grey sigh now and then
				e.Texture = SMOKE
				e.Color = ColorSequence.new(Color3.fromRGB(200, 200, 210))
				e.Size = NumberSequence.new(0.4, 1.1)
				e.Transparency = NumberSequence.new(0.35, 1)
				e.Rate, e.Lifetime, e.Speed =
					1.2, NumberRange.new(1.4, 1.8), NumberRange.new(1, 1.5)
				e.SpreadAngle = Vector2.new(10, 10)
			elseif mood == "Happy" then -- a few small sparkles
				e.Texture = SPARK
				e.Color =
					ColorSequence.new(Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 200, 90))
				e.Size = NumberSequence.new(0.45, 0)
				e.Transparency = NumberSequence.new(0, 1)
				e.Rate, e.Lifetime, e.Speed = 2, NumberRange.new(0.8, 1.2), NumberRange.new(1, 2)
				e.SpreadAngle = Vector2.new(60, 60)
			else
				e.Enabled = false
			end
			e.Parent = at
		end
	end
	return Instance.new("Configuration") -- not parented: nothing to show
end

-- a group standing in a small cluster round `centre`, facing `look`; the card rides on the first guest
local function group(
	i: number,
	centre: Vector3,
	look: Vector3,
	mood: string,
	spots: { Vector3 }?,
	seated: boolean?
)
	local kinds = MIX[i]
	local fwd = Vector3.new(look.X - centre.X, 0, look.Z - centre.Z).Unit
	local side = Vector3.new(-fwd.Z, 0, fwd.X)
	local first
	local all = {}
	-- a loose huddle, not a grid (user 2026-12-13: "คนมันยืนกันเป็นระเบียบไปหน่อย"): each group drifts off the line a
	-- little, friends stand at uneven spots, and each guest turns part-way toward the others instead of all facing the door
	local rng = Random.new(i * 97 + 13)
	local loose = LOOSE and not spots and not seated
	local places = {}
	for k in kinds do
		local pos
		if spots then
			pos = spots[k]
		elseif loose then
			local shape = HUDDLE[#kinds] or HUDDLE[4]
			local o = shape[(k - 1) % #shape + 1]
			local q = Look.QueueSpacing * 0.85
			pos = centre
				+ side * (o.X * q + rng:NextNumber(-0.35, 0.35) + (i % 2 * 2 - 1) * 0.6)
				+ fwd * (o.Y * q + rng:NextNumber(-0.3, 0.3))
		else
			pos = centre
				+ side * ((k - 1) % 2 - 0.5) * Look.QueueSpacing
				- fwd * ((k - 1) // 2) * Look.QueueSpacing * 0.9
		end
		places[k] = pos
	end
	for k, kind in kinds do
		local pos = places[k]
		local face = look
		if loose then
			local mid = Vector3.zero
			for j, q in places do
				if j ~= k then
					mid += q
				end
			end
			mid /= math.max(1, #places - 1)
			local toDoor = Vector3.new(look.X - pos.X, 0, look.Z - pos.Z).Unit
			local toFriends = Vector3.new(mid.X - pos.X, 0, mid.Z - pos.Z)
			local turn = math.atan2(toDoor:Cross(toFriends.Unit).Y, toDoor:Dot(toFriends.Unit))
			local yaw = turn * rng:NextNumber(0.25, 0.6) + math.rad(rng:NextNumber(-12, 12))
			face = pos + CFrame.Angles(0, yaw, 0):VectorToWorldSpace(toDoor) * 10
		end
		local a = guest(pos, face, kind, mood, seated)
		first = first or a
		table.insert(all, a)
	end
	local m = MOODS[mood]
	if SHOW ~= "card" then
		return moodShow(all, mood)
	end
	local label = World.label(first, Look.LabelHeight)
	World.setLabel(label, "Wait", "Guest")
	label:SetAttribute("Bar", m.bar)
	label:SetAttribute("BarColor", m.color)
	return label
end

local function model(kind: string, at: CFrame): Model
	local m = ModelBuild(require(Shared.Models[kind .. "Data"]), at, kind) :: Model
	-- lowest point on the ground (y = 0)
	local cf, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, -(cf.Y - size.Y / 2), 0))
	m.Parent = folder()
	CollectionService:AddTag(m, "Animated")
	return m
end

-- A: they stroll in along the beach and wait in little clusters on the sand below the front steps, one behind another
local function buildA()
	-- front of the line has waited longest (user 2026-12-13 wants to see who goes in first: the line itself shows it)
	group(1, FOOT, DOOR, "Angry")
	group(2, FOOT + Vector3.new(0, 0, 8), DOOR, "Bored")
	group(3, FOOT + Vector3.new(0, 0, 16), DOOR, "Happy")
	-- a fourth group still walking in from the beach (toward the queue)
	local from = FOOT + Vector3.new(26, 0, 30)
	group(4, from, FOOT + Vector3.new(0, 0, 18), "Walk")
end

-- B: benches in front of the shop, one per group, either side of the way in; groups sit and wait, a full bench
-- means the next group stands beside the benches
local function buildB()
	local benches = {}
	for i, dx in { -16, 16, -32 } do
		local at = CFrame.new(FOOT + Vector3.new(dx, 0, 6))
			* CFrame.Angles(0, if dx < 0 then math.rad(90) else math.rad(-90), 0)
		local b = model("LongBench", at)
		benches[i] = b
	end
	-- a 7-stud bench seats up to 3: the 4-guest group (MIX[3]) is the one standing beside the benches
	local moods = { "Happy", "Bored", "Angry" }
	local which = { 1, 2, 4 }
	for i, b in benches do
		local cf, size = b:GetBoundingBox()
		local seatY = cf.Y + size.Y / 2 -- backless bench: the top is the seat
		local along = cf.RightVector * (if size.X > size.Z then 1 else 0)
			+ cf.LookVector * (if size.Z >= size.X then 1 else 0)
		local length = math.max(size.X, size.Z)
		local kinds = MIX[which[i]]
		local spots = {}
		for k = 1, #kinds do
			local t = (k - (#kinds + 1) / 2) * math.min(2.6, length / (#kinds + 0.5))
			spots[k] = Vector3.new(cf.X, seatY - Look.SeatHeight, cf.Z) + along * t
		end
		-- sit facing the way in (the path to the steps runs along x = DOOR.X)
		local facing = Vector3.new(DOOR.X, 0, cf.Z)
		group(which[i], Vector3.new(cf.X, 0, cf.Z), facing, moods[i], spots, true)
	end
	model("StoolStack", CFrame.new(FOOT + Vector3.new(26, 0, -1)))
	-- the overflow: a group standing beside the benches
	group(3, FOOT + Vector3.new(6, 0, 16), DOOR, "Bored")
end

-- C: they come by boat. One group steps off at the end of the pier, one walks up the pier, and the groups that
-- are already ashore wait at the foot of the front steps (the door is far from the pier, so the queue stays there)
local function buildC()
	local d = L.Pier.Deck
	local top = d[5]
	group(3, Vector3.new(d[2] - 6, top, 0), Vector3.new(d[1], top, 0), "Walk")
	group(4, Vector3.new((d[1] + d[2]) / 2 - 4, top, 0), Vector3.new(d[1], top, 0), "Walk")
	group(1, FOOT, DOOR, "Happy")
	group(2, FOOT + Vector3.new(0, 0, 8), DOOR, "Angry")
end

-- AB (user 2026-12-13: "อยากเอาผสมๆและก็ต่อคิวให้รู้ว่าคิวไหนต้องเข้าก่อนเป็นแถวอะ" → "A B"): the benches of B set out
-- as one queue line like A. The line runs along the shop front from the foot of the steps (+x), so from the steps
-- the player sees every group side by side (cards never stack) and the bench nearest the steps goes in first;
-- queue ropes mark the lane. Groups wait seated facing the shop; when the front group is greeted the others move up
-- a bench (not mocked: the mock is static). The one who waited longest is at the front, so slot 1 is the angriest.
-- `numbers` puts the queue place (1, 2, 3, ...) on each group's card (numbers are allowed in-game, words are not).
local AB_SLOTS = { -- { MIX group, mood } front of the line first
	{ 1, "Angry" },
	{ 2, "Bored" },
	{ 4, "Happy" },
}
local function buildAB(numbers: boolean)
	local x0, gap, z = FOOT.X + 9, 11, FOOT.Z + 3
	local benchLen = 0
	for slot, spec in AB_SLOTS do
		local b = model("LongBench", CFrame.new(x0 + (slot - 1) * gap, 0, z))
		local cf, size = b:GetBoundingBox()
		local seatY = cf.Y + size.Y / 2
		local along = if size.X >= size.Z then Vector3.xAxis else Vector3.zAxis
		benchLen = math.max(size.X, size.Z)
		local kinds = MIX[spec[1]]
		local spots = {}
		for k = 1, #kinds do
			local t = (k - (#kinds + 1) / 2) * math.min(2.6, benchLen / (#kinds + 0.5))
			spots[k] = Vector3.new(cf.X, seatY - Look.SeatHeight, cf.Z) + along * t
		end
		local label = group(
			spec[1],
			Vector3.new(cf.X, 0, cf.Z),
			Vector3.new(cf.X, 0, cf.Z - 10),
			spec[2],
			spots,
			true
		)
		if numbers then
			label:SetAttribute("Num", slot)
		end
	end
	-- the next group, too many for the benches, waits standing at the back of the line
	local tail = x0 + #AB_SLOTS * gap
	local label = group(3, Vector3.new(tail, 0, z), Vector3.new(tail, 0, z - 10), "Happy")
	if numbers then
		label:SetAttribute("Num", #AB_SLOTS + 1)
	end
	-- queue rope behind the benches only: the shop side stays open so the player can walk up to any group
	-- (a rope on the shop side hid the front group and blocked the way in, first in-game shot 2026-12-13)
	local rope = model("QueueRope", CFrame.new(0, 0, 0))
	local _, rsize = rope:GetBoundingBox()
	local rlen = math.max(rsize.X, rsize.Z)
	local turn = if rsize.X >= rsize.Z then CFrame.identity else CFrame.Angles(0, math.rad(90), 0)
	rope:Destroy()
	local xStart, xEnd = x0 - benchLen / 2, tail + 3
	for _, rz in { z + 3.4 } do
		local x = xStart + rlen / 2
		while x - rlen / 2 < xEnd do
			model("QueueRope", CFrame.new(x, 0, rz) * turn)
			x += rlen
		end
	end
end

function Lab.build(option: string, show: string?)
	Lab.clear()
	SHOW = show or "card"
	local fn = ({
		A = buildA,
		B = buildB,
		C = buildC,
		AB = function()
			buildAB(false)
		end,
		AB1 = function()
			buildAB(true)
		end,
	})[option]
	assert(fn, `unknown option {option}`)
	fn()
	return `#{#folder():GetChildren()} in Lab_Greet`
end

-- camera spots: a wide 3/4 view, and what the player sees walking up to the front group (eye ~5 studs up)
function Lab.shots(option: string)
	local eye = FOOT + Vector3.new(4, 5, 14)
	local wide = { "wide", FOOT + Vector3.new(34, 26, 46), FOOT + Vector3.new(0, 2, 6) }
	if option == "C" then
		wide = { "wide", Vector3.new(30, 34, 80), Vector3.new(-20, 2, 18) }
	end
	return { wide, { "player", eye, FOOT + Vector3.new(0, 3, 0) } }
end

-- ---------- cartoon mood marks (user 2026-12-13, ref = a manga anger mark: "อยากได้ vfx แนวๆการ์ตูนแบบโกรธก็มีแบบแนวๆนี้")
-- Lab.marks("smooth" | "stud"): a mark beside every waiting guest's head, facing the way the guest faces.
--   Angry = anger mark (four arcs bowed toward the centre) · Bored = sweat drop at the temple · Happy = twinkle star
-- smooth = round cartoon strokes with a dark outline, like the ref · stud = the same marks as chunky blocks, like the models
local INK = {
	Angry = { Color3.fromRGB(255, 40, 45), Color3.fromRGB(120, 10, 20) },
	Bored = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(30, 70, 140) },
	Happy = { Color3.fromRGB(255, 225, 70), Color3.fromRGB(170, 100, 10) },
}
local SPOT = { -- (right, up, forward) from the guest's feet, studs
	Angry = Vector3.new(1.7, 6.4, 0),
	Bored = Vector3.new(1.3, 4.7, -0.2),
	Happy = Vector3.new(1.6, 6.4, 0),
}

local RunService = game:GetService("RunService")
local marks: { any } = {}
local beat: RBXScriptConnection?
local paused = false

local function bit(parent: Instance, shape: Enum.PartType, size: Vector3, cf: CFrame, color: Color3)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
		true, false, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
end

-- a stroke along 2D points (x right, y up) in the plane of `at`: fill balls in front, bigger dark balls behind (outline)
local function stroke(parent: Instance, at: CFrame, pts: { Vector2 }, w: number, ink: { Color3 })
	for _, q in pts do
		bit(
			parent,
			Enum.PartType.Ball,
			Vector3.one * (w + 0.1),
			at * CFrame.new(q.X, q.Y, 0.06),
			ink[2]
		)
		bit(parent, Enum.PartType.Ball, Vector3.one * w, at * CFrame.new(q.X, q.Y, -0.04), ink[1])
	end
end

local function arc(c: Vector2, r: number, a0: number, a1: number, n: number): { Vector2 }
	local out = {}
	for i = 0, n do
		local a = math.rad(a0 + (a1 - a0) * i / n)
		table.insert(out, c + Vector2.new(math.cos(a), math.sin(a)) * r)
	end
	return out
end

local function smoothMark(parent: Instance, mood: string, at: CFrame)
	local ink = INK[mood]
	if mood == "Angry" then
		for k = 0, 3 do
			local t = 45 + 90 * k
			local d = Vector2.new(math.cos(math.rad(t)), math.sin(math.rad(t)))
			stroke(parent, at, arc(d * 0.82, 0.42, t + 180 - 62, t + 180 + 62, 22), 0.17, ink)
		end
	elseif mood == "Bored" then
		local pts = {}
		for i = 0, 8 do -- a drop: round bottom, narrowing to a point at the top
			table.insert(pts, Vector2.new(0, -0.26 + i * 0.075))
		end
		for i, q in pts do
			local w = math.max(0.09, 0.46 - (i - 1) * 0.05)
			bit(
				parent,
				Enum.PartType.Ball,
				Vector3.one * (w + 0.1),
				at * CFrame.new(q.X, q.Y, 0.06),
				ink[2]
			)
			bit(
				parent,
				Enum.PartType.Ball,
				Vector3.one * w,
				at * CFrame.new(q.X, q.Y, -0.04),
				ink[1]
			)
		end
		bit(
			parent,
			Enum.PartType.Ball,
			Vector3.one * 0.1,
			at * CFrame.new(-0.09, -0.2, -0.22),
			Color3.new(1, 1, 1)
		)
	else
		for _, dir in { Vector2.new(0, 1), Vector2.new(1, 0) } do -- a four-point twinkle: two strokes thinning to the tips
			for i = -6, 6 do
				local w = 0.26 * (1 - math.abs(i) / 7) + 0.05
				local q = dir * (i * 0.075)
				bit(
					parent,
					Enum.PartType.Ball,
					Vector3.one * (w + 0.1),
					at * CFrame.new(q.X, q.Y, 0.06),
					ink[2]
				)
				bit(
					parent,
					Enum.PartType.Ball,
					Vector3.one * w,
					at * CFrame.new(q.X, q.Y, -0.04),
					ink[1]
				)
			end
		end
	end
end

local PIX = { -- 7x7 cells, row 1 = top
	Angry = { "..#.#..", "..#.#..", "###.###", ".......", "###.###", "..#.#..", "..#.#.." },
	Bored = { "...#...", "..###..", "..###..", ".#####.", ".##o##.", "..###..", "......." },
	Happy = { "...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..." },
}

local function studMark(parent: Instance, mood: string, at: CFrame)
	local ink, cell = INK[mood], 0.2
	for row, line in PIX[mood] do
		for col = 1, 7 do
			local ch = string.sub(line, col, col)
			if ch ~= "." then
				local cf = at * CFrame.new((col - 4) * cell, (4 - row) * cell, 0)
				bit(
					parent,
					Enum.PartType.Block,
					Vector3.new(cell + 0.1, cell + 0.1, 0.16),
					cf * CFrame.new(0, 0, 0.08),
					ink[2]
				)
				bit(
					parent,
					Enum.PartType.Block,
					Vector3.new(cell, cell, 0.2),
					cf,
					if ch == "o" then Color3.new(1, 1, 1) else ink[1]
				)
			end
		end
	end
end

function Lab.marks(style: string)
	local f = folder()
	local old = f:FindFirstChild("Marks")
	if old then
		old:Destroy()
	end
	local m = Instance.new("Folder")
	m.Name = "Marks"
	m.Parent = f
	table.clear(marks)
	for _, a in f:GetChildren() do
		local mood = a:IsA("BasePart") and a:GetAttribute("Mood")
		if typeof(mood) == "string" and SPOT[mood] then
			local one = Instance.new("Model")
			one.Name = mood
			one.Parent = m
			local o = SPOT[mood]
			local feet = a.CFrame
			-- the mark faces the door (toward a player on the steps) even when the guest turns to a friend; in the
			-- game it will face the camera. Fill sits on -Z
			local face = CFrame.lookAt(feet.Position, Vector3.new(DOOR.X, feet.Position.Y, DOOR.Z))
			local at = face * CFrame.new(o.X, o.Y, -o.Z) * CFrame.Angles(0, 0, math.rad(-12))
			if style == "stud" then
				studMark(one, mood, at)
			else
				smoothMark(one, mood, at)
			end
			one.WorldPivot = at
			local parts = {}
			for _, p in one:GetChildren() do
				parts[p] = (p :: BasePart).Transparency
			end
			table.insert(
				marks,
				{ model = one, base = at, mood = mood, phase = math.random() * 10, parts = parts }
			)
		end
	end
	Lab.pose(os.clock())
	if not beat then
		beat = RunService.Heartbeat:Connect(function()
			if not paused then
				Lab.pose(os.clock())
			end
		end)
	end
	return #marks
end

-- the marks' motion at time t (seconds). Angry: a double throb then a rest, with a little shake on the beat.
-- Bored: the drop slides down the temple and fades, then a new one forms. Happy: stars bob, turn and twinkle.
function Lab.pose(t: number)
	for _, k in marks do
		local u = t + k.phase
		local m: Model = k.model
		if not m.Parent then
			continue
		end
		local cf, sc, fade = k.base, 1, 0
		if k.mood == "Angry" then
			local c = u % 0.9 -- two quick beats in the first 0.45 s
			local beat = if c < 0.45 then math.abs(math.sin(c / 0.45 * 2 * math.pi)) else 0
			sc = 1 + 0.28 * beat
			cf = cf
				* CFrame.new(0.05 * beat * math.sin(u * 60), 0, 0)
				* CFrame.Angles(0, 0, math.rad(8 * beat))
		elseif k.mood == "Bored" then
			local c = (u % 1.8) / 1.8
			local grow = math.clamp(c / 0.15, 0, 1)
			sc = 0.4 + 0.6 * grow
			cf = cf * CFrame.new(0, -0.9 * math.max(0, c - 0.2) ^ 1.6, 0)
			fade = math.clamp((c - 0.7) / 0.3, 0, 1)
		else
			sc = 0.85 + 0.25 * math.abs(math.sin(u * 3))
			cf = cf
				* CFrame.new(0, 0.18 * math.sin(u * 2), 0)
				* CFrame.Angles(0, 0, math.rad(25 * math.sin(u * 1.3)))
		end
		m:ScaleTo(sc)
		m:PivotTo(cf)
		for p, base in k.parts do
			p.Transparency = base + (1 - base) * fade
		end
	end
end

-- freeze the marks at time t (for evenly spaced capture frames); Lab.frame(nil) lets them run again
function Lab.frame(t: number?)
	paused = t ~= nil
	if t then
		Lab.pose(t)
	end
end

_G.GreetLab = Lab
return Lab
