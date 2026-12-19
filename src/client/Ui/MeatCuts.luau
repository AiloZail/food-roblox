--!strict
-- The cutting part of a basil stir-fry's board game for every meat but the squid (design/prompts/62-basil-meats.md):
-- Mince (pork): tap as fast as you like, two knives chop and bits fly everywhere. Bone (chicken): drag the bone out of
-- the thigh until it springs away, then mince. Slice (beef): the knife slides to and fro, tap as it crosses the line;
-- off the line the slice comes out thick and wobbles. Peel (prawns): they hop about the board, tap one and its shell
-- pops off. Crack (crispy pork): chop on the beat (Core.Beat), crackling sprays. The cut pieces heap up in the middle.
-- Ui/SquidGame runs this first, then the mortar as for the squid. Display only, like every board game.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Beat = require(ReplicatedStorage.Shared.Core.Beat)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local MEATS = KitchenLook.Basil.Meats :: any
local S = KitchenLook.Basil.Slice
local LINE = KitchenLook.Board
local K = MEATS.Chop
local PIECES = #MEATS.Heap

type Hopper = {
	m: Model,
	at: Vector2,
	from: Vector2,
	to: Vector2,
	hop: number,
	wait: number,
	peeled: boolean,
}

export type Cut = {
	dish: string,
	M: any,
	frame: CFrame,
	knife: Model, -- Ui/SquidGame's
	knife2: Model?, -- the mince's second knife
	slab: Model?,
	slabSize: number,
	pieces: { Model }, -- the heap, shown as it grows
	thick: { number }, -- per piece: its wobble's start (os.clock), or 0
	got: number, -- pieces cut
	mode: string, -- the game's step: bone | chop | slice | peel | crack | done
	chop: number, -- seconds since the last chop
	chops: number, -- mince: taps so far
	side: number, -- which mince knife came down last
	x: number, -- the beef knife
	way: number,
	line: BasePart?,
	beat: Beat.Beat,
	bone: Model?,
	boneAt: Vector3, -- where it is, board space
	held: boolean,
	hoppers: { Hopper },
	rng: Random,
	last: Vector2,
}

local MeatCuts = {}

local function at(c: Cut, p: Vector3): CFrame
	return c.frame * CFrame.new(p)
end

local function heapAt(i: number): CFrame
	local h = MEATS.Heap[i]
	return CFrame.new(h[1], h[2], h[3]) * CFrame.Angles(0, h[4], 0)
end

local function fly(c: Cut, hex: string, size: number, from: Vector3, n: number)
	for _ = 1, n do
		local m = Pieces.crumb(hex, size, c.frame * from)
		local a = c.rng:NextNumber(0, math.pi * 2)
		local out = c.rng:NextNumber(K.Out[1], K.Out[2])
		local v =
			Vector3.new(math.cos(a) * out, c.rng:NextNumber(K.Up[1], K.Up[2]), math.sin(a) * out)
		Pieces.fling(m, c.frame:VectorToWorldSpace(v))
	end
end

local function newLine(): BasePart
	local d = Instance.new("Part")
	d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow =
		true, false, false, false, false
	d.Size, d.Material, d.Color = S.Line, Enum.Material.Neon, LINE.Dash
	d.Parent = workspace.CurrentCamera
	return d
end

--- `dish`: a key of KitchenLook.Basil.Meats; `knife`: Ui/SquidGame's, moved by us until we are done.
function MeatCuts.new(dish: string, frame: CFrame, knife: Model): Cut
	local M = MEATS[dish]
	local c: Cut = {
		dish = dish,
		M = M,
		frame = frame,
		knife = knife,
		knife2 = nil,
		slab = nil,
		slabSize = 1,
		pieces = {},
		thick = table.create(PIECES, 0),
		got = 0,
		mode = ({ Mince = "chop", Bone = "bone", Slice = "slice", Peel = "peel", Crack = "crack" })[M.Game],
		chop = math.huge,
		chops = 0,
		side = 1,
		x = M.From or 0,
		way = 1,
		line = nil,
		beat = Beat.new(),
		bone = nil,
		boneAt = M.BoneAt or Vector3.zero,
		held = false,
		hoppers = {},
		rng = Random.new(),
		last = Vector2.zero,
	}
	for i = 1, PIECES do
		local m = Pieces.meat(dish, i)
		m.Parent = nil
		c.pieces[i] = m
	end
	if M.Game == "Peel" then
		for i = 1, M.Count do
			local m = Pieces.slab(dish) -- the whole prawn
			m:ScaleTo(M.Scale)
			table.insert(c.hoppers, {
				m = m,
				at = M.Spots[i],
				from = M.Spots[i],
				to = M.Spots[i],
				hop = 1,
				wait = c.rng:NextNumber(M.Hop[1], M.Hop[2]),
				peeled = false,
			})
		end
	else
		c.slab = Pieces.slab(dish)
	end
	if M.Game == "Mince" or M.Game == "Bone" then
		c.knife2 = Pieces.prop("ChefKnife")
	end
	if M.Game == "Bone" then
		local own = Icons.built(M.Food) == M.Food
		c.bone = if own
			then Pieces.piece(M.Food, "bone")
			else Pieces.crumb(M.BoneTint, 1, Vector3.zero)
		if not own then
			(c.bone :: Model).PrimaryPart.Size = M.BoneSize
		end
	end
	if M.Game == "Slice" or M.Game == "Crack" then
		c.line = newLine()
	end
	return c
end

local function got(c: Cut, n: number, thick: boolean?)
	for _ = 1, n do
		if c.got < PIECES then
			c.got += 1
			c.thick[c.got] = if thick then os.clock() else 0
		end
	end
	if c.got >= PIECES then
		c.mode = "done"
	end
end

local function chop(c: Cut, need: number)
	c.chop, c.side, c.chops = 0, -c.side, c.chops + 1
	fly(c, c.M.Tint, K.BitSize, Vector3.new(c.side * K.Apart * 0.5, 0.3, 0), K.Bits)
	local share = math.min(c.chops / need, 1)
	c.slabSize = 1 - (1 - K.Least) * share
	got(c, math.floor(share * PIECES + 1e-6) - c.got) -- the heap grows with the chops
end

local function lineX(c: Cut): number
	return c.M.From + c.got * c.M.Step
end

-- the beat of the crackling cuts, as the squid's (the sharp knife does not help here)
local BEAT = S.Beat

--- A press. True when the cutting is done (then Ui/SquidGame goes on to the mortar).
function MeatCuts.down(c: Cut, screen: Vector2): boolean
	c.last = screen
	local M = c.M
	if c.mode == "chop" then
		chop(c, M.Chops)
	elseif c.mode == "bone" then
		c.held = Pieces.reach(at(c, c.boneAt).Position, screen) < MEATS.Grab
	elseif c.mode == "slice" then
		local good = math.abs(c.x - lineX(c)) < M.Good
		c.chop = 0
		got(c, 1, not good)
	elseif c.mode == "peel" then
		local best, pick = MEATS.Grab, nil
		for _, h in c.hoppers do
			local d = Pieces.reach(h.m:GetBoundingBox().Position, screen)
			if not h.peeled and d < best then
				best, pick = d, h
			end
		end
		if pick then
			pick.peeled = true -- the shell bursts off, the prawn under it goes onto the heap
			local where = c.frame:PointToObjectSpace(pick.m:GetBoundingBox().Position)
			fly(c, M.Shell, M.ShellSize, where, M.ShellBits)
			pick.m.Parent = nil
			got(c, PIECES // M.Count)
		end
	elseif c.mode == "crack" then
		if Beat.tap(c.beat, BEAT) == "hit" then
			c.chop = 0
			fly(c, M.TopTint, M.CrumbSize, Vector3.new(lineX(c), M.Block.Y, 0), M.Crumbs)
			got(c, if c.got + 1 == M.Cuts then PIECES - c.got else 1)
		end
	end
	return c.mode == "done"
end

function MeatCuts.move(c: Cut, screen: Vector2)
	c.last = screen
	if c.held then
		local p = BoardGame.point(c.frame, screen, c.boneAt.Y)
		if p then
			c.boneAt = Vector3.new(p.X, c.boneAt.Y, p.Y)
		end
	end
end

function MeatCuts.up(c: Cut)
	if not c.held then
		return
	end
	c.held = false
	local M = c.M
	if (c.boneAt - M.BoneAt).Magnitude >= M.Pull then -- out: boing, away it goes
		local bone = c.bone :: Model
		c.bone = nil
		Pieces.fling(bone, c.frame:VectorToWorldSpace(M.Spring))
		c.mode = "chop"
	end
end

--- Animate one frame.
function MeatCuts.step(c: Cut, dt: number)
	local M = c.M
	c.chop += dt
	c.beat.t += dt
	local now = os.clock()
	for i, m in c.pieces do
		local on = i <= c.got
		m.Parent = if on then workspace.CurrentCamera else nil
		if on then
			local wob = now - c.thick[i]
			local big = 1
			if c.thick[i] > 0 then -- a thick beef slice: bigger, and it jiggles at first
				big = M.Thick
				if wob < M.Wobble then
					big *= 1 + 0.25 * math.sin(wob * 40) * (1 - wob / M.Wobble)
				end
			end
			m:PivotTo(at(c, Vector3.zero) * heapAt(i))
			if c.thick[i] > 0 then
				m:ScaleTo(big * (if Icons.built(M.Food) == M.Food then 1 else MEATS.StandIn))
			end
		end
	end
	-- the slab: shrinks as it is cut, slides right along the beef and crispy pork as slices come off it
	local slab = c.slab
	if slab then
		local share = c.got / PIECES
		local size = if M.Game == "Slice" or M.Game == "Crack"
			then 1 - share * (1 - K.Least)
			else c.slabSize
		slab.Parent = if c.mode == "done" then nil else workspace.CurrentCamera
		local punch = if c.chop < 0.15 then 1 + 0.08 * (1 - c.chop / 0.15) else 1 -- it jumps when cut
		if slab:GetScale() ~= size * punch then
			slab:ScaleTo(size * punch)
		end
		local shift = if M.Block then M.Block.X * (1 - size) / 2 else 0
		slab:PivotTo(at(c, Vector3.new(if M.Game == "Bone" then 0 else shift, 0, -0.1)))
	end
	-- the bone: in the thigh, in the hand, or snapping back
	if c.bone then
		if not c.held then
			c.boneAt = c.boneAt:Lerp(M.BoneAt, math.min(1, dt * M.Back))
		end
		c.bone:PivotTo(at(c, c.boneAt) * CFrame.Angles(0, 0, 0.3))
	end
	-- the knives
	if c.mode == "chop" or c.mode == "bone" then
		local u = math.clamp(c.chop / K.Time, 0, 1)
		for k, knife in { c.knife, c.knife2 :: Model } do
			local side = if k == 1 then -1 else 1
			local down = if side == c.side then math.sin(u * math.pi) else 0
			local y = K.High * (1 - down)
			knife:PivotTo(
				c.frame
					* CFrame.new(side * K.Apart, y - S.Edge + 0.2, S.KnifeZ)
					* CFrame.Angles(0, math.pi / 2, 0)
			)
		end
	elseif c.mode == "slice" then
		c.x += c.way * M.Speed * dt
		local lo, hi = M.From - M.Step, M.From + (M.Cuts - 1) * M.Step + M.Step
		if c.x > hi or c.x < lo then
			c.way = -c.way
			c.x = math.clamp(c.x, lo, hi)
		end
		local u = math.clamp(c.chop / S.ChopTime, 0, 1)
		local y = S.KnifeHigh * (1 - math.sin(u * math.pi) * 0.8)
		c.knife:PivotTo(
			c.frame * CFrame.new(c.x, y - S.Edge, S.KnifeZ) * CFrame.Angles(0, math.pi / 2, 0)
		)
	elseif c.mode == "crack" then
		local u = math.clamp(c.chop / S.ChopTime, 0, 1)
		local y = S.KnifeHigh * (1 - math.sin(u * math.pi))
		c.knife:PivotTo(
			c.frame * CFrame.new(lineX(c), y - S.Edge, S.KnifeZ) * CFrame.Angles(0, math.pi / 2, 0)
		)
	end
	if c.knife2 then
		c.knife2.Parent = if c.mode == "chop" or c.mode == "bone"
			then workspace.CurrentCamera
			else nil
	end
	local line = c.line
	if line then
		local on = c.mode == "slice" or c.mode == "crack"
		line.Transparency = if on then 0 else 1
		line.CFrame = c.frame * CFrame.new(lineX(c), S.LineHigh, 0)
		local good = if c.mode == "slice"
			then math.abs(c.x - lineX(c)) < M.Good
			else Beat.open(c.beat, BEAT)
		line.Color = if good then LINE.Good else LINE.Dash
	end
	-- the prawns: each waits, then hops somewhere else on the board, turning over
	for _, h in c.hoppers do
		if h.peeled then
			continue
		end
		h.wait -= dt
		if h.wait <= 0 and h.hop >= 1 then
			h.from, h.hop = h.at, 0
			h.to = Vector2.new(
				c.rng:NextNumber(-M.Room.X, M.Room.X),
				c.rng:NextNumber(-M.Room.Y, M.Room.Y)
			)
			h.wait = c.rng:NextNumber(M.Hop[1], M.Hop[2])
		end
		local y, flip = 0, 0
		if h.hop < 1 then
			h.hop = math.min(h.hop + dt / M.HopTime, 1)
			h.at = h.from:Lerp(h.to, h.hop)
			y = 4 * h.hop * (1 - h.hop) * M.HopHigh
			flip = h.hop * math.pi * 2
		end
		local face = math.atan2(h.to.X - h.from.X, h.to.Y - h.from.Y)
		h.m:PivotTo(
			at(c, Vector3.new(h.at.X, y + 0.1, h.at.Y))
				* CFrame.Angles(0, face, 0)
				* CFrame.Angles(flip, 0, 0)
		)
	end
end

--- What glows: what to touch next.
function MeatCuts.next(c: Cut): Instance?
	if c.mode == "bone" then
		return c.bone
	elseif c.mode == "peel" then
		for _, h in c.hoppers do
			if not h.peeled then
				return h.m
			end
		end
	elseif c.mode ~= "done" then
		return c.slab
	end
	return nil
end

--- What the last tap takes: the heap.
function MeatCuts.heap(c: Cut): Instance
	return c.pieces[1]
end

--- Show what to do now (Ui/Guide).
function MeatCuts.guide(c: Cut)
	local M = c.M
	if c.mode == "chop" then
		Guide.tap(at(c, Vector3.new(0, 0.4, 0)).Position)
	elseif c.mode == "bone" then
		local from = at(c, c.boneAt).Position
		Guide.drag(from, at(c, M.BoneAt + Vector3.new(M.Pull + 0.3, 0, 0)).Position)
	elseif c.mode == "slice" then
		local p = at(c, Vector3.new(lineX(c), S.LineHigh, 0)).Position
		local d = math.abs(c.x - lineX(c))
		Guide.beat(p, math.clamp(d / (M.Step * 2), 0, 1), d < M.Good, false)
	elseif c.mode == "peel" then
		local h = MeatCuts.next(c) :: Model?
		if h then
			Guide.tap(h:GetBoundingBox().Position)
		end
	elseif c.mode == "crack" then
		local p = at(c, Vector3.new(lineX(c), S.LineHigh, 0)).Position
		Guide.beat(p, Beat.ring(c.beat, BEAT), Beat.open(c.beat, BEAT), Beat.lost(c.beat, BEAT))
	end
end

function MeatCuts.destroy(c: Cut)
	for _, m in c.pieces do
		m:Destroy()
	end
	for _, h in c.hoppers do
		h.m:Destroy()
	end
	for _, m in { c.slab, c.knife2, c.bone, c.line } :: { Instance? } do
		if m then
			m:Destroy()
		end
	end
end

return MeatCuts
