-- Prawn cook-by-side lab (Edit). User 2026-12-14: "ด้านที่โดนไฟจะเริ่มสุกไม่ใช่อย่างละครึ่งหัวท้าย".
-- Needs ReplicatedStorage.Shared.Models.PrawnRawData (side-split codes <code>P / <code>N) and ModelBuild.
-- Run AFTER design/mock/skewer_lab.luau. Then put skewer_play_lab.client.luau in StarterPlayerScripts as SkewerPlayLab.
-- 1) rebuilds Lab_Skewer.PrawnRaw1..3 from the real data (curled, on their side)  2) builds Lab_PrawnCook: a row on a slab
-- behind the counter: raw | cooked underside (seen from above: still raw, orange at the rim) | same prawn flipped |
-- both sides cooked | burnt. Colours: raw = the model palette, cooked/burnt picked from design/refs/food/states-2-prawn-fish.jpg.
local RS = game:GetService("ReplicatedStorage")
local Models = RS.Shared.Models
local ModelBuild = require(Models.ModelBuild)
local data = require(Models.PrawnRawData)

local COOK = {
	cooked = { B1 = "b4472d", B2 = "e67856", B3 = "8f3a24", BK = "6a2c1c", YL = "e0a188", SP = "6a2c1c", UB = "f1dbd6",
		LG = "e67856", LJ = "b4472d", AN = "e67856", AD = "b4472d" },
	burnt = { B1 = "3c271d", B2 = "614638", B3 = "201510", BK = "201510", YL = "4b3429", SP = "201510", UB = "8f7a6b",
		LG = "4b3429", LJ = "361b10", AN = "3c271d", AD = "201510" },
}
local CURL = { abd1 = 16, abd2 = 22, abd3 = 26, fan = 14 }
local LAY = CFrame.Angles(0, 0, math.rad(90))

local function visible(m)
	local list = {}
	for _, b in m:GetChildren() do
		if b:IsA("BasePart") and b.Transparency < 1 and b.Name ~= "Root" and not b.Name:find("^B_") then table.insert(list, b) end
	end
	return list
end
local function lowest(m)
	local lo = math.huge
	for _, b in visible(m) do
		local c, s = b.CFrame, b.Size / 2
		lo = math.min(lo, c.Position.Y - (math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z))
	end
	return lo
end

local function makePrawn(parent, name, at, surfaceY)
	local m = ModelBuild(data, CFrame.new(at), name)
	for _, j in m.Joints:GetChildren() do
		if CURL[j.Name] then j.C0 = j.C0 * CFrame.fromAxisAngle(Vector3.xAxis, math.rad(CURL[j.Name])) end
	end
	m.Parent = parent
	task.wait()
	m:PivotTo(CFrame.new(at) * LAY)
	m:PivotTo(m:GetPivot() + Vector3.new(0, surfaceY - lowest(m), 0))
	return m
end

-- which flank is down now: compare the average height of the P parts and the N parts
local function downSide(m)
	local sum, n = { P = 0, N = 0 }, { P = 0, N = 0 }
	for _, b in visible(m) do
		local s = b.Name:sub(-1)
		if sum[s] then sum[s] += b.Position.Y; n[s] += 1 end
	end
	return if sum.P / n.P < sum.N / n.N then "P" else "N"
end

-- state per flank: "raw" | "cooked" | "burnt"
local function colour(m, down, up)
	local d = downSide(m)
	for _, b in visible(m) do
		local s, base = b.Name:sub(-1), b.Name:sub(1, -2)
		local st = if s == d then down else up
		local hex = if st == "raw" then data.Colors[b.Name] else COOK[st][base]
		if hex then b.Color = Color3.fromHex(hex) end
	end
end

local lab = workspace.Lab_Skewer
local board = lab.Board
local TOP = board.PrimaryPart.Position.Y + 0.62
for i, x in { -0.45, 0, 0.45 } do
	local old = lab:FindFirstChild("PrawnRaw" .. i)
	local at = if old then old:GetPivot().Position else Vector3.new(board.PrimaryPart.Position.X + x, TOP, board.PrimaryPart.Position.Z)
	if old then old:Destroy() end
	makePrawn(lab, "PrawnRaw" .. i, Vector3.new(at.X, TOP + 1, at.Z), TOP)
end

local old = workspace:FindFirstChild("Lab_PrawnCook")
if old then old:Destroy() end
local row = Instance.new("Model")
row.Name = "Lab_PrawnCook"
row.Parent = workspace
local slab = Instance.new("Part")
slab.Name, slab.Anchored, slab.Size = "Slab", true, Vector3.new(9, 0.4, 2.2)
slab.Color, slab.Material = Color3.fromHex("3a3a3e"), Enum.Material.Slate
slab.CFrame = CFrame.new(0, TOP - 0.2, 556.5)
slab.Parent = row
local STATES = { { "raw", "raw" }, { "cooked", "raw" }, { "raw", "cooked" }, { "cooked", "cooked" }, { "burnt", "burnt" } }
for i, st in STATES do
	local m = makePrawn(row, "Cook" .. i, Vector3.new(-3.6 + (i - 1) * 1.8, TOP + 1, 556.5), TOP)
	colour(m, st[1], st[2])
end

-- grill step + play-lab setup (2026-12-14): charcoal Grill on the lab floor right of the counter (grate top ends up 63.60),
-- the lab streams to the client as one piece, the board's food blocks are hidden and the arm-pose dummy is removed
local oldGrill = lab:FindFirstChild("Grill")
if oldGrill then oldGrill:Destroy() end
-- 2026-12-14 stations: the grill stands apart from the board so the skewer has to be carried there in the hand
-- (user: "หยิบออกและก็อยู่ในมืออะ"): floor widened to the right, grill at x 12
lab.Floor.Size = Vector3.new(62, 1, 36) -- board x 0, grill x 12, plates x 22, pass x 32
lab.Floor.CFrame = CFrame.new(12, 59.5, 562)
local grill = require(Models.ModelBuild)(require(Models.GrillData), CFrame.new(12, 60, 560), "Grill")
grill.Parent = lab
local gcf, gsize = grill:GetBoundingBox()
grill:PivotTo(grill:GetPivot() + Vector3.new(0, 60 - (gcf.Y - gsize.Y / 2), 0)) -- sit on the floor
lab.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
for _, b in board:GetDescendants() do
	if b:IsA("BasePart") and b.Name == "FP" then b.Transparency = 1 end
end
local dummy = lab:FindFirstChild("Cook")
if dummy then dummy:Destroy() end
row.Parent = game:GetService("ServerStorage") -- the side-by-side row is a reference only: keep it out of the play view
return "ok"
