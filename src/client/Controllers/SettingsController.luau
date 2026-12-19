--!strict
-- SettingsController - the player's settings (Config/Settings, design/lobby-balance.md): applied here at once, sent to
-- ProgressService a moment after the last change (saved with the profile). No UI of its own: the settings screen
-- (look still being chosen) calls Get / Set and listens to Changed.
-- Studio try-out, command bar in Client mode: _G.KruaSettings:Set("Graphics", "Low")

local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Signal = require(ReplicatedStorage.Packages.Signal)
local Cfg = require(ReplicatedStorage.Shared.Config.Settings)
local Net = require(ReplicatedStorage.Shared.Net)
local Settings = require(ReplicatedStorage.Shared.Core.Settings)
local Sfx = require(ReplicatedStorage.Shared.Sfx)

local SettingsController = Knit.CreateController({
	Name = "SettingsController",
	Changed = Signal.new(), -- (key: string, value: any)
})

local player = Players.LocalPlayer
local current = Settings.sanitize(nil, Cfg)
local touched = false -- the player changed something before the saved settings arrived: keep theirs
local saveAt: number? = nil

-- graphics: what the place had, so High gives back exactly that
local placeShadows = Lighting.GlobalShadows
local EFFECTS =
	{ BloomEffect = "Bloom", SunRaysEffect = "SunRays", DepthOfFieldEffect = "DepthOfField" }
local placeEnabled: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local baseRate: { [ParticleEmitter]: number } = setmetatable({}, { __mode = "k" }) :: any
local particleScale = 1

local function level()
	return Cfg.Graphics[current.Graphics]
end

local function effect(e: Instance)
	local key = EFFECTS[e.ClassName]
	if key then
		local pe = e :: PostEffect
		if placeEnabled[pe] == nil then
			placeEnabled[pe] = pe.Enabled
		end
		pe.Enabled = placeEnabled[pe] and level()[key]
	end
end

local function emitter(e: Instance)
	if not e:IsA("ParticleEmitter") then
		return
	end
	if baseRate[e] == nil then
		baseRate[e] = e.Rate
		-- other scripts set Rate too (CustomerController's mood puffs): take theirs as the new base
		e:GetPropertyChangedSignal("Rate"):Connect(function()
			local want = (baseRate[e] or 0) * particleScale
			if math.abs(e.Rate - want) > 1e-4 then
				baseRate[e] = e.Rate
				e.Rate = e.Rate * particleScale
			end
		end)
	end
	e.Rate = baseRate[e] * particleScale
end

local function applyGraphics()
	local g = level()
	Lighting.GlobalShadows = placeShadows and g.Shadows
	particleScale = g.Particles
	for _, e in Lighting:GetChildren() do
		effect(e)
	end
	for _, e in workspace:GetDescendants() do
		emitter(e)
	end
end

local function volume(name: string, v: number)
	-- every SoundGroup of that name: one may come from the server and one from this client (Sfx.group)
	for _, g in SoundService:GetChildren() do
		if g.Name == name and g:IsA("SoundGroup") then
			g.Volume = v
		end
	end
end

local function apply(key: string)
	local v = current[key]
	if key == "Sensitivity" then
		-- UserGameSettings().MouseSensitivity cannot be set by a script; this scales the mouse delta the camera reads
		-- shortcut: mouse only, gamepad and touch turn speed stay Roblox's, add them if players ask
		UserInputService.MouseDeltaSensitivity = v
	elseif key == "CameraBob" then
		Knit.GetController("CameraController"):SetShake(v)
	elseif key == "Music" or key == "Sfx" then
		volume(key, v)
	elseif key == "Graphics" then
		applyGraphics()
	end
end

local function applyAll()
	for key in current do
		apply(key)
	end
end

function SettingsController:Get(key: string): any
	return current[key]
end

--- Change one setting: cleaned, applied at once, saved Config.SaveDelay seconds after the last change.
function SettingsController:Set(key: string, value: any)
	if Cfg.Defaults[key] == nil then
		warn(`[Settings] no such setting: {key}`)
		return
	end
	local merged = table.clone(current)
	merged[key] = value
	merged = Settings.sanitize(merged, Cfg)
	if merged[key] == current[key] then
		return
	end
	current, touched = merged, true
	apply(key)
	saveAt = os.clock() + Cfg.SaveDelay
	self.Changed:Fire(key, current[key])
end

function SettingsController:KnitStart()
	Sfx.group("Music")
	Sfx.group("Sfx")
	SoundService.ChildAdded:Connect(function(c)
		if c:IsA("SoundGroup") and current[c.Name] ~= nil then
			volume(c.Name, current[c.Name])
		end
	end)
	Lighting.ChildAdded:Connect(effect)
	workspace.DescendantAdded:Connect(emitter)
	applyAll()

	local function loaded()
		local raw = player:GetAttribute("Settings")
		if touched or typeof(raw) ~= "string" then
			return
		end
		local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
		current = Settings.sanitize(if ok then data else nil, Cfg)
		applyAll()
		for key, v in current do
			self.Changed:Fire(key, v)
		end
	end
	player:GetAttributeChangedSignal("Settings"):Connect(loaded)
	loaded()

	task.spawn(function()
		local remote = Net.client("Settings")
		while true do
			task.wait(0.5)
			if saveAt and os.clock() >= saveAt and remote then
				saveAt = nil
				remote:FireServer(current)
			end
		end
	end)

	if RunService:IsStudio() then
		-- selene: allow(global_usage)
		_G.KruaSettings = self -- Studio command bar only
	end
end

return SettingsController
