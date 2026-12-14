-- Plate station for the play lab (2026-12-14, user picked plating A: "แบบ A น้ำจิ้มมันต้องเป็น seafood ไทยนะ").
-- Edit only. Run AFTER design/mock/prawn_cook_lab.luau. Adds to Workspace.Lab_Skewer:
--   PlateCounter  a Counter at x 22 (walk: board x 0 -> grill x 12 -> plates x 22)
--   Plate         the approved GrilledPrawns oval plate with its prawns and bowl hidden (PlateRound is too small)
--   SeafoodDip    the dish's green seafood sauce bowl, scaled to the dip cup's size, on the plate's back-right corner
--                 (serving A 2026-12-14: the bowl rides on the plate, one plate in the hands), all parts
--                 transparent: skewer_play_lab.client.luau pops it in when the skewer is laid on the plate
--   ServeCounter  a Counter at x 32: the pass. Carry the finished plate here and click to hand it out (2026-12-14, user
--                 "ไปต่อ" after serving A). PassShelf is 1.0 deep, too shallow for the 2.04 plate, so a plain Counter for now
--   PassTray      on the pass: the big tray (Trays x2.05, round tray hidden) that takes up to 4 finished plates in 2 x 2
--                 (user 2026-12-14 "A ถาด" then "แบบ A แหละ" from design/refs/kitchen/serving/tray/tray-ABC.jpg)
--   CustomerTable a CheckTable across from the pass: carry the loaded tray there, all plates arrive together
-- Attributes on Lab_Skewer for the client: PlateBed (height the skewer lies on), PlateTop (counter top), PlateMid,
-- ServeAt (where a served plate's centre rests on the pass).
local Models = game:GetService("ReplicatedStorage").Shared.Models
local ModelBuild = require(Models.ModelBuild)

local AT = Vector3.new(22, 60, 560)
local DIP_SCALE = 1.75 -- the dish's bowl is 0.32 wide; the table's dip cup (DipCup) is 0.55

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
local function topAt(m, x, z)
	local top = -math.huge
	for _, b in visible(m) do
		local e = extent(b)
		if math.abs(b.Position.X - x) <= e.X and math.abs(b.Position.Z - z) <= e.Z then top = math.max(top, b.Position.Y + e.Y) end
	end
	return top
end
local function sitOn(m, y) m:PivotTo(m:GetPivot() + Vector3.new(0, y - lowest(m), 0)) end

local lab = workspace.Lab_Skewer
for _, n in { "PlateCounter", "Plate", "SeafoodDip", "ServeCounter", "PassTray", "CustomerTable" } do
	local o = lab:FindFirstChild(n)
	if o then o:Destroy() end
end

local counter = ModelBuild(require(Models.CounterData), CFrame.new(AT), "PlateCounter")
counter.Parent = lab
local top = topAt(counter, AT.X, AT.Z + 0.3)

local plate = ModelBuild(require(Models.GrilledPrawnsData), CFrame.new(AT.X - 0.4, top + 1, AT.Z + 0.3), "Plate")
plate.Parent = lab
for _, w in plate:GetDescendants() do
	if w:IsA("Weld") and w.Part0 and w.Part1 and (w.Part0.Name:find("^B_p%d") or w.Part0.Name == "B_bowl") then
		w.Part1.Transparency = 1
	end
end
sitOn(plate, top)
local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, b in visible(plate) do local e = extent(b); lo, hi = lo:Min(b.Position - e), hi:Max(b.Position + e) end
local mid = (lo + hi) / 2
local bed = topAt(plate, mid.X, mid.Z)
if bed == -math.huge then bed = lo.Y + 0.05 end

-- the seafood bowl, lifted out of a second dish
local dish = ModelBuild(require(Models.GrilledPrawnsData), CFrame.new(AT + Vector3.new(0, 20, 0)), "Dish")
local bowl = Instance.new("Model")
bowl.Name = "SeafoodDip"
for _, w in dish:GetDescendants() do
	if w:IsA("Weld") and w.Part0 and w.Part0.Name == "B_bowl" and w.Part1 then
		local c = w.Part1:Clone()
		c:ClearAllChildren()
		c.Anchored, c.CFrame = true, w.Part1.CFrame
		c.CanCollide, c.CanQuery, c.CanTouch = false, false, false
		c.Parent = bowl
	end
end
dish:Destroy()
bowl.WorldPivot = CFrame.new(bowl:GetBoundingBox().Position)
bowl.Parent = lab
bowl:ScaleTo(DIP_SCALE)
bowl:PivotTo(CFrame.new(hi.X - 0.42, top + 5, lo.Z + 0.42))
sitOn(bowl, bed)
for _, b in bowl:GetChildren() do
	b:SetAttribute("Shown", b.Transparency) -- the client restores this when the bowl pops in
	b.Transparency = 1
end

local SERVE = Vector3.new(32, 60, 560)
local serve = ModelBuild(require(Models.CounterData), CFrame.new(SERVE), "ServeCounter")
serve.Parent = lab
local serveTop = topAt(serve, SERVE.X, SERVE.Z + 0.3)
lab:SetAttribute("ServeAt", Vector3.new(SERVE.X, serveTop + (bed - top), SERVE.Z + 0.3)) -- the plate's bed when it sits there

-- the big tray on the pass
local tray = ModelBuild(require(Models.TraysData), CFrame.new(SERVE.X, serveTop + 2, SERVE.Z + 0.3), "PassTray")
tray.Parent = lab
for _, w in tray:GetDescendants() do
	if w:IsA("Weld") and w.Part0 and w.Part1 and w.Part0.Name == "B_round" then w.Part1.Transparency = 1 end
end
tray:ScaleTo(2.05)
sitOn(tray, serveTop)
for _, b in tray:GetDescendants() do
	if b:IsA("BasePart") then b.Anchored, b.CanCollide, b.CanQuery = true, false, false end
end
local tlo, thi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, b in visible(tray) do local e = extent(b); tlo, thi = tlo:Min(b.Position - e), thi:Max(b.Position + e) end
local tmid = (tlo + thi) / 2
-- the floor is embossed: measured at the centre it is 0.35 lower than under the four plate spots, and plates sank out of
-- sight. Take the highest top under any of the four spots (the client puts plates at +-(size + 0.12) / 2 from the centre)
local psz = hi - lo
local trayTop = -math.huge
for _, ix in { -1, 1 } do
	for _, iz in { -1, 1 } do
		for _, f in { 0, 0.5, 1 } do -- the spot's centre and toward its outer edge
			local x = tmid.X + ix * (psz.X + 0.12) / 2 * (1 + f * 0.4)
			local z = tmid.Z + iz * (psz.Z + 0.12) / 2 * (1 + f * 0.4)
			trayTop = math.max(trayTop, topAt(tray, x, z))
		end
	end
end
-- the model's pivot is its PrimaryPart (Root, at the bottom), not WorldPivot: hand the client the floor's height above it
lab:SetAttribute("TrayFloor", trayTop - tray:GetPivot().Y)
lab:SetAttribute("TrayMid", Vector3.new(tmid.X - tray:GetPivot().X, 0, tmid.Z - tray:GetPivot().Z))

-- a customer table across the aisle from the pass
local TABLE = Vector3.new(32, 60, 548)
local tableM = ModelBuild(require(Models.CheckTableData), CFrame.new(TABLE), "CustomerTable")
tableM.Parent = lab
local tableTop = topAt(tableM, TABLE.X, TABLE.Z)
local clo, chi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, b in visible(tableM) do local e = extent(b); clo, chi = clo:Min(b.Position - e), chi:Max(b.Position + e) end
lab:SetAttribute("TableAt", Vector3.new(TABLE.X, tableTop, TABLE.Z))
lab:SetAttribute("PlateSize", hi - lo)

lab:SetAttribute("PlateBed", bed)
lab:SetAttribute("PlateTop", top)
lab:SetAttribute("PlateMid", mid)
return string.format("plate mid %s bed %.2f top %.2f | tray %s top %.2f | table top %.2f size %s", tostring(mid), bed, top,
	tostring(thi - tlo), trayTop, tableTop, tostring(chi - clo))
