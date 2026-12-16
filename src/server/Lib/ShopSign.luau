--!strict
-- The wooden sign in front of the shop, bare until the players paint it, and the paint box that starts the drawing.
-- The picture is drawn by each client (SignController); looks in Config.SignLook.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local K = require(ReplicatedStorage.Shared.Config.SignLook)
local Shop = require(ReplicatedStorage.Shared.Config.ShopLook)
local World = require(script.Parent.World)

local V, N = Vector3.new, CFrame.new

local ShopSign = {}

--- Builds it in one of the `Places`; returns the board (its front, -Z, is the picture) and the paint box.
function ShopSign.build(style: string, parent: Instance): (BasePart, BasePart)
	local place = K.Places[style]
	local model = Instance.new("Model")
	model.Name = "ShopSign"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local w, h, t, e = K.Board[1], K.Board[2], K.Thick, K.Edge
	local at = N(World.v(place.At)) * CFrame.Angles(0, math.pi, 0) -- the front to the beach
	local function part(
		name: string,
		cf: CFrame,
		size: Vector3,
		color: Color3,
		round: boolean?
	): Part
		local p = World.part(name, Vector3.zero, size, color, model)
		p.CFrame = cf
		p.Material = Enum.Material.SmoothPlastic
		p.CanTouch = false
		if round then
			p.Shape = Enum.PartType.Cylinder
		end
		return p
	end
	local board = part("SignBoard", at, V(w, h, t), K.Bare)
	CollectionService:AddTag(board, "ShopSign")
	for _, s in { -1, 1 } do
		part("Frame", at * N(0, s * (h + e) / 2, 0), V(w + e * 2, e, t + 0.3), Shop.Post)
		part("Frame", at * N(s * (w + e) / 2, 0, 0), V(e, h, t + 0.3), Shop.Post)
	end
	part("Back", at * N(0, 0, t / 2 + 0.05), V(w, h, 0.1), Shop.Planks[1])
	local top = h / 2 + e
	if style == "Stand" then
		local feet = place.At[2] - h / 2 - e
		for _, s in { -1, 1 } do
			local x = s * (w / 2 + e + 0.4)
			part(
				"Post",
				at * N(x, (top + 1.4 - h / 2 - e - feet) / 2, 0),
				V(0.8, top + 1.4 + h / 2 + e + feet, 0.8),
				Shop.Post
			)
		end
		for _, s in { -1, 1 } do -- a little tiled roof over it
			part(
				"Roof",
				at * N(0, top + 1.5, s * 0.95) * CFrame.Angles(math.rad(s * 24), 0, 0),
				V(w + 4, 0.4, 2.2),
				Shop.Tiles[2]
			)
		end
		part("Ridge", at * N(0, top + 2, 0), V(w + 4.4, 0.5, 0.7), Shop.Cap)
	elseif style == "Hang" then
		for _, s in { -1, 1 } do -- back to the beam under the eave
			part("Arm", at * N(s * w * 0.36, 0, 2.6), V(0.4, 0.4, 5), Shop.Trim)
		end
	else
		for _, s in { -1, 1 } do
			part("Leg", at * N(s * w * 0.36, -h / 2 - e - 0.8, 0.3), V(0.5, 3, 0.5), Shop.Trim)
			part(
				"Leg",
				at * N(s * w * 0.36, -0.6, 2) * CFrame.Angles(math.rad(-40), 0, 0),
				V(0.4, 6, 0.4),
				Shop.Trim
			)
		end
	end
	for _, s in { -1, 1 } do -- a lamp over each half
		local x = s * w / 4
		part("LampArm", at * N(x, top + 0.2, -0.9), V(0.15, 0.15, 1.8), Shop.Trim)
		local shade = part(
			"Lamp",
			at * N(x, top + 0.1, -1.8) * CFrame.Angles(0, 0, math.pi / 2),
			V(0.5, 1, 1),
			Shop.Rattan[1],
			true
		)
		local l = Instance.new("PointLight")
		l.Range, l.Brightness, l.Shadows = K.Lamp.Range, K.Lamp.Brightness, false
		l.Color = Shop.Glow
		l.Parent = shade
	end

	-- the paint box on the sand: a crate of pots
	local foot = N(World.v(place.Box))
	local crate = part("Crate", foot * N(0, 0.8, 0), V(3.2, 1.6, 2.2), Shop.Planks[3])
	for i = 1, 6 do
		local spot = foot * N(((i - 1) % 3 - 1) * 1, 1.85, (i - 1) // 3 * 1 - 0.5)
		local up = CFrame.Angles(0, 0, math.pi / 2)
		part("Pot", spot * up, V(0.5, 0.8, 0.8), Shop.Stone, true)
		part("Paint", spot * N(0, 0.26, 0) * up, V(0.06, 0.66, 0.66), K.Paints[i + 2], true)
	end
	local box = part("PaintBox", foot * N(0, 1.3, 0), V(3.4, 2.6, 2.4), crate.Color)
	box.Transparency, box.CanCollide = 1, false
	model.Parent = parent
	return board, box
end

return ShopSign
