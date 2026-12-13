--!strict
-- Night light lab (client mock, not game code): three looks for the evening service, on the real shop.
-- User 2026-12-13: "อย่าลืมเรื่องไฟมันสว่างไปนะ" → "เรื่องไฟสว่าง". Today nothing sets the light: the place keeps
-- ClockTime 14.5 / Brightness 3 all day, and the 17 shop lamps (PointLight 1.8, range 18) add on top.
-- Ref (approved): design/refs/shop/I-shop5-night.jpeg - deep blue sky, warm pools under each lantern, sand lit
-- near the shop, nothing pitch black.
-- Run in the Client datamodel: NightLab.set("A" | "B" | "C"), NightLab.restore(), NightLab.cam("kitchen" | ...).

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local Lab = {}

-- every value one look changes; lamps = shop PointLights (multiplier on their own brightness, range in studs)
-- round 1 (A dusk 18.6 / B night 20.5 / C late 22 with lamps x0.6-0.8, range 18-22): outside read as night in all
-- three, but inside stayed bright and C (range 22, bloom threshold 1.0) blew out the room: the light inside comes
-- from 17 overlapping lamps in a small room, not the sky. Round 2 keeps one night sky and changes only the lamps.
local SKY = { ClockTime = 20.5, Brightness = 0.4, OutdoorAmbient = { 70, 80, 125 } }
Lab.Looks = {
	A = { -- soft all over: every lamp on low, the room evenly warm
		Ambient = { 60, 55, 65 },
		Exposure = -0.1,
		Lamp = 0.5,
		LampRange = 16,
		Bloom = { 0.5, 1.3 }, -- intensity, threshold
	},
	B = { -- pools under each lantern like the ref, darker between them
		Ambient = { 40, 42, 65 },
		Exposure = -0.1,
		Lamp = 0.5,
		LampRange = 11,
		Bloom = { 0.6, 1.2 },
	},
	C = { -- dim: lanterns glow, the room is in shade, faces still readable
		Ambient = { 28, 30, 48 },
		Exposure = -0.1,
		Lamp = 0.35,
		LampRange = 10,
		Bloom = { 0.6, 1.2 },
	},
}
for _, look in Lab.Looks do
	for k, v in SKY do
		(look :: any)[k] = v
	end
end

Lab.Views = {
	kitchen = { Vector3.new(-41, 7.5, -19), Vector3.new(-41, 5, -27) }, -- the cook's eye at Grill1
	dining = { Vector3.new(-45, 9, 22), Vector3.new(-62, 4, 4) }, -- from the host stand over the tables
	front = { Vector3.new(-55, 10, 64), Vector3.new(-48, 6, 22) }, -- from the queue toward the shop
}

local saved: { [string]: any }? = nil

local function lamps(): { PointLight }
	local out = {}
	for _, l in workspace:GetDescendants() do
		if
			l:IsA("PointLight")
			and l.Parent
			and l.Parent:IsA("BasePart")
			and l.Parent.Name == "LT"
		then
			table.insert(out, l)
		end
	end
	return out
end

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

function Lab.set(name: string)
	local look = Lab.Looks[name]
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if not saved then
		saved = {
			ClockTime = Lighting.ClockTime,
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			Exposure = Lighting.ExposureCompensation,
			Bloom = bloom and { bloom.Intensity, bloom.Threshold },
		}
		for _, l in lamps() do
			l:SetAttribute("LabBrightness", l.Brightness)
			l:SetAttribute("LabRange", l.Range)
		end
	end
	Lighting.ClockTime = look.ClockTime
	Lighting.Brightness = look.Brightness
	Lighting.Ambient = rgb(look.Ambient)
	Lighting.OutdoorAmbient = rgb(look.OutdoorAmbient)
	Lighting.ExposureCompensation = look.Exposure
	if bloom then
		bloom.Intensity, bloom.Threshold = look.Bloom[1], look.Bloom[2]
	end
	for _, l in lamps() do
		l.Brightness = (l:GetAttribute("LabBrightness") :: number) * look.Lamp
		l.Range = look.LampRange
	end
end

function Lab.restore()
	local s = saved
	if not s then
		return
	end
	Lighting.ClockTime = s.ClockTime
	Lighting.Brightness = s.Brightness
	Lighting.Ambient = s.Ambient
	Lighting.OutdoorAmbient = s.OutdoorAmbient
	Lighting.ExposureCompensation = s.Exposure
	local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
	if bloom and s.Bloom then
		bloom.Intensity, bloom.Threshold = s.Bloom[1], s.Bloom[2]
	end
	for _, l in lamps() do
		l.Brightness = l:GetAttribute("LabBrightness") :: number
		l.Range = l:GetAttribute("LabRange") :: number
	end
	saved = nil
end

-- hold the camera on a view (the game camera writes it every frame); nil gives it back
function Lab.cam(view: string?)
	pcall(function()
		RunService:UnbindFromRenderStep("NightLabCam")
	end)
	local cam = workspace.CurrentCamera
	if not view then
		cam.CameraType = Enum.CameraType.Custom
		return
	end
	local v = Lab.Views[view]
	RunService:BindToRenderStep("NightLabCam", Enum.RenderPriority.Last.Value + 10, function()
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame = CFrame.lookAt(v[1], v[2])
	end)
end
(_G :: any).NightLab = Lab
return Lab
