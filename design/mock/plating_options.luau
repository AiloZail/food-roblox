-- Plating options A/B/C for the grilled prawn skewer (2026-12-14, after the user passed carry-in-hand: "ทำต่อกันเลย").
-- Edit only, not saved into the place. Builds Workspace.Lab_Plating: three counters side by side, one finished plate each.
-- One change between them: what the finished plate looks like (GDD row "จัดจาน: วางบนจาน + ถ้วยน้ำจิ้ม").
--   A  the whole skewer on the oval plate (street-style prawns on a stick)
--   B  prawns slid off the skewer, laid in a row on the oval plate (like the GrilledPrawns dish model)
--   C  the whole skewer on a banana leaf plate
-- The oval plate is the approved GrilledPrawns dish with its prawns and bowl hidden (PlateRound is 1.56 studs: too
-- small for prawns that are 1.8 long).
-- Every option has the same dip bowl on the counter beside the plate: Thai seafood sauce (user 2026-12-14 picked A:
-- "แบบ A น้ำจิ้มมันต้องเป็น seafood ไทยนะ"), the green bowl of the approved GrilledPrawns dish (DipCup is fish sauce + chili). Prawns are cooked on both sides (colours from
-- design/mock/prawn_cook_lab.luau). Things sit on the measured top of what is under them, never a bounding box guess.
local RS = game:GetService("ReplicatedStorage")
local Models = RS.Shared.Models
local ModelBuild = require(Models.ModelBuild)
local prawnData = require(Models.PrawnRawData)

local ORIGIN = Vector3.new(0, 60, 600)
local SPACING = 9
local COUNTER_TOP = 3.72 -- Counter's flat top above its pivot (the 4.8 box height is the back rail)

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

local old = workspace:FindFirstChild("Lab_Plating")
if old then old:Destroy() end
local lab = Instance.new("Model")
lab.Name = "Lab_Plating"
lab.Parent = workspace

local floor = Instance.new("Part")
floor.Name, floor.Anchored, floor.Size = "Floor", true, Vector3.new(SPACING * 3 + 8, 1, 14)
floor.CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.5, 1))
floor.Color, floor.TopSurface = Color3.fromRGB(196, 160, 120), Enum.SurfaceType.Studs
floor.Parent = lab

local report = {}
for i, opt in { "A", "B", "C" } do
	local base = ORIGIN + Vector3.new((i - 2) * SPACING, 0, 0)
	local spot = Instance.new("Model")
	spot.Name = "Option" .. opt
	spot.Parent = lab
	local counter = ModelBuild(require(Models.CounterData), CFrame.new(base), "Counter")
	counter.Parent = spot
	local top = topAt(counter, base.X, base.Z + 0.3)

	local plateKind = if opt == "C" then "LeafPlate" else "GrilledPrawns"
	local plateAt = Vector3.new(base.X - 0.4, top + 1, base.Z + 0.3)
	local plate = ModelBuild(require(Models[plateKind .. "Data"]), CFrame.new(plateAt), plateKind)
	plate.Parent = spot
	if plateKind == "GrilledPrawns" then -- keep only the plate: hide what is welded to the prawn and bowl bones
		for _, w in plate:GetDescendants() do
			if w:IsA("Weld") and w.Part0 and w.Part1 and (w.Part0.Name:find("^B_p%d") or w.Part0.Name == "B_bowl") then
				w.Part1.Transparency = 1
			end
		end
	end
	sitOn(plate, top)
	local pcf, psize = plate:GetBoundingBox()
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in visible(plate) do local e = extent(b); lo, hi = lo:Min(b.Position - e), hi:Max(b.Position + e) end
	pcf, psize = CFrame.new((lo + hi) / 2), hi - lo
	local bed = topAt(plate, pcf.X, pcf.Z) -- the plate's own floor at its centre
	if bed == -math.huge then bed = lo.Y + 0.05 end

	if opt == "B" then
		for k = 1, 3 do -- the same three, side by side as they were on the stick, slightly fanned, no stick
			prawn(spot, Vector3.new(pcf.X + (k - 2) * 0.55, bed + 1, pcf.Z), math.rad((k - 2) * 10), bed)
		end
	else
		loadedSkewer(spot, Vector3.new(pcf.X, 0, pcf.Z), bed)
	end

	seafoodDip(spot, Vector3.new(base.X + 1.9, 0, base.Z + 0.5), top)

	table.insert(report, string.format("%s counterTop %.2f plate %s size %.2f x %.2f x %.2f bed %.2f", opt, top, plateKind,
		psize.X, psize.Y, psize.Z, bed))
end
lab.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
return table.concat(report, "\n")
