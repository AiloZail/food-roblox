--!strict
-- Skewering on the board (kitchen-steps ✅ "ผู้เล่นลงมือเอง", ported from design/mock/skewer_play_lab.client.luau):
-- the shrimp put on the board lies as raw prawns waiting on the counter left of it. In the close-up: drag a prawn to
-- move it (let go near another's line, it joins that line), tap it to turn it a quarter, drag the stick to aim (chalk
-- dashes show the line, the prawns it will go through get an outline), let go to stab. When every prawn is on the
-- line they stick (green = across the body and centred, yellow = the edge or lengthwise) and the stick lifts to show
-- them, then rests loaded; a tap on it asks for the skewer. Fewer on the line: the stick slides back out.
-- Display only: the server holds the shrimp and hands out the skewer (KitchenService:_boardTake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Guide = require(script.Parent.Guide)
local SkewerModel = require(script.Parent.SkewerModel)

local B = KitchenLook.Board

export type Prawn = {
	m: Model,
	base: CFrame, -- its rotation as it lies on the stick
	half: Vector3, -- X along a stick through it, Z across, Y up
	pos: Vector2, -- board space x, z
	yaw: number,
	shown: number,
	lift: number,
	held: boolean,
	pinned: CFrame?, -- relative to the stick, once stuck
	quality: string?,
	hl: Highlight,
}

export type Game = {
	frame: CFrame, -- board space -> world
	counter: Vector2, -- the counter's half size in board space (x, z)
	counterY: number, -- the counter top below the board top
	prawns: { Prawn },
	stick: Model,
	dashes: { BasePart },
	mode: string, -- rest | aim | thrust | lift | back | loaded
	tip: Vector3,
	aimZ: number,
	t: number,
	stuck: { Prawn }?,
	press: { kind: string, pr: Prawn?, start: Vector2, moved: boolean }?,
	hidden: { BasePart }, -- the counter's own props over the play area (B.Hide), shown again on destroy
}

local BoardGame = {}

local function ease(u: number): number
	return 1 - (1 - u) * (1 - u)
end

-- board space for a board counter part, +Z toward `toward` (the cook's side; the counter's front, its -Z, when nil)
function BoardGame.frameOf(part: BasePart, toward: Vector3?): CFrame
	local z = -part.CFrame.ZVector
	if toward and z:Dot(toward) < 0 then
		z = -z
	end
	z = Vector3.new(z.X, 0, z.Z).Unit
	local top = part.CFrame * CFrame.new(0, part.Size.Y / 2 + KitchenLook.BoardTop, 0)
	return CFrame.fromMatrix(top.Position, Vector3.new(z.Z, 0, -z.X), Vector3.yAxis) -- x = up cross z
end

local function onBoard(p: Vector2): boolean
	return p.Magnitude < B.R + 0.15
end

-- the prawn's half extents on the board plane (along the stick, across it) at its current quarter turn
local function halfXZ(pr: Prawn): (number, number)
	local odd = math.round(pr.yaw / (math.pi / 2)) % 2 == 1
	return if odd then pr.half.Z else pr.half.X, if odd then pr.half.X else pr.half.Z
end

local function wouldHit(pr: Prawn, z: number): string?
	if pr.held or pr.pinned or not onBoard(pr.pos) then
		return nil
	end
	local along, across = halfXZ(pr)
	return Grill.stab(z - pr.pos.Y, along, across, GameConfig.Grill)
end

local function restTip(g: Game): Vector3
	return Vector3.new(B.RestTip.X, g.counterY + B.PierceY, B.RestTip.Z)
end

--- Hide the counter's own props over the play area (B.Hide) on this client; returns them to show again.
function BoardGame.clear(part: BasePart): { BasePart }
	local hidden = {}
	local drawn = part:FindFirstChild("Drawn") -- KitchenService: the counter model
	local model = if drawn and drawn:IsA("ObjectValue") then drawn.Value else nil
	for _, b in if model then model:GetDescendants() else {} do
		if b:IsA("BasePart") and B.Hide[b.Name] then
			b.LocalTransparencyModifier = 1
			table.insert(hidden, b)
		end
	end
	return hidden
end

--- The prawns waiting and the bare stick on `part` (a "SkewerBoard" counter), seen from `toward`. Parented under the
--- camera (this client only).
function BoardGame.new(part: BasePart, toward: Vector3?): Game
	local frame = BoardGame.frameOf(part, toward)
	local g: Game = {
		frame = frame,
		counter = Vector2.new(part.Size.X / 2, part.Size.Z / 2),
		counterY = -KitchenLook.BoardTop,
		prawns = {},
		stick = SkewerModel.stick(),
		dashes = {},
		mode = "rest",
		tip = Vector3.zero,
		aimZ = 0,
		t = 0,
		stuck = nil,
		press = nil,
		hidden = BoardGame.clear(part),
	}
	g.tip = restTip(g)
	g.stick.Parent = workspace.CurrentCamera
	for i, z in B.WaitZ do
		local m, half = SkewerModel.prawn()
		local hl = Instance.new("Highlight")
		hl.FillTransparency, hl.OutlineTransparency, hl.Enabled = 1, 0, false
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = m
		m.Parent = workspace.CurrentCamera
		local yaw = (i % 4) * math.pi / 2 -- each a different way round: turning them is part of the job
		table.insert(g.prawns, {
			m = m,
			base = m:GetPivot().Rotation,
			half = half,
			pos = Vector2.new(B.WaitX, z),
			yaw = yaw,
			shown = yaw,
			lift = 0,
			held = false,
			pinned = nil,
			quality = nil,
			hl = hl,
		})
	end
	for i = 1, B.Dashes do
		local d = Instance.new("Part")
		d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow =
			true, false, false, false, false
		d.Size = Vector3.new(0.11, 0.035, 0.035)
		d.Material, d.Color, d.Transparency = Enum.Material.Neon, B.Dash, 1
		d.Parent = workspace.CurrentCamera
		g.dashes[i] = d
	end
	BoardGame.step(g, 0)
	return g
end

--- A screen point on the level `y` of a board `frame` (board space, default the board's top), as board space (x, z); nil when the ray
--- runs level with it. Things on the lower counter are picked at their own height, not through the board's level.
function BoardGame.point(frame: CFrame, screen: Vector2, y: number?): Vector2?
	local ray = workspace.CurrentCamera:ViewportPointToRay(screen.X, screen.Y)
	local o, d = frame:PointToObjectSpace(ray.Origin), frame:VectorToObjectSpace(ray.Direction)
	if math.abs(d.Y) < 1e-4 then
		return nil
	end
	local p = o + d * (((y or 0) - o.Y) / d.Y)
	return Vector2.new(p.X, p.Z)
end

local function nearStick(g: Game, screen: Vector2): boolean
	local p = BoardGame.point(g.frame, screen, g.tip.Y)
	return p ~= nil
		and p.X > g.tip.X - 0.3
		and p.X < g.tip.X + 2.7
		and math.abs(p.Y - g.tip.Z) < 0.45
end

--- A press: returns "take" when it was on the loaded stick (the controller asks the server for the skewer).
function BoardGame.down(g: Game, screen: Vector2): string?
	local p = BoardGame.point(g.frame, screen)
	if not p or g.mode == "thrust" or g.mode == "lift" or g.mode == "back" then
		return nil
	end
	if g.mode == "loaded" then
		return if nearStick(g, screen) then "take" else nil
	end
	local best, bd = nil, B.Grab
	for _, pr in g.prawns do
		local at = BoardGame.point(g.frame, screen, pr.m:GetPivot().Y - g.frame.Y) -- at the prawn's own height
		local d = if at then (at - pr.pos).Magnitude else math.huge
		if not pr.pinned and d < bd then
			best, bd = pr, d
		end
	end
	if best then
		g.press = { kind = "prawn", pr = best, start = screen, moved = false }
	elseif nearStick(g, screen) then
		g.press = { kind = "stick", start = screen, moved = false }
		g.mode = "aim"
		g.aimZ = math.clamp(p.Y, -B.AimRangeZ, B.AimRangeZ)
	end
	return nil
end

function BoardGame.move(g: Game, screen: Vector2)
	local press = g.press
	local p = press and BoardGame.point(g.frame, screen)
	if not (press and p) then
		return
	end
	if press.kind == "prawn" then
		local pr = press.pr :: Prawn
		if not press.moved and (screen - press.start).Magnitude > B.DragPixels then
			press.moved, pr.held = true, true
		end
		if press.moved then
			pr.pos = p
		end
	else
		g.aimZ = math.clamp(p.Y, -B.AimRangeZ, B.AimRangeZ)
	end
end

function BoardGame.up(g: Game)
	local press = g.press
	g.press = nil
	if not press then
		return
	end
	if press.kind == "stick" then
		g.mode, g.t = "thrust", 0
		return
	end
	local pr = press.pr :: Prawn
	if not press.moved then -- a tap turns it
		pr.yaw += math.pi / 2
		return
	end
	pr.held = false
	local p = pr.pos
	if p.Magnitude > B.R and p.Magnitude < B.R + B.EdgePull then -- near the edge: pulled onto the board
		p = p.Unit * B.R
	end
	if onBoard(p) then
		for _, o in g.prawns do
			if
				o ~= pr
				and not o.pinned
				and onBoard(o.pos)
				and math.abs(o.pos.Y - p.Y) < B.LaneSnap
			then
				p = Vector2.new(p.X, o.pos.Y)
				break
			end
		end
	end
	-- shortcut: let go past the counter's edge it stays on the edge (the lab drops it to the floor), add the fall
	-- when the counters can stand anywhere
	local hx, hz = halfXZ(pr)
	pr.pos = Vector2.new(
		math.clamp(p.X, -g.counter.X + hx, g.counter.X - hx),
		math.clamp(p.Y, -g.counter.Y + hz, g.counter.Y - hz)
	)
end

local function stickCF(g: Game): CFrame
	return g.frame * CFrame.new(g.tip) * CFrame.new(-B.TipLocal, 0, 0)
end

--- Animate one frame.
function BoardGame.step(g: Game, dt: number)
	local aimTip = Vector3.new(B.AimTipX, B.PierceY, g.aimZ)
	if g.mode == "rest" then
		g.tip = g.tip:Lerp(restTip(g), math.min(1, dt * 12))
	elseif g.mode == "aim" then
		g.tip = g.tip:Lerp(aimTip, math.min(1, dt * 18))
	elseif g.mode == "thrust" then
		g.t += dt
		local u = ease(math.min(1, g.t / B.ThrustTime))
		g.tip = Vector3.new(B.AimTipX + (B.ThrustTipX - B.AimTipX) * u, B.PierceY, g.aimZ)
		if not g.stuck then
			local stuck = {}
			for _, pr in g.prawns do
				local q = wouldHit(pr, g.aimZ)
				if q then
					pr.quality = q
					table.insert(stuck, pr)
				end
			end
			g.stuck = stuck
		end
		if u >= 1 then
			local stuck = g.stuck :: { Prawn }
			if #stuck == #g.prawns then -- every prawn on the line: they stick
				local cf = stickCF(g)
				for _, pr in stuck do
					pr.pinned = cf:ToObjectSpace(pr.m:GetPivot())
					pr.hl.Enabled = true
					pr.hl.OutlineColor = if pr.quality == "good" then B.Good else B.Ok
					pr.hl.FillColor, pr.hl.FillTransparency = pr.hl.OutlineColor, 0.8
				end
				g.mode = "lift"
			else
				g.mode = "back"
			end
			g.t, g.stuck = 0, nil
		end
	elseif g.mode == "lift" then
		g.t += dt
		local u = ease(math.min(1, g.t / B.LiftTime))
		g.tip = Vector3.new(B.ThrustTipX + 0.3 * u, B.PierceY + u, g.aimZ + 0.8 * u)
		if g.t > B.LiftTime + B.ShowTime then -- down onto the counter, loaded
			g.mode = "loaded"
			for _, pr in g.prawns do
				pr.hl.Enabled = false
			end
		end
	elseif g.mode == "back" then
		g.t += dt
		g.tip = g.tip:Lerp(aimTip, math.min(1, dt * 10))
		if g.t > B.BackTime then
			g.mode = "rest"
		end
	elseif g.mode == "loaded" then
		g.tip = g.tip:Lerp(restTip(g), math.min(1, dt * 10))
	end
	local cf = stickCF(g)
	g.stick:PivotTo(cf)
	local aiming = g.mode == "aim"
	for i, d in g.dashes do
		local x = g.tip.X - B.DashGap * i
		d.Transparency = if aiming and x > B.ThrustTipX then 0.15 else 1
		d.CFrame = g.frame * CFrame.new(x, B.PierceY, g.aimZ) -- the line the tip will travel
	end
	for _, pr in g.prawns do
		if pr.pinned then
			pr.m:PivotTo(cf * pr.pinned)
			continue
		end
		pr.shown += (pr.yaw - pr.shown) * math.min(1, dt * 16)
		pr.lift += ((if pr.held then B.HeldLift else 0) - pr.lift) * math.min(1, dt * 14)
		local surface = if onBoard(pr.pos) then 0 else g.counterY
		local y = surface + pr.half.Y + pr.lift
		pr.m:PivotTo(
			g.frame * CFrame.new(pr.pos.X, y, pr.pos.Y) * CFrame.Angles(0, pr.shown, 0) * pr.base
		)
		if aiming then
			pr.hl.Enabled = wouldHit(pr, g.aimZ) ~= nil
			pr.hl.OutlineColor, pr.hl.FillTransparency = Color3.new(1, 1, 1), 1
		elseif g.mode == "rest" then
			pr.hl.Enabled = false
		end
	end
end

--- Show what to do now (Ui/Guide), in the close-up: each prawn onto the board, across the line, then the stick through.
function BoardGame.guide(g: Game)
	local function stick(): Vector3
		return g.frame * (g.tip + Vector3.new(1.2, 0, 0))
	end
	if g.mode == "loaded" then
		Guide.tap(stick())
		return
	elseif g.mode ~= "rest" and g.mode ~= "aim" then
		return
	end
	local lane: number? = nil -- the line the prawns lie on: the first one put down sets it
	for _, pr in g.prawns do
		if not lane and not pr.held and onBoard(pr.pos) then
			lane = pr.pos.Y
		end
	end
	local z = lane or 0
	if g.mode == "aim" then
		Guide.tap(g.frame * Vector3.new(0, B.PierceY, z))
		return
	end
	local held = if g.press and g.press.moved then g.press.pr else nil
	for i, pr in g.prawns do
		if held and held ~= pr then
			continue
		end
		local on = onBoard(pr.pos) and not pr.held
		local spot = g.frame * Vector3.new(if on then pr.pos.X else B.LaneX[i], B.PierceY, z)
		if pr.held then
			Guide.tap(spot)
			return
		elseif not on or not wouldHit(pr, z) then
			Guide.drag(pr.m:GetPivot().Position, spot)
			return
		end
		local along, across = halfXZ(pr)
		if along > across then -- lengthwise: a tap turns it
			Guide.tap(pr.m:GetPivot().Position)
			return
		end
	end
	Guide.drag(stick(), g.frame * Vector3.new(B.AimTipX, B.PierceY, z))
end

function BoardGame.destroy(g: Game)
	for _, b in g.hidden do
		b.LocalTransparencyModifier = 0
	end
	g.stick:Destroy()
	for _, pr in g.prawns do
		pr.m:Destroy()
	end
	for _, d in g.dashes do
		d:Destroy()
	end
end

return BoardGame
