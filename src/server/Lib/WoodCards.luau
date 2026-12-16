--!strict
-- The walkout tokens on the wall (GDD 7): one wooden face per guest the shop can lose. Looks in Config/CardLook.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.CardLook)
local Piece = require(script.Parent.Piece)
local World = require(script.Parent.World)

local WoodCards = {}

local function piece(model: Instance, size: Vector3, cf: CFrame, color: Color3): Part
	local p = World.part("Wood", Vector3.zero, size, color, model)
	p.CFrame = cf
	p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
	return p
end

local function picture(model: Model, name: string, size: number, cf: CFrame): Decal
	local p = piece(model, Vector3.new(size, size, 0.02), cf, Look.Wood)
	p.Transparency, p.CastShadow = 1, false
	local d = Instance.new("Decal")
	d.Texture = `{Icons.Base}{name}.png`
	d.Face = Enum.NormalId.Front
	d.Parent = p
	return d
end

--- The walkout boards; returns what sets how many guests have left for good.
function WoodCards.walkouts(): (number) -> ()
	local T = Look.Tokens
	local model = Instance.new("Model")
	model.Name = "WalkoutBoard"
	local tokens: { { index: number, disc: BasePart, face: Decal } } = {}
	local most = C.Lose.Walkouts
	for _, side in T.At do
		local at = CFrame.new(side[1]) * CFrame.Angles(0, if side[2] < 0 then 0 else math.pi, 0)
		Piece.put("WoodCard/board", at, model)
		for i = 1, most do
			local to = at * CFrame.new(((most + 1) / 2 - i) * T.Step, T.Drop, -T.Out)
			local disc = piece(
				model,
				Vector3.new(0.16, T.Size, T.Size),
				to * CFrame.Angles(0, math.pi / 2, 0),
				T.Wood
			)
			disc.Shape = Enum.PartType.Cylinder
			local face = picture(model, "face_happy", T.Size * 0.8, to * CFrame.new(0, 0, -0.1))
			table.insert(tokens, { index = i, disc = disc, face = face })
		end
	end
	model.Parent = World.root()
	return function(left: number)
		for _, t in tokens do
			local gone = t.index > most - left -- the last ones turn first, as in the approved picture
			t.disc.Color = if gone then T.Angry else T.Wood
			t.face.Texture = `{Icons.Base}{if gone then "face_angry" else "face_happy"}.png`
		end
	end
end

return WoodCards
