--!strict
-- Salting the fish on the board (kitchen-steps ปลาเผาเกลือ ✅): drag the herb bundle waiting on the counter into the belly,
-- rub to and fro over the fish (press and hold) until the side facing up is packed in salt head to tail, tap it to turn
-- it, rub the other side, then a tap on it asks for the fish. What to touch next glows.
-- Same calls as Ui/BoardGame. Display only: the server holds the fish and hands it out (KitchenService:_boardTake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local FishModel = require(script.Parent.FishModel)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local F = KitchenLook.Fish

export type Game = {
	frame: CFrame, -- board space -> world (Ui/BoardGame)
	fish: Model,
	salt: { { FishModel.Salt } },
	grains: { { BasePart } },
	herbs: { BasePart },
	bundle: Model,
	heap: Model,
	glow: Highlight,
	mode: string, -- stuff | slide | rub | flip | turn | done
	up: number, -- the side facing up: 2 first, then 1
	cover: { number }, -- salt rubbed on each stretch of that side, head to tail (Core.Grill.rub)
	at: Vector2, -- the bundle, board space x, z
	lift: number,
	t: number,
	last: Vector2?, -- the press: where the pointer was
	hidden: { BasePart },
}

local FishGame = {}

local function bare(): { number }
	return table.create(F.Stretches, 0)
end

--- The fish on `part` (a "SkewerBoard" counter), seen from `toward`. Parented under the camera (this client only).
function FishGame.new(part: BasePart, toward: Vector3?): Game
	local fish, salt, grains, herbs = FishModel.raw()
	fish.Parent = workspace.CurrentCamera
	local g: Game = {
		frame = BoardGame.frameOf(part, toward),
		fish = fish,
		salt = salt,
		grains = grains,
		herbs = herbs,
		bundle = Pieces.prop("HerbBundle"),
		heap = Pieces.prop("SaltHeap"),
		glow = Pieces.glow(),
		mode = "stuff",
		up = 2,
		cover = bare(),
		at = F.BundleAt,
		lift = 0,
		t = 0,
		last = nil,
		hidden = BoardGame.clear(part),
	}
	g.heap:PivotTo(g.frame * CFrame.new(F.HeapAt.X, -KitchenLook.BoardTop, F.HeapAt.Y))
	FishGame.step(g, 0)
	return g
end

local function point(g: Game, screen: Vector2, y: number): Vector2
	return BoardGame.point(g.frame, screen, y) or Vector2.one * math.huge
end

local function onFish(p: Vector2): boolean
	return math.abs(p.X) < F.Half.X and math.abs(p.Y) < F.Half.Y
end

--- A press: returns "take" when it was on the finished fish (the controller asks the server for it).
function FishGame.down(g: Game, screen: Vector2): string?
	local p = point(g, screen, F.Thick)
	if g.mode == "stuff" then
		if (point(g, screen, -KitchenLook.BoardTop) - g.at).Magnitude < F.Grab then
			g.last = p
		end
	elseif not onFish(p) then
		return nil
	elseif g.mode == "rub" then
		g.last = p
	elseif g.mode == "flip" then
		g.mode, g.t = "turn", 0
		for _, b in g.grains[3 - g.up] do
			b.Transparency = 0
		end
	elseif g.mode == "done" then
		return "take"
	end
	return nil
end

-- show a stretch's salt as far as it is covered, the boxes nearest the pointer (pivot frame) first, inner before outer
local function pack(g: Game, bin: number, p: Vector2)
	local all, waiting, shown = 0, {}, 0
	for _, s in g.salt[g.up] do
		if FishGame.stretch(s.at.X) == bin then
			all += 1
			if s.shown then
				shown += 1
			else
				table.insert(waiting, s)
			end
		end
	end
	local want = math.floor(g.cover[bin] / GameConfig.GrillFish.RubStuds * all + 1e-6) - shown
	if want <= 0 then
		return
	end
	local function far(s: FishModel.Salt): number
		local dx = math.max(math.abs(s.at.X - p.X) - s.half.X, 0)
		local dz = math.max(math.abs(s.at.Z - p.Y) - s.half.Z, 0)
		return math.sqrt(dx * dx + dz * dz) + math.abs(s.at.Y) * 0.1
	end
	local order = {}
	for _, s in waiting do
		order[s] = far(s)
	end
	table.sort(waiting, function(a, b)
		return order[a] < order[b]
	end)
	for i = 1, math.min(want, #waiting) do
		waiting[i].shown = true
		waiting[i].part.Transparency = 0
	end
end

--- Which stretch (1 = head) an x along the fish (pivot frame, the head at +X) lies in; the last one is the tail.
function FishGame.stretch(x: number): number
	return math.clamp(math.floor((F.HeadX - x) / F.StretchLong) + 1, 1, F.Stretches)
end

function FishGame.move(g: Game, screen: Vector2)
	local from = g.last
	if not from then
		return
	end
	local p = point(g, screen, F.Thick)
	g.last = p
	if g.mode == "stuff" then
		g.at = p
		return
	elseif g.mode ~= "rub" then
		return
	end
	local long = (p - from).Magnitude
	local n = math.clamp(math.ceil(long / (F.StretchLong / 2)), 1, 20) -- a fast swipe fills every stretch it crosses
	local done = false
	for i = 1, n do
		local q = from:Lerp(p, i / n)
		if onFish(q) then
			local bin = FishGame.stretch(q.X)
			g.cover, done = Grill.rub(g.cover, bin, long / n, GameConfig.GrillFish.RubStuds)
			pack(g, bin, Vector2.new(q.X, if g.up == 2 then q.Y else -q.Y)) -- turned over, its belly is away
		end
	end
	if done then
		for _, b in g.grains[g.up] do
			b.Transparency = 1
		end
		g.mode, g.last = if g.up == 2 then "flip" else "done", nil
	end
end

function FishGame.up(g: Game)
	if g.mode == "stuff" and g.last and (g.at - F.Belly).Magnitude < F.BellyReach then
		g.mode, g.t = "slide", 0
	end
	g.last = nil
end

--- Animate one frame.
function FishGame.step(g: Game, dt: number)
	g.t += dt
	-- the bundle: waiting, in the hand, or sliding into the belly
	if g.mode == "stuff" or g.mode == "slide" then
		local held = g.mode == "stuff" and g.last ~= nil
		if not held then
			local to = if g.mode == "slide" then Vector2.new(F.Belly.X, 0) else F.BundleAt
			g.at = g.at:Lerp(to, math.min(1, dt * 14))
		end
		g.lift += ((if held then F.Lift else 0) - g.lift) * math.min(1, dt * 14)
		local y = if held
				or g.mode == "slide"
				or g.at.Magnitude < F.Half.X
			then g.lift
			else g.lift - KitchenLook.BoardTop
		g.bundle:PivotTo(
			g.frame * CFrame.new(g.at.X, y, g.at.Y) * CFrame.Angles(0, F.BundleTurn, 0)
		)
		if g.mode == "slide" and g.t >= F.SlideTime then
			g.bundle:Destroy()
			for _, b in g.herbs do
				b.Transparency = 0
			end
			g.mode = "rub"
		end
	end
	-- the fish: the side facing down is bare the first time, packed after the turn
	local u = if g.mode == "turn" then math.min(g.t / F.TurnTime, 1) else 0
	local turned = if g.up == 1 then 1 else u * u * (3 - 2 * u)
	local rest = F.Thin + (F.Thick / 2 - F.Thin) * turned
	g.fish:PivotTo(
		g.frame
			* CFrame.new(0, rest + math.sin(u * math.pi) * F.TurnLift, 0)
			* CFrame.Angles(turned * math.pi, 0, 0)
	)
	if u >= 1 then
		g.mode, g.up, g.cover = "rub", 1, bare()
	end
	local next: Model? = if g.mode == "stuff"
		then (if g.last then g.fish else g.bundle)
		elseif g.mode == "flip" or g.mode == "done" or (g.mode == "rub" and not g.last) then g.fish
		else nil
	g.glow.Adornee = next
end

--- Show what to do now (Ui/Guide), in the close-up.
function FishGame.guide(g: Game)
	if g.mode == "stuff" then
		local belly = g.frame * Vector3.new(F.Belly.X, F.Thin, F.Belly.Y)
		if g.last then
			Guide.tap(belly)
		else
			Guide.drag(g.bundle:GetBoundingBox().Position, belly)
		end
	elseif g.mode == "rub" then -- over the stretches still bare
		local first, last = nil, 0
		for i, c in g.cover do
			if c < GameConfig.GrillFish.RubStuds then
				first, last = first or i, i
			end
		end
		if first then
			local function edge(i: number): Vector3
				return g.frame * Vector3.new(F.HeadX - i * F.StretchLong, F.Thick, 0)
			end
			Guide.rub(edge(first - 1), edge(last))
		end
	elseif g.mode == "flip" or g.mode == "done" then
		Guide.tap(g.frame * Vector3.new(0, F.Thick, 0))
	end
end

--- The glow shows only in the close-up (the controller turns it on entering and off leaving).
function FishGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function FishGame.destroy(g: Game)
	for _, b in g.hidden do
		b.LocalTransparencyModifier = 0
	end
	g.fish:Destroy()
	g.bundle:Destroy()
	g.heap:Destroy()
	g.glow:Destroy()
end

return FishGame
