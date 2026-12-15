--!strict
-- Tom yum on the board (design/prompts/41-tom-yum.md ✅ steps B): three raw prawns lie across it; drag each head off and the
-- prawn is left peeled. Then three lemongrass stalks: tap on the beat (Core.Beat) and the pestle bruises one. Tap the board
-- to take it all on its plate; the other herbs, chilli paste and milk lie ready beside it.
-- Same calls as Ui/BoardGame. Display only: the server holds the food (KitchenService:_boardTake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Beat = require(ReplicatedStorage.Shared.Core.Beat)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local T = KitchenLook.TomYum.Board

type Prawn = {
	whole: Model,
	head: Model,
	body: Model,
	z: number,
	at: Vector2, -- the head
	bodyAt: Vector2,
	off: boolean,
}

export type Game = {
	part: BasePart,
	frame: CFrame, -- board space -> world (Ui/BoardGame)
	prawns: { Prawn },
	stalks: { Model },
	bruised: { Model },
	pestle: Model,
	rest: { { m: Model, at: CFrame } }, -- what lies ready beside the board
	glow: Highlight,
	mode: string, -- pull | pound | done
	hits: number,
	beat: Beat.Beat,
	pound: number, -- seconds since the last hit
	held: Prawn?,
	hidden: { BasePart },
}

local PrawnGame = {}

local HEADWISE = CFrame.Angles(0, math.pi / 2, 0) -- the raw prawn's head to -X

function PrawnGame.new(part: BasePart, toward: Vector3?): Game
	local prawns: { Prawn }, stalks, bruised, rest = {}, {}, {}, {}
	for i, z in T.Rows do
		prawns[i] = {
			whole = Pieces.prop("PrawnRaw"),
			head = Pieces.piece("PrawnRaw", "body"),
			body = Pieces.piece("TomYumBits", "body"),
			z = z,
			at = Vector2.new(T.HeadX, z),
			bodyAt = Vector2.new(T.BodyX, z),
			off = false,
		}
		stalks[i] = Pieces.piece("TomYumBits", "stalk")
		stalks[i]:ScaleTo(T.StalkScale)
		bruised[i] = Pieces.piece("TomYumBits", `piece{i}`)
	end
	for _, r in T.Rest do
		local m = if r.bone then Pieces.piece(r.model, r.bone) else Pieces.prop(r.model)
		m:ScaleTo(r.scale or 1)
		local y = (r.y or 0) - KitchenLook.BoardTop
		table.insert(
			rest,
			{ m = m, at = CFrame.new(r.x, y, r.z) * CFrame.Angles(0, r.turn or 0, 0) }
		)
	end
	local g: Game = {
		part = part,
		frame = BoardGame.frameOf(part, toward),
		prawns = prawns,
		stalks = stalks,
		bruised = bruised,
		pestle = Pieces.piece("Mortar", "pestle"),
		rest = rest,
		glow = Pieces.glow(),
		mode = "pull",
		hits = 0,
		beat = Beat.new(),
		pound = math.huge,
		held = nil,
		hidden = BoardGame.clear(part),
	}
	PrawnGame.step(g, 0)
	return g
end

local function headOf(g: Game, pr: Prawn): Vector3
	return g.frame * Vector3.new(pr.at.X, T.HeadHigh, pr.at.Y)
end

local function nextPrawn(g: Game): Prawn?
	for _, pr in g.prawns do
		if not pr.off then
			return pr
		end
	end
	return nil
end

--- A press: returns "take" when it was on the board with everything ready.
function PrawnGame.down(g: Game, screen: Vector2): string?
	if g.mode == "pull" then
		local best = T.Grab
		for _, pr in g.prawns do
			local d = Pieces.reach(headOf(g, pr), screen)
			if not pr.off and d < best then
				best, g.held = d, pr
			end
		end
	elseif g.mode == "pound" then -- a tap anywhere: it is about the beat, not the aim
		if Beat.tap(g.beat, T.Beat) == "hit" then
			g.pound = 0
			g.hits += 1
			if g.hits >= #g.stalks then
				g.mode = "done"
			end
		end
	else
		local p = BoardGame.point(g.frame, screen)
		if p and math.abs(p.X) < T.TakeHalf.X and math.abs(p.Y) < T.TakeHalf.Y then
			return "take"
		end
	end
	return nil
end

function PrawnGame.move(g: Game, screen: Vector2)
	local pr = g.held
	local p = pr and BoardGame.point(g.frame, screen, T.HeadHigh)
	if pr and p then
		pr.at = p
		if (p - Vector2.new(T.HeadX, pr.z)).Magnitude > T.Pull then
			pr.off = true
		end
	end
end

function PrawnGame.up(g: Game)
	g.held = nil
	if g.mode == "pull" and not nextPrawn(g) then
		g.mode, g.beat = "pound", Beat.new()
	end
end

--- Animate one frame.
function PrawnGame.step(g: Game, dt: number)
	g.beat.t += dt
	g.pound += dt
	local ease = math.min(1, dt * 14)
	local pulling = g.mode == "pull"
	for i, pr in g.prawns do
		local home = Vector2.new(T.HeadX, pr.z)
		local pile = Vector2.new(0, T.PileStep * (i - 2))
		if g.held ~= pr then
			pr.at = pr.at:Lerp(if pr.off then T.HeadPile + pile else home, ease)
		end
		-- pounding: the board is for the lemongrass
		pr.bodyAt =
			pr.bodyAt:Lerp(if pulling then Vector2.new(T.BodyX, pr.z) else T.BodyPile + pile, ease)
		pr.whole.Parent = if pr.off then nil else workspace.CurrentCamera
		pr.head.Parent = if pr.off then workspace.CurrentCamera else nil
		pr.body.Parent = pr.head.Parent
		-- still on: the whole prawn gives a little toward the hand
		local give = if pr.off then Vector2.zero else (pr.at - home) * T.Give
		pr.whole:PivotTo(g.frame * CFrame.new(T.PrawnX + give.X, 0, pr.z + give.Y) * HEADWISE)
		local lie = if g.held == pr then T.Lift else T.PileHigh
		pr.head:PivotTo(g.frame * CFrame.new(pr.at.X, lie, pr.at.Y) * CFrame.Angles(0, math.pi, 0))
		pr.body:PivotTo(
			g.frame
				* CFrame.new(pr.bodyAt.X, if pulling then 0 else T.PileHigh, pr.bodyAt.Y)
				* CFrame.Angles(0, T.BodyTurn, 0)
		)
	end
	for i, m in g.stalks do
		local at = g.frame * CFrame.new(T.Rows[i], 0, 0)
		m.Parent = if not pulling and g.hits < i then workspace.CurrentCamera else nil
		m:PivotTo(at)
		g.bruised[i].Parent = if g.hits >= i then workspace.CurrentCamera else nil
		g.bruised[i]:PivotTo(at)
	end
	-- the pestle waits over the next stalk and comes down on a hit
	local striking = g.pound < T.PoundTime
	g.pestle.Parent = if g.mode == "pound" or striking then workspace.CurrentCamera else nil
	local u = math.clamp(g.pound / T.PoundTime, 0, 1)
	local at = if striking then g.hits else math.min(g.hits + 1, #g.stalks)
	local up = T.PestleHigh * math.abs(math.cos(u * math.pi))
	g.pestle:PivotTo(g.frame * CFrame.new(T.Rows[at], T.PestleFloor + up, 0))
	for _, r in g.rest do
		r.m:PivotTo(g.frame * r.at)
	end
	local pr = nextPrawn(g)
	local on: Instance? = nil
	if g.mode == "pull" and pr and not g.held then
		on = pr.whole
	elseif g.mode == "done" then
		on = g.bruised[2]
	end
	g.glow.Adornee = on
end

--- Show what to do now (Ui/Guide), in the close-up.
function PrawnGame.guide(g: Game)
	if g.mode == "pull" then
		local pr = g.held or nextPrawn(g)
		if pr and not pr.off then
			Guide.drag(headOf(g, pr), g.frame * Vector3.new(T.HeadPile.X, T.HeadHigh, T.HeadPile.Y))
		end
	elseif g.mode == "pound" then
		Guide.beat(
			g.frame * Vector3.new(T.Rows[g.hits + 1], T.HeadHigh, 0),
			Beat.ring(g.beat, T.Beat),
			Beat.open(g.beat, T.Beat),
			Beat.lost(g.beat, T.Beat)
		)
	else
		Guide.tap(g.frame * Vector3.new(0, T.HeadHigh, 0))
	end
end

--- The glow shows only in the close-up.
function PrawnGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function PrawnGame.destroy(g: Game)
	for _, b in g.hidden do
		b.LocalTransparencyModifier = 0
	end
	for i, pr in g.prawns do
		for _, m in { pr.whole, pr.head, pr.body, g.stalks[i], g.bruised[i] } do
			m:Destroy()
		end
	end
	for _, r in g.rest do
		r.m:Destroy()
	end
	g.pestle:Destroy()
	g.glow:Destroy()
end

return PrawnGame
