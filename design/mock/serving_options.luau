-- Serving options A/B/C (2026-12-14, after plating A passed; user: "ไปต่อ"). Open question from plating A:
-- how do the plate and the seafood dip bowl travel to the customer? One change between them: what is in the hands.
--   A  the dip bowl moves onto the plate (like the approved GrilledPrawns dish): one plate in both hands
--   B  plate and bowl on a tray (Trays model): one tray in both hands, room for more later
--   C  plate in the left hand, bowl in the right
-- Edit only, not saved. Builds Workspace.Lab_Serving: three first-person spots side by side, the held things placed where the play lab holds them in front of the camera. CAMS[i] is the camera.
local RS = game:GetService("ReplicatedStorage")
local Models = RS.Shared.Models
local ModelBuild = require(Models.ModelBuild)
local prawnData = require(Models.PrawnRawData)

local ORIGIN = Vector3.new(0, 60, 660)
local SPACING = 14
local EYE = 4.6 -- first-person eye above the floor (character 5.2)
local PITCH = math.rad(-22) -- looking a little down, as when walking with a dish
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

local old = workspace:FindFirstChild("Lab_Serving")
if old then old:Destroy() end
local lab = Instance.new("Model")
lab.Name = "Lab_Serving"
lab.Parent = workspace
local floor = Instance.new("Part")
floor.Name, floor.Anchored, floor.Size = "Floor", true, Vector3.new(SPACING * 3 + 10, 1, 24)
floor.CFrame = CFrame.new(ORIGIN + Vector3.new(0, -0.5, -6))
floor.Color, floor.TopSurface = Color3.fromRGB(196, 160, 120), Enum.SurfaceType.Studs
floor.Parent = lab

local BUILD = ORIGIN + Vector3.new(0, 40, 0) -- held sets are built flat up here, then moved in front of the camera
local CAMS = {}
local report = {}
for i, opt in { "A", "B", "C" } do
	local base = ORIGIN + Vector3.new((i - 2) * SPACING, 0, 0)
	local spot = Instance.new("Model")
	spot.Name = "Option" .. opt
	spot.Parent = lab

	local eye = base + Vector3.new(0, EYE, 0)
	local yawCF = CFrame.new(eye) -- facing -Z
	local cam = yawCF * CFrame.Angles(PITCH, 0, 0)
	CAMS[i] = cam

	local held = Instance.new("Model")
	held.Name = "Held"
	held.Parent = spot
	local b0 = BUILD + Vector3.new((i - 2) * SPACING, 0, 0)
	if opt == "A" then -- bowl on the plate's back-right corner, on the plate bed
		local m, mid, bed, lo, hi = finishedPlate(held, b0)
		local bowl = seafoodDip(held, Vector3.new(hi.X - 0.42, 0, lo.Z + 0.42), bed)
		freeze(held, CFrame.new(mid.X, bed, mid.Z))
		held:PivotTo(yawCF * CFrame.new(0, -2.0, -3.5))
	elseif opt == "B" then -- tray, plate on its left, bowl on its right
		local tray = ModelBuild(require(Models.TraysData), CFrame.new(b0 + Vector3.new(0, 1, 0)), "Tray")
		tray.Parent = held
		for _, w in tray:GetDescendants() do -- the model is a square tray with a round one on it: keep the square one
			if w:IsA("Weld") and w.Part0 and w.Part1 and w.Part0.Name == "B_round" then w.Part1.Transparency = 1 end
		end
		sitOn(tray, b0.Y)
		local t = topAt(tray, b0.X, b0.Z)
		finishedPlate(held, Vector3.new(b0.X - 0.35, t, b0.Z))
		seafoodDip(held, Vector3.new(b0.X + 1.15, 0, b0.Z - 0.45), t)
		freeze(held, CFrame.new(b0.X, t, b0.Z))
		held:PivotTo(yawCF * CFrame.new(0, -2.25, -3.9))
		table.insert(report, string.format("B tray top %.2f", t - b0.Y))
	else -- plate low on the left, bowl in the right hand
		local m, mid, bed = finishedPlate(held, b0)
		freeze(m, CFrame.new(mid.X, bed, mid.Z))
		m:PivotTo(yawCF * CFrame.new(-0.95, -2.05, -3.4))
		local bowlHolder = Instance.new("Model")
		bowlHolder.Name = "RightHand"
		bowlHolder.Parent = held
		local bowl = seafoodDip(bowlHolder, b0 + Vector3.new(0, 0, 6), b0.Y)
		freeze(bowlHolder, CFrame.new(b0.X, b0.Y, b0.Z + 6))
		bowlHolder:PivotTo(yawCF * CFrame.new(1.55, -1.75, -3.1))
	end
	table.insert(report, opt .. " cam " .. tostring(cam.Position))
end
lab.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
return table.concat(report, "\n")
