--!strict
-- The stir-fry's prep (kitchen-steps ผัดกะเพราหมึก ✅): the squid lies across the board and the knife waits over
-- the next chalk line: tap on the beat (Core.Beat) and it cuts there; a miss costs the next beat. Then drag the chillies and the garlic
-- into the mortar, tap the mortar on the same beat until they are pounded, and tap the board to take it all on its plate.
-- Every other basil meat (the board's Food: BasilPork, BasilChicken ...) is cut by its own game first (Ui/MeatCuts), then
-- the mortar is the same. Same calls as Ui/BoardGame. Display only: the server holds the food (KitchenService:_boardTake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Beat = require(ReplicatedStorage.Shared.Core.Beat)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local Guide = require(script.Parent.Guide)
local MeatCuts = require(script.Parent.MeatCuts)
local Pieces = require(script.Parent.Pieces)

local S = KitchenLook.Basil.Slice
local LINE = KitchenLook.Board
local CUTS = S.Rings + 1 -- between the head, the rings and the fin

type Load = { m: Model, home: Vector2, at: Vector2, lift: number, inside: boolean }

export type Game = {
	part: BasePart,
	frame: CFrame, -- board space -> world (Ui/BoardGame)
	squid: { { m: Model, x: number, turn: CFrame } }, -- head to fin, along X
	arms: Model,
	lines: { BasePart },
	cut: { boolean },
	knife: Model,
	knifeX: number,
	chop: number, -- seconds since the last chop
	mortar: Model,
	pestle: Model,
	paste: Model,
	loads: { Load }, -- chillies, garlic
	bulbs: Model,
	leaves: { Model },
	glow: Highlight,
	mode: string, -- slice | fill | pound | done
	hits: number,
	beat: Beat.Beat,
	pound: number, -- seconds since the last tap of the pestle
	held: Load?,
	last: Vector2, -- the pointer
	hidden: { BasePart },
	meat: MeatCuts.Cut?, -- any meat but the squid
}

local SquidGame = {}

local ALONG = CFrame.Angles(0, 0, -math.pi / 2) -- a ring lies flat as built: stood on its side, its axis along X
local HEADWISE = CFrame.Angles(0, math.pi / 2, 0) -- arms to -X, fin to +X

function SquidGame.new(part: BasePart, toward: Vector3?): Game
	local food = part:GetAttribute("Food")
	local other = type(food) == "string" and (KitchenLook.Basil.Meats :: any)[food] ~= nil
	local squid = {}
	for i = if other then S.Rings + 2 else 0, S.Rings + 1 do -- the head, the rings, the fin; none for another meat
		if i == 0 then
			table.insert(
				squid,
				{ m = Pieces.piece("BasilFood", "head"), x = S.From - S.HeadHalf, turn = HEADWISE }
			)
			continue
		elseif i == S.Rings + 1 then
			table.insert(squid, {
				m = Pieces.piece("BasilFood", "fin"),
				x = S.From + S.Rings * S.RingLong,
				turn = HEADWISE,
			})
			continue
		end
		table.insert(squid, {
			m = Pieces.piece("BasilFood", `ring{i}`),
			x = S.From + (i - 1) * S.RingLong,
			turn = ALONG,
		})
	end
	local lines = {}
	for i = 1, if other then 0 else CUTS do
		local d = Instance.new("Part")
		d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow =
			true, false, false, false, false
		d.Size, d.Material, d.Color = S.Line, Enum.Material.Neon, LINE.Dash
		d.Parent = workspace.CurrentCamera
		lines[i] = d
	end
	local mortar = Pieces.prop("Mortar")
	Pieces.strip(mortar, "pestle")
	local function load(model: string, home: Vector2, scale: number): Load
		local m = Pieces.prop(model)
		m:ScaleTo(scale)
		return { m = m, home = home, at = home, lift = 0, inside = false }
	end
	local garlic = load("GarlicPile", S.GarlicAt, 1)
	Pieces.strip(garlic.m, "bulbs") -- the bulbs stay: the pile never runs out
	local leaves = {}
	for i = 1, 8 do
		leaves[i] = Pieces.piece("BasilFood", `leaf{i}`)
	end
	local g: Game = {
		part = part,
		frame = BoardGame.frameOf(part, toward),
		squid = squid,
		arms = Pieces.piece("BasilFood", "armsR"),
		lines = lines,
		cut = table.create(CUTS, false),
		knife = Pieces.prop("ChefKnife"),
		knifeX = S.From,
		chop = math.huge,
		mortar = mortar,
		pestle = Pieces.piece("Mortar", "pestle"),
		paste = Pieces.piece("BasilFood", "paste"),
		loads = { load("ChiliPile", S.ChiliAt, S.ChiliScale), garlic },
		bulbs = Pieces.piece("GarlicPile", "bulbs"),
		leaves = leaves,
		glow = Pieces.glow(),
		mode = "slice",
		hits = 0,
		beat = Beat.new(),
		pound = math.huge,
		held = nil,
		last = Vector2.zero,
		hidden = BoardGame.clear(part),
		meat = nil,
	}
	if other then
		g.meat = MeatCuts.new(food :: string, g.frame, g.knife)
		g.arms.Parent = nil
	end
	SquidGame.step(g, 0)
	return g
end

-- how far piece or line `i` has moved aside: the cuts before it push it right, those after it left
local function apart(g: Game, before: number): number
	local x = 0
	for i, done in g.cut do
		if done then
			x += if i <= before then S.Gap / 2 else -S.Gap / 2
		end
	end
	return x
end

local function lineX(g: Game, i: number): number
	return S.From + (i - 1) * S.RingLong + (apart(g, i - 1) + apart(g, i)) / 2
end

-- slicing: the sharp knife upgrade gives an easier beat (KitchenService:RefreshStations)
local function rhythm(g: Game): Beat.Cfg
	if g.mode ~= "slice" then
		return S.Beat
	end
	local sharp = (g.part:GetAttribute("KnifeFaster") or 0) :: number
	return {
		Period = S.Beat.Period,
		Window = math.min(S.Beat.Window * (1 + sharp), S.WindowMost),
	}
end

local function ground(g: Game, at: Vector2, y: number): CFrame
	return g.frame * CFrame.new(at.X, y - KitchenLook.BoardTop, at.Y)
end

--- A press: returns "take" when it was on the board with everything ready.
function SquidGame.down(g: Game, screen: Vector2): string?
	if g.mode == "slice" and g.meat then
		if MeatCuts.down(g.meat, screen) then
			g.mode = "fill"
		end
	elseif g.mode == "slice" then -- a tap anywhere: it is about the beat, not the aim
		local i = table.find(g.cut, false)
		if i and Beat.tap(g.beat, rhythm(g)) == "hit" then
			g.chop = 0
			g.cut[i] = true
			if not table.find(g.cut, false) then
				g.mode = "fill"
			end
		end
	elseif g.mode == "fill" then
		local best = S.Grab
		for _, l in g.loads do
			local d = Pieces.reach(l.m:GetBoundingBox().Position, screen)
			if not l.inside and d < best then
				best, g.held = d, l
			end
		end
	elseif g.mode == "pound" then
		if
			Pieces.reach(ground(g, S.MortarAt, 0.6).Position, screen) < S.GrabMortar
			and Beat.tap(g.beat, rhythm(g)) == "hit"
		then
			g.pound = 0
			g.hits += 1
			g.paste:ScaleTo(S.PasteFrom + (1 - S.PasteFrom) * g.hits / S.Hits)
			if g.hits >= S.Hits then
				g.mode = "done"
			end
		end
	elseif g.mode == "done" then
		local p = BoardGame.point(g.frame, screen)
		if p and math.abs(p.X) < S.TakeHalf.X and math.abs(p.Y) < S.TakeHalf.Y then
			return "take"
		end
	end
	return nil
end

function SquidGame.move(g: Game, screen: Vector2)
	g.last = screen
	if g.meat and g.mode == "slice" then
		MeatCuts.move(g.meat, screen)
		return
	end
	local l = g.held
	local p = l and BoardGame.point(g.frame, screen, S.Lift)
	if l and p then
		l.at = p
	end
end

function SquidGame.up(g: Game)
	if g.meat and g.mode == "slice" then
		MeatCuts.up(g.meat)
		return
	end
	local l = g.held
	g.held = nil
	if l and Pieces.reach(ground(g, S.MortarAt, 0.9).Position, g.last) < S.DropReach then
		l.inside = true
		l.m:ScaleTo(l.m:GetScale() * S.InScale)
		if g.loads[1].inside and g.loads[2].inside then
			g.mode, g.beat = "pound", Beat.new()
		end
	end
end

--- Animate one frame.
function SquidGame.step(g: Game, dt: number)
	g.chop += dt
	g.beat.t += dt
	g.pound += dt
	local slicing = g.mode == "slice"
	for i, s in g.squid do
		local y = if i == 1 or i == #g.squid then S.AxisHigh else S.RingHigh
		s.m:PivotTo(g.frame * CFrame.new(s.x + apart(g, i - 1), y, 0) * s.turn)
	end
	if g.meat then
		MeatCuts.step(g.meat, dt)
	end
	g.arms:PivotTo(
		g.frame * CFrame.new(S.From - S.ArmsBack + apart(g, 0), S.ArmsHigh, 0) * HEADWISE
	)
	local at = table.find(g.cut, false)
	local now = Beat.open(g.beat, rhythm(g))
	for i, d in g.lines do
		d.CFrame = g.frame * CFrame.new(lineX(g, i), S.LineHigh, 0)
		d.Transparency = if slicing and not g.cut[i] then 0 else 1
		d.Color = if i == at and now then LINE.Good else LINE.Dash
	end
	-- the knife: over the next line, down and up on a cut, then laid by
	if slicing and not g.meat then -- another meat's own game (Ui/MeatCuts) moves the knife
		if at and g.chop > S.ChopTime then
			g.knifeX += (lineX(g, at) - g.knifeX) * math.min(1, dt * 14)
		end
		local u = math.clamp(g.chop / S.ChopTime, 0, 1)
		local y = S.KnifeHigh * (1 - math.sin(u * math.pi))
		g.knife:PivotTo(
			g.frame * CFrame.new(g.knifeX, y - S.Edge, S.KnifeZ) * CFrame.Angles(0, math.pi / 2, 0)
		)
	elseif not slicing then
		g.knife:PivotTo(
			ground(g, S.KnifeRest, S.KnifeFlat)
				* CFrame.Angles(0, S.KnifeTurn, 0)
				* CFrame.Angles(math.pi / 2, 0, 0)
		)
	end
	-- the mortar, what is in it, the pestle
	local mortar = ground(g, S.MortarAt, 0)
	g.mortar:PivotTo(mortar)
	local u = math.clamp(g.pound / S.PoundTime, 0, 1)
	local up = if g.mode == "pound" or u < 1
		then S.PestleHigh * math.abs(math.cos(u * math.pi))
		else 0
	g.pestle:PivotTo(mortar * CFrame.new(S.PestleAt + Vector3.yAxis * up))
	g.paste.Parent = if g.hits > 0 then workspace.CurrentCamera else nil
	g.paste:PivotTo(mortar * CFrame.new(0, S.Bowl, 0))
	for _, l in g.loads do
		if l.inside then
			l.m.Parent = if g.hits * 2 < S.Hits then workspace.CurrentCamera else nil
			l.m:PivotTo(mortar * CFrame.new(0, S.Bowl, 0))
		else
			local held = g.held == l
			if not held then
				l.at = l.at:Lerp(l.home, math.min(1, dt * 14))
			end
			l.lift += ((if held then S.Lift + KitchenLook.BoardTop else 0) - l.lift) * math.min(
				1,
				dt * 14
			)
			l.m:PivotTo(ground(g, l.at, l.lift))
		end
	end
	g.bulbs:PivotTo(ground(g, S.GarlicAt, 0))
	for i, m in g.leaves do
		local a = i * 2.4
		m:PivotTo(
			ground(g, S.LeafAt + Vector2.new(math.cos(a), math.sin(a)) * 0.07 * i ^ 0.5, 0.03 * i)
				* CFrame.Angles(0, a, 0)
		)
	end
	local next: Instance? = nil
	if g.mode == "slice" and g.meat then
		next = MeatCuts.next(g.meat)
	elseif g.mode == "fill" and not g.held then
		next = if g.loads[1].inside then g.loads[2].m else g.loads[1].m
	elseif g.mode == "pound" or g.held then
		next = g.mortar
	elseif g.mode == "done" then
		next = if g.meat then MeatCuts.heap(g.meat) else g.squid[4].m
	end
	g.glow.Adornee = next
end

--- Show what to do now (Ui/Guide), in the close-up.
function SquidGame.guide(g: Game)
	local bowl = ground(g, S.MortarAt, 0.9).Position
	local cfg = rhythm(g)
	local left, open, lost = Beat.ring(g.beat, cfg), Beat.open(g.beat, cfg), Beat.lost(g.beat, cfg)
	if g.mode == "slice" and g.meat then
		MeatCuts.guide(g.meat)
	elseif g.mode == "slice" then
		local i = table.find(g.cut, false)
		if i then
			Guide.beat(g.frame * Vector3.new(lineX(g, i), S.LineHigh, 0), left, open, lost)
		end
	elseif g.mode == "fill" then
		local l = if g.loads[1].inside then g.loads[2] else g.loads[1]
		if g.held then
			Guide.tap(bowl)
		else
			Guide.drag(l.m:GetBoundingBox().Position, bowl)
		end
	elseif g.mode == "pound" then
		Guide.beat(bowl, left, open, lost)
	else
		Guide.tap(g.frame * Vector3.new(0, S.RingHigh, 0))
	end
end

--- The glow shows only in the close-up.
function SquidGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function SquidGame.destroy(g: Game)
	for _, b in g.hidden do
		b.LocalTransparencyModifier = 0
	end
	for _, s in g.squid do
		s.m:Destroy()
	end
	for _, d in g.lines do
		d:Destroy()
	end
	for _, l in g.loads do
		l.m:Destroy()
	end
	for _, m in g.leaves do
		m:Destroy()
	end
	for _, m in { g.arms, g.knife, g.mortar, g.pestle, g.paste, g.bulbs } do
		m:Destroy()
	end
	g.glow:Destroy()
	if g.meat then
		MeatCuts.destroy(g.meat)
	end
end

return SquidGame
