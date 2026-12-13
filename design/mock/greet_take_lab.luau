-- Lab: รับแขก ขั้น 4 "กดรับกลุ่มแล้วแขกทักทาย + เด้ง" (design/night-greet.md). Not game code.
-- A rough in-game mock of options A/B/C so the user judges in the real game (game-design step 3).
-- Builds its own group of 4 guests (the real stud customer models + clips) at the front of the door queue, facing a
-- player spot between them and the steps, and plays the reaction to the press at t = 0:
--   A  wave + hop together: the existing Happy clip (wave) and one hop, sparkles burst
--   B  Thai wai one after another: hop, then palms together at the chest and a bow (pose made here by hand: a real
--      clip needs an approved picture first)
--   C  hop in a ripple + hat tip: front guest first, the existing HappyHat clip, a big block heart pops over the group
--      (a block star tilted read as an X, "no", so it is a heart)
-- Run in the Client datamodel (execute_luau) during Play, or in Edit for stills. API:
--   _G.TakeLab.build()           -- the group, waiting (HappyRest)
--   _G.TakeLab.frame("A", t)     -- every guest posed at t seconds after the press (deterministic, for captures)
--   _G.TakeLab.play("A")         -- runs it live from the press (sparkles too), then rests
--   _G.TakeLab.cam("show"|"fp"|nil) -- holds the camera: 3/4 show view, first-person play view, or lets it go
--   _G.TakeLab.clear()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = (ReplicatedStorage :: any).Shared
local Look = require(Shared.Config.CustomerLook)
local L = require(Shared.Config.Layout)
local Models = Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local ModelAnimator = require(Models.ModelAnimator) :: any

local KINDS = { "CustTourist", "CustOtter", "CustGranny", "CustStudent" }
-- {side, toward the door} studs per guest: spaced so no two models ever overlap in any frame of A/B/C (checked with a
-- box test, user 2026-12-13 "ระวังเรื่อง texture ซ้อนกัน"); the hat wearers (Tourist, Otter) stand apart
local SPOTS = { Vector2.new(-2.4, 0.2), Vector2.new(2.3, 0.6), Vector2.new(-1.2, -3.8), Vector2.new(2.9, -3.6) }
local HEART = { ".##.##.", "#######", "#######", ".#####.", "..###..", "...#..." }
local DOOR = Vector3.new(L.CustomerDoor[1], 0, L.CustomerDoor[3])
local CENTRE = DOOR + Vector3.new(0, 0, Look.QueueStart + 1) -- first group in the queue
local PLAYER = DOOR + Vector3.new(1, 0, Look.QueueStart - 7) -- where the player stands to press
local EYE = 4.7
local FPS = 30

local Lab = {}
local folder: Folder? = nil
local guests: { any } = {}
local star: { parts: { BasePart }, offsets: { Vector3 }, sizes: { Vector3 } }? = nil
local live: RBXScriptConnection? = nil
local camBind = false

local function ground(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { folder :: any, workspace:FindFirstChild("Customers") :: any }
	local hit = workspace:Raycast(Vector3.new(x, 30, z), Vector3.new(0, -60, 0), params)
	return if hit then hit.Position.Y else 0
end

local function clipsOf(kind: string): any
	local clips = require(Models:FindFirstChild(kind .. "Clips")) :: any
	local all = table.clone(clips.Clips)
	for name, clip in (require(Models:FindFirstChild(kind .. "Wait")) :: any).Clips do
		all[name] = clip
	end
	return { Bones = clips.Bones, Clips = all }
end

function Lab.clear()
	if live then
		live:Disconnect()
		live = nil
	end
	if folder then
		folder:Destroy()
		folder = nil
	end
	guests, star = {}, nil
end

local function buildStar(parent: Instance)
	local M = Look.MoodMarks
	local rows = HEART
	local ink = { Color3.fromRGB(255, 95, 130), Color3.fromRGB(120, 20, 50) }
	local s = { parts = {}, offsets = {}, sizes = {} }
	local w = #rows[1]
	local cell = M.Cell * 2.2
	local function block(off: Vector3, size: Vector3, color: Color3)
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material = size, color, Enum.Material.SmoothPlastic
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = parent
		table.insert(s.parts, p)
		table.insert(s.offsets, off)
		table.insert(s.sizes, size)
	end
	for r, line in rows do
		for c = 1, w do
			if string.sub(line, c, c) ~= "." then
				local x, y = (c - (w + 1) / 2) * cell, ((#rows + 1) / 2 - r) * cell
				block(Vector3.new(x, y, 0.15), Vector3.new(cell * 1.5, cell * 1.5, 0.3), ink[2])
				block(Vector3.new(x, y, 0), Vector3.new(cell, cell, 0.4), ink[1])
				s.parts[#s.parts].Material = Enum.Material.Neon -- reads at night
			end
		end
	end
	star = s
end

function Lab.build()
	Lab.clear()
	local f = Instance.new("Folder")
	f.Name = "Lab_GreetTake"
	f.Parent = workspace
	folder = f
	-- the huddle faces the door (toward -z); side = x
	for i, kind in KINDS do
		local x = CENTRE.X + SPOTS[i].X
		local z = CENTRE.Z - SPOTS[i].Y
		local y = ground(x, z)
		local pos = Vector3.new(x, y, z)
		local yaw = math.rad((i % 2 == 0 and 1 or -1) * (14 + 6 * i))
		local data = require(Models:FindFirstChild(kind .. "Data")) :: any
		local model = ModelBuild(data, CFrame.new(), kind)
		model.Parent = f
		local anim = ModelAnimator.new(model, data, clipsOf(kind))
		table.insert(guests, {
			model = model,
			anim = anim,
			pos = pos,
			idle = CFrame.lookAt(pos, pos + Vector3.new(0, 0, -1)) * CFrame.Angles(0, yaw, 0),
			face = CFrame.lookAt(pos, Vector3.new(PLAYER.X, pos.Y, PLAYER.Z)),
			fx = nil :: ParticleEmitter?,
		})
	end
	buildStar(f)
	Lab.frame("A", -1)
end

-- one hop: a little dip, up, land, small rebound
local function hop(u: number, height: number): number
	if u < 0 then
		return 0
	elseif u < 0.08 then
		return -0.12 * math.sin(u / 0.08 * math.pi)
	elseif u < 0.42 then
		return height * math.sin((u - 0.08) / 0.34 * math.pi)
	elseif u < 0.56 then
		return 0.12 * height * math.sin((u - 0.42) / 0.14 * math.pi)
	end
	return 0
end

local function ease(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- the wai, laid over whatever clip the bones hold: w = 0..1 blend
local WAI = {
	-- joints are identity frames, models face -Z: +X swings an arm forward, -X bows the hips/head forward,
	-- +Z turns the left arm in (right arm -Z). Hands meet under the chin, small bow (a deep bow hid the hands under hats)
	["arm.L"] = CFrame.Angles(math.rad(40), 0, math.rad(20)),
	["arm.R"] = CFrame.Angles(math.rad(40), 0, math.rad(-20)),
	["fore.L"] = CFrame.Angles(math.rad(92), 0, math.rad(30)),
	["fore.R"] = CFrame.Angles(math.rad(92), 0, math.rad(-30)),
	hips = CFrame.Angles(math.rad(-9), 0, 0),
	head = CFrame.Angles(math.rad(-10), 0, 0),
}
Lab.WAI = WAI

local function wai(g: any, w: number)
	if w <= 0 then
		return
	end
	for bone, cf in WAI do
		local m = g.anim.Motors[bone]
		if m then
			m.Transform = m.Transform:Lerp(cf, w)
		end
	end
end

-- per option: { delay per guest index, clip, clip length cap, hop height }
local OPT = {
	A = { stagger = 0.04, clip = "Happy", hold = 1.3, hopAt = 0, hopH = 0.9 },
	B = { stagger = 0.16, clip = nil, hold = 0, hopAt = 0, hopH = 0.7 },
	C = { stagger = 0.13, clip = "HappyHat", hold = 1.4, hopAt = 0, hopH = 1.1 },
}

local function poseGuest(g: any, i: number, option: string, t: number)
	local o = OPT[option]
	local u = t - (i - 1) * o.stagger
	-- turn to the player in 0.15 s from the press
	local turn = ease(u / 0.15)
	local rot = g.idle.Rotation:Lerp(g.face.Rotation, turn)
	-- body clip at time u
	local anim = g.anim
	if u < 0 or (option ~= "B" and u > o.hold) or (option == "B") then
		anim:Play("HappyRest", true, 0)
		anim:Step(math.max(0, t + i * 0.7)) -- each guest at its own point of the rest loop
	end
	if u >= 0 and o.clip and u <= o.hold then
		anim:Play(o.clip, false, 0)
		anim:Step(u)
	end
	local lift = hop(u - o.hopAt, o.hopH)
	if option == "B" then
		-- hop (0..0.56) then hands together and bow: in 0.5..0.8, hold to 1.4, out to 1.7
		local w = ease((u - 0.5) / 0.3) * (1 - ease((u - 1.4) / 0.3))
		wai(g, w)
	end
	g.model:PivotTo(CFrame.new(g.pos + Vector3.new(0, lift, 0)) * rot)
end

local function poseStar(option: string, t: number)
	local s = star
	if not s then
		return
	end
	local show = option == "C" and t >= 0.25 and t <= 1.6
	local cam = workspace.CurrentCamera.CFrame.Position
	local centre = CENTRE + Vector3.new(0, ground(CENTRE.X, CENTRE.Z) + 7.2, 0)
	local u = t - 0.25
	local sc = if u < 0.18 then 1.3 * ease(u / 0.18) elseif u < 0.32 then 1.3 - 0.3 * ease((u - 0.18) / 0.14) else 1
	local fade = math.clamp((u - 1.05) / 0.3, 0, 1)
	local flat = Vector3.new(cam.X - centre.X, 0, cam.Z - centre.Z)
	local cf = CFrame.lookAt(centre + Vector3.new(0, 0.9 * ease(u / 1.35), 0), centre + flat)
		* CFrame.Angles(0, 0, math.rad(8 * math.sin(u * 5)))
	local cfs = {}
	for k, p in s.parts do
		p.Transparency = if show then fade else 1
		p.Size = s.sizes[k] * math.max(sc, 0.01)
		cfs[k] = cf * CFrame.new(s.offsets[k] * sc)
	end
	workspace:BulkMoveTo(s.parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end

function Lab.frame(option: string, t: number)
	for i, g in guests do
		poseGuest(g, i, option, t)
	end
	poseStar(option, t)
end

local function burst(g: any)
	local head = g.model:FindFirstChild("B_head") :: BasePart?
	if not head then
		return
	end
	local at = Instance.new("Attachment")
	at.Position = Vector3.new(0, Look.FxHeight, 0)
	at.Parent = head
	local fx = Look.MoodFx.Happy
	local e = Instance.new("ParticleEmitter")
	e.Rate, e.LightInfluence = 0, 0
	e.Texture = fx.Texture
	e.Color = ColorSequence.new(fx.Colors[1], fx.Colors[2])
	e.Size = NumberSequence.new(1.1, 0)
	e.Transparency = NumberSequence.new(0, 1)
	e.Lifetime = NumberRange.new(0.6, 1)
	e.Speed = NumberRange.new(4, 7)
	e.SpreadAngle = Vector2.new(80, 80)
	e.Parent = at
	e:Emit(10)
	task.delay(2, function()
		at:Destroy()
	end)
end

Lab.burst = burst
Lab.guests = function()
	return guests
end

function Lab.play(option: string)
	if live then
		live:Disconnect()
	end
	local t = -0.6
	local fired = {}
	live = RunService.Heartbeat:Connect(function(dt)
		t += dt
		Lab.frame(option, t)
		for i, g in guests do
			local u = t - (i - 1) * OPT[option].stagger
			if option == "A" and u >= 0.2 and not fired[i] then
				fired[i] = true
				burst(g)
			end
		end
		if t > 2.6 then
			t = -0.6
			table.clear(fired)
		end
	end)
end

function Lab.stop()
	if live then
		live:Disconnect()
		live = nil
	end
end

function Lab.cam(view: string?)
	if camBind then
		RunService:UnbindFromRenderStep("ztakecam")
		camBind = false
	end
	local cam = workspace.CurrentCamera
	if not view then
		cam.CameraType = Enum.CameraType.Custom
		return
	end
	local y = ground(CENTRE.X, CENTRE.Z)
	local at, from, fov
	if view == "fp" then
		from = Vector3.new(PLAYER.X, ground(PLAYER.X, PLAYER.Z) + EYE, PLAYER.Z)
		at = CENTRE + Vector3.new(0, y + 2.2, 0)
		fov = 85
	else
		from = CENTRE + Vector3.new(-8, y + 4.6, -12)
		at = CENTRE + Vector3.new(0.6, y + 2.6, -0.8)
		fov = 50
	end
	cam.CameraType = Enum.CameraType.Scriptable
	RunService:BindToRenderStep("ztakecam", Enum.RenderPriority.Camera.Value + 5, function()
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = fov
		cam.CFrame = CFrame.lookAt(from, at)
	end)
	camBind = true
end

_G.TakeLab = Lab
return Lab
