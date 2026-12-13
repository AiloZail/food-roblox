--!strict
-- DecorService - the scenery: approved stud models that are only there to be looked at (Config.Decor), placed on
-- the ground after WorldService has built the land, the beach terrain and the pier. Cosmetic only: a missing
-- model is skipped with a warning. Each is tagged "Animated" so PropController plays its Idle on every client.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local D = require(ReplicatedStorage.Shared.Config.Decor)
local World = require(script.Parent.Parent.Lib.World)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local DecorService = Knit.CreateService({ Name = "DecorService" })

-- the model's lowest point onto the first thing straight below (x, z), or its pivot to opts.y
local function settle(
	m: Model,
	x: number,
	z: number,
	opts: { [string]: any },
	params: RaycastParams
)
	if opts.y then
		local p = m:GetPivot()
		m:PivotTo(p + Vector3.new(0, opts.y - p.Y, 0))
		return
	end
	local hit =
		workspace:Raycast(Vector3.new(x, D.RayTop, z), Vector3.new(0, -D.RayLength, 0), params)
	local ground = if hit then hit.Position.Y else 0
	local box, size = m:GetBoundingBox()
	m:PivotTo(m:GetPivot() + Vector3.new(0, ground + (opts.dy or 0) - (box.Y - size.Y / 2), 0))
end

function DecorService:KnitStart()
	task.spawn(function()
		local root = Instance.new("Folder")
		root.Name = "Decor"
		root.Parent = World.root()
		-- the ground ray sees terrain, the land, the pier and tables; never other decor or the invisible walls
		local skip: { Instance } = {}
		for _, p in World.root():GetDescendants() do
			if p:IsA("BasePart") and p.Transparency >= 1 and not p.Name:find("^Collide") then
				table.insert(skip, p)
			end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.IgnoreWater = true
		params.FilterDescendantsInstances = skip
		for i, item in D.Items do
			local kind, x, z = item[1] :: string, item[2] :: number, item[3] :: number
			local yaw = (item[4] or 0) :: number
			local opts = (item[5] or {}) :: { [string]: any }
			local data = Models:FindFirstChild(kind .. "Data")
			if data then
				local ok, err = pcall(function()
					local cf = CFrame.new(x, 0, z) * CFrame.Angles(0, math.rad(yaw), 0)
					local m = ModelBuild(require(data :: ModuleScript) :: any, cf, kind) :: Model
					settle(m, x, z, opts, params)
					m:SetAttribute("Kind", kind)
					CollectionService:AddTag(m, "Animated")
					m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
					m.Parent = root
					if not opts.base then
						table.insert(skip, m)
						params.FilterDescendantsInstances = skip
					end
				end)
				if not ok then
					warn(`[Decor] {kind} failed: {err}`)
				end
			else
				warn(`[Decor] no model data for {kind}`)
			end
			if i % D.PerYield == 0 then
				task.wait()
			end
		end
		print(`[Decor] placed {#root:GetChildren()} models`)
	end)
end

return DecorService
