--!strict
-- The grilled prawn skewer as one model: the Skewer stick with three bent PrawnRaw on it, lying across their bodies
-- (design/kitchen-port.md, from the kitchen lab). Its pivot is the stick's axis; side 1 of every prawn faces down
-- (-Y) when the model is upright, so a skewer with side 2 on the grate is the same model rolled half a turn.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Look = require(ReplicatedStorage.Shared.Config.KitchenLook)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)
local Grill = require(ReplicatedStorage.Shared.Core.Grill)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local SkewerModel = {}

local LAY = CFrame.Angles(0, 0, math.rad(90)) -- a prawn on its side, as on the lab board
local template: Model? = nil

local function visible(m: Instance): { BasePart }
	local list = {}
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 then
			table.insert(list, b)
		end
	end
	return list
end

local function middle(parts: { BasePart }): Vector3
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in parts do
		lo, hi = lo:Min(b.Position), hi:Max(b.Position)
	end
	return (lo + hi) / 2
end

-- built once (the bent prawns need a frame for their joints to settle), then cloned
local function build(): Model
	local model = Instance.new("Model")
	model.Name = "KitchenSkewer"
	local stick = ModelBuild(require(Models.SkewerData), CFrame.new(), "Skewer") :: Model
	stick.Parent = model
	model.PrimaryPart = stick.PrimaryPart
	local data = require(Models.PrawnRawData) :: any
	local prawns = {}
	for i, x in Look.PrawnX do
		local pr = ModelBuild(data, LAY, `Prawn{i}`) :: Model
		for _, j in (pr:FindFirstChild("Joints") :: Folder):GetChildren() do
			local deg = Look.Curl[j.Name]
			if deg and j:IsA("Motor6D") then
				j.C0 *= CFrame.fromAxisAngle(Vector3.xAxis, math.rad(deg))
			end
		end
		pr.Parent = model
		prawns[i] = { m = pr, x = x }
	end
	model.Parent = workspace -- joints only solve in the world
	RunService.Heartbeat:Wait()
	RunService.Heartbeat:Wait()
	for _, p in prawns do
		local parts = visible(p.m)
		local mid = middle(parts)
		p.m:PivotTo(p.m:GetPivot() + (Vector3.new(p.x, 0, 0) - mid)) -- the body's middle on the stick
		p.m.WorldPivot = CFrame.new(p.x, 0, 0) -- a loose prawn turns about its middle
		local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, b in parts do
			local h = b.Size / 2
			lo, hi = lo:Min(b.Position - h), hi:Max(b.Position + h)
		end
		p.m:SetAttribute("Half", (hi - lo) / 2) -- half extents: X along the stick, Z across it, Y up
		-- the side letter (P/N) whose parts sit lower is side 1
		local sum, n = { P = 0, N = 0 }, { P = 0, N = 0 }
		for _, b in parts do
			local s = string.sub(b.Name, -1)
			if sum[s] then
				sum[s] += b.Position.Y
				n[s] += 1
			end
		end
		local down = if sum.P / math.max(n.P, 1) < sum.N / math.max(n.N, 1) then "P" else "N"
		for _, b in parts do
			local s, code = string.sub(b.Name, -1), string.sub(b.Name, 1, -2)
			if Look.Cooked[code] and (s == "P" or s == "N") then
				b:SetAttribute("Code", code)
				b:SetAttribute("Side", if s == down then 1 else 2)
				b:SetAttribute("Raw", b.Color)
			end
		end
	end
	for _, b in model:GetDescendants() do
		if b:IsA("BasePart") then
			b.CanCollide, b.CanQuery, b.CanTouch = false, false, false
			b.CastShadow = false
		end
	end
	model.Parent = nil
	return model
end

--- A new skewer model, not parented. Yields the first time (the template is built).
function SkewerModel.new(): Model
	if not template then
		template = build()
	end
	return (template :: Model):Clone()
end

--- The bare stick (same pivot as a skewer), not parented.
function SkewerModel.stick(): Model
	local m = SkewerModel.new()
	for _, c in m:GetChildren() do
		if c.Name:match("^Prawn") then
			c:Destroy()
		end
	end
	return m
end

--- One loose raw prawn lying on its side, bent as on the skewer, pivot at its middle; and its half extents (X along a
--- stick through it, Z across, Y up). Not parented.
function SkewerModel.prawn(): (Model, Vector3)
	local m = SkewerModel.new()
	local pr = m:FindFirstChild("Prawn1") :: Model
	pr.Parent = nil
	m:Destroy()
	return pr, pr:GetAttribute("Half") :: Vector3
end

--- Colour each prawn side by its doneness (Core.Grill): raw -> cooked -> black.
function SkewerModel.paint(m: Model, sides: { number })
	for _, b in m:GetDescendants() do
		local side = b:GetAttribute("Side")
		if side and b:IsA("BasePart") then
			local code = b:GetAttribute("Code") :: string
			local t = Grill.look(sides[side :: number], GameConfig.Grill)
			local raw = b:GetAttribute("Raw") :: Color3
			local cooked = Color3.fromHex(Look.Cooked[code])
			b.Color = if t <= 1
				then raw:Lerp(cooked, t)
				else cooked:Lerp(Color3.fromHex(Look.Burnt[code]), t - 1)
		end
	end
end

return SkewerModel
