--!strict
-- The soup pot (design/prompts/41-tom-yum.md ✅ steps B, picture design/refs/food/tomyum-pot-states.webp): drag what glows off
-- the prep plate into the pot, wait for the ring while it boils, lift the heads out with the ladle, turn the gas off, pour
-- the fish sauce, squeeze the lime, and ladle the soup into its hot pot. Boiled over: a tap pours it away.
-- One per stove, drawn for everyone; the plate, ladle and glow only in this player's close-up (`focus`).
-- The server keeps the pot (Core.Pot, KitchenService:_potAction); what we do shows at once and its answer follows.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Pot = require(ReplicatedStorage.Shared.Core.Pot)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)
local PrepPlate = require(script.Parent.PrepPlate)

local Y = KitchenLook.TomYum
local P = Y.Pot
local player = Players.LocalPlayer

type Send = (action: string, speed: number?) -> ()
type Float = {
	m: Model,
	at: CFrame, -- in the pot's frame, floating
	from: number, -- the steps it is in the pot for
	to: number,
	set: string?, -- its cooked colours (Cook)
	third: number, -- which ladleful takes it
	born: number, -- seconds since it went in
	painted: number,
}
-- only in the close-up: the prep plate, the plate the heads go on, the hot pot the soup goes in
type Hands = {
	plate: PrepPlate.Plate,
	bin: Model,
	binned: { Model },
	bowl: Model,
	broth: Model,
}

export type Game = {
	part: BasePart,
	frame: CFrame, -- the burner's top, z toward the cook
	pot: Model,
	soup: Model,
	oil: Model,
	foam: Model,
	spill: Model,
	knob: Model,
	floats: { Float },
	ladle: Model,
	load: Model, -- what lies in the ladle
	bottle: Model,
	fire: Fire,
	steam: Smoke,
	water: Color3,
	hands: Hands?,
	glow: Highlight,
	send: Send,
	guess: { pot: Pot.Pot, at: number }?, -- what we just did, until the server has it
	press: { kind: string, at: Vector2 }?, -- kind: an item, or "ladle"
	scoops: number, -- ladlefuls so far, of this step
	pourAt: number, -- when the fish sauce was tapped
	foamed: number,
	sent: boolean,
}

local PotGame = {}

local STEP: { [string]: number } = {}
for i, s in C.Pot.Steps do
	STEP[s.Add] = i
end
local LAST = #C.Pot.Steps

function PotGame.new(part: BasePart, _toward: Vector3?, send: Send): Game
	local anchor = Instance.new("Part")
	anchor.Name = "PotFire"
	anchor.Size, anchor.Transparency, anchor.Anchored = Vector3.one * 0.2, 1, true
	anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = false, false, false
	anchor.Parent = workspace.CurrentCamera
	local fire = Instance.new("Fire")
	fire.Enabled, fire.Size, fire.Heat = false, P.Flame, 0
	fire.Color, fire.SecondaryColor = P.FlameColor, P.FlameTip
	fire.Parent = anchor
	local top = Instance.new("Attachment")
	top.Position = Vector3.yAxis * P.SteamHigh
	top.Parent = anchor
	local steam = Instance.new("Smoke")
	steam.Enabled, steam.Size, steam.RiseVelocity, steam.Opacity = false, 0.3, 3, P.SteamOpacity
	steam.Color = Color3.new(1, 1, 1)
	steam.Parent = top
	local floats: { Float } = {}
	for i, f in P.Floats do
		local m = Pieces.piece(f.model or "TomYumBits", f.bone)
		m:ScaleTo(P.FoodScale)
		table.insert(floats, {
			m = m,
			at = CFrame.new(f.x, P.Top, f.z) * CFrame.Angles(0, f.turn, 0),
			from = STEP[f.from],
			to = if f.to then STEP[f.to] else math.huge,
			set = f.set,
			third = (i - 1) % P.Ladles + 1,
			born = 0,
			painted = -1,
		})
	end
	local ladle = Pieces.prop("CoconutLadle")
	ladle:ScaleTo(P.LadleScale)
	local load = Pieces.piece("TomYumBits", "body")
	load:ScaleTo(P.LoadScale)
	return {
		part = part,
		frame = Pieces.frame(part, nil, P.Floor),
		pot = Pieces.piece("TomYumPot", "pot"),
		soup = Pieces.piece("TomYumPot", "soup"),
		oil = Pieces.piece("TomYumPot", "oil"),
		foam = Pieces.piece("TomYumPot", "foam"),
		spill = Pieces.piece("TomYumPot", "spill"),
		knob = Pieces.piece("TomYumPot", "knob"),
		floats = floats,
		ladle = ladle,
		load = load,
		bottle = Pieces.piece("SpiceRack", "fish"),
		fire = fire,
		steam = steam,
		water = P.Water.Clear,
		hands = nil,
		glow = Pieces.glow(),
		send = send,
		guess = nil,
		press = nil,
		scoops = 0,
		pourAt = -math.huge,
		foamed = -1,
		sent = false,
	}
end

--- The pot on a stove as the server has it, and the seconds since its last step.
function PotGame.read(part: Instance): (Pot.Pot, number)
	local step = part:GetAttribute("PotStep")
	if type(step) ~= "number" then
		return { step = 0, ruined = false }, 0
	end
	local since = part:GetAttribute("Since")
	local t = if type(since) == "number" then workspace:GetServerTimeNow() - since else 0
	return { step = step, ruined = part:GetAttribute("PotRuined") == true }, math.max(t, 0)
end

local function items(): { string }
	local s = player:GetAttribute("Items")
	return if player:GetAttribute("Carry") == "TomYum" and type(s) == "string"
		then string.split(s, ",")
		else {}
end

local function bottleHere(): boolean
	return player:GetAttribute("Bottle") == "Fish"
end

local function current(g: Game): (Pot.Pot, number)
	local pot, t = PotGame.read(g.part)
	local guess = g.guess
	if guess then
		local age = os.clock() - guess.at
		if not pot.ruined and pot.step < guess.pot.step and age < P.GuessSeconds then
			return guess.pot, age
		end
		g.guess = nil
	end
	return pot, t
end

local function try(g: Game, action: string)
	local pot, t = current(g)
	local after = Pot.add(pot, action, t, C.Pot)
	if after then
		g.guess, g.scoops = { pot = after, at = os.clock() }, 0
		g.send(action)
	end
end

local function aside(at: CFrame): CFrame
	return workspace.CurrentCamera.CFrame * at
end

-- the pointer a little above the pot's rim, in the world
local function over(g: Game, screen: Vector2): Vector3
	local ray = workspace.CurrentCamera:ViewportPointToRay(screen.X, screen.Y)
	local t = (g.frame.Y + P.CarryHigh - ray.Origin.Y) / math.min(ray.Direction.Y, -1e-3)
	return ray.Origin + ray.Direction * t
end

local function middle(g: Game): Vector3
	return g.frame * Vector3.new(0, P.Top, 0)
end

local function heapAt(hands: Hands, item: string): Vector3
	return aside(P.PlateAt) * hands.plate.middles[item]
end

-- is it the ladle's turn: the heads come out, or the soup is done
local function ladling(next: string?, pot: Pot.Pot): boolean
	return next == "Scoop" or (next == nil and not pot.ruined)
end

function PotGame.down(g: Game, screen: Vector2): string?
	local hands = g.hands
	if not hands then
		return nil
	end
	local pot, t = current(g)
	local next = Pot.next(pot, t, C.Pot)
	local onPot = Pieces.reach(middle(g), screen) < P.GrabPot
	if pot.ruined then
		if onPot then
			g.send("Dump")
		end
	elseif ladling(next, pot) then
		if onPot and g.scoops < P.Ladles then
			g.press = { kind = "ladle", at = screen }
		end
	elseif next == "Off" then
		if Pieces.reach(g.knob:GetPivot().Position, screen) < P.Grab then
			try(g, "Off")
		end
	elseif next == "Fish" then
		if
			bottleHere()
			and os.clock() - g.pourAt > P.PourTime
			and Pieces.reach(g.bottle:GetBoundingBox().Position, screen) < P.Grab
		then
			g.pourAt = os.clock()
			task.delay(P.PourTime / 2, try, g, "Fish")
		end
	elseif next and table.find(items(), next) then
		if Pieces.reach(heapAt(hands, next), screen) < P.Grab then
			g.press = { kind = next, at = screen }
		end
	end
	return nil
end

function PotGame.move(g: Game, screen: Vector2)
	if g.press then
		g.press.at = screen
	end
end

function PotGame.up(g: Game)
	local press = g.press
	g.press = nil
	if not (press and g.hands) then
		return
	end
	if press.kind ~= "ladle" then
		local at = g.frame:PointToObjectSpace(over(g, press.at))
		if Vector2.new(at.X, at.Z).Magnitude < P.DropReach then
			try(g, press.kind)
		end
	elseif Pieces.reach(aside(P.SideAt).Position, press.at) < P.SideReach then
		g.scoops += 1
		if g.scoops < P.Ladles then
			return
		elseif current(g).step < LAST then
			try(g, "Scoop")
		elseif not g.sent then
			g.sent = true
			task.delay(P.ShowSeconds, g.send, "Take")
		end
	end
end

-- the soup's colour for how far it is
local function waterOf(pot: Pot.Pot, t: number): Color3
	local w = P.Water
	if pot.ruined then
		return w.Ruin
	elseif pot.step < STEP.Heads then
		return w.Clear
	elseif pot.step == STEP.Heads then
		return w.Clear:Lerp(w.Stock, Pot.cooked(pot, t, C.Pot))
	elseif pot.step < STEP.Paste then
		return w.Stock
	end
	return if pot.step < STEP.Milk then w.Red else w.Cream
end

local function stepFloats(g: Game, pot: Pot.Pot, t: number, here: boolean, dt: number)
	local cook = math.floor(Pot.cooked(pot, t, C.Pot) * 10) / 10
	local hot = Pot.hot(pot, C.Pot)
	local lifted = if g.press and g.press.kind == "ladle" then 1 else 0 -- what is in the ladle now
	local taken = if pot.step >= LAST or pot.step == STEP.Heads then g.scoops + lifted else 0
	for i, f in g.floats do
		local on = here and pot.step >= f.from and pot.step < f.to and f.third > taken
		f.m.Parent = if on then workspace.CurrentCamera else nil
		if not on then
			f.born = 0
			continue
		end
		f.born += dt
		local fall = 1 - math.min(1, f.born / P.DropSeconds)
		local bob = math.sin(os.clock() * P.BobSpeed + i * 1.7) * (if hot then P.Bob else P.Bob / 3)
		f.m:PivotTo(
			g.frame
				* CFrame.new(0, fall * fall * P.DropHigh + bob, 0)
				* f.at
				* CFrame.Angles(bob, 0, bob)
		)
		local shrunk = pot.ruined and f.set == "prawn"
		local done = if shrunk then 2 elseif pot.step > f.from then 1 else cook
		if f.set and done ~= f.painted then
			f.painted = done
			Pieces.paint(f.m, nil, Y.Cook[if shrunk then "ruined" else f.set], math.min(done, 1))
			f.m:ScaleTo(P.FoodScale * (if shrunk then P.RuinScale else 1))
		end
	end
end

-- the ladle, what it fills, and the prep plate
local function stepHands(g: Game, hands: Hands, pot: Pot.Pot, next: string?)
	local cam = workspace.CurrentCamera
	local press = g.press
	local lifted = press ~= nil and press.kind == "ladle"
	local held = if press and not lifted then press.kind else nil
	local list = items()
	if g.guess then -- already in the pot, the server has not said so yet
		local i = table.find(list, C.Pot.Steps[g.guess.pot.step].Add)
		if i then
			table.remove(list, i)
		end
	end
	hands.plate.model.Parent = if #list > 0 then cam else nil
	PrepPlate.step(
		hands.plate,
		aside(P.PlateAt),
		list,
		held,
		if press and held then CFrame.new(over(g, press.at)) else nil
	)
	local out, serve = next == "Scoop", next == nil and not pot.ruined
	g.ladle.Parent = if out or serve then cam else nil
	local at = if press and lifted
		then CFrame.new(over(g, press.at)) * g.frame.Rotation
		else g.frame * CFrame.new(P.LadleRest)
	g.ladle:PivotTo(at * P.LadleTurn)
	g.load.Parent = if serve and lifted then cam else nil
	g.load:PivotTo(at * CFrame.new(P.LoadAt))
	local side = aside(P.SideAt)
	hands.bin.Parent = if out then cam else nil
	hands.bin:PivotTo(side)
	for i, m in hands.binned do
		local carried = lifted and i == g.scoops + 1 -- in the ladle
		m.Parent = if out and (carried or g.scoops >= i) then cam else nil
		m:PivotTo(
			if carried
				then at * CFrame.new(P.LoadAt)
				else side * CFrame.new(P.BinnedAt[i]) * CFrame.Angles(0, i, 0)
		)
	end
	hands.bowl.Parent = if serve then cam else nil
	hands.bowl:PivotTo(side)
	hands.broth.Parent = if serve and g.scoops > 0 then cam else nil
	local low = P.BrothLow * (1 - g.scoops / P.Ladles)
	hands.broth:PivotTo(side * CFrame.new(0, P.BrothHigh - low, 0))
	local on: Instance? = nil
	if pot.ruined or ((out or serve) and g.scoops < P.Ladles) then
		on = g.pot
	elseif next == "Off" then
		on = g.knob
	elseif next == "Fish" then
		on = if bottleHere() then g.bottle else nil
	elseif next and table.find(list, next) then
		on = hands.plate.heaps[next].model
	end
	g.glow.Adornee = if press then nil else on
end

-- the fish sauce: taken off the rack it is in the hand, then by the stove; a tap tips it over the pot and back
local function stepBottle(g: Game, here: boolean)
	local u = math.clamp((os.clock() - g.pourAt) / P.PourTime, 0, 1)
	local shown = here and (bottleHere() or u < 1)
	g.bottle.Parent = if shown then workspace.CurrentCamera else nil
	for _, rack in CollectionService:GetTagged("SpiceRack") do -- its place on the rack is empty meanwhile
		Pieces.hide(rack :: Model, "fish", shown)
	end
	if not shown then
		return
	end
	local turn = CFrame.Angles(0, math.pi, 0) -- the label to the cook
	local home = if g.hands
		then g.frame * CFrame.new(P.BottleAt) * turn
		else aside(KitchenLook.Basil.Wok.SauceHand)
	local tip = if u < 1 then math.sin(u * math.pi) ^ 0.5 else 0
	local pour = g.frame * CFrame.new(P.PourAt) * CFrame.Angles(0, 0, P.PourTip) * turn
	g.bottle:PivotTo(home:Lerp(pour, tip))
end

--- Animate one frame.
function PotGame.step(g: Game, dt: number)
	g.frame = Pieces.frame(g.part, nil, P.Floor) -- the kitchen can be rearranged
	local here = g.part.CanQuery -- hidden (not unlocked): CanQuery off
	local cam = if here then workspace.CurrentCamera else nil
	local pot, t = current(g)
	local next = Pot.next(pot, t, C.Pot)
	local hot = Pot.hot(pot, C.Pot)
	local boil = if hot then math.sin(os.clock() * P.BobSpeed * 1.6) * P.Bob / 2 else 0
	local surface = g.frame * CFrame.new(0, P.SoupHigh + boil, 0)
	g.pot.Parent, g.soup.Parent, g.knob.Parent = cam, cam, cam
	g.pot:PivotTo(g.frame)
	g.soup:PivotTo(surface)
	g.oil.Parent = if pot.step >= STEP.Paste and not pot.ruined then cam else nil
	g.oil:PivotTo(surface * CFrame.Angles(0, os.clock() / 8, 0))
	local turned = CFrame.Angles(0, 0, if hot then P.KnobOn else 0)
	g.knob:PivotTo(g.frame * CFrame.new(P.KnobAt) * turned)
	-- the water turns from one colour to the next
	g.water = g.water:Lerp(waterOf(pot, t), math.min(1, dt * P.WaterSpeed))
	for _, b in g.soup:GetChildren() do
		if b:IsA("BasePart") and b:GetAttribute("Raw") then
			b.Color = if b.Name == "SL" then g.water:Lerp(Color3.new(1, 1, 1), P.Swirl) else g.water
		end
	end
	stepFloats(g, pot, t, here, dt)
	-- the heads' froth while they boil, then foam that climbs until it runs over
	local foam = if pot.ruined then 1 else Pot.foam(pot, t, C.Pot)
	local froth = if pot.step == STEP.Heads then Pot.cooked(pot, t, C.Pot) * P.Froth else 0
	local size = math.floor(math.max(froth, foam) * 10) / 10
	g.foam.Parent = if size > 0 then cam else nil
	if size > 0 and size ~= g.foamed then
		g.foamed = size
		g.foam:ScaleTo(P.FoamFrom + (1 - P.FoamFrom) * size)
	end
	g.foam:PivotTo(surface * CFrame.new(0, foam * P.FoamRise, 0))
	g.spill.Parent = if pot.ruined then cam else nil
	g.spill:PivotTo(g.frame)
	local anchor = g.fire.Parent :: BasePart
	anchor.CFrame = g.frame * CFrame.new(0, P.FlameDown, 0)
	g.fire.Enabled = here and hot
	g.steam.Enabled = here and hot
	stepBottle(g, here)
	if g.hands then
		stepHands(g, g.hands, pot, next)
	else
		g.ladle.Parent, g.load.Parent = nil, nil
	end
end

--- The fish sauce is next and still on the rack: the close-up ends, Ui/NextStop shows the way there.
function PotGame.fetch(g: Game): boolean
	local pot, t = current(g)
	return Pot.next(pot, t, C.Pot) == "Fish"
		and not bottleHere()
		and os.clock() - g.pourAt > P.PourTime
end

--- Show what to do now (Ui/Guide), in the close-up: the ring closes while it boils.
function PotGame.guide(g: Game)
	local pot, t = current(g)
	local next = Pot.next(pot, t, C.Pot)
	if g.sent or os.clock() - g.pourAt < P.PourTime then
		return
	elseif pot.ruined or (g.press and g.press.kind ~= "ladle") then
		Guide.tap(middle(g))
	elseif next == "Wait" then
		Guide.beat(middle(g), 1 - Pot.cooked(pot, t, C.Pot), false, false)
	elseif ladling(next, pot) then
		local to = aside(P.SideAt).Position
		if g.press then
			Guide.tap(to)
		else
			Guide.drag(middle(g), to)
		end
	elseif next == "Off" then
		Guide.tap(g.knob:GetPivot().Position)
	elseif next == "Fish" then
		if bottleHere() then
			Guide.tap(g.bottle:GetBoundingBox().Position)
		end
	elseif g.hands and next and table.find(items(), next) then
		Guide.drag(heapAt(g.hands, next), middle(g))
	end
end

--- The close-up opens or closes.
function PotGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
	local hands = g.hands
	if hands and not on then
		PrepPlate.destroy(hands.plate)
		for _, m in { hands.bin, hands.bowl, hands.broth, table.unpack(hands.binned) } do
			m:Destroy()
		end
		g.hands, g.press = nil, nil
	elseif on and not hands then
		g.scoops, g.sent = 0, false
		local bin = Pieces.prop("PlateRound")
		bin:ScaleTo(P.BinScale)
		local binned = {}
		for i = 1, P.Ladles do
			local m = Pieces.piece("PrawnRaw", "body")
			m:ScaleTo(P.FoodScale)
			Pieces.paint(m, nil, Y.Cook.head, 1)
			binned[i] = m
		end
		Pieces.paint(g.load, nil, Y.Cook.prawn, 1)
		g.hands = {
			plate = PrepPlate.new(P.PlateScale, Y.Prep),
			bin = bin,
			binned = binned,
			bowl = Pieces.piece("TomYumDish", "pot"),
			broth = Pieces.piece("TomYumDish", "food"),
		}
	end
end

function PotGame.destroy(g: Game)
	PotGame.focus(g, false)
	for _, f in g.floats do
		f.m:Destroy()
	end
	for _, m in { g.pot, g.soup, g.oil, g.foam, g.spill, g.knob, g.ladle, g.load, g.bottle } do
		m:Destroy()
	end
	g.glow:Destroy()
	local anchor = g.fire.Parent
	if anchor then
		anchor:Destroy()
	end
end

return PotGame
