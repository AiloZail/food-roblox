--!strict
-- PropController - plays the idle clip of every model the server tags "Animated" (attribute Kind = <Kind>Data /
-- <Kind>Clips in Shared.Models, optional Clip; default "Idle"). Motor6D.Transform does not replicate, so each client
-- animates its own copy. Cosmetic only: a model that fails to load is skipped with a warning.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Models = ReplicatedStorage.Shared.Models
local ModelAnimator = require(Models.ModelAnimator) :: any

local PropController = Knit.CreateController({ Name = "PropController" })

local running: { [Model]: any } = {}

local function add(inst: Instance)
	if not inst:IsA("Model") or running[inst] then
		return
	end
	local kind = inst:GetAttribute("Kind")
	local d = typeof(kind) == "string" and Models:FindFirstChild(kind .. "Data")
	local c = typeof(kind) == "string" and Models:FindFirstChild(kind .. "Clips")
	if not d or not c then
		warn(`[Props] no model data for {kind}`)
		return
	end
	local ok, err = pcall(function()
		local anim = ModelAnimator.new(inst, require(d :: ModuleScript), require(c :: ModuleScript))
		local clip = inst:GetAttribute("Clip")
		anim:Play(if typeof(clip) == "string" then clip else "Idle", true, 0)
		running[inst] = anim
	end)
	if not ok then
		warn(`[Props] {kind} failed: {err}`)
	end
end

function PropController:KnitStart()
	CollectionService:GetInstanceAddedSignal("Animated"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Animated"):Connect(function(m)
		running[m :: Model] = nil
	end)
	for _, m in CollectionService:GetTagged("Animated") do
		add(m)
	end
	RunService.Heartbeat:Connect(function(dt)
		for m, anim in running do
			if m.Parent then
				anim:Step(dt)
			end
		end
	end)
end

return PropController
