--!strict
-- GreetService - what tells the shop a group has come in (night-greet step 2, approved 2026-12-13): the counter
-- bell on the host stand, and the lucky cat in the kitchen. Players move the cat in arrange mode like any kitchen
-- item (ArrangeService id "LuckyCat"). Both are stud models tagged "Animated" (PropController plays their loop) and
-- "Greeter" with attribute GreetClip; GreetController plays that clip when CustomerService fires Net "GuestArrived".
-- The server only builds and places them.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Look = require(ReplicatedStorage.Shared.Config.CustomerLook)
local World = require(script.Parent.Parent.Lib.World)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local GreetService = Knit.CreateService({ Name = "GreetService" })

local S = L.Shop
local A = Look.Arrival
local CAT = "LuckyCat" -- arrange id and model kind

-- a model built at the origin, and its pivot seen from the floor point under its middle (so cf * base stands it
-- on cf); nil when the model data is missing
local function build(kind: string): (Model?, CFrame)
	local data = Models:FindFirstChild(kind .. "Data")
	if not data then
		warn(`[Greet] no model data for {kind}`)
		return nil, CFrame.identity
	end
	local m = ModelBuild(require(data :: ModuleScript), CFrame.new(), kind) :: Model
	local box, size = m:GetBoundingBox()
	local floor = CFrame.new(box.X, box.Y - size.Y / 2, box.Z)
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m:SetAttribute("Kind", kind)
	m:SetAttribute("GreetClip", A.Clips[kind])
	CollectionService:AddTag(m, "Animated")
	CollectionService:AddTag(m, "Greeter")
	return m, floor:Inverse() * m:GetPivot()
end

function GreetService:KnitStart()
	self.Arrange = Knit.GetService("ArrangeService")

	local bell, bellBase = build("CounterBell")
	if bell then
		local top = World.v(S.Host) + Vector3.new(0, S.HostSize[2] / 2, 0)
		bell:PivotTo(CFrame.new(top) * bellBase)
		bell.Parent = World.root()
	end

	local cat, catBase = build(CAT)
	if not cat then
		return
	end
	for _, p in cat:GetDescendants() do -- star eyes stay hidden until guests come (GreetController)
		if p:IsA("BasePart") and p.Name == A.StarKey then
			p.Transparency = 1
		end
	end
	cat:SetAttribute("ArrangeId", CAT) -- the arrange preview copies everything with this id
	-- the invisible box a player clicks to pick the cat up in arrange mode
	local _, size = cat:GetBoundingBox()
	local fp = S.Sizes[CAT]
	local hit =
		World.part(CAT, Vector3.zero, Vector3.new(fp[1], size.Y, fp[2]), Color3.new(1, 1, 1))
	hit.Transparency, hit.CanCollide, hit.CanTouch = 1, false, false
	hit:SetAttribute("ArrangeId", CAT)
	CollectionService:AddTag(hit, "Arrangeable")
	cat.Parent = World.root()
	local function place()
		local cf = self.Arrange:CFrameOf(CAT)
		if cf then
			cat:PivotTo(cf * catBase)
			hit.CFrame = cf * CFrame.new(0, size.Y / 2, 0)
		end
		hit.CanQuery = cf ~= nil
		cat.Parent = if cf then World.root() else nil -- still in its box (shop-unbox)
	end
	self.Arrange.Changed:Connect(place)
	place()
end

return GreetService
