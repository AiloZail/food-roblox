--!strict
-- Washing up, one plate at a time (design/refs/kitchen/wash-ABC.webp row A): round and round with the sponge, foam grows
-- where it went and takes away what is left of the dish; all foamed, it rinses off and the clean plate glints.
-- Display only: the server turns a dirty plate into a clean one (KitchenService:_washed).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local BoardGame = require(script.Parent.BoardGame)
local Guide = require(script.Parent.Guide)
local Pieces = require(script.Parent.Pieces)

local W = KitchenLook.Wash

type Spot = { at: Vector2, part: BasePart, size: number, grown: number, on: boolean }

export type Game = {
	part: BasePart, -- the sink; its "Dirty" lists the plates waiting, the last one is next
	frame: CFrame, -- the counter top, the basin in its middle, z toward the cook
	list: string?, -- "Dirty" when this plate came up
	plate: Model,
	mess: { { b: BasePart, at: Vector2 } }, -- what the dish left
	sponge: Model,
	foam: { Spot },
	glints: { BasePart },
	glow: Highlight,
	send: (action: string) -> (),
	at: Vector2?, -- the pointer on the plate, while pressed
	clean: number?, -- seconds since the last spot was foamed
	sent: boolean,
}

local WashGame = {}

local PLATE = W.PlateAt * CFrame.new(0, W.Plate, 0) -- its top

local function bit(size: Vector3, color: Color3, material: Enum.Material): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CastShadow = false
	p.Size, p.Color, p.Material = size, color, material
	p.Transparency = 1
	p.Parent = workspace.CurrentCamera
	return p
end

-- the next plate off the pile
local function fresh(g: Game)
	g.plate:Destroy()
	g.list = g.part:GetAttribute("Dirty") :: string?
	g.mess, g.clean, g.sent = {}, nil, false
	for _, s in g.foam do
		s.on, s.grown = false, 0
	end
	local names = string.split(g.list or "", ",")
	local name = Icons.DishModel[names[#names]]
	g.plate = if name then Pieces.piece(name, "plate") else Instance.new("Model")
	g.plate:PivotTo(g.frame * W.PlateAt)
	if name then
		local mess = Pieces.piece(name, "mess")
		mess:PivotTo(g.frame * W.PlateAt)
		mess.Parent = g.plate
		for _, b in mess:GetChildren() do
			if b:IsA("BasePart") and b ~= mess.PrimaryPart then
				local p = (g.frame * PLATE):PointToObjectSpace(b.Position)
				table.insert(g.mess, { b = b, at = Vector2.new(p.X, p.Z) })
			end
		end
	end
end

function WashGame.new(part: BasePart, toward: Vector3?, send: (action: string) -> ()): Game
	local g: Game = {
		part = part,
		frame = Pieces.frame(part, toward, 0),
		list = nil,
		plate = Instance.new("Model"),
		mess = {},
		sponge = Pieces.prop("Sponge"),
		foam = {},
		glints = {},
		glow = Pieces.glow(),
		send = send,
		at = nil,
		clean = nil,
		sent = false,
	}
	for ring, n in W.Spots do
		for i = 1, n do
			local a = math.pi * 2 * i / n
			local size = W.Foam[1] + math.random() * (W.Foam[2] - W.Foam[1])
			local color = W.FoamColors[math.random(#W.FoamColors)]
			local p = bit(Vector3.one, color, Enum.Material.SmoothPlastic)
			p.Shape = Enum.PartType.Ball
			table.insert(g.foam, {
				at = Vector2.new(math.cos(a), math.sin(a)) * W.Rings[ring],
				part = p,
				size = size,
				grown = 0,
				on = false,
			})
		end
	end
	for _ in W.Glint.At do -- two crossed strips each, a four-pointed star
		for _ = 1, 2 do
			table.insert(g.glints, bit(Vector3.one, Color3.new(1, 1, 1), Enum.Material.Neon))
		end
	end
	g.sponge:ScaleTo(W.SpongeScale)
	fresh(g)
	return g
end

local function onPlate(g: Game, screen: Vector2): Vector2?
	local p = BoardGame.point(g.frame * PLATE, screen, 0)
	return if p and p.Magnitude < W.Reach then p else nil
end

-- foam everything the sponge passes from `a` to `b`
local function rub(g: Game, a: Vector2, b: Vector2)
	local steps = math.ceil((b - a).Magnitude / (W.Sponge / 2)) + 1
	for i = 1, steps do
		local p = a:Lerp(b, i / steps)
		for _, s in g.foam do
			s.on = s.on or (s.at - p).Magnitude < W.Sponge
		end
	end
end

function WashGame.down(g: Game, screen: Vector2): string?
	g.at = onPlate(g, screen)
	return nil
end

function WashGame.move(g: Game, screen: Vector2)
	local p = g.at and onPlate(g, screen)
	if p then
		if not g.clean then
			rub(g, g.at :: Vector2, p)
		end
		g.at = p
	end
end

function WashGame.up(g: Game)
	g.at = nil
end

function WashGame.step(g: Game, dt: number)
	local top = g.frame * PLATE
	if g.sent and g.part:GetAttribute("Dirty") ~= g.list then -- the server took it; more wait
		fresh(g)
	end
	local lit, rinse = 0, 0
	if g.clean then
		g.clean += dt
		rinse = math.min(1, g.clean :: number / W.RinseSeconds)
	end
	for _, s in g.foam do
		lit += if s.on then 1 else 0
		s.grown = math.clamp(s.grown + (if s.on then dt else -dt) / W.GrowSeconds, 0, 1)
		local size = s.size * s.grown * (1 - rinse)
		s.part.Transparency = if size > 0.01 then 0 else 1
		s.part.Size = Vector3.one * math.max(size, 0.05)
		s.part.CFrame = top * CFrame.new(s.at.X, size * 0.25, s.at.Y)
	end
	for _, m in g.mess do -- gone once the foam nearest to it is out
		local best, near = math.huge, nil :: Spot?
		for _, s in g.foam do
			local d = (s.at - m.at).Magnitude
			if d < best then
				best, near = d, s
			end
		end
		local gone = g.clean ~= nil or (near ~= nil and near.grown >= 1)
		m.b.Transparency = if gone then 1 else 0
	end
	if not g.clean and lit >= #g.foam * W.Done then
		g.clean = 0
	end

	local rest = W.SpongeAt
	local at = g.at
	local to = if at then Vector3.new(at.X, 0.08, at.Y) else rest
	g.sponge:PivotTo(top * CFrame.new(to) * CFrame.Angles(0, 0.5, 0))

	local glint = if g.clean
		then math.clamp(((g.clean :: number) - W.RinseSeconds) / W.ShowSeconds, 0, 1)
		else 0
	local shine = math.sin(glint * math.pi) * W.Glint.Size
	for i, p in g.glints do
		local spot = W.Glint.At[(i + 1) // 2]
		p.Transparency = if shine > 0.02 then 0 else 1
		p.Size = Vector3.new(math.max(shine, 0.05), 0.03, math.max(shine, 0.05) * 0.18)
		p.CFrame = top
			* CFrame.new(spot.X, 0.06, spot.Y)
			* CFrame.Angles(0, (i % 2) * math.pi / 2 + glint, 0)
	end
	if glint >= 1 and not g.sent then
		g.sent = true
		g.send("Take")
	end
	g.glow.Adornee = if g.at or g.clean then nil else g.sponge
end

--- Show what to do now (Ui/Guide), in the close-up.
function WashGame.guide(g: Game)
	if not g.clean then
		local top, c = g.frame * PLATE, W.Circle
		Guide.round(function(turn: number): Vector3
			local a = turn * math.pi * 2
			return top * Vector3.new(math.cos(a) * c.R, 0, math.sin(a) * c.R)
		end, c.Seconds)
	end
end

function WashGame.focus(g: Game, on: boolean)
	g.glow.Enabled = on
end

function WashGame.destroy(g: Game)
	g.plate:Destroy()
	g.sponge:Destroy()
	g.glow:Destroy()
	for _, s in g.foam do
		s.part:Destroy()
	end
	for _, p in g.glints do
		p:Destroy()
	end
end

return WashGame
