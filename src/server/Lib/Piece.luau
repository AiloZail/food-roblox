--!strict
-- Still pieces of the stud models: a whole one, or one bone of it ("TomYumBits/can"), anchored and click-through.

local Models = game:GetService("ReplicatedStorage").Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local Icons = require(game:GetService("ReplicatedStorage").Shared.Config.Icons)

local Piece = {}

local built: { [string]: Model } = {}

-- one thing, standing on its pivot: a whole model, or one bone of it ("TomYumBits/can")
local function thing(name: string): Model
	if not built[name] then
		local kind, bone = string.match(Icons.built(name), "^([^/]+)/?(.*)$")
		local whole = ModelBuild(
			require(Models:FindFirstChild(kind .. "Data") :: ModuleScript),
			CFrame.identity,
			name
		) :: Model
		local m = Instance.new("Model")
		m.Name = name
		m:SetAttribute("Piece", true) -- ModelBuild already solved z-fighting inside it (Shop's unfight skips piece-to-piece pairs)
		local from = if bone ~= "" then whole:FindFirstChild("B_" .. bone) :: BasePart else nil
		for _, p in whole:GetChildren() do
			local w = p:FindFirstChildOfClass("Weld")
			if p:IsA("BasePart") and w and (not from or w.Part0 == from) then
				w:Destroy()
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
				p.Parent = m
			end
		end
		m.WorldPivot = if from then from.CFrame else CFrame.identity
		whole:Destroy()
		built[name] = m
	end
	return built[name]:Clone()
end

--- A copy of `name` standing on its pivot at `cf`.
function Piece.put(name: string, cf: CFrame, parent: Instance, scale: number?): Model
	local m = thing(name)
	if scale then
		m:ScaleTo(scale)
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

return Piece
