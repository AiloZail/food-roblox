--!strict
-- GreetController - a new group joined the door queue (Net "GuestArrived"): every model tagged "Greeter" plays its
-- GreetClip once (the counter bell's Ding, the lucky cat's Wave), and a model with star-eye parts shows them and
-- glows warm for the wave (CustomerLook.Arrival; ref design/refs/greet/luckycat-A.jpg panel 2). Cosmetic only.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)
local Net = require(ReplicatedStorage.Shared.Net)

local GreetController = Knit.CreateController({ Name = "GreetController" })

local A = Look.Arrival

type Glow = { light: PointLight, stars: { BasePart }, t0: number }
local glows: { [Model]: Glow } = {}
local waving: { [Model]: boolean } = {}

local function setStars(g: Glow, on: boolean)
	for _, p in g.stars do
		p.Transparency = if on then 0 else 1
	end
end

-- the star parts and a warm light on the head; nil when the model has no star eyes
local function glowOf(m: Model): Glow?
	local g = glows[m]
	if g then
		return g
	end
	local stars = {}
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") and p.Name == A.StarKey then
			table.insert(stars, p)
		end
	end
	local head = m:FindFirstChild("B_head") or m.PrimaryPart
	if #stars == 0 or not head then
		return nil
	end
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(A.GlowColor[1], A.GlowColor[2], A.GlowColor[3])
	light.Range, light.Brightness, light.Shadows = A.GlowRange, 0, false
	light.Parent = head
	g = { light = light, stars = stars, t0 = 0 }
	glows[m] = g
	return g
end

local function ring()
	local props = Knit.GetController("PropController") :: any
	for _, m in CollectionService:GetTagged("Greeter") do
		local clip = m:GetAttribute("GreetClip")
		if not m:IsA("Model") or typeof(clip) ~= "string" then
			continue
		end
		if props:PlayOnce(m, clip, A.WaveSeconds, A.FadeIn, A.FadeOut) then
			local g = glowOf(m)
			if g then
				g.t0 = os.clock()
				waving[m] = true
				setStars(g, true)
			end
		end
	end
end

function GreetController:KnitStart()
	task.spawn(function()
		local remote = Net.client("GuestArrived")
		if remote then
			remote.OnClientEvent:Connect(ring)
		end
	end)
	-- glow: a quick rise, a light flicker, faded out by the end of the wave
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		for m in waving do
			local g = glows[m]
			local t = (now - g.t0) / A.WaveSeconds
			if t >= 1 or not m.Parent then
				g.light.Brightness = 0
				setStars(g, false)
				waving[m] = nil
			else
				local env = math.min(t * A.GlowRise, 1) * (1 - t)
				local flicker = 1 - A.GlowFlicker + A.GlowFlicker * math.sin(t * A.GlowFlickerRate)
				g.light.Brightness = A.GlowBrightness * env * flicker
			end
		end
	end)
end

return GreetController
