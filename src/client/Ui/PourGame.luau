--!strict
-- Plating the stir-fry (kitchen-steps ผัดกะเพราหมึก ✅): the wok stands beside the empty plate; drag it over the plate and
-- hold it there: it tips and the food slides out. Let go and it stops. When the wok is empty the plate is in the hands.
-- Display only: the server turns the wok into a plate (KitchenService:_pour).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)
local WokFood = require(script.Parent.WokFood)

local R = KitchenLook.Basil.Pour

export type Game = {
	frame: CFrame, -- the counter top, the plate in its middle, z toward the cook
	view: WokFood.View,
	glow: Highlight,
	send: (action: string) -> (),
	at: Vector2,
	lift: number,
	tilt: number, -- 0..1
	grab: Vector2?, -- dragging: from the pointer to the wok
	flow: number, -- 0..1 of the food out of the wok
	falling: { { m: Model, from: CFrame, to: CFrame, t: number } },
	sent: boolean,
}

local PourGame = {}

function PourGame.new(part: BasePart, toward: Vector3?, send: (action: string) -> ()): Game
	local g: Game = {
		frame = Pieces.frame(part, toward, 0),
		view = WokFood.new(),
		glow = Pieces.glow(),
		send = send,
		at = R.Rest,
		lift = 0,
		tilt = 0,
		grab = nil,
		flow = 0,
		falling = {},
		sent = false,
	}
	g.view.poured = {}
	WokFood.set(g.view, WokFood.read(Players.LocalPlayer))
	g.view.air = nil
	return g
end

function PourGame.down(g: Game, screen: Vector2): string?
	local p = BoardGame.point(g.frame, screen, R.High)
	for _, z in { 0, 0.8, 1.6, 2.4, 3.1 } do -- the wok or its handle
		local at = g.view.frame * Vector3.new(0, KitchenLook.Basil.Wok.HandleHigh, z)
		if p and Pieces.reach(at, screen) < (if z < 1 then R.GrabWok else R.Grab) then
			g.grab = g.at - p
			return nil
		end
	end
	return nil
end

function PourGame.move(g: Game, screen: Vector2)
	local p = g.grab and BoardGame.point(g.frame, screen, R.High)
	if g.grab and p then
		local to = p + g.grab
		g.at = Vector2.new(math.clamp(to.X, R.MinX, R.Rest.X + 0.5), math.clamp(to.Y, -1, 1))
	end
end

function PourGame.up(g: Game)
	g.grab = nil
end

function PourGame.step(g: Game, dt: number)
	if not g.grab then
		g.at = g.at:Lerp(R.Rest, math.min(1, dt * 8))
	end
	local over = g.grab ~= nil and g.at.X < R.PourX
	g.lift += ((if g.grab then R.High else 0) - g.lift) * math.min(1, dt * 12)
	g.tilt += ((if over then 1 else 0) - g.tilt) * math.min(1, dt * 9)
	if over and g.tilt > 0.6 then
		g.flow = math.min(1, g.flow + dt / R.Seconds)
	end
	local cf = g.frame
		* CFrame.new(g.at.X, g.lift + R.Floor, g.at.Y)
		* CFrame.Angles(0, 0, g.tilt * R.Tip)
	WokFood.step(g.view, cf, 0, dt)
	-- piece after piece from the wok to its place on the plate
	local poured = g.view.poured :: { [Model]: boolean }
	local here = {}
	for _, b in g.view.bits do
		if not b.gone then
			table.insert(here, b)
		end
	end
	for i, b in here do
		if i <= g.flow * #here + 1e-6 and not poured[b.m] then
			poured[b.m] = true
			local home = b.home * R.Squeeze
			table.insert(g.falling, {
				m = b.m,
				from = b.m:GetPivot(),
				to = g.frame
					* CFrame.new(home.X, R.PlateHigh + b.home.Y + (i % 3) * 0.05, home.Z)
					* CFrame.Angles(0, i, 0),
				t = 0,
			})
		end
	end
	local landed = true
	for _, f in g.falling do
		f.t = math.min(1, f.t + dt / R.FallSeconds)
		landed = landed and f.t >= 1
		local at = f.from:Lerp(f.to, f.t)
		f.m:PivotTo(at + Vector3.yAxis * math.sin(f.t * math.pi) * R.Arc)
	end
	if g.flow >= 1 and landed and not g.sent then
		g.sent = true
		task.delay(R.ShowSeconds, g.send, "Take")
	end
	g.glow.Adornee = if g.grab or g.flow >= 1 then nil else g.view.pan
end

--- Show what to do now (Ui/Guide), in the close-up.
function PourGame.guide(g: Game)
	local plate = g.frame * Vector3.new(0, R.PlateHigh, 0)
	if g.flow >= 1 then
		return
	elseif g.grab then
		Guide.tap(plate)
	else
		Guide.drag(g.view.frame.Position, plate)
	end
end

function PourGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function PourGame.destroy(g: Game)
	WokFood.destroy(g.view)
	g.glow:Destroy()
end

return PourGame
