--!strict
-- Stir-frying (kitchen-steps ผัดกะเพราหมึก ✅): drag what glows off the prep plate into the wok, tap the sauce bottle once,
-- and between them grab the handle and flick it up: the food flies up and turns over. Too soft and it only slides, too
-- hard and some flies out. When it is done (or spoilt) a tap takes the wok off the stove.
-- One per stove, drawn for everyone; the plate, bottle and glow only in this player's close-up (`focus`).
-- The server keeps the pan (Core.Wok, KitchenService:_wokAction); what we do shows at once and its answer follows.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Wok = require(ReplicatedStorage.Shared.Core.Wok)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)
local PrepPlate = require(script.Parent.PrepPlate)
local WokFood = require(script.Parent.WokFood)

local W = KitchenLook.Basil.Wok
local player = Players.LocalPlayer

type Send = (action: string, speed: number?) -> ()

export type Game = {
	part: BasePart,
	frame: CFrame, -- the burner's top, z toward the cook
	view: WokFood.View,
	sauce: Model,
	shelf: CFrame, -- its place in the condiment rack
	fire: Fire,
	smoke: Smoke,
	plate: PrepPlate.Plate?, -- in the close-up
	glow: Highlight,
	send: Send,
	guess: Wok.Pan?, -- what we just did, until the server has it (or `till`)
	till: number,
	press: { kind: string, start: Vector2, at: Vector2, last: Vector2, lastT: number }?, -- kind: an item, or "pan"
	speed: number, -- the pointer's, upwards, screen heights per second, smoothed
	peak: number, -- the fastest of this flick
	pull: Vector2, -- how far the wok is pulled: x right, y up (screen heights)
	pourAt: number, -- when the sauce bottle was tapped
	flare: number,
}

local WokGame = {}

function WokGame.new(part: BasePart, _toward: Vector3?, send: Send): Game
	local frame = Pieces.frame(part, nil, W.Top)
	local anchor = Instance.new("Part")
	anchor.Name = "WokFire"
	anchor.Size, anchor.Transparency, anchor.Anchored = Vector3.one * 0.2, 1, true
	anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = false, false, false
	anchor.CFrame = frame
	anchor.Parent = workspace.CurrentCamera
	local fire = Instance.new("Fire")
	fire.Enabled, fire.Size, fire.Heat = false, W.Flame, W.FlameHeat
	fire.Parent = anchor
	local smoke = Instance.new("Smoke")
	smoke.Enabled, smoke.Size, smoke.RiseVelocity, smoke.Color = false, 0.4, 4, W.SmokeColor
	smoke.Parent = anchor
	local sauce = Pieces.piece("SpiceRack", "oyster")
	local view = WokFood.new()
	view.through = part
	return {
		part = part,
		frame = frame,
		view = view,
		sauce = sauce,
		shelf = sauce:GetPivot(), -- as built, with the rack at the origin
		fire = fire,
		smoke = smoke,
		plate = nil,
		glow = Pieces.glow(),
		send = send,
		guess = nil,
		till = 0,
		press = nil,
		speed = 0,
		peak = 0,
		pull = Vector2.zero,
		pourAt = -math.huge,
		flare = 0,
	}
end

local function items(): { string }
	local s = player:GetAttribute("Items")
	return if type(s) == "string" then string.split(s, ",") else {}
end

local function current(g: Game): Wok.Pan
	local real = WokFood.read(g.part)
	local guess = g.guess
	if guess then
		local ahead = not real
			or real.step < guess.step
			or (real.step == guess.step and real.tossed < guess.tossed)
		if ahead and os.clock() < g.till and not (real and real.burnt) then
			return guess
		end
		g.guess = nil
	end
	local carry = player:GetAttribute("Carry") -- the prep plate in the hands says which stir-fry an empty wok is for
	return real
		or Wok.empty(if type(carry) == "string" and C.Wok.Steps[carry] then carry else "BasilSquid")
end

local function try(g: Game, pan: Wok.Pan, action: string, speed: number?)
	g.guess, g.till = pan, os.clock() + W.GuessSeconds
	g.send(action, speed)
end

-- can the sauce be poured: the rack stands beside the stove, or the bottle was fetched
local function sauceHere(g: Game): boolean
	return g.part:GetAttribute("Rack") ~= nil or player:GetAttribute("Bottle") == true
end

local function plateCF(): CFrame
	return workspace.CurrentCamera.CFrame * W.PlateAt
end

-- the pointer on the level of the wok's rim, in the world
local function over(g: Game, screen: Vector2): Vector3
	local ray = workspace.CurrentCamera:ViewportPointToRay(screen.X, screen.Y)
	local y = g.frame.Y + W.CarryHigh
	local t = (y - ray.Origin.Y) / math.min(ray.Direction.Y, -1e-3)
	return ray.Origin + ray.Direction * t
end

function WokGame.down(g: Game, screen: Vector2): string?
	local pan = current(g)
	local want = Wok.next(pan, C.Wok)
	local plate = g.plate
	if not plate then
		return nil
	end
	local kind = nil
	if
		want == "Sauce"
		and sauceHere(g)
		and Pieces.reach(g.sauce:GetBoundingBox().Position, screen) < W.Grab
	then
		if os.clock() - g.pourAt > W.PourTime then
			g.pourAt = os.clock()
			task.delay(W.PourTime / 2, function()
				local after = Wok.add(current(g), "Sauce", C.Wok)
				if after then
					try(g, after, "Sauce")
				end
			end)
		end
		return nil
	end
	local list = items()
	for item in plate.heaps do
		if
			item == want
			and table.find(list, item)
			and Pieces.reach(plateCF() * PrepPlate.middle(item), screen) < W.Grab
		then
			kind = item
		end
	end
	if not kind then -- anywhere on the wok or along its handle
		for _, z in { 0, 0.8, 1.6, 2.4, 3.1 } do
			local at = g.view.frame * Vector3.new(0, W.HandleHigh, z)
			if Pieces.reach(at, screen) < (if z < 1 then W.GrabWok else W.Grab) then
				kind = "pan"
			end
		end
	end
	if kind == "pan" and want == nil then -- done or spoilt: off the stove, once the food has landed
		if g.view.air == nil then
			g.send("Take")
		end
		return nil
	end
	if kind then
		g.press = { kind = kind, start = screen, at = screen, last = screen, lastT = os.clock() }
		g.speed, g.peak = 0, 0
	end
	return nil
end

-- the flick is over: how hard it was decides the toss
local function toss(g: Game)
	local peak = g.peak
	g.peak = 0
	local pan = current(g)
	local after = Wok.toss(pan, peak, C.Wok)
	if after ~= pan and Wok.state(pan, C.Wok) == "cooking" and g.view.air == nil then
		g.flare = 1
		try(g, after, "Toss", peak)
	end
end

function WokGame.move(g: Game, screen: Vector2)
	local press = g.press
	if not press then
		return
	end
	press.at = screen
	if press.kind ~= "pan" then
		return
	end
	local now = os.clock()
	local dt = now - press.lastT
	if dt <= 0 then
		return
	end
	local high = workspace.CurrentCamera.ViewportSize.Y
	local up = (press.last.Y - screen.Y) / high / dt
	press.last, press.lastT = screen, now
	g.speed += (up - g.speed) * math.min(1, dt / W.SmoothSeconds)
	g.peak = math.max(g.peak, g.speed)
	if g.peak >= C.Wok.FlickMin and g.speed < g.peak * W.FlickEnd then
		toss(g)
	elseif g.speed < 0 then
		g.peak = 0 -- brought down again without a flick
	end
end

function WokGame.up(g: Game)
	local press = g.press
	g.press = nil
	if not press then
		return
	end
	if press.kind == "pan" then
		toss(g)
		return
	end
	local at = g.frame:PointToObjectSpace(over(g, press.at))
	if Vector2.new(at.X, at.Z).Magnitude < W.DropReach then
		local after = Wok.add(current(g), press.kind, C.Wok)
		if after then
			try(g, after, press.kind)
		end
	end
end

--- Animate one frame.
function WokGame.step(g: Game, dt: number)
	g.frame = Pieces.frame(g.part, nil, W.Top) -- the kitchen can be rearranged
	local pan = current(g)
	local state = if pan.step > 0 then pan else nil
	WokFood.set(g.view, state)
	local since = g.part:GetAttribute("Since")
	local idle = if type(since) == "number"
			and state
			and not g.guess
		then workspace:GetServerTimeNow() - since
		else 0
	local burn = if pan.burnt then 1 else Wok.burn(idle, C.Wok)
	-- the wok follows the hand: up and tipped back, a little to the side
	local press = g.press
	local want = Vector2.zero
	if press and press.kind == "pan" then
		local d = (press.at - press.start) / workspace.CurrentCamera.ViewportSize.Y
		want = Vector2.new(math.clamp(d.X, -0.15, 0.15), math.clamp(-d.Y, -0.06, 0.3))
	end
	g.pull = g.pull:Lerp(want, math.min(1, dt * 22))
	local cf = g.frame
		* CFrame.new(g.pull.X * W.PullSide, math.max(g.pull.Y, 0) * W.PullUp, g.pull.Y * W.PullBack)
		* CFrame.Angles(0, W.Turn, 0)
		* CFrame.Angles(math.clamp(g.pull.Y, 0, 0.3) * W.PullTilt, 0, 0)
	local away = g.part:GetAttribute("Away") == true
	local here = g.part.CanQuery and not away -- hidden (not unlocked): CanQuery off
	g.view.pan.Parent = if here then workspace.CurrentCamera else nil
	WokFood.step(g.view, cf, burn, dt)
	-- the flame leaps up with each toss; smoke when it starts to burn
	g.flare = math.max(0, g.flare - dt / W.FlareSeconds)
	local anchor = g.fire.Parent :: BasePart
	anchor.CFrame = g.frame * CFrame.new(0, W.FlameDown, 0)
	g.fire.Enabled = here and g.flare > 0
	g.smoke.Enabled = here and burn > 0
	g.smoke.Opacity = 0.1 + burn * 0.4
	-- the bottle tips over the wok and back
	local u = math.clamp((os.clock() - g.pourAt) / W.PourTime, 0, 1)
	local tip = if u < 1 then math.sin(u * math.pi) ^ 0.5 else 0
	local rack = CollectionService:GetTagged("SpiceRack")[1] :: Model?
	local side = g.part:GetAttribute("Rack") :: number?
	local turn = CFrame.Angles(0, math.pi, 0) -- the label to the cook
	local home = if rack then rack:GetPivot() * g.shelf else nil
	if player:GetAttribute("Bottle") == true then
		home = if g.plate
			then g.frame * CFrame.new(W.SauceAt) * turn
			else workspace.CurrentCamera.CFrame * W.SauceHand
	end
	g.sauce.Parent = if g.part.CanQuery and home then workspace.CurrentCamera else nil
	if home then
		local s = if side == 1 and player:GetAttribute("Bottle") ~= true then -1 else 1
		local pour = g.frame
			* CFrame.new(W.SaucePour * Vector3.new(s, 1, 1))
			* CFrame.Angles(0, 0, -W.SauceTip * s)
			* turn
		local out = if side then math.sin(tip * math.pi) * W.SauceOut else 0
		g.sauce:PivotTo(home:Lerp(pour, tip) + g.frame.ZVector * out)
	end
	-- the close-up's own things
	local plate = g.plate
	if plate then
		local next = Wok.next(pan, C.Wok)
		local held = if press and press.kind ~= "pan" then press.kind else nil
		local list = items()
		if g.guess and pan.step > 0 then -- already in the wok, the server has not said so yet
			local i = table.find(list, C.Wok.Steps[pan.dish][pan.step].Add)
			if i then
				table.remove(list, i)
			end
		end
		plate.model.Parent = if #items() > 0 then workspace.CurrentCamera else nil
		PrepPlate.step(
			plate,
			plateCF(),
			list,
			held,
			if press and held then CFrame.new(over(g, press.at)) else nil
		)
		local on: Instance? = g.view.pan
		if next == "Sauce" then
			on = if sauceHere(g) then g.sauce else nil
		elseif next and next ~= "Toss" then
			on = if table.find(list, next) then plate.heaps[next].model else nil
		end
		g.glow.Adornee = if press then nil else on
	end
end

--- Show what to do now (Ui/Guide), in the close-up.
function WokGame.guide(g: Game)
	local pan = current(g)
	local next = Wok.next(pan, C.Wok)
	local handle = g.view.frame * Vector3.new(0, W.HandleHigh, 1.6)
	local middle = g.frame * Vector3.new(0, W.HandleHigh, 0)
	if g.view.air ~= nil or os.clock() - g.pourAt < W.PourTime then
		return
	elseif next == nil then
		Guide.tap(handle)
	elseif next == "Toss" then
		Guide.flick(handle)
	elseif next == "Sauce" then
		if not sauceHere(g) then
			return
		end
		Guide.tap(g.sauce:GetBoundingBox().Position)
	elseif g.press and g.press.kind == next then
		Guide.tap(middle)
	elseif table.find(items(), next) then
		Guide.drag(plateCF() * PrepPlate.middle(next), middle)
	end
end

--- The close-up opens or closes.
function WokGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
	if on and not g.plate then
		local carry = player:GetAttribute("Carry")
		g.plate = PrepPlate.new(nil, nil, if type(carry) == "string" then carry else nil)
	elseif not on and g.plate then
		PrepPlate.destroy(g.plate)
		g.plate, g.press = nil, nil
	end
end

function WokGame.destroy(g: Game)
	WokGame.focus(g, false)
	WokFood.destroy(g.view)
	g.sauce:Destroy()
	g.glow:Destroy()
	local anchor = g.fire.Parent
	if anchor then
		anchor:Destroy()
	end
end

return WokGame
