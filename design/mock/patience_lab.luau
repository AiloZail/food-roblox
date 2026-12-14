--!nocheck
-- Mock (client, Play): how the patience bar shows it starts over when a group sits (night-greet step 6).
-- Sits on top of the real game, no game code changed: when a table's card appears it hides the real one and plays
-- a clone. Every option starts the bar where the group's bar was while being led (it was low) and fills it up.
--   _G.PatienceLab.mode = "A" | "B" | "C" | nil   (nil = the game as it is)
--   A  card waits until everyone sits, pops up, bar fills smoothly, a burst behind the card
--   B  card shows at once with the old bar; each guest that lands on a stool fills one share (bump + small burst)
--   C  card waits until everyone sits, appears big with the old bar, fills while turning green, then shrinks back
--   _G.PatienceLab.stop()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local old = rawget(_G, "PatienceLab")
if old then
	old.stop()
end

local Lab = {
	mode = "A",
	K = { Fill = 0.9, Share = 0.3, Big = 1.7, Hold = 0.3, Shrink = 0.35, Burst = 1.7, Timeout = 12, Near = 0.3 },
}
local conns = {}
local seen = {} -- holder -> { bar, color } while a group walks (its bar under the card or the slim bar)
local recent = { bar = nil, color = nil, at = 0 }
local GREEN = Color3.fromRGB(90, 200, 90)
Lab.log = {} -- what happened, for the lead to read back through the MCP

local function gui()
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function tw(obj, t, props, style)
	local x = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
	x:Play()
	return x
end

-- the bar of the card: the frame anchored to the bottom edge that holds the fill
local function barOf(bb)
	for _, d in bb:GetDescendants() do
		if d:IsA("Frame") and d.AnchorPoint == Vector2.new(0.5, 1) then
			local fill = d:FindFirstChildWhichIsA("Frame")
			if fill then
				return d, fill
			end
		end
	end
end

-- the burst sits on its own bigger sign behind the card, so the card's small sign does not clip it
local function burst(real, size)
	local bb = Instance.new("BillboardGui")
	bb.Name = "PatienceLabBurst"
	bb.Adornee = real.Adornee
	bb.Size = UDim2.new(real.Size.X.Scale * 3, real.Size.X.Offset * 3, real.Size.Y.Scale * 3, real.Size.Y.Offset * 3)
	bb.StudsOffset = real.StudsOffset
	bb.StudsOffsetWorldSpace = real.StudsOffsetWorldSpace
	bb.AlwaysOnTop = real.AlwaysOnTop
	bb.MaxDistance = real.MaxDistance
	bb.Parent = real.Parent
	local b = Instance.new("ImageLabel")
	b.BackgroundTransparency = 1
	b.Image = "rbxasset://textures/KruaIcons/burst.png"
	b.AnchorPoint = Vector2.new(0.5, 0.5)
	b.Position = UDim2.fromScale(0.5, 0.5)
	b.Size = UDim2.fromScale(0.2, 0.2)
	b.Parent = bb
	tw(b, 0.45, { Size = UDim2.fromScale(size / 3, size / 3), Rotation = 40 })
	tw(b, 0.6, { ImageTransparency = 1 }, Enum.EasingStyle.Sine)
	task.delay(0.65, function()
		bb:Destroy()
	end)
end

-- drive the real card ourselves every frame for `dur` seconds (the game's binding rewrites the bar whenever the
-- server ticks patience, so a tween would be overwritten): f(a) gets 0..1
local function animate(dur, f)
	local t0 = os.clock()
	repeat
		local a = math.clamp((os.clock() - t0) / dur, 0, 1)
		f(a)
		RunService.RenderStepped:Wait()
	until a >= 1
end

-- guests of this table and whether each sits on its stool yet (drawn model on its anchor, standing still)
local function guestsAt(index)
	local out = {}
	for _, a in CollectionService:GetTagged("Customer") do
		if a:GetAttribute("Table") == index and a:GetAttribute("Seated") then
			local d = a:FindFirstChild("Drawn")
			local m = d and d.Value
			if m then
				table.insert(out, { anchor = a, model = m })
			end
		end
	end
	return out
end

local function seated(g)
	local p, q = g.model:GetPivot().Position, g.anchor.Position
	local on = Vector2.new(p.X - q.X, p.Z - q.Z).Magnitude < Lab.K.Near
	local still = g.last and (p - g.last).Magnitude < 0.01
	g.last = p
	return on and still
end

local function play(holder, real)
	-- a LocalScript has its own _G: the lead sets LocalPlayer attribute PatienceLab = "A"|"B"|"C" through the MCP
	local mode = Players.LocalPlayer:GetAttribute("PatienceLab") or Lab.mode
	local K = Lab.K
	local index = tonumber(holder.Parent.Name:match("%d+"))
	local from = if os.clock() - recent.at < 1.5 and recent.bar then recent.bar else 0.5
	local fromColor = recent.color or Color3.fromRGB(235, 190, 60)
	-- the real card, animated in place (a copy taken now would be blank: its picture is set a little later)
	local card = real:WaitForChild("Tag")
	local ui = card:FindFirstChildWhichIsA("UIScale")
	local base = ui.Scale -- the game may size the card; every pop is relative to that
	-- pops grow the whole sign (a bigger card inside a sign of the same size is clipped at its edge)
	local S = real.Size
	local scale = setmetatable({}, {
		__newindex = function(_, _, v)
			real.Size = UDim2.new(S.X.Scale * v, S.X.Offset * v, S.Y.Scale * v, S.Y.Offset * v)
		end,
	})
	local back, fill = barOf(real)
	local shown = from -- what the bar shows while the lab holds it
	local holdConn = RunService.RenderStepped:Connect(function()
		back.Visible = true
		fill.Size = UDim2.fromScale(shown, 1)
		fill.BackgroundColor3 = fromColor:Lerp(GREEN, (shown - from) / math.max(1 - from, 1e-3))
	end)
	real.Enabled = mode == "B"
	local t0 = os.clock()
	local guests = guestsAt(index)
	local landed, n = {}, 0
	local function allSat()
		for i, g in guests do
			if not landed[i] and seated(g) then
				landed[i] = true
				n += 1
				if mode == "B" then
					local a0, a1 = shown, from + (1 - from) * n / #guests
					burst(real, 1.1)
					task.spawn(animate, K.Share, function(a)
						shown = a0 + (a1 - a0) * a
						scale.Scale = 1 + 0.15 * math.sin(a * math.pi)
					end)
				end
			end
		end
		return n == #guests
	end
	while not allSat() and os.clock() - t0 < K.Timeout and real.Parent do
		RunService.Heartbeat:Wait()
	end
	table.insert(Lab.log, string.format("mode=%s table=%s from=%.2f sat after %.2fs", mode, tostring(index), from, os.clock() - t0))
	Players.LocalPlayer:SetAttribute("PatienceLabLog", table.concat(Lab.log, " | "))
	if mode == "A" then
		real.Enabled = true
		animate(0.3, function(a) -- pop: 0.6 -> 1.15 -> 1
			scale.Scale = if a < 0.7 then 0.6 + 0.55 * (a / 0.7) else 1.15 - 0.15 * ((a - 0.7) / 0.3)
		end)
		animate(K.Fill, function(a)
			shown = from + (1 - from) * (1 - (1 - a) ^ 2)
		end)
		burst(real, K.Burst)
		task.wait(0.6)
	elseif mode == "B" then
		task.wait(K.Share + 0.5)
	elseif mode == "C" then
		real.Enabled = true
		scale.Scale = K.Big
		task.wait(K.Hold)
		animate(K.Fill, function(a)
			shown = from + (1 - from) * (1 - (1 - a) ^ 2)
		end)
		burst(real, K.Burst * K.Big)
		animate(K.Shrink, function(a)
			scale.Scale = K.Big + (1 - K.Big) * a
		end)
		task.wait(0.3)
	end
	holdConn:Disconnect()
	scale.Scale = 1
	ui.Scale = base
	real.Enabled = true
end

local function added(holder)
	local host = holder.Parent
	if not (Lab.mode and host and CollectionService:HasTag(host, "DiningTable")) then
		return
	end
	task.spawn(function()
		local real
		for _ = 1, 30 do
			for _, bb in gui():GetChildren() do
				if bb.Name == "StatusTag" and bb.Adornee == host then
					real = bb
				end
			end
			if real then
				break
			end
			RunService.Heartbeat:Wait()
		end
		if real then
			play(holder, real)
		end
	end)
end

table.insert(conns, RunService.Heartbeat:Connect(function()
	for _, h in CollectionService:GetTagged("Status") do
		local b = h:GetAttribute("Bar")
		if typeof(b) == "number" and h.Parent and not CollectionService:HasTag(h.Parent, "DiningTable") then
			seen[h] = { bar = b, color = h:GetAttribute("BarColor") }
		end
	end
end))
table.insert(conns, CollectionService:GetInstanceRemovedSignal("Status"):Connect(function(h)
	local s = seen[h]
	if s then
		recent = { bar = s.bar, color = s.color, at = os.clock() }
		seen[h] = nil
	end
end))
table.insert(conns, CollectionService:GetInstanceAddedSignal("Status"):Connect(added))

function Lab.stop()
	for _, c in conns do
		c:Disconnect()
	end
	for _, bb in gui():GetChildren() do
		if bb.Name == "PatienceLabBurst" then
			bb:Destroy()
		elseif bb.Name == "StatusTag" then
			bb.Enabled = true
		end
	end
	_G.PatienceLab = nil
end

_G.PatienceLab = Lab
return "PatienceLab ready, mode " .. tostring(Lab.mode)
