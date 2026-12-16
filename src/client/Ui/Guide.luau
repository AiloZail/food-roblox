--!strict
-- Shows what to do right now, without words (user 2026-12-15 "highlight หน่อยให้ทั่วที่ทำ"): a gold ring = touch here,
-- a ring that closes = tap when it is shut (green = now), arrows running along = drag this way. Drawn over
-- everything, the same marks in every close-up and at the station to walk to.
-- Redrawn every frame: the controller calls Guide.clear, then what is on screen asks for its marks (`guide`).

local Players = game:GetService("Players")

local Look = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook).Guide

local Guide = {}

type Ring = { frame: Frame, line: UIStroke, edge: UIStroke }

local gui: ScreenGui? = nil
local rings: { Ring } = {}
local arrows: { Frame } = {}
local usedRings, usedArrows = 0, 0

local function screen(): ScreenGui
	local g = gui
	if not g then
		g = Instance.new("ScreenGui")
		local s = g :: ScreenGui
		s.Name = "KitchenGuide"
		s.IgnoreGuiInset, s.ResetOnSpawn = true, false
		s.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
		gui = s
	end
	return g :: ScreenGui
end

local function stroke(parent: GuiObject, color: Color3, thick: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color, s.Thickness = color, thick
	s.Parent = parent
	return s
end

local function circle(parent: Instance): Frame
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundTransparency = 1
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	f.Parent = parent
	return f
end

-- a ring of `size` screen heights round `at` (pixels)
local function ring(at: Vector2, size: number, color: Color3, clear: number)
	usedRings += 1
	local r = rings[usedRings]
	if not r then
		local f = circle(screen()) -- the dark edge behind, the coloured line on top
		local top = circle(f)
		top.Position, top.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1)
		r = { frame = f, edge = stroke(f, Look.Edge, 0), line = stroke(top, color, 0) }
		rings[usedRings] = r
	end
	local high = workspace.CurrentCamera.ViewportSize.Y
	r.frame.Visible = true
	r.frame.Position = UDim2.fromOffset(at.X, at.Y)
	r.frame.Size = UDim2.fromOffset(size * high, size * high)
	r.line.Color, r.line.Thickness = color, Look.Line * high
	r.edge.Thickness = Look.Line * high * 1.6
	r.line.Transparency, r.edge.Transparency = clear, 0.4 + clear * 0.6
end

-- an arrow head at `at` (pixels) pointing along `way`
local function arrow(at: Vector2, way: Vector2, clear: number)
	usedArrows += 1
	local a = arrows[usedArrows]
	if not a then
		a = Instance.new("Frame")
		a.AnchorPoint = Vector2.new(0.5, 0.5)
		a.BackgroundTransparency = 1
		for i, side in { -1, 1 } do -- points right as built; its tip on the frame's right edge
			local bar = Instance.new("Frame")
			bar.Name = `Bar{i}`
			bar.AnchorPoint = Vector2.new(0.5, 0.5)
			bar.Size = UDim2.fromScale(0.8, 0.24)
			bar.Position = UDim2.fromScale(0.55, 0.5 + side * 0.22)
			bar.Rotation = -side * 45
			bar.BorderSizePixel = 0
			bar.BackgroundColor3 = Look.Color
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0.5, 0)
			c.Parent = bar
			stroke(bar, Look.Edge, 2).Transparency = 0.4
			bar.Parent = a
		end
		a.Parent = screen()
		arrows[usedArrows] = a
	end
	local size = Look.Arrow * workspace.CurrentCamera.ViewportSize.Y
	a.Visible = true
	a.Position, a.Size = UDim2.fromOffset(at.X, at.Y), UDim2.fromOffset(size, size)
	a.Rotation = math.deg(math.atan2(way.Y, way.X))
	for _, bar in a:GetChildren() do
		local b = bar :: Frame
		b.BackgroundTransparency = clear
		local s = b:FindFirstChildOfClass("UIStroke") :: UIStroke
		s.Transparency = 0.4 + clear * 0.6
	end
end

local function pixels(at: Vector3): Vector2?
	local p = workspace.CurrentCamera:WorldToViewportPoint(at)
	return if p.Z > 0 then Vector2.new(p.X, p.Y) else nil
end

-- 0..1..0, the slow breath of everything that waits for the player
local function breath(): number
	return 0.5 - 0.5 * math.cos(os.clock() * math.pi * 2 / Look.BreathSeconds)
end

-- arrows running from a to b
local function run(a: Vector2, b: Vector2)
	local way = b - a
	if way.Magnitude < 1 then
		return
	end
	for i = 1, Look.Arrows do
		local u = (os.clock() / Look.RunSeconds + i / Look.Arrows) % 1
		arrow(a + way * u, way, 1 - math.sin(u * math.pi) ^ 0.6)
	end
end

function Guide.clear()
	for _, r in rings do
		r.frame.Visible = false
	end
	for _, a in arrows do
		a.Visible = false
	end
	usedRings, usedArrows = 0, 0
end

--- Touch here (or let go here, while something is dragged).
function Guide.tap(at: Vector3)
	local p = pixels(at)
	if p then
		ring(p, Look.Ring * (1 + 0.2 * breath()), Look.Color, 0)
	end
end

--- Tap when the closing ring is shut. `left`: 1 wide open .. 0 shut; `now`: it counts; `lost`: this one will not.
function Guide.beat(at: Vector3, left: number, now: boolean, lost: boolean)
	local p = pixels(at)
	if p then
		local color = if lost then Look.No elseif now then Look.Good else Look.Color
		ring(p, Look.Ring, color, 0)
		ring(p, Look.Ring * (1 + left * Look.Open), color, 0.15)
	end
end

--- Drag what is at `from` to `to`.
function Guide.drag(from: Vector3, to: Vector3)
	local a, b = pixels(from), pixels(to)
	if a and b then
		ring(a, Look.Ring * (1 + 0.2 * breath()), Look.Color, 0)
		ring(b, Look.Ring * 0.7, Look.Color, 0.35)
		run(a, b)
	end
end

--- Rub to and fro between the two.
function Guide.rub(from: Vector3, to: Vector3)
	local a, b = pixels(from), pixels(to)
	if a and b then
		if os.clock() % (Look.RunSeconds * 2) < Look.RunSeconds then
			a, b = b, a
		end
		run(a :: Vector2, b :: Vector2)
	end
end

--- Round and round: arrows chasing each other on a circle, given as points on it.
function Guide.round(at: (turn: number) -> Vector3, seconds: number)
	for i = 1, Look.Arrows do
		local turn = os.clock() / seconds + i / Look.Arrows
		local a, b = pixels(at(turn)), pixels(at(turn + 0.02))
		if a and b then
			arrow(a, b - a, 0)
		end
	end
end

--- Grab it and flick it up.
function Guide.flick(at: Vector3)
	local p = pixels(at)
	if p then
		ring(p, Look.Ring * (1 + 0.2 * breath()), Look.Color, 0)
		run(p, p - Vector2.yAxis * Look.Flick * workspace.CurrentCamera.ViewportSize.Y)
	end
end

--- Go there next: an arrow bobbing over a station.
function Guide.go(at: Vector3)
	local p = pixels(at)
	if p then
		local high = workspace.CurrentCamera.ViewportSize.Y
		for i = 0, 1 do
			arrow(p - Vector2.yAxis * (0.02 * breath() + i * 0.035) * high, Vector2.yAxis, i * 0.3)
		end
	end
end

return Guide
