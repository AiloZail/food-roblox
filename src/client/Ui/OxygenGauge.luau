--!strict
-- OxygenGauge - the air left while underwater, no words (GDD 4): one thin ring in the bottom-left corner with
-- the O2 symbol and the air left as a number in its middle (no catch bag on screen: user 2026-12-12). Amber at the
-- first warning; at the last one the ring pulses red and the screen edges glow red. Look: Icons.Oxygen.
-- The ring is two clipped halves, each a circle stroke whose UIGradient hides half of it, turned to the angle.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)

local O = Icons.Oxygen

export type Gauge = {
	update: (inWater: boolean, air: number, airMax: number, warn: number) -> (),
}

local HALF = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0),
	NumberSequenceKeypoint.new(0.4999, 0),
	NumberSequenceKeypoint.new(0.5, 1),
	NumberSequenceKeypoint.new(1, 1),
})

local function circle(parent: Instance, size: UDim2, pos: UDim2): Frame
	local f = Instance.new("Frame")
	f.BackgroundTransparency = 1
	f.Size, f.Position = size, pos
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0.5, 0)
	c.Parent = f
	f.Parent = parent
	return f
end

local function stroke(f: Frame, color: Color3, transparency: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Thickness = O.Thickness
	s.Color = color
	s.Transparency = transparency
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = f
	return s
end

local function number(parent: Instance, size: number): TextLabel
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = O.Font
	t.TextSize = size
	t.TextColor3 = O.Colors[0]
	t.TextStrokeTransparency = O.TextStroke
	t.Text = ""
	t.Parent = parent
	return t
end

local OxygenGauge = {}

function OxygenGauge.new(gui: ScreenGui, edgeGui: ScreenGui): Gauge
	local d = O.Size
	local root = Instance.new("Frame")
	root.Name = "Oxygen"
	root.BackgroundTransparency = 1
	root.AnchorPoint = Vector2.new(0, 1)
	root.Position = UDim2.new(0, O.Margin.X, 1, -O.Margin.Y)
	root.Size = UDim2.fromOffset(d, d)
	root.Visible = false
	root.Parent = gui
	local scale = Instance.new("UIScale")
	scale.Parent = root

	local disc = circle(root, UDim2.fromScale(1, 1), UDim2.new())
	disc.BackgroundColor3 = O.Disc
	disc.BackgroundTransparency = O.DiscTransparency
	stroke(disc, O.Track, O.TrackTransparency)

	-- the filled arc: the right half shows 0..180 degrees, the left half 180..360 (clockwise from the top)
	local fills: { UIStroke } = {}
	local grads: { UIGradient } = {}
	for i, side in { 1, 0 } do
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency = 1
		clip.ClipsDescendants = true
		-- the stroke is drawn outside the circle, so each clip reaches T past the ring's outer edges
		local t = O.Thickness
		clip.Size = UDim2.fromOffset(d / 2 + t, d + 2 * t)
		clip.Position = UDim2.fromOffset(if side == 1 then d / 2 else -t, -t)
		clip.Parent = root
		local ring = circle(
			clip,
			UDim2.fromOffset(d, d),
			UDim2.fromOffset(if side == 1 then -d / 2 else t, t)
		)
		fills[i] = stroke(ring, O.Colors[0], 0)
		local g = Instance.new("UIGradient")
		g.Transparency = HALF
		g.Parent = fills[i]
		grads[i] = g
	end

	-- the O2 symbol over the number (user 2026-12-12: the one exception to "no letters", GDD 4)
	local sym = number(root, O.SymbolSize)
	sym.Text = O.Symbol
	sym.AnchorPoint = Vector2.new(0.5, 1)
	sym.Position = UDim2.new(0.5, 0, 0.5, -O.NumberSize * 0.15)
	sym.Size = UDim2.fromOffset(d, O.SymbolSize)
	local air = number(root, O.NumberSize)
	air.AnchorPoint = Vector2.new(0.5, 0.5)
	air.Position = UDim2.new(0.5, 0, 0.5, O.NumberSize * 0.3)
	air.Size = UDim2.fromOffset(d, O.NumberSize)

	-- red screen edges: four bands fading inward, never over the middle
	local E = O.Edge
	edgeGui.Enabled = false
	local bands: { UIGradient } = {}
	for i, rot in { 0, 90, 180, 270 } do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = E.Color
		f.BorderSizePixel = 0
		local side = i % 2 == 1
		f.Size = if side then UDim2.fromScale(E.Depth, 1) else UDim2.fromScale(1, E.Depth)
		f.AnchorPoint = Vector2.new(if rot == 180 then 1 else 0, if rot == 270 then 1 else 0)
		f.Position = UDim2.fromScale(if rot == 180 then 1 else 0, if rot == 270 then 1 else 0)
		local g = Instance.new("UIGradient")
		g.Rotation = rot
		g.Parent = f
		f.Parent = edgeGui
		bands[i] = g
	end
	local function edges(opacity: number)
		edgeGui.Enabled = opacity > 0
		local seq = NumberSequence.new(1 - opacity, 1)
		for _, g in bands do
			g.Transparency = seq
		end
	end

	local function update(inWater: boolean, a: number, aMax: number, warn: number)
		root.Visible = inWater
		if not inWater then
			edges(0)
			return
		end
		local frac = if aMax > 0 then math.clamp(a / aMax, 0, 1) else 0
		local angle = frac * 360
		grads[1].Rotation = math.min(angle, 180)
		grads[2].Rotation = 180 + math.clamp(angle - 180, 0, 180)
		local col = O.Colors[warn] or O.Colors[0]
		for _, f in fills do
			f.Color = col
		end
		air.TextColor3 = col
		sym.TextColor3 = col
		air.Text = tostring(math.max(0, math.ceil(a)))
		local wave = 0.5 + 0.5 * math.sin(os.clock() * O.Pulse.Hz * 2 * math.pi)
		if warn >= 2 then
			scale.Scale = 1 + O.Pulse.Scale * wave
			edges(E.Warn2 * (0.4 + 0.6 * wave))
		else
			scale.Scale = 1
			edges(if warn == 1 then E.Warn1 else 0)
		end
	end

	return { update = update }
end

return OxygenGauge
