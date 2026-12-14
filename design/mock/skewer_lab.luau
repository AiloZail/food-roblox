-- Lab for the first cooking move: skewering three prawns (K1 row 3, design/refs/kitchen/K1-prep-hands.jpg).
-- Builds Workspace.Lab_Skewer in Edit: floor, counter, board (its cleaver hidden), three raw prawns in a row,
-- the bamboo skewer, and an R15 dummy standing at the counter so arm poses can be judged from its eyes.
-- Not saved into the place. Re-running replaces the lab.
local M = game.ReplicatedStorage.Shared.Models
local build = require(M.ModelBuild)

local LAB = CFrame.new(0, 60, 560)
local COUNTER_TOP = 3.72
local BOARD_TOP = 0.62

local old = workspace:FindFirstChild("Lab_Skewer")
if old then
	old:Destroy()
end
local lab = Instance.new("Model")
lab.Name = "Lab_Skewer"

local floor = Instance.new("Part")
floor.Name = "Floor"
floor.Size = Vector3.new(20, 1, 20)
floor.CFrame = LAB * CFrame.new(0, -0.5, 2)
floor.Anchored = true
floor.Color = Color3.fromRGB(196, 160, 120)
floor.TopSurface = Enum.SurfaceType.Studs
floor.Parent = lab

local function make(kind, cf)
	local m = build(require(M[kind .. "Data"]), cf, kind)
	m.Parent = lab
	return m
end

make("Counter", LAB)
local boardCf = LAB * CFrame.new(0, COUNTER_TOP + 0.02, 0.4)
local board = make("Board", boardCf)
-- hide the cleaver that lives on the board: every box welded to the "knife" bone part
for _, w in board:GetDescendants() do
	if w:IsA("Weld") and w.Part0 and w.Part0.Name == "B_knife" and w.Part1 then
		w.Part1.Transparency = 1
	end
end

local top = boardCf.Y + BOARD_TOP
-- three prawns side by side along X, heads away from the cook (-Z), lying upright on the board
local prawns = {}
for i, x in { -0.55, 0, 0.55 } do
	prawns[i] = make("Prawn", CFrame.new(boardCf.X + x, top, boardCf.Z) * CFrame.Angles(0, 0, 0))
	prawns[i].Name = "Prawn" .. i
end
-- the skewer starts to the right of the row, pointing left (-X) at the prawns, at body height
local skewer = make("Skewer", CFrame.new(boardCf.X + 2.2, top + 0.22, boardCf.Z) * CFrame.Angles(0, math.rad(180), 0))

-- R15 dummy at the counter, facing it (-Z)
local Players = game:GetService("Players")
local desc = Instance.new("HumanoidDescription")
local dummy = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
dummy.Name = "Cook"
local hrp = dummy:WaitForChild("HumanoidRootPart")
hrp.Anchored = true
local hip = dummy.Humanoid.HipHeight
dummy:PivotTo(LAB * CFrame.new(0, hip + hrp.Size.Y / 2, 3.1))
dummy.Parent = lab

lab.Parent = workspace
return lab
