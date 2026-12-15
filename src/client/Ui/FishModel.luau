--!strict
-- The salt-crusted fish (models/saltsnapper.py) lying on its side: raw on the board (Ui/FishGame salts it) or packed, on
-- the grill and in the hand. Its pivot is the body's middle: side 1 (its P flank) faces down (-Y) when the model is
-- upright, the head points +X, the belly +Z, so a fish with side 2 on the grate is the same model rolled half a turn,
-- like Ui/SkewerModel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Look = require(ReplicatedStorage.Shared.Config.KitchenLook).Fish
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local FishModel = {}

-- one box of salt on a flank, in the pivot's frame
export type Salt = { part: BasePart, at: Vector3, half: Vector3, shown: boolean }

-- the model stands upright with its head toward -Z: the lying frame, seen from its root
local LAY = CFrame.fromMatrix(Look.Middle, -Vector3.zAxis, Vector3.xAxis, -Vector3.yAxis)
local SIDE = { P = 1, N = 2 }
local template: Model? = nil

-- built once (about 750 boxes, 0.3 s), then cloned
local function build(): Model
	local m = ModelBuild(require(Models.SaltSnapperData), CFrame.new(), "SaltFish") :: Model
	local root = m.PrimaryPart :: BasePart
	root.PivotOffset = LAY
	for _, b in m:GetChildren() do
		if b:IsA("BasePart") then
			b.CastShadow = false
			local w = b:FindFirstChildOfClass("Weld")
			local bone = w and w.Part0
			if bone then
				b:SetAttribute("Bone", string.sub(bone.Name, 3)) -- "B_crustP" -> "crustP"
			end
			local side = SIDE[string.sub(b.Name, -1)]
			if side and bone and bone.Name ~= "B_herb" then
				b:SetAttribute("Side", side)
				b:SetAttribute("Raw", b.Color)
			end
		end
	end
	return m
end

local function clone(): Model
	if not template then
		template = build()
	end
	return (template :: Model):Clone()
end

--- The fish packed in salt on both sides, herbs in its belly. Not parented.
function FishModel.new(): Model
	local m = clone()
	for _, b in m:GetChildren() do
		if string.match(b:GetAttribute("Bone") or "", "^grain") then
			b:Destroy() -- loose grains only lie on a flank that is still bare
		end
	end
	return m
end

--- The bare fish for the board, and the hidden parts salting shows: the salt and the loose grains of each side (1, 2),
--- the herbs. Not parented.
function FishModel.raw(): (Model, { { Salt } }, { { BasePart } }, { BasePart })
	local m = clone()
	local frame = m:GetPivot()
	local salt: { { Salt } }, grains: { { BasePart } }, herbs: { BasePart } =
		{ {}, {} }, { {}, {} }, {}
	for _, b in m:GetChildren() do
		local bone = b:GetAttribute("Bone")
		if not (b:IsA("BasePart") and bone and bone ~= "body") then
			continue
		end
		b.Transparency = 1
		if bone == "herb" then
			table.insert(herbs, b)
			continue
		end
		local side = b:GetAttribute("Side") :: number
		if string.match(bone, "^grain") then
			table.insert(grains[side], b)
		else
			local r = frame:ToObjectSpace(b.CFrame)
			local s = b.Size / 2
			local half = r.XVector:Abs() * s.X + r.YVector:Abs() * s.Y + r.ZVector:Abs() * s.Z
			table.insert(salt[side], { part = b, at = r.Position, half = half, shown = false })
		end
	end
	return m, salt, grains, herbs
end

local function stage(code: string, i: number, raw: Color3): Color3
	local hex = Look.Cook[i] and Look.Cook[i][code]
	return if hex then Color3.fromHex(hex) else raw
end

--- Colour each side by its doneness (Core.Grill): damp salt -> chalky -> charred spots (cooked) -> black.
function FishModel.paint(m: Model, sides: { number })
	for _, b in m:GetChildren() do
		local side = b:GetAttribute("Side")
		if side and b:IsA("BasePart") then
			-- 0 raw, 1 half, 2 cooked, 3 burnt
			local t = Grill.look(sides[side :: number], GameConfig.GrillFish)
			t = if t <= 1 then t * 2 else t + 1
			local i = math.min(math.floor(t), 2)
			local raw, code = b:GetAttribute("Raw") :: Color3, string.sub(b.Name, 1, -2)
			b.Color = stage(code, i, raw):Lerp(stage(code, i + 1, raw), t - i)
		end
	end
end

return FishModel
