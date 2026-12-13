-- StandDemo: plays the showcase built by StandBuild. Loops every item's clip (silent, effects on cue frames),
-- and on a click replays the item's action with its sounds. Client only: cosmetics, nothing replicates.
-- Studio only, and only when a Stand was built (StandBuild in Edit). Key T: go to the stand and back.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
if not RunService:IsStudio() then
	return
end
local stand = workspace:WaitForChild("Stand", 10)
if not stand then
	return
end
local Models = RS:WaitForChild("Shared"):WaitForChild("Models")
local ModelAnimator = require(Models.ModelAnimator)
local Sfx = require(RS.Shared.Sfx)
local Items = require(RS:WaitForChild("StandKit"):WaitForChild("StandItems"))

local player = game:GetService("Players").LocalPlayer
player:RequestStreamAroundAsync(stand:GetPivot().Position) -- Stand is Persistent; this just waits for it to land

-- T: teleport to the stand's arrival pad, T again: back to where you were
local back: CFrame? = nil
UserInputService.InputBegan:Connect(function(input, processed)
	if processed or input.KeyCode ~= Enum.KeyCode.T then
		return
	end
	local root = player.Character
		and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local arrive = stand:FindFirstChild("Arrive") :: BasePart?
	if not (root and arrive) then
		return
	end
	if back then
		root.CFrame, back = back, nil
	else
		back = root.CFrame
		-- face -z, towards the rows
		root.CFrame = CFrame.new(arrive.Position + Vector3.new(0, 4, 0))
	end
end)
local live = {}

local function fire(holder, name)
	local fx = holder.Model:FindFirstChild("Fx")
	if not fx then
		return
	end
	for _, e in fx:GetDescendants() do
		if e.Name == name and e:IsA("ParticleEmitter") then
			e:Emit(e:GetAttribute("Burst") or 10)
		end
	end
end

-- cue list: { {frame, name}, ... } -> calls fn(name) for every cue crossed between f0 and f1 (no wrap)
local function cues(list, f0, f1, fn)
	for _, c in list or {} do
		if c[1] >= f0 and c[1] < f1 then
			fn(c[2])
		end
	end
end

-- a named clip, or the item's loop clip, or the first clip the model has
local function pick(clips, ...)
	for _, name in { ... } do
		if name and clips.Clips[name] then
			return name
		end
	end
	return next(clips.Clips)
end

for _, it in Items.Items do
	local holder = stand.Items:FindFirstChild(it.id) -- skipped by StandBuild if its model failed
	local m = holder and holder:FindFirstChild("Model")
	if not m then
		continue
	end
	local clips = require(Models[it.id .. "Clips"])
	it = table.clone(it)
	it.loop = pick(clips, it.loop, "Idle")
	it.click = pick(clips, it.click, it.loop)
	local anim = ModelAnimator.new(m, require(Models[it.id .. "Data"]), clips)
	anim:Play(it.loop, true, 0)
	local s = { it = it, holder = holder, anim = anim, mode = "loop", last = 0 }
	if it.ambient then
		s.ambient = Sfx.play(it.ambient, m:WaitForChild("Fx"):WaitForChild("Top"))
	end
	local function click()
		s.mode = "click"
		s.last = -1
		anim:Play(it.click, false, 0.1)
	end
	for _, cd in holder:GetDescendants() do
		if cd:IsA("ClickDetector") then
			cd.MouseClick:Connect(click)
		end
	end
	live[it.id] = s
end

local t = 0
RunService.Heartbeat:Connect(function(dt)
	t += dt
	for _, s in live do
		local a = s.anim
		a:Step(dt)
		local f = a:Frame()
		local L = a.Clip.Length
		if s.mode == "loop" then
			if f < s.last then -- wrapped
				cues(s.it.loopFx, s.last, L + 1, function(n)
					fire(s.holder, n)
				end)
				s.last = -1
			end
			cues(s.it.loopFx, s.last, f, function(n)
				fire(s.holder, n)
			end)
		else
			local fxList = s.it.clickFx or s.it.loopFx
			cues(fxList, s.last, f, function(n)
				fire(s.holder, n)
			end)
			cues(s.it.clickSfx, s.last, f, function(n)
				Sfx.play(n, s.holder.Pedestal, 0.06)
			end)
			if f >= L then
				s.mode = "loop"
				a:Play(s.it.loop, true, 0.25)
				f = 0
			end
		end
		s.last = f
	end
	-- coal flicker on the grills, blue flame flutter on the wok stove
	for id, seed in { Grill = 0, LongGrill = 7 } do
		local g = live[id]
		local l = g and g.holder.Model.Fx.Top:FindFirstChild("Coals")
		if l then
			l.Brightness = 1.8 + 0.5 * math.noise(t * 3 + seed) + 0.25 * math.sin(t * 11 + seed)
		end
	end
	local w = live.WokStove
	local fl = w and w.holder.Model.Fx.Top:FindFirstChild("Flame")
	if fl then
		fl.Brightness = 1.4 + 0.3 * math.noise(t * 6)
	end
	-- conveyor: slide every slat along its weld by one slat pitch per second, wrapping (slats are identical)
	local c = live.Conveyor
	if c then
		c.slats = c.slats
			or (function()
				local list = {}
				for _, p in c.holder.Model:GetChildren() do
					local wd = p:IsA("BasePart")
						and p.Name == "SL"
						and p:FindFirstChildOfClass("Weld")
					if wd then
						table.insert(list, { wd, wd.C0 })
					end
				end
				local mdl = c.holder.Model
				local d = (mdl.B_rollR.Position - mdl.B_rollL.Position).Unit -- belt runs towards the right roller
				c.dir = mdl.B_root.CFrame:VectorToObjectSpace(d)
				return list
			end)()
		local pitch = 0.08 * 3 -- PITCH (m) x STUDS in conveyor.py
		local off = (t * pitch) % pitch
		for _, e in c.slats do
			e[1].C0 = CFrame.new(c.dir * off) * e[2] -- C0 lives in the bone part's space
		end
	end
end)
