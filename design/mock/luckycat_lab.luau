--!strict
-- Lab: แมวกวักประจำร้าน (รับแขก ขั้น 2, ref design/refs/greet/luckycat-A.jpg approved 2026-12-13 "เอานี่แหละ").
-- CLIENT mock, not game code. The desk bell (CounterBell) sits on the host stand at the entrance; when a new group joins
-- the queue it dings, and the lucky cat beside the grill switches from its slow beckon (Idle) to a fast wave (Wave) so
-- the cook knows guests came. The cat stands on the kitchen floor next to the first grill (GameState Layout Grill1), so
-- it moves with the grill; in the real game it becomes an item the player places when arranging the shop.
-- Run in the Client datamodel (execute_luau). Uses Shared.Models.LuckyCatData/Clips when Rojo has synced them, else
-- _G.LuckyCatData / _G.LuckyCatClips pasted beforehand. API: _G.CatLab.start(), .ring(), .stop()

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Models = (ReplicatedStorage :: any).Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local ModelAnimator = require(Models.ModelAnimator) :: any

local FLOOR_Y = 2.7
local WALL_Z = -26.73
local CAT_SIDE = 3.6 -- studs right of the grill centre
local CAT_OUT = 1.6 -- studs out from the back wall
local CAT_SCALE = 1.0
local HOST_TOP = Vector3.new(-41.05, 6.5, 25.2) -- top of the host stand (Layout Shop.Host + half its height)
local DOOR_Z = 40 -- queue groups stand beyond this z
local WAVE_SECONDS = 2
local SPARKLE = "fff4c0" -- colour key SP: the star eyes, hidden until guests ring (ref panel 2)
local GLOW_COLOR = Color3.fromRGB(255, 214, 140)
local GLOW_BRIGHTNESS = 4
local GLOW_RANGE = 9

local Lab = {}
local folder: Folder? = nil
local cat: any, bell: any = nil, nil
local conns: { RBXScriptConnection } = {}

local function module(name: string): any
	local m = Models:FindFirstChild(name)
	return if m then require(m :: ModuleScript) else (_G :: any)[name]
end

-- pasted data keeps axis-aligned boxes short ({bone, key, size, pos}); ModelBuild wants the 3 axes too
local function full(data: any): any
	for _, b in data.Boxes do
		if b[5] == nil then
			b[5], b[6], b[7] = Vector3.new(-1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0)
		end
	end
	return data
end

local function grillX(): number
	local state = ReplicatedStorage:FindFirstChild("GameState", true)
	local ok, lay =
		pcall(HttpService.JSONDecode, HttpService, state and state:GetAttribute("Layout") or "")
	local g = ok and lay and lay.Grill1
	return if g then g[1] else -41
end

local function lowest(m: Model): number
	local low = math.huge
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Transparency < 1 then
			low = math.min(low, p.Position.Y - p.Size.Y / 2)
		end
	end
	return low
end

local function place(kind: string, at: Vector3, yaw: number, scale: number): any
	local data, clips = full(module(kind .. "Data")), module(kind .. "Clips")
	local m = ModelBuild(data, CFrame.new(at) * CFrame.Angles(0, math.rad(yaw), 0), "Lab_" .. kind)
	if scale ~= 1 then
		m:ScaleTo(scale)
	end
	m:PivotTo(m:GetPivot() + Vector3.new(0, at.Y - lowest(m), 0))
	m.Parent = folder
	local anim = ModelAnimator.new(m, data, clips)
	if clips.Clips.Idle then -- the desk bell only has Ding
		anim:Play("Idle", true, 0)
	end
	return { model = m, anim = anim }
end

function Lab.ring()
	if bell then
		bell.anim:Play("Ding", false, 0)
	end
	if cat then
		cat.anim:Play("Wave", false, 0.05)
		cat.t0 = os.clock()
		for _, p in cat.stars do
			p.Transparency = 0
		end
		task.delay(WAVE_SECONDS, function()
			if cat then
				cat.anim:Play("Idle", true, 0.2)
				cat.t0 = nil
				cat.light.Brightness = 0
				for _, p in cat.stars do
					p.Transparency = 1
				end
			end
		end)
	end
end

function Lab.stop()
	for _, c in conns do
		c:Disconnect()
	end
	conns = {}
	if folder then
		folder:Destroy()
	end
	folder, cat, bell = nil, nil, nil
end

function Lab.start()
	Lab.stop()
	local f = Instance.new("Folder")
	f.Name = "Lab_LuckyCat"
	f.Parent = workspace
	folder = f
	local x = grillX() + CAT_SIDE
	cat = place("LuckyCat", Vector3.new(x, FLOOR_Y, WALL_Z + CAT_OUT), 180, CAT_SCALE) -- faces the cook (+z)
	bell = place("CounterBell", HOST_TOP, 0, 1)
	-- star eyes start hidden; a warm light on the head pulses while the cat waves
	cat.stars = {}
	for _, p in cat.model:GetDescendants() do
		if p:IsA("BasePart") and p.Color:ToHex():lower() == SPARKLE then
			p.Transparency = 1
			table.insert(cat.stars, p)
		end
	end
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows = GLOW_COLOR, GLOW_RANGE, 0, false
	light.Parent = cat.model:FindFirstChild("B_head")
	cat.light = light
	table.insert(
		conns,
		RunService.RenderStepped:Connect(function(dt)
			for _, it in { cat, bell } do
				if it then
					it.anim:Step(dt)
				end
			end
			if cat and cat.t0 then -- glow: quick rise, gentle flicker, fade out by the end of the wave
				local t = (os.clock() - cat.t0) / WAVE_SECONDS
				local env = math.min(t * 6, 1) * (1 - t)
				cat.light.Brightness = GLOW_BRIGHTNESS * env * (0.8 + 0.2 * math.sin(t * 40))
			end
		end)
	)
	table.insert(
		conns,
		CollectionService:GetInstanceAddedSignal("Customer"):Connect(function(a)
			task.wait(0.3) -- the server labels and places the group right after tagging its guests
			if a:IsA("BasePart") and a:FindFirstChild("Status") and a.Position.Z > DOOR_Z then
				Lab.ring()
			end
		end)
	)
end
(_G :: any).CatLab = Lab
return Lab
