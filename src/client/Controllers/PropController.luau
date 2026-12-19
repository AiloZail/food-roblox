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
local onceToken: { [Model]: {} } = {}

local function loopOf(m: Model): string
	local clip = m:GetAttribute("Clip")
	return if typeof(clip) == "string" then clip else "Idle"
end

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
		local loop = loopOf(inst)
		if anim.Clips[loop] then -- a prop with no loop (the counter bell) just rests until PlayOnce
			anim:Play(loop, true, 0)
		end
		running[inst] = anim
		inst:GetAttributeChangedSignal("Clip")
			:Connect(function() -- the server switches the loop (the dip counter)
				local now = loopOf(inst)
				if running[inst] == anim and anim.Clips[now] then
					anim:Play(now, true, 0.15)
				end
			end)
	end)
	if not ok then
		warn(`[Props] {kind} failed: {err}`)
	end
end

--- Play `clip` once on a model this controller animates, then blend back to its loop (if it has one) after
--- `seconds`. False when the model is not running here or has no such clip.
function PropController:PlayOnce(
	m: Model,
	clip: string,
	seconds: number,
	fadeIn: number,
	fadeOut: number
): boolean
	local anim = running[m]
	if not anim or not anim.Clips[clip] then
		return false
	end
	anim:Play(clip, false, fadeIn)
	local token = {}
	onceToken[m] = token
	task.delay(seconds, function()
		if running[m] ~= anim or onceToken[m] ~= token then
			return -- removed, or played again meanwhile
		end
		onceToken[m] = nil
		local loop = loopOf(m)
		if anim.Clips[loop] then
			anim:Play(loop, true, fadeOut)
		end
	end)
	return true
end

function PropController:KnitStart()
	CollectionService:GetInstanceAddedSignal("Animated"):Connect(add)
	CollectionService:GetInstanceRemovedSignal("Animated"):Connect(function(m)
		running[m :: Model] = nil
		onceToken[m :: Model] = nil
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
