-- Tray with four finished plates (2026-12-14, user picked "A ถาด": a group's dishes go to the table together on one
-- tray, up to 4 plates = the largest group). Edit only, not saved. Builds Workspace.Lab_Tray:
--   first-person spot: the loaded tray held level in front of the eye
--   side spot: the same tray in front of a stand-in character, to judge its size against the body
-- One thing to judge: the size. Trays (3.04 x 2.19) holds one 2.18 plate.
--   A  the tray scaled up (x2.05, 6.2 x 4.5) to fit four kitchen-size plates
--   B  the tray as built, the finished dishes at half size (plate 1.09): dishes leave the kitchen at table scale
--   C  stacked (user 2026-12-14: "ให้มันซ้อนๆกันก็ได้นะจะได้สมจริงหน่อย"): kitchen-size plates overlapping on a smaller tray;
--      a far-row / right-column plate tilts: its overlapping edge rests on the rim of the plate in front / to its left,
--      its other edge on the tray (level raised plates read as floating)
-- Each plate is plating A + serving A: the whole skewer, the seafood dip bowl on the plate's back-right corner.
local RS = game:GetService("ReplicatedStorage")
local Models = RS.Shared.Models
local ModelBuild = require(Models.ModelBuild)
local prawnData = require(Models.PrawnRawData)

local ORIGIN = Vector3.new(0, 60, 700)
local EYE = 4.6
local PITCH = math.rad(-22)
local GAP = 0.12 -- between plates on the tray
local COOKED = { B1 = "b4472d", B2 = "e67856", B3 = "8f3a24", BK = "6a2c1c", YL = "e0a188", SP = "6a2c1c", UB = "f1dbd6",
	LG = "e67856", LJ = "b4472d", AN = "e67856", AD = "b4472d" }
local CURL = { abd1 = 16, abd2 = 22, abd3 = 26, fan = 14 }
local LAY = CFrame.Angles(0, 0, math.rad(90))
local TIP_LOCAL = -1.30 -- Skewer model: tip on local -X
local DIP_SCALE = 1.75 -- seafood sauce bowl to the size of the table's dip cup
local PIERCE_Y = 0.18 -- skewer height above the surface the prawns lie on (same as the play lab)

-- world-axis extents of a (possibly rotated) box
local function extent(b)
	local c, s = b.CFrame, b.Size / 2
	return Vector3.new(
		math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z,
		math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z,
		math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z)
end
local function visible(m)
	local list = {}
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 and b.Name ~= "Root" and not b.Name:find("^B_") then table.insert(list, b) end
	end
	return list
end
local function lowest(m)
	local lo = math.huge
	for _, b in visible(m) do lo = math.min(lo, b.Position.Y - extent(b).Y) end
	return lo
end
-- the surface something would rest on at (x, z): the highest top of the parts that cover that point
local function topAt(m, x, z)
	local top = -math.huge
	for _, b in visible(m) do
		local e = extent(b)
		if math.abs(b.Position.X - x) <= e.X and math.abs(b.Position.Z - z) <= e.Z then top = math.max(top, b.Position.Y + e.Y) end
	end
	return top
end
local function sitOn(m, y) m:PivotTo(m:GetPivot() + Vector3.new(0, y - lowest(m), 0)) end

-- the seafood sauce bowl lifted out of the GrilledPrawns dish: every part welded to its bowl bone, as one anchored model
local function seafoodDip(parent, at, y)
	local dish = ModelBuild(require(Models.GrilledPrawnsData), CFrame.new(at + Vector3.new(0, 20, 0)), "Dish")
	local bowl = Instance.new("Model")
	bowl.Name = "SeafoodDip"
	for _, w in dish:GetDescendants() do
		if w:IsA("Weld") and w.Part0 and w.Part0.Name == "B_bowl" and w.Part1 then
			local c = w.Part1:Clone()
			c:ClearAllChildren()
			c.Anchored, c.CFrame = true, w.Part1.CFrame
			c.Parent = bowl
		end
	end
	dish:Destroy()
	local cf = bowl:GetBoundingBox()
	bowl.WorldPivot = CFrame.new(cf.Position)
	bowl:PivotTo(CFrame.new(at.X, y + 5, at.Z))
	bowl.Parent = parent
	bowl:ScaleTo(DIP_SCALE) -- the dish's bowl is 0.32 wide; the table's dip cup (DipCup) is 0.55
	sitOn(bowl, y)
	return bowl
end

local function prawn(parent, at, yaw, surfaceY)
	local m = ModelBuild(prawnData, CFrame.new(at), "PrawnCooked")
	for _, j in m.Joints:GetChildren() do
		if CURL[j.Name] then j.C0 = j.C0 * CFrame.fromAxisAngle(Vector3.xAxis, math.rad(CURL[j.Name])) end
	end
	m.Parent = parent
	for _, b in visible(m) do
		local hex = COOKED[b.Name:sub(1, -2)]
		if hex then b.Color = Color3.fromHex(hex) end
	end
	m:PivotTo(CFrame.new(at) * CFrame.Angles(0, yaw, 0) * LAY)
	sitOn(m, surfaceY)
	return m
end

-- a skewer with three prawns, the stick along X, laid on a surface at height y
local function loadedSkewer(parent, centre, y)
	local tip = Vector3.new(centre.X - 1.33, y + PIERCE_Y, centre.Z)
	local sk = ModelBuild(require(Models.SkewerData), CFrame.new(tip) * CFrame.new(-TIP_LOCAL, 0, 0), "Skewer")
	sk.Parent = parent
	for _, dx in { 0.85, 1.35, 1.85 } do
		local p = prawn(parent, Vector3.new(tip.X + dx, y + 1, tip.Z), 0, y)
		-- centre the body on the stick line (the lab pins them where the stick passed through)
		local cf, size = p:GetBoundingBox()
		p:PivotTo(p:GetPivot() + Vector3.new(0, 0, tip.Z - cf.Z))
	end
	return sk
end


-- a finished plate: oval plate, whole skewer on it, built on the flat floor at `at`; returns the model and its bed height
local function finishedPlate(parent, at)
	local m = Instance.new("Model")
	m.Name = "FinishedPlate"
	m.Parent = parent
	local plate = ModelBuild(require(Models.GrilledPrawnsData), CFrame.new(at + Vector3.new(0, 1, 0)), "Plate")
	plate.Parent = m
	for _, w in plate:GetDescendants() do
		if w:IsA("Weld") and w.Part0 and w.Part1 and (w.Part0.Name:find("^B_p%d") or w.Part0.Name == "B_bowl") then
			w.Part1.Transparency = 1
		end
	end
	sitOn(plate, at.Y)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in visible(plate) do local e = extent(b); lo, hi = lo:Min(b.Position - e), hi:Max(b.Position + e) end
	local mid = (lo + hi) / 2
	local bed = topAt(plate, mid.X, mid.Z)
	loadedSkewer(m, Vector3.new(mid.X, 0, mid.Z), bed)
	return m, mid, bed, lo, hi
end

-- everything under `root` becomes one anchored, non-colliding model pivoted at `pivot`
local function freeze(root, pivot)
	for _, b in root:GetDescendants() do
		if b:IsA("BasePart") then b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false end
	end
	root.WorldPivot = pivot
end


local function finishedPlate(parent, at, scale) -- plate + whole skewer + dip bowl on the corner, on a surface at at.Y
	local m = Instance.new("Model")
	m.Name = "Dish"
	m.Parent = parent
	local plate = ModelBuild(require(Models.GrilledPrawnsData), CFrame.new(at + Vector3.new(0, 1, 0)), "Plate")
	plate.Parent = m
	for _, w in plate:GetDescendants() do
		if w:IsA("Weld") and w.Part0 and w.Part1 and (w.Part0.Name:find("^B_p%d") or w.Part0.Name == "B_bowl") then
			w.Part1.Transparency = 1
		end
	end
	sitOn(plate, at.Y)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in visible(plate) do local e = extent(b); lo, hi = lo:Min(b.Position - e), hi:Max(b.Position + e) end
	local mid = (lo + hi) / 2
	local bed = topAt(plate, mid.X, mid.Z)
	loadedSkewer(m, Vector3.new(mid.X - 0.3, 0, mid.Z), bed)
	seafoodDip(m, Vector3.new(hi.X - 0.42, 0, lo.Z + 0.42), bed)
	m.WorldPivot = CFrame.new(mid.X, at.Y, mid.Z)
	if scale and scale ~= 1 then m:ScaleTo(scale) end
	return m, (hi - lo) * (scale or 1)
end

local function freeze(root)
	for _, b in root:GetDescendants() do
		if b:IsA("BasePart") then b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch = true, false, false, false end
	end
end

local OVER = 0.8 -- C: how far neighbouring plates overlap
local RISE_X, RISE_Z = 0.32, 0.55 -- C: right column clears the left plates' dip bowl; far row clears the near row's prawn heads
local function loadedTray(parent, at, dishScale, stacked) -- the tray scaled to hold 2 x 2 plates, built flat at `at`
	local m = Instance.new("Model")
	m.Name = "LoadedTray"
	m.Parent = parent
	local tray = ModelBuild(require(Models.TraysData), CFrame.new(at + Vector3.new(0, 1, 0)), "Tray")
	tray.Parent = m
	for _, w in tray:GetDescendants() do
		if w:IsA("Weld") and w.Part0 and w.Part1 and w.Part0.Name == "B_round" then w.Part1.Transparency = 1 end
	end
	-- one test plate for its footprint, then the scale that fits two by two inside the rim (rim ~0.12 each side)
	local probe, size = finishedPlate(workspace, at + Vector3.new(0, 30, 0), dishScale)
	probe:Destroy()
	local tcf, tsize = tray:GetBoundingBox()
	local step = if stacked then Vector3.new(size.X - OVER, 0, size.Z - OVER) else Vector3.new(size.X + GAP, 0, size.Z + GAP)
	local k = math.max(1, (step.X + size.X + 0.3) / tsize.X, (step.Z + size.Z + 0.3) / tsize.Z)
	if k > 1 then tray:ScaleTo(k) end
	sitOn(tray, at.Y)
	tcf, tsize = tray:GetBoundingBox()
	local top = topAt(tray, tcf.X, tcf.Z)
	for _, ix in { -1, 1 } do
		for _, iz in { -1, 1 } do
			local x, z = tcf.X + ix * step.X / 2, tcf.Z + iz * step.Z / 2
			local d = finishedPlate(m, Vector3.new(x, top, z), dishScale)
			sitOn(d, top)
			if stacked then -- far row (-Z) lifts its near (+Z) edge; right column lifts its left (-X) edge
				local rz = if iz < 0 then RISE_Z else 0
				local rx = if ix > 0 then RISE_X else 0
				local pv = d:GetPivot()
				d:PivotTo(CFrame.new(pv.Position + Vector3.new(0, (rz + rx) / 2, 0))
					* CFrame.Angles(-math.atan(rz / size.Z), 0, -math.atan(rx / size.X)))
			end
		end
	end
	freeze(m)
	m.WorldPivot = CFrame.new(tcf.X, top, tcf.Z)
	return m, tsize, k
end

local old = workspace:FindFirstChild("Lab_Tray")
if old then old:Destroy() end
local lab = Instance.new("Model")
lab.Name = "Lab_Tray"
lab.Parent = workspace
local floor = Instance.new("Part")
floor.Name, floor.Anchored, floor.Size = "Floor", true, Vector3.new(44, 1, 30)
floor.CFrame = CFrame.new(ORIGIN + Vector3.new(6, -0.5, -6))
floor.Color, floor.TopSurface = Color3.fromRGB(196, 160, 120), Enum.SurfaceType.Studs
floor.Parent = lab

-- per option: a first-person spot, and a stand-in body holding the same tray, seen from the side
local report = {}
for i, opt in { { "A", 1 }, { "B", 0.5 }, { "C", 1, true } } do
	local base = ORIGIN + Vector3.new((i - 1) * 30, 0, 0)
	local eye = base + Vector3.new(0, EYE, 0)
	local fp, tsize, k = loadedTray(lab, base + Vector3.new(0, 40, 0), opt[2], opt[3])
	fp.Name = "FirstPerson" .. opt[1]
	fp:PivotTo(CFrame.new(eye) * CFrame.new(0, -1.2, -1.1 - tsize.Z / 2))

	local side = base + Vector3.new(12, 0, 0)
	local ok, rig = pcall(function()
		return game:GetService("Players"):CreateHumanoidModelFromDescription(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	end)
	if ok and rig then
		rig.Name = "StandIn" .. opt[1]
		rig.Parent = lab
		local _, rs = rig:GetBoundingBox()
		rig:PivotTo(CFrame.new(side + Vector3.new(0, rs.Y / 2, 0)))
		for _, b in rig:GetDescendants() do if b:IsA("BasePart") then b.Anchored = true end end
	end
	local st = loadedTray(lab, base + Vector3.new(12, 40, 0), opt[2], opt[3])
	st.Name = "SideTray" .. opt[1]
	st:PivotTo(CFrame.new(side + Vector3.new(0, EYE, 0)) * CFrame.new(0, -1.2, -0.6 - tsize.Z / 2))
	table.insert(report, string.format("%s tray x%.2f %.2f x %.2f", opt[1], k, tsize.X, tsize.Z))
end
floor.Size = Vector3.new(110, 1, 30)
floor.CFrame = CFrame.new(ORIGIN + Vector3.new(35, -0.5, -6))
lab.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
return table.concat(report, " | ")
