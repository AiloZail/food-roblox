--!strict
-- LightController - day or night light for the current phase (Config.Atmosphere): sky, ambient, exposure, bloom
-- and the shop lanterns (PointLights WorldService tags "ShopLamp"). A phase change fades over BlendSeconds,
-- blended here every frame (Atmosphere and Lighting do not tween smoothly). Cosmetic only, each client its own.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local A = require(ReplicatedStorage.Shared.Config.Atmosphere)
local L = require(ReplicatedStorage.Shared.Config.Layout)

local LightController = Knit.CreateController({ Name = "LightController" })

type Look = {
	clock: number,
	brightness: number,
	ambient: Color3,
	outdoor: Color3,
	exposure: number,
	bloom: Vector2, -- intensity, threshold
	lamp: number, -- absolute lantern brightness
	range: number,
	bulb: Color3,
}

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function look(spec: any): Look
	return {
		clock = spec.ClockTime,
		brightness = spec.Brightness,
		ambient = rgb(spec.Ambient),
		outdoor = rgb(spec.OutdoorAmbient),
		exposure = spec.Exposure,
		bloom = Vector2.new(spec.Bloom[1], spec.Bloom[2]),
		lamp = L.Shop.Lamp.Brightness * spec.Lamp,
		range = spec.LampRange or L.Shop.Lamp.Range,
		bulb = rgb(spec.Bulb),
	}
end

local DAY, NIGHT = look(A.Day), look(A.Night)

local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- the clock only moves forward (14.5 -> 20.5 through sunset, 20.5 -> 14.5 through the night and dawn)
local function clockLerp(a: number, b: number, t: number): number
	return (a + ((b - a) % 24) * t) % 24
end

local function mix(a: Look, b: Look, t: number): Look
	return {
		clock = clockLerp(a.clock, b.clock, t),
		brightness = lerp(a.brightness, b.brightness, t),
		ambient = a.ambient:Lerp(b.ambient, t),
		outdoor = a.outdoor:Lerp(b.outdoor, t),
		exposure = lerp(a.exposure, b.exposure, t),
		bloom = a.bloom:Lerp(b.bloom, t),
		lamp = lerp(a.lamp, b.lamp, t),
		range = lerp(a.range, b.range, t),
		bulb = a.bulb:Lerp(b.bulb, t),
	}
end

local function apply(v: Look)
	Lighting.ClockTime = v.clock
	Lighting.Brightness = v.brightness
	Lighting.Ambient = v.ambient
	Lighting.OutdoorAmbient = v.outdoor
	Lighting.ExposureCompensation = v.exposure
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom then
		bloom.Intensity, bloom.Threshold = v.bloom.X, v.bloom.Y
	end
	for _, l in CollectionService:GetTagged("ShopLamp") do
		if l:IsA("PointLight") then
			l.Brightness, l.Range = v.lamp, v.range;
			(l.Parent :: BasePart).Color = v.bulb
		end
	end
end

function LightController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Instance?
	if not gs then
		warn("[Light] no GameState: light stays as the place has it")
		return
	end
	local function target(): Look
		local phase = gs:GetAttribute("Phase")
		return if typeof(phase) == "string" and A.NightPhases[phase] then NIGHT else DAY
	end
	local now = target()
	local from, to, t = now, now, 1
	apply(now)
	gs:GetAttributeChangedSignal("Phase"):Connect(function()
		local goal = target()
		if goal ~= to then
			from, to, t = now, goal, 0
		end
	end)
	-- a lantern the shop builds later takes the current look at once
	CollectionService:GetInstanceAddedSignal("ShopLamp"):Connect(function()
		apply(now)
	end)
	-- another script borrowed the light (LoseController): put ours back
	self.Restore = function()
		apply(now)
	end
	RunService.Heartbeat:Connect(function(dt)
		if t >= 1 then
			return
		end
		t = math.min(t + dt / A.BlendSeconds, 1)
		now = mix(from, to, t)
		apply(now)
	end)
end

return LightController
