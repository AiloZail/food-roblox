--!strict
-- The seafood dip at the blender (design/prompts/79-seafood-dip.md, picture refs/food/seafood-dip-blend-states-v2.jpg,
-- the owner picked "like the old games" 2026-12-19): drag what glows into the jar (chillies, garlic), hold on the jar to
-- blend and let go when the ring is green; then the lime, fish sauce and sugar, a short blend, and drag the jar over the
-- pot to pour it. Held too long the lid pops off and the dip splashes all over: the jar is lost, start again.
-- Display only, this client: the server fills the pot on "Take" (KitchenService:_dipTake). The ingredients cost nothing yet.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Dip = require(ReplicatedStorage.Shared.Core.Dip)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local D = KitchenLook.Dip
local JAR = { "jar", "lid", "fill" } -- the bones that move on their own

-- a bit falling into the jar, then whirled; `sink`: it falls into the dip and is gone (lime juice, fish sauce, sugar)
type Drop = { m: Model, at: Vector3, to: Vector3, t: number, spin: number, sink: boolean }
export type Game = {
	frame: CFrame, -- the counter's top, z toward the cook
	send: (action: string) -> (),
	server: { Model }, -- the blender the server shows, hidden here while the close-up is open
	pot: Model?,
	copy: Model?, -- this close-up's own pot, when the real one stands away from the blender
	place: CFrame, -- where the blender stands
	base: Model,
	parts: { [string]: Model }, -- jar, lid, fill (the dip: a liquid of our own, the fill bone only gives its room)
	room: Vector3, -- the fill bone's box: the inside of the jar
	level: number, -- 0..1 how full the jar is, and as shown
	shown: number,
	pourFrom: number,
	stream: BasePart?,
	rest: { [string]: CFrame }, -- each from the blender's pivot
	items: { [string]: Model },
	home: { [string]: CFrame },
	bits: { Drop },
	done: number, -- steps done (Core.Dip)
	held: number, -- seconds this blend has been held
	holding: boolean,
	press: { kind: string, at: Vector2 }?, -- an item or the jar being dragged
	adding: { kind: string, t: number }?,
	pour: number?, -- seconds into the pour
	finished: boolean,
	mess: { Model },
	glow: Highlight,
	t: number,
}

local DipGame = {}

local function fit(m: Model, room: number)
	local size = m:GetExtentsSize()
	m:ScaleTo(math.floor(room / math.max(size.X, size.Y, size.Z) * 20) / 20)
end

-- the jar's top middle and its middle, in the world
local function jarTop(g: Game): Vector3
	local cf, size = g.parts.jar:GetBoundingBox()
	return cf.Position + Vector3.yAxis * size.Y / 2
end

local function jarMiddle(g: Game): Vector3
	return g.parts.jar:GetBoundingBox().Position
end

local function potTop(g: Game): Vector3
	if not g.pot then
		return g.frame.Position
	end
	return g.pot:GetPivot().Position + Vector3.yAxis * D.PotTop -- its box turns with the lid open
end

-- the pointer `high` studs over the counter, in the world
local function over(g: Game, screen: Vector2, high: number): Vector3
	local ray = workspace.CurrentCamera:ViewportPointToRay(screen.X, screen.Y)
	local t = (g.frame.Y + high - ray.Origin.Y) / math.min(ray.Direction.Y, -1e-3)
	return ray.Origin + ray.Direction * t
end

local function part(name: string, hex: string, parent: Instance): BasePart
	local b = Instance.new("Part")
	b.Name = name
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow =
		true, false, false, false, false
	b.Material, b.Color = Enum.Material.SmoothPlastic, Color3.fromHex(hex)
	b.Size = Vector3.one * 0.2
	b.Parent = parent
	return b
end

-- the dip in the jar: a level body of liquid with chilli and garlic specks on top (refs panel 3, 4)
local function liquid(): Model
	local L = D.Liquid
	local m = Instance.new("Model")
	m.Name = "fill"
	local root = part("Root", L.Hex, m)
	root.Transparency = 1
	m.PrimaryPart = root
	local body = part("Body", L.Hex, m)
	body.Transparency, body.Reflectance = L.Clear, L.Shine
	for i = 1, L.Specks do
		local sp = part("Speck", L.SpeckHex[(i - 1) % #L.SpeckHex + 1], m)
		local w = L.SpeckSize[1] + math.random() * (L.SpeckSize[2] - L.SpeckSize[1])
		sp.Size = Vector3.new(w, 0.03, w * (0.5 + math.random() * 0.5))
		sp:SetAttribute("X", math.random() - 0.5)
		sp:SetAttribute("Z", math.random() - 0.5)
	end
	return m
end

local function fresh(g: Game, name: string)
	if name == "fill" then
		g.parts.fill = liquid() -- under the camera only while there is some (fillAt)
	else
		g.parts[name] = Pieces.piece("DipBlender", name)
	end
end

-- lay the dip out at the jar's floor `cf`, as deep as `shown`
local function fillAt(g: Game, cf: CFrame)
	local m = g.parts.fill
	local h = g.room.Y * g.shown
	m.Parent = if g.shown > 0.02 then workspace.CurrentCamera else nil
	if not m.Parent then
		return
	end
	local w, d = g.room.X, g.room.Z
	local root = m.PrimaryPart :: BasePart
	root.CFrame = cf
	local body = m:FindFirstChild("Body") :: BasePart
	body.Size = Vector3.new(w, h, d)
	body.CFrame = cf * CFrame.new(0, h / 2, 0)
	for _, sp in m:GetChildren() do
		if sp.Name == "Speck" and sp:IsA("BasePart") then
			local x, z = sp:GetAttribute("X") :: number, sp:GetAttribute("Z") :: number
			sp.CFrame = cf * CFrame.new(x * w * 0.85, h + 0.005, z * d * 0.85)
		end
	end
end

local function reset(g: Game) -- a new jar: empty, the items back on the counter
	for _, b in g.bits do
		b.m:Destroy()
	end
	g.bits, g.done, g.held, g.holding, g.press, g.adding, g.pour = {}, 0, 0, false, nil, nil, nil
	g.level, g.shown = 0, 0
	for name, m in g.items do
		m.Parent = workspace.CurrentCamera
		m:PivotTo(g.home[name])
	end
	for _, name in JAR do
		if not g.parts[name] then
			fresh(g, name)
		end
	end
end

function DipGame.new(slot: BasePart, toward: Vector3?, send: (action: string) -> ()): Game
	local drawn = slot:FindFirstChild("Drawn") :: ObjectValue?
	local station = drawn and drawn.Value
	local blender = station and station:FindFirstChild("DipBlender") :: Model?
	local potVal = slot:FindFirstChild("Pot") :: ObjectValue?
	local pot = potVal and potVal.Value :: Model?
	local beside = slot:GetAttribute("Beside")
	local hide: { Model } = {}
	-- the pot is a piece of its own (GDD ✅ "ช่องวางบนโต๊ะ"): away from the blender's side, this close-up shows a pot of its
	-- own in the neighbouring spot (whatever stands there hidden meanwhile); the server fills the real one
	-- the row of ingredients runs over the next spot: whatever stands there is hidden meanwhile, but for the real pot
	local there = slot:FindFirstChild("BesideModel") :: ObjectValue?
	if
		there
		and there.Value
		and there.Value:IsA("Model")
		and not (pot and pot.Parent == there.Value)
	then
		table.insert(hide, there.Value)
	end
	if pot and typeof(beside) == "Vector3" then
		local flat = pot:GetPivot().Position - beside
		if Vector3.new(flat.X, 0, flat.Z).Magnitude > D.PotNear then
			local copy = pot:Clone()
			-- the same height over the counter top as the real pot (the server stood it there; every counter top is level)
			local at = pot:GetPivot()
			copy:PivotTo(CFrame.new(beside.X, at.Y, beside.Z) * at.Rotation)
			copy.Parent = workspace.CurrentCamera
			pot = copy
		end
	end
	local frame = Pieces.frame(slot, toward, 0)
	local base = Pieces.prop("DipBlender")
	local origin = base:GetPivot()
	local g: Game = {
		frame = frame,
		send = send,
		server = {},
		pot = pot,
		copy = if pot and pot.Parent == workspace.CurrentCamera then pot else nil,
		place = if blender then blender:GetPivot() else frame,
		base = base,
		parts = {},
		rest = {},
		room = D.Liquid.Room,
		level = 0,
		shown = 0,
		pourFrom = 0,
		items = {},
		home = {},
		bits = {},
		done = 0,
		held = 0,
		holding = false,
		finished = false,
		mess = {},
		glow = Pieces.glow(),
		t = 0,
	}
	if blender then
		table.insert(hide, blender)
	end
	for _, m in hide do
		table.insert(g.server, m)
		for _, b in m:GetDescendants() do
			if b:IsA("BasePart") then
				b.LocalTransparencyModifier = 1
			end
		end
	end
	for _, name in JAR do
		Pieces.strip(base, name)
		fresh(g, name)
		if name ~= "fill" then
			g.rest[name] = origin:ToObjectSpace(g.parts[name]:GetPivot())
		end
	end
	g.rest.fill = CFrame.identity
	-- the liquid fills the glass of the jar (still as built, at the origin): its see-through parts' box, a little in
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in g.parts.jar:GetChildren() do
		if b:IsA("BasePart") and b.Transparency >= D.Liquid.Glass then
			local c = b.CFrame -- some glass panes are turned: their half extents along the world axes
			local half = (c.RightVector * b.Size.X / 2):Abs()
				+ (c.UpVector * b.Size.Y / 2):Abs()
				+ (c.LookVector * b.Size.Z / 2):Abs()
			lo, hi = lo:Min(b.Position - half), hi:Max(b.Position + half)
		end
	end
	if lo.X < hi.X then
		local L = D.Liquid
		g.room =
			Vector3.new((hi.X - lo.X) * L.Inside, (hi.Y - lo.Y) * L.Deep, (hi.Z - lo.Z) * L.Inside)
		g.rest.fill =
			origin:ToObjectSpace(CFrame.new((lo.X + hi.X) / 2, lo.Y + L.Floor, (lo.Z + hi.Z) / 2))
	end
	base:PivotTo(g.place)
	-- slide the row along the counter so its ends stay on the top (user 2026-12-19: it may run over the next spot, never
	-- off the edge); the frame's x runs along the counter
	local shift = 0
	local mid = slot:GetAttribute("Mid")
	if typeof(mid) == "Vector3" then
		local wide = 0
		for _, it in D.Items do
			wide = math.max(wide, math.abs(it.At.X) + D.ItemRoom / 2)
		end
		local cx, room = frame:PointToObjectSpace(mid).X, math.max(0, D.CounterHalf - wide)
		shift = math.clamp(0, cx - room, cx + room)
	end
	for kind, it in D.Items do
		local m = Pieces.prop(it.Model)
		fit(m, D.ItemRoom)
		local _, size = m:GetBoundingBox()
		g.home[kind] = frame
			* CFrame.new(shift + it.At.X, 0, it.At.Y)
			* CFrame.new(0, size.Y / 2, 0)
		g.items[kind] = m
	end
	reset(g)
	return g
end

local function next(g: Game): string?
	return Dip.next(g.done, C.Dip)
end

function DipGame.down(g: Game, screen: Vector2): string?
	local now = next(g)
	if not now or g.adding or g.pour then
		return nil
	end
	local onJar = Pieces.reach(jarMiddle(g), screen) < D.Grab
		or Pieces.reach(jarTop(g), screen) < D.Grab
	if C.Dip.Blends[now] then
		g.holding = onJar
	elseif now == "Pour" then
		if onJar then
			g.press = { kind = now, at = screen }
		end
	elseif g.items[now] and Pieces.reach(g.items[now]:GetPivot().Position, screen) < D.Grab then
		g.press = { kind = now, at = screen }
	end
	return nil
end

function DipGame.move(g: Game, screen: Vector2)
	if g.press then
		g.press.at = screen
	end
end

function DipGame.up(g: Game)
	local now = next(g)
	if g.holding and now and C.Dip.Blends[now] then
		g.holding = false
		if Dip.blend(g.held, C.Dip.Blends[now]) == "good" then
			g.done += 1
			g.held = 0
			if now == "Blend" then -- smooth: the bits are now the dip
				for _, b in g.bits do
					b.m:Destroy()
				end
				g.bits = {}
				g.level = D.Liquid.Blended
			end
		end
		return
	end
	local press = g.press
	g.press = nil
	if not press then
		return
	end
	if press.kind == "Pour" then
		if Pieces.reach(potTop(g), press.at) < D.DropReach * 1.5 then
			g.pour, g.pourFrom = 0, g.level
			if g.pot then
				g.pot:SetAttribute("Clip", "Open") -- this client only; the server's own Clip comes after "Take"
			end
		end
	elseif Pieces.reach(jarTop(g), press.at) < D.DropReach then
		g.adding = { kind = press.kind, t = 0 }
	end
end

-- bits of `kind` tipped in from over the jar
local function dropBits(g: Game, kind: string)
	local top = jarTop(g)
	local hexes = D.Items[kind].Bits
	for i = 1, D.Bits do
		local size = D.BitSize[1] + math.random() * (D.BitSize[2] - D.BitSize[1])
		local sink = g.level > 0 -- poured into the dip: drops, gone into it
		if sink then
			size *= D.Liquid.DropScale
		end
		local m = Pieces.crumb(hexes[(i - 1) % #hexes + 1], size, top + Vector3.yAxis * 0.4)
		local a, r = math.random() * math.pi * 2, math.random() * 0.3
		local floor = 0.05 + 0.25 * math.min(#g.bits / 30, 1) + math.random() * 0.15
		table.insert(g.bits, {
			m = m,
			at = top + Vector3.yAxis * 0.4,
			to = Vector3.new(math.cos(a) * r, floor, math.sin(a) * r), -- from the jar's floor
			t = -i * 0.03,
			spin = a,
			sink = sink,
		})
	end
end

-- the lid pops off and the dip splashes all over; the jar is lost
local function pop(g: Game)
	local top = jarTop(g)
	local lid = g.parts.lid
	lid.Parent = workspace.CurrentCamera
	g.parts.lid = nil :: any
	Pieces.fling(
		lid,
		Vector3.new(math.random(-4, 4), D.Pop.Lid, math.random(-4, 4)),
		g.base.PrimaryPart
	);
	(lid.PrimaryPart :: BasePart).AssemblyAngularVelocity =
		Vector3.new(D.Pop.Spin, D.Pop.Spin / 2, 0)
	local S = D.Splash
	for i = 1, S.Bits do
		local m = Pieces.crumb(S.Hex[(i - 1) % #S.Hex + 1], 0.12 + math.random() * 0.14, top)
		local a = math.random() * math.pi * 2
		local speed = S.Speed[1] + math.random() * (S.Speed[2] - S.Speed[1])
		Pieces.fling(m, Vector3.new(math.cos(a) * speed * 0.35, speed, math.sin(a) * speed * 0.35))
	end
	local floor = g.base:GetBoundingBox().Position.Y - g.base:GetExtentsSize().Y / 2
	for i = 1, S.Puddles do -- splats left on the counter for a while
		local a, r = math.random() * math.pi * 2, 0.5 + math.random() * S.Spread
		local m = Pieces.crumb(S.Hex[(i - 1) % #S.Hex + 1], 0.1, g.place.Position)
		local w = 0.25 + math.random() * 0.35
		local b = m.PrimaryPart :: BasePart
		b.Size = Vector3.new(w, 0.04, w * (0.6 + math.random() * 0.6))
		b.CFrame = CFrame.new(
			g.place.X + math.cos(a) * r,
			floor + 0.03 + i * 0.002,
			g.place.Z + math.sin(a) * r
		) * CFrame.Angles(0, a, 0)
		table.insert(g.mess, m)
		task.delay(S.Seconds, function()
			m:Destroy()
		end)
	end
	reset(g)
end

local function blenderAt(g: Game, shake: CFrame)
	local at = g.place * shake
	g.base:PivotTo(at)
	if g.pour or (g.press and g.press.kind == "Pour") then
		return -- the jar is in the hand (jarTo)
	end
	for _, name in JAR do
		local m = g.parts[name]
		if name == "fill" then
			fillAt(g, at * g.rest.fill)
		elseif m then
			m:PivotTo(at * g.rest[name])
		end
	end
end

-- the jar (with its lid and the dip) carried or tipped, from the jar's rest, `cf` in the world
local function jarTo(g: Game, cf: CFrame)
	local jarRest = g.rest.jar
	for _, name in JAR do
		local m = g.parts[name]
		if name == "fill" then
			fillAt(g, cf * jarRest:ToObjectSpace(g.rest.fill))
		elseif m then
			m:PivotTo(cf * jarRest:ToObjectSpace(g.rest[name]))
		end
	end
end

function DipGame.step(g: Game, dt: number)
	g.t += dt
	g.shown += (g.level - g.shown) * math.min(1, dt * 6)
	local now = next(g)
	local window = now and C.Dip.Blends[now]
	-- blending: held time grows, the blender shakes harder, at Over the lid pops
	local shake = CFrame.identity
	if g.holding and window then
		g.held += dt
		local k = math.clamp(g.held / window.Over, 0, 1)
		local amp = D.Shake[1] + (D.Shake[2] - D.Shake[1]) * k * k
		shake = CFrame.new((math.random() - 0.5) * amp * 2, 0, (math.random() - 0.5) * amp * 2)
			* CFrame.Angles(0, (math.random() - 0.5) * amp, 0)
		if Dip.blend(g.held, window) == "over" then
			pop(g)
			shake = CFrame.identity
		end
	end
	blenderAt(g, shake)
	-- an item dragged, or tipped over the jar
	for kind, m in g.items do
		local press = g.press
		if press and press.kind == kind then
			m:PivotTo(CFrame.new(over(g, press.at, D.CarryHigh)) * g.home[kind].Rotation)
		elseif g.adding and g.adding.kind == kind then
			local a = g.adding
			a.t += dt
			local k = math.clamp(a.t / D.AddSeconds, 0, 1)
			m:PivotTo(
				CFrame.new(jarTop(g) + Vector3.new(0.35, D.CarryHigh * 0.6, 0))
					* CFrame.Angles(0, 0, k * 1.9)
			)
			if a.t - dt < D.AddSeconds * 0.5 and a.t >= D.AddSeconds * 0.5 then
				dropBits(g, kind)
			end
			if a.t >= D.AddSeconds then
				m.Parent = nil -- used up
				g.adding = nil
				g.done += 1
			end
		elseif m.Parent then
			m:PivotTo(g.home[kind])
		end
	end
	-- the bits fall to the bottom, then whirl while it blends
	local whirl = if g.holding then D.Swirl else 0
	local jcf, jsize = g.parts.jar:GetBoundingBox()
	local bottom = jcf.Position - Vector3.yAxis * jsize.Y * D.JarFloor
	for i = #g.bits, 1, -1 do
		local b = g.bits[i]
		b.t += dt
		b.spin += whirl * dt
		local k = math.clamp(b.t / D.BitFall, 0, 1)
		if b.sink then -- into the dip: gone, and the jar a little fuller
			b.m:PivotTo(CFrame.new(b.at:Lerp(jarMiddle(g), k * k)))
			if k >= 1 then
				b.m:Destroy()
				table.remove(g.bits, i)
				g.level = math.min(g.level + D.Liquid.PerItem / D.Bits, 1)
			end
			continue
		end
		local r = Vector2.new(b.to.X, b.to.Z).Magnitude
		local inJar = bottom + Vector3.new(math.cos(b.spin) * r, b.to.Y, math.sin(b.spin) * r)
		local start = bottom + b.to
		b.m:PivotTo(
			CFrame.new(if k < 1 then b.at:Lerp(start, k * k) else inJar)
				* CFrame.Angles(b.spin, b.spin * 0.7, 0)
		)
	end
	-- the jar carried to the pot, or tipped over it
	local press = g.press
	if press and press.kind == "Pour" then
		jarTo(g, CFrame.new(over(g, press.at, D.PourHigh)) * (g.place * g.rest.jar).Rotation)
	elseif g.pour then
		g.pour += dt
		local k = math.clamp(g.pour / D.PourSeconds, 0, 1)
		local top = potTop(g)
		g.level = g.pourFrom * (1 - k)
		jarTo(
			g,
			CFrame.new(top + g.frame:VectorToWorldSpace(D.PourAt))
				* g.frame.Rotation
				* CFrame.Angles(0, 0, -D.PourTilt * math.min(k * 3, 1)) -- its top over toward the pot
		)
		-- the stream: one unbroken pour from the jar's lip down into the pot, thinning as it empties
		if not g.stream then
			local st = part("Stream", D.Liquid.Hex, workspace.CurrentCamera)
			st.Shape = Enum.PartType.Cylinder
			st.Transparency, st.Reflectance = D.Liquid.Clear, D.Liquid.Shine
			g.stream = st
		end
		local st = g.stream :: BasePart
		local lipCf, lipSize = g.parts.jar:GetBoundingBox() -- turns with the jar: its top is the lip now over the pot
		local from = lipCf * Vector3.new(0, lipSize.Y / 2, 0)
		local to = Vector3.new(from.X, top.Y - D.StreamDeep, from.Z)
		local thick = D.StreamWidth * math.clamp((1 - k) * 3, 0, 1) * math.min(k * 6, 1)
		st.Parent = if thick > 0.02 then workspace.CurrentCamera else nil
		st.Size = Vector3.new((to - from).Magnitude, thick, thick)
		st.CFrame = CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.pi / 2, 0)
		if k >= 1 and not g.finished then
			g.finished = true
			g.done = #C.Dip.Steps
			g.level = 0
			task.delay(D.ShowSeconds, g.send, "Take")
		end
	end
	-- what to touch now glows
	local ready = g.holding and window and Dip.blend(g.held, window) == "good"
	local color = if ready then KitchenLook.Board.Good else Icons.Glow.Color
	g.glow.FillColor, g.glow.OutlineColor = color, color
	g.glow.FillTransparency = if ready then 0.6 else Icons.Glow.Fill
	g.glow.Adornee = if g.adding
			or g.pour
			or not now
		then nil
		elseif g.items[now] then g.items[now]
		elseif
			window
		then g.base -- blending: the motor glows, the dip in the glass stays clear to see
		else g.parts.jar
end

--- Show what to do now (Ui/Guide): drag the item into the jar, the ring while it blends, the jar to the pot.
function DipGame.guide(g: Game)
	local now = next(g)
	if not now or g.adding or g.pour then
		return
	end
	local window = C.Dip.Blends[now]
	if window then
		local good = Dip.blend(g.held, window) == "good"
		local lost = g.held > window.Good + (window.Over - window.Good) * 0.6
		Guide.beat(jarMiddle(g), math.max(1 - g.held / window.Good, 0), good, lost)
	elseif now == "Pour" then
		Guide.drag(jarTop(g), potTop(g))
	elseif g.items[now] then
		Guide.drag(g.items[now]:GetPivot().Position, jarTop(g))
	end
end

--- Poured, and the server told: the close-up can end.
function DipGame.done(g: Game): boolean
	return g.finished and g.pour ~= nil and g.pour > D.PourSeconds + D.ShowSeconds + 0.2
end

function DipGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function DipGame.destroy(g: Game)
	for _, m in g.server do
		for _, b in m:GetDescendants() do
			if b:IsA("BasePart") then
				b.LocalTransparencyModifier = 0
			end
		end
	end
	if g.pot and g.pot:GetAttribute("Clip") == "Open" and not g.finished then
		g.pot:SetAttribute("Clip", "Idle")
	end
	for _, b in g.bits do
		b.m:Destroy()
	end
	for _, m in g.mess do
		m:Destroy()
	end
	for _, m in g.parts do
		m:Destroy()
	end
	for _, m in g.items do
		m:Destroy()
	end
	if g.copy then
		g.copy:Destroy()
	end
	g.base:Destroy()
	g.glow:Destroy()
	if g.stream then
		g.stream:Destroy()
	end
end

return DipGame
