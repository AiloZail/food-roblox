--!strict
-- Scooping steamed rice (kitchen-steps ข้าวสวย ✅ a plate of its own): hold on the cooker and the rice heaps up on the
-- paddle; let go while it glows green and it goes onto the plate. Too little falls back in the pot, too much tumbles
-- off: try again. Display only: the server takes the rice out of stock (KitchenService:_riceTake).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local R = KitchenLook.Rice

export type Game = {
	frame: CFrame, -- the counter top, the cooker in its middle, z toward the cook
	plate: Model,
	heap: Model, -- the rice on the plate
	paddle: Model,
	scoop: Model, -- the rice on the paddle
	lid: Motor6D?,
	shut: CFrame, -- the lid's joint, closed
	open: number,
	glow: Highlight,
	send: (action: string) -> (),
	mode: string, -- rest | scoop | serve | done
	amount: number, -- rice on the paddle, 1 = a plateful
	at: Vector3, -- the paddle
	t: number,
}

local RiceGame = {}

function RiceGame.new(part: BasePart, toward: Vector3?, send: (action: string) -> ()): Game
	local drawn = part:FindFirstChild("Drawn") :: ObjectValue?
	local lid = drawn and drawn.Value and drawn.Value:FindFirstChild("lid", true)
	local joint = if lid and lid:IsA("Motor6D") then lid else nil
	local paddle = Pieces.prop("RicePaddle")
	Pieces.strip(paddle, "scoop")
	return {
		frame = Pieces.frame(part, toward, 0),
		plate = Pieces.piece("RicePlate", "plate"),
		heap = Pieces.piece("RicePlate", "rice"),
		paddle = paddle,
		scoop = Pieces.piece("RicePaddle", "scoop"),
		lid = joint,
		shut = if joint then CFrame.new(joint.C0.Position) else CFrame.identity,
		open = 0,
		glow = Pieces.glow(),
		send = send,
		mode = "rest",
		amount = 0,
		at = R.PaddleRest,
		t = 0,
	}
end

function RiceGame.down(g: Game, screen: Vector2): string?
	if g.mode == "rest" and Pieces.reach(g.frame * R.Pot, screen) < R.Grab then
		g.mode, g.amount = "scoop", 0
	end
	return nil
end

function RiceGame.move(_g: Game, _screen: Vector2) end

local function good(g: Game): boolean
	return g.amount >= R.Good[1] and g.amount <= R.Good[2]
end

function RiceGame.up(g: Game)
	if g.mode ~= "scoop" then
		return
	end
	if good(g) then
		g.mode, g.t = "serve", 0
	else
		g.mode, g.amount = "rest", 0
	end
end

function RiceGame.step(g: Game, dt: number)
	g.t += dt
	g.open += (1 - g.open) * math.min(1, dt * 8)
	if g.lid then
		g.lid.C0 = g.shut * CFrame.Angles(R.LidOpen * g.open, 0, 0)
	end
	local to = R.PaddleRest
	if g.mode == "scoop" then
		g.amount += dt / R.Seconds
		to = R.Pot + Vector3.yAxis * math.sin(g.t * 9) * R.Dig
		if g.amount > R.Over then -- too high: it tumbles off
			for _ = 1, R.Spill do
				local m = g.scoop:Clone()
				m.Parent = workspace.CurrentCamera
				m:ScaleTo(0.3)
				Pieces.fling(m, Vector3.new(math.random(-3, 3), 6, math.random(-3, 3)))
			end
			g.mode, g.amount = "rest", 0
		end
	elseif g.mode == "serve" then
		to = R.PlateAt + Vector3.yAxis * R.ServeHigh
		if g.t > R.ServeSeconds then
			g.mode, g.t = "done", 0
			g.amount = 0
			task.delay(R.ShowSeconds, g.send, "Take")
		end
	end
	g.at = g.at:Lerp(to, math.min(1, dt * 14))
	local tilt = if g.mode == "serve"
		then R.ServeTilt * math.clamp(g.t / R.ServeSeconds * 2 - 1, 0, 1)
		else 0
	local cf = g.frame * CFrame.new(g.at) * CFrame.Angles(R.PaddleTilt, 0, tilt)
	g.paddle:PivotTo(cf)
	g.scoop.Parent = if g.amount > 0.1 then workspace.CurrentCamera else nil
	if g.scoop.Parent then
		g.scoop:ScaleTo(math.floor((0.35 + 0.75 * g.amount) * 20) / 20)
		g.scoop:PivotTo(cf * CFrame.new(0, 0.06, 0))
	end
	g.plate:PivotTo(g.frame * CFrame.new(R.PlateAt))
	g.heap.Parent = if g.mode == "done" then workspace.CurrentCamera else nil
	g.heap:PivotTo(g.frame * CFrame.new(R.PlateAt + Vector3.yAxis * 0.15))
	-- green while letting go is right
	local ready = g.mode == "scoop" and good(g)
	local color = if ready then KitchenLook.Board.Good else Icons.Glow.Color
	g.glow.FillColor, g.glow.OutlineColor = color, color
	g.glow.FillTransparency = if ready then 0.6 else Icons.Glow.Fill
	g.glow.Adornee = if g.mode == "rest"
		then g.paddle
		elseif g.mode == "scoop" and ready then g.scoop
		else nil
end

--- Show what to do now (Ui/Guide), in the close-up: the ring closes while the paddle fills, green = let go.
function RiceGame.guide(g: Game)
	local pot = g.frame * R.Pot
	if g.mode == "rest" then
		Guide.tap(pot)
	elseif g.mode == "scoop" then
		Guide.beat(pot, math.max(1 - g.amount / R.Good[1], 0), good(g), g.amount > R.Good[2])
	end
end

function RiceGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function RiceGame.destroy(g: Game)
	if g.lid then
		g.lid.C0 = g.shut
	end
	for _, m in { g.plate, g.heap, g.paddle, g.scoop, g.glow } :: { Instance } do
		m:Destroy()
	end
end

return RiceGame
