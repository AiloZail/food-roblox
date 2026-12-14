-- Playable lab: skewer prawns by hand (2026-12-14, user: "ให้คนอะจัดท่าเอาเองดีไหมอะ ให้พลิกเองไรงี้จะเสียบไม้ก็เล็งให้ตรง" -> "ลอง")
-- Needs workspace.Lab_Skewer (design/mock/skewer_lab.luau + PrawnRaw1..3 on the board). Put this as a LocalScript in
-- StarterPlayer.StarterPlayerScripts named SkewerPlayLab; it does nothing when the lab is missing. Lab only, not game code.
-- Controls (mouse or touch, no text anywhere):
--   drag a prawn          -> move it (drops onto the board or the counter, snaps into a row with prawns near the same line)
--   tap a prawn           -> turn it 90 degrees
--   drag the skewer       -> aim (chalk dashes show the line, prawns it will go through get a white outline)
--   let go of the skewer  -> stab: prawns on the line stick (green = across the body and centred, yellow = edge or lengthwise)
-- After a stab the skewer lifts to show the prawns and goes back to the counter loaded. Grill step (2026-12-14, user:
-- "มันต้องพลิกดูเอาควันเปลี่ยนสี + ขอบสัมขึ้น ด้วยก็ได้"):
--   tap it on the grill   -> flip (roll half a turn) to look at / cook the other side
--   smoke: thin white -> thick warm grey (underside cooked) -> dark (burning) · orange creeps up the edges · too long = burnt
-- Stations (2026-12-14, user: "อยากให้หยิบของออกจาก อุปกรณ์นั้นก่อนแล้วก็ย้ายไปเพื่อทำต่อในอีกอุปกรณ์อะ" -> "หยิบออกและก็อยู่ในมืออะ"):
--   left click only, no keys (user 2026-12-14: "เราจะเน้นคลิกซ้ายอะไม่กดปุ่มอะ"):
--   the player walks freely. Aim at the board or the grill: it glows with everything that belongs to it (user 2026-12-14:
--   "ตอนเราเลือก จะให้อุปกรณ์หรือทุกอย่างที่มันเกี่ยวอะแบบอุปรณ์วัตถุดิยให้มันเรืองแสงอะ"), left click -> the camera
--   zooms in on it and the player stands still there.
--   tap the loaded skewer on the counter -> it goes into the hand, the camera comes back, walk it to the grill
--   click the grill with it in hand -> it hovers over the grate under the pointer, tap the grate -> it lies down
--   it keeps cooking while the player walks away · drag it off the grate -> into the hand again
--   click the board holding a cooked skewer -> it is put down on the counter to show the result, then a new round
--   walk (WASD / stick) while zoomed -> leave the station
-- Plating A (user 2026-12-14: "แบบ A น้ำจิ้มมันต้องเป็น seafood ไทยนะ"; needs design/mock/plate_station_lab.luau):
--   click the plate holding the skewer -> it hovers over the plate, click -> the whole skewer lies on the plate and the
--   Thai seafood sauce bowl drops onto the plate's corner (serving A: one plate carries both)
--   click the finished plate -> it goes into both hands -> walk to the pass (ServeCounter) -> click -> the plate goes onto
--   the big tray there (2 x 2, up to 4) and a new round starts. A group's dishes must arrive together (GDD), so:
--   empty hands, click the pass -> the whole tray comes up -> walk to the customer table -> the tray is never put on the
--   table: it stays in the hands and each click takes one plate off it onto the table (user 2026-12-14 "เราจะไม่วางถาดใน
--   โต๊ะลูกค้าเราจะถือเฉยๆและค่อยหยิบทีละจาน"). Once the tray is empty the table is cleared a moment later (stand-in for
--   eating) and the empty tray goes back with a click on the pass (user "A ถาด", "แบบ A แหละ").
--   Hands full (a plate or the tray): the board and the grill do not answer a click · click the finished plate -> cleared, a new round
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local lab = workspace:WaitForChild("Lab_Skewer", 5)
if not lab then return end
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")
-- the lab is far from spawn: set lab.ModelStreamingMode = Persistent in Edit, and wait until its parts are here
for _, n in { "Board", "Skewer", "Counter", "PrawnRaw1", "PrawnRaw2", "PrawnRaw3" } do lab:WaitForChild(n, 10) end
while not (lab.Board.PrimaryPart and lab.Counter.PrimaryPart and lab.Skewer.PrimaryPart) do task.wait(0.1) end
task.wait(1)

-- skewer in the hand (user 2026-12-14: "ไม้ถือไว้ปลายแหลมไว้ด้านบนสิเป็นมุมทะแยงอะ"): diagonal, sharp tip up and to the left,
-- the handle low on the right where the hand would hold it. Camera space; the model's tip end is its -X.
local HAND_TIP_DIR = Vector3.new(-0.45, 0.88, -0.15).Unit
local HAND_X = -HAND_TIP_DIR -- model +X runs from the tip to the handle
local HAND_Y = (Vector3.zAxis - HAND_X * HAND_X.Z).Unit -- the prawns' flat side (the skewer's +Y) faces the camera
local T = {
	BoardR = 1.05, -- usable radius of the round board (studs)
	TrayX = -2.55, TrayDZ = { -1.15, 0, 1.15 }, -- raw prawns wait on the counter left of the board
	RestTip = Vector3.new(0.95, 0, 0.8), -- skewer rest: tip position relative to the board centre (front right, whole stick on the counter)
	Gravity = 60, FallSpin = 9, LieTime = 0.9, -- prawn pushed off the counter: falls to the floor, lies there, then comes back to the tray
	AimTipX = 1.45, ThrustTipX = -1.35, -- tip x relative to the board centre before and after the stab
	PierceY = 0.18, -- skewer height above the board top: a PrawnRaw on its side is 0.35 tall, body 0.05..0.30 (measured in game)
	AimRangeZ = 1.0,
	LaneSnap = 0.22, -- drop within this of another prawn's line -> same line
	GoodFrac = 0.4, HitFrac = 0.9, -- |offset| / half depth of the prawn: under Good = centred, under Hit = sticks
	ThrustTime = 0.13, LiftTime = 0.45, ShowTime = 1.3,
	DragPixels = 8, HeldLift = 0.45,
	Hands = false, -- user 2026-12-14 "ตัดมือออกไปก่อน": tools only, no player arms
	TipLocal = -1.30, HandleLocal = 1.37, -- Skewer model: tip and handle end on local X
	-- grill
	CookBase = 0.4, -- doneness per second at the grate; underside parts sit ~0.1 up (heat ~0.5) -> cooked ~5 s, starts burning ~7.5 s, black ~11 s
	HeatFalloff = 0.35, -- studs above the grate where heat reaches the minimum (a prawn on its side is 0.35 tall)
	HeatMin = 0.06, -- the top side still cooks a little: that is the orange creeping up the edges
	BurnStart = 1.5, BurnFull = 2.2, -- doneness: cooked 1..1.5, then browns to burnt by 2.2
	FlipTime = 0.28, FlipHop = 0.35, CarryLift = 0.6, ResultTime = 2.0,
	Rim = { LG = 0.9, LJ = 0.9, AN = 0.9, AD = 0.9, SP = 0.9, UB = 0.9 }, RimShell = 0.35, -- top side colour as a share of the underside
	GrillCamX = -0.2, -- camera over the grill, same framing as over the board
	ZoomSpeed = 8, -- camera blend into a station per second
	PlateR = 1.1, -- studs from the plate centre that count as on the plate
	PlateShift = 0.3, -- the skewer lies this far left of the plate centre so the sauce bowl has the right-hand corner
	DishHold = CFrame.new(0, -1.2, -2.7), -- the plate bed from the eye, level, while carried (user 2026-12-14: "ต่ำลงหน่อย")
	DishR = 1.1, -- the carried plate's reach around its centre, for lifting it over what is under it
	DishLiftSpeed = 14, -- how fast it rises over a counter top / eases back down
	EatTime = 3, -- once the last plate is on the table it stays this long, then the table is cleared (stand-in for eating)
	-- the tray floor's centre from the eye while carried: low, at the waist, so every plate on it shows (user 2026-12-14
	-- "ถาดต้องต่ำอีกให้เห็นทุกจานอะ"; was 0, -1.2, -3.4 and the near row hid the far one)
	TrayHold = CFrame.new(0, -2.3, -3.1),
	TrayR = 2.4, -- the carried tray's reach around its centre, for lifting it over what is under it
	TrayTurn = math.rad(35), -- the tray turns with the view only past this: inside it the dot can move over the plates to pick one
	TrayBack = 1.8, -- up to this far the low tray is pulled in toward the body before a table or counter makes it rise
	TraySlot = { Vector3.new(-1, 0, -1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(1, 0, 1) }, -- far row first
	DipDrop = 0.7, DipPopTime = 0.35, -- the sauce bowl drops in from this high, this fast, when the skewer is plated
	StepBack = 1.5, -- studs the player steps back from a station on leaving (else the hand is inside the counter)
	ClickRange = 7, -- studs: how close to a station a click works
	HandTip = CFrame.fromMatrix(Vector3.new(0.45, 0.1, -3.3), HAND_X, HAND_Y),
}
local COOK = { -- picked from design/refs/food/states-2-prawn-fish.jpg (same as design/mock/prawn_cook_lab.luau)
	cooked = { B1 = "b4472d", B2 = "e67856", B3 = "8f3a24", BK = "6a2c1c", YL = "e0a188", SP = "6a2c1c", UB = "f1dbd6",
		LG = "e67856", LJ = "b4472d", AN = "e67856", AD = "b4472d" },
	burnt = { B1 = "3c271d", B2 = "614638", B3 = "201510", BK = "201510", YL = "4b3429", SP = "201510", UB = "8f7a6b",
		LG = "4b3429", LJ = "361b10", AN = "3c271d", AD = "201510" },
}

local cam = workspace.CurrentCamera
local board, skewer = lab.Board, lab.Skewer
local BC = board.PrimaryPart.Position
local TOP = BC.Y + 0.62
local COUNTER = lab.Counter:GetPivot().Y + 3.72
local GRILL = lab:WaitForChild("Grill", 10)
local G = { lo = Vector3.zero, hi = Vector3.zero }
do -- the grate (parts named GR): top height and area
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in GRILL:GetChildren() do
		if b:IsA("BasePart") and b.Name == "GR" then
			local c, s2 = b.CFrame, b.Size / 2
			local e = Vector3.new(
				math.abs(c.RightVector.X) * s2.X + math.abs(c.UpVector.X) * s2.Y + math.abs(c.LookVector.X) * s2.Z,
				math.abs(c.RightVector.Y) * s2.X + math.abs(c.UpVector.Y) * s2.Y + math.abs(c.LookVector.Y) * s2.Z,
				math.abs(c.RightVector.Z) * s2.X + math.abs(c.UpVector.Z) * s2.Y + math.abs(c.LookVector.Z) * s2.Z)
			lo, hi = lo:Min(c.Position - e), hi:Max(c.Position + e)
		end
	end
	G.lo, G.hi, G.top = lo, hi, hi.Y
	G.mid = (lo + hi) / 2
	G.slots = { lo.Z + (hi.Z - lo.Z) * 0.3, lo.Z + (hi.Z - lo.Z) * 0.7 } -- two skewers side by side
end
local PLATE, DIP = lab:WaitForChild("Plate", 10), lab:WaitForChild("SeafoodDip", 10)
local PB = { bed = lab:GetAttribute("PlateBed"), mid = lab:GetAttribute("PlateMid"), top = lab:GetAttribute("PlateTop") }
local DIP_BASE = DIP:GetPivot()
local PLATE_BASE = PLATE:GetPivot()
local SERVE_COUNTER = lab:WaitForChild("ServeCounter", 10)
local SERVE_AT = lab:GetAttribute("ServeAt")
local TRAY = lab:WaitForChild("PassTray", 10)
local TRAY_BASE = TRAY:GetPivot()
local CUSTOMER_TABLE = lab:WaitForChild("CustomerTable", 10)
local TABLE_AT = lab:GetAttribute("TableAt")
local PLATE_SIZE = lab:GetAttribute("PlateSize")
local TRAY_FLOOR = CFrame.new(lab:GetAttribute("TrayMid") + Vector3.new(0, lab:GetAttribute("TrayFloor"), 0)) -- from the pivot
local trayDishes = {} -- finished plates sitting on the tray (clones), in slot order; attribute Slot = the tray spot
local tableDishes = {} -- plates taken off the tray onto the customer table
local function overPlate(p) return Vector2.new(p.X - PB.mid.X, p.Z - PB.mid.Z).Magnitude < T.PlateR end
local function overGrill(p) return p.X > G.lo.X + 0.2 and p.X < G.hi.X - 0.2 and p.Z > G.lo.Z and p.Z < G.hi.Z end

local function visibleParts(m)
	local list = {}
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 and b.Name ~= "Root" and not b.Name:find("^B_") then table.insert(list, b) end
	end
	return list
end
local function worldBox(parts)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in parts do
		local c, s = b.CFrame, b.Size / 2
		local e = Vector3.new(
			math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z,
			math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z,
			math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z)
		lo, hi = lo:Min(c.Position - e), hi:Max(c.Position + e)
	end
	return lo, hi
end

-- prawns: pivot moved to the middle of the body so turning spins in place
local prawns = {}
for i = 1, 3 do
	local m = lab:FindFirstChild("PrawnRaw" .. i)
	if m then
		local parts = visibleParts(m)
		local lo, hi = worldBox(parts)
		local mid = (lo + hi) / 2
		m.WorldPivot = CFrame.new(mid) * m:GetPivot().Rotation
		local hl = Instance.new("Highlight")
		hl.FillTransparency, hl.OutlineTransparency, hl.Enabled = 1, 0, false
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.Parent = m
		local cook = {}
		for _, b in parts do
			local code = b.Name:sub(1, -2)
			if COOK.cooked[code] then table.insert(cook, { b = b, code = code, raw = b.Color, d = 0 }) end
		end
		local att0 = Instance.new("Attachment")
		att0.Parent = m.PrimaryPart
		att0.WorldPosition = mid
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
		smoke.Rate, smoke.Lifetime, smoke.Speed = 0, NumberRange.new(1.0, 1.6), NumberRange.new(1.2, 2.0)
		smoke.SpreadAngle, smoke.Acceleration = Vector2.new(12, 12), Vector3.new(0, 0.8, 0)
		smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1.6) })
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.6, 0.6), NumberSequenceKeypoint.new(1, 1) })
		smoke.LightEmission, smoke.LightInfluence, smoke.EmissionDirection = 0, 1, Enum.NormalId.Top
		smoke.Parent = att0
		table.insert(prawns, {
			m = m, base = m:GetPivot().Rotation, half = (hi - lo) / 2, seat = mid.Y - lo.Y,
			pos = Vector3.new(mid.X, 0, mid.Z), yaw = 0, shown = 0, lift = 0, hl = hl, cook = cook, smoke = smoke,
		})
	end
end

local function onBoard(p) return Vector2.new(p.X - BC.X, p.Z - BC.Z).Magnitude < T.BoardR + 0.15 end
local CB_CF, CB_SIZE = lab.Counter:GetBoundingBox()
local function onCounter(p) -- centre over the counter top (studs): otherwise nothing holds it up
	local l = CB_CF:PointToObjectSpace(Vector3.new(p.X, CB_CF.Y, p.Z))
	return math.abs(l.X) < CB_SIZE.X / 2 and math.abs(l.Z) < CB_SIZE.Z / 2
end
local FLOOR = lab.Floor.Position.Y + lab.Floor.Size.Y / 2
local function surfaceAt(p) return if onBoard(p) then TOP elseif onCounter(p) then COUNTER else FLOOR end
local function halfXZ(pr) -- half extents on the counter plane at the current quarter turn
	local odd = math.round(pr.yaw / (math.pi / 2)) % 2 == 1
	return if odd then pr.half.Z else pr.half.X, if odd then pr.half.X else pr.half.Z
end

local function resetRound()
	for i, pr in prawns do
		pr.pinned, pr.held, pr.fall = nil, false, nil
		pr.pos = Vector3.new(BC.X + T.TrayX + (math.random() - 0.5) * 0.2, 0, BC.Z + T.TrayDZ[i] - 0.3)
		pr.yaw = math.random(0, 3) * math.pi / 2
		pr.shown = pr.yaw
		pr.hl.Enabled = false
		pr.hl.FillTransparency = 1
		pr.smoke.Rate = 0
		for _, c in pr.cook do c.d = 0; c.b.Color = c.raw end
	end
end

-- skewer state
-- modes: rest | aim | thrust | lift | back | loaded (on the counter with prawns) | hand (held, walking) | hover (from the
-- hand, over the grill) | carry | grill | flip | result | drop
-- S.at: nil (walking) | "board" | "grill" (zoomed in at that station)
local S = { mode = "rest", tip = BC + T.RestTip, aimZ = BC.Z, t = 0, roll = 0, rollShown = 0, at = nil, tray = "pass", trayT = 0 }
S.tip = Vector3.new(S.tip.X, COUNTER + 0.05, S.tip.Z)
local restTip = S.tip
local function skewerCF(tip, roll) return CFrame.new(tip) * CFrame.Angles(roll or 0, 0, 0) * CFrame.new(-T.TipLocal, 0, 0) end
local function stuckCount() local n = 0 for _, pr in prawns do if pr.pinned then n += 1 end end return n end
local function nearStick(p) return p.X > S.tip.X - 0.3 and p.X < S.tip.X + 2.8 and math.abs(p.Z - S.tip.Z) < 0.45 end

-- chalk dashes for aiming
local dashes = {}
for i = 1, 14 do
	local d = Instance.new("Part")
	d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
	d.Size = Vector3.new(0.11, 0.035, 0.035)
	d.Material, d.Color, d.Transparency = Enum.Material.Neon, Color3.fromRGB(255, 244, 200), 1
	d.Name = "AimDash"
	d.Parent = lab
	dashes[i] = d
end

local function wouldHit(pr, z)
	if pr.held or pr.pinned or pr.fall or not onBoard(pr.pos) then return nil end
	local hx, hz = halfXZ(pr)
	local dz = math.abs(z - pr.pos.Z)
	if dz > hz * T.HitFrac then return nil end
	local across = hz > hx
	return if across and dz < hz * T.GoodFrac then "good" else "ok"
end

-- hands follow the props (IKControl on the player's own avatar)
local function ik(name, side, att)
	local k = hum:FindFirstChild(name) or Instance.new("IKControl")
	k.Name, k.Type = name, Enum.IKControlType.Position
	k.ChainRoot, k.EndEffector = char:FindFirstChild(side .. "UpperArm"), char:FindFirstChild(side .. "Hand")
	k.Target, k.SmoothTime, k.Enabled = att, 0.05, false
	k.Parent = hum
	return k
end
local function att(name)
	local a = workspace.Terrain:FindFirstChild(name) or Instance.new("Attachment")
	a.Name, a.Parent = name, workspace.Terrain
	return a
end
local gripR, gripL = att("SkewerGripR"), att("SkewerGripL")
local ikR, ikL -- an arm shows only while its hand is doing something
ikR, ikL = ik("RightHandIK", "Right", gripR), ik("LeftHandIK", "Left", gripL)

-- input, in board-plane points so it can be driven by tests too
local press -- { kind = "prawn"|"skewer", pr, startScreen, moved }
local function pointOnPlane(screen, isTouch)
	local ray = if isTouch then cam:ScreenPointToRay(screen.X, screen.Y) else cam:ViewportPointToRay(screen.X, screen.Y)
	local planeY = if S.at == "grill" then G.top elseif S.at == "plate" then PB.bed else TOP -- the surface being worked on
	local t = (planeY - ray.Origin.Y) / ray.Direction.Y
	return ray.Origin + ray.Direction * t
end

local API = {}
local leaveStation -- set below
local function snapToGrate(p)
	local z = if math.abs(p.Z - G.slots[1]) < math.abs(p.Z - G.slots[2]) then G.slots[1] else G.slots[2]
	S.mode = "grill"
	S.tip = Vector3.new(math.clamp(p.X - 1.3, G.lo.X + 0.15, G.hi.X - 3.0), G.top + T.PierceY, z)
end
function API.down(p, screen)
	if not S.at then return end -- walking: hands are for carrying
	if S.mode == "thrust" or S.mode == "lift" or S.mode == "flip" or S.mode == "result" or S.mode == "drop" or S.mode == "hand" then return end
	if S.at == "plate" then
		if S.mode == "hover" then
			if overPlate(p) then -- the whole skewer lies on the plate, the sauce drops in beside it
				S.mode = "plated"
				S.tip = Vector3.new(PB.mid.X - 1.33 - T.PlateShift, PB.bed + T.PierceY, PB.mid.Z)
				S.dipT = 0
			end
		elseif S.mode == "plated" and overPlate(p) then -- pick the finished plate up: it goes into both hands
			takeDish()
			leaveStation()
		end
		return
	end
	if S.at == "grill" then
		if S.mode == "hover" then
			if overGrill(p) then snapToGrate(p) end
		elseif S.mode == "grill" and nearStick(p) then
			press = { kind = "grillstick", start = screen or Vector2.zero, moved = false }
		end
		return
	end
	if S.mode == "loaded" and nearStick(p) then -- take it out of the station: it goes into the hand
		S.mode = "hand"
		leaveStation()
		return
	end
	local best, bd = nil, 0.6
	for _, pr in prawns do
		if not pr.pinned and not pr.fall then
			local d = Vector2.new(p.X - pr.pos.X, p.Z - pr.pos.Z).Magnitude
			if d < bd then best, bd = pr, d end
		end
	end
	if best then
		press = { kind = "prawn", pr = best, start = screen or Vector2.zero, moved = false }
		return
	end
	local sx0 = S.tip.X
	if p.X > sx0 - 0.3 and p.X < sx0 + 2.7 and math.abs(p.Z - S.tip.Z) < 0.4 then
		press = { kind = "skewer" }
		S.mode = "aim"
		S.aimZ = math.clamp(p.Z, BC.Z - T.AimRangeZ, BC.Z + T.AimRangeZ)
	end
end
function API.move(p, screen)
	if S.mode == "hover" then S.carry = p end
	if not press then return end
	if press.kind == "prawn" then
		if not press.moved and (not screen or (screen - press.start).Magnitude > T.DragPixels) then
			press.moved, press.pr.held = true, true
		end
		if press.moved then press.pr.pos = Vector3.new(p.X, 0, p.Z) end
	elseif press.kind == "skewer" then
		S.aimZ = math.clamp(p.Z, BC.Z - T.AimRangeZ, BC.Z + T.AimRangeZ)
	elseif press.kind == "carry" then
		S.carry = p
	elseif press.kind == "grillstick" then
		if not press.moved and (not screen or (screen - press.start).Magnitude > T.DragPixels) then
			press.moved = true
			press.kind, S.mode, S.carry = "carry", "carry", p -- lifted off the grill
		end
	end
end
function API.up()
	if not press then return end
	local pr = press.pr
	if press.kind == "prawn" then
		if not press.moved then
			pr.yaw += math.pi / 2
		else
			pr.held = false
			local p = pr.pos
			local d = Vector2.new(p.X - BC.X, p.Z - BC.Z)
			if d.Magnitude < T.BoardR + 0.45 and d.Magnitude > T.BoardR then -- near the edge: pull onto the board
				d = d.Unit * T.BoardR
				p = Vector3.new(BC.X + d.X, 0, BC.Z + d.Y)
			end
			if onBoard(p) then
				for _, o in prawns do
					if o ~= pr and not o.pinned and onBoard(o.pos) and math.abs(o.pos.Z - p.Z) < T.LaneSnap then
						p = Vector3.new(p.X, 0, o.pos.Z)
						break
					end
				end
			end
			pr.pos = p
			if not onCounter(p) then -- let go past the edge: it drops
				pr.fall = { y = COUNTER + pr.seat + pr.lift, vy = 0, spin = 0, t = 0 }
			end
		end
	elseif press.kind == "skewer" then
		S.mode, S.t = "thrust", 0
	elseif press.kind == "grillstick" then -- tap: flip
		S.mode, S.t, S.rollFrom = "flip", 0, S.roll
		S.roll += math.pi
	elseif press.kind == "carry" then -- dragged off the grill
		local p = S.carry
		if overGrill(p) then
			snapToGrate(p)
		else -- taken off the grate: into the hand
			press = nil
			S.mode = "hand"
			leaveStation()
		end
	end
	press = nil
end
-- test hook (the Studio command bar runs in another _G): lab.SkewerPlayTest:Invoke("down"|"move"|"up"|"state", x, z)
local hook = lab:FindFirstChild("SkewerPlayTest") or Instance.new("BindableFunction")
hook.Name, hook.Parent = "SkewerPlayTest", lab
hook.OnInvoke = function(cmd, x, z)
	local p = Vector3.new(x or 0, TOP, z or 0)
	if cmd == "down" then API.down(p, nil) elseif cmd == "move" then API.move(p, nil) elseif cmd == "up" then API.up() end
	if cmd == "speed" then T.CookBase = x end
	if cmd == "board" or cmd == "grill" or cmd == "plate" or cmd == "serve" or cmd == "table" then API.enter(cmd) elseif cmd == "leave" then leaveStation() end
	if cmd == "click" and not S.at then local n = API.stationUnder(API.aimPoint(), false) if n then API.enter(n) end end
	local out = { S.mode, tostring(S.at), "under " .. tostring(S.under), "glow " .. (S.lit or ""), "tray " .. S.tray .. " " .. #trayDishes .. " table " .. #tableDishes, string.format("tip %.2f %.2f %.2f roll %d", S.tip.X, S.tip.Y, S.tip.Z, math.deg(S.roll) % 360) }
	for i, pr in prawns do
		local dn, up = 0, 0
		for _, c in pr.cook do dn = math.max(dn, c.d); up += c.d end
		out[#out + 1] = string.format("p%d %.2f %.2f yaw%d%s%s%s cook max %.2f avg %.2f", i, pr.pos.X, pr.pos.Z, math.deg(pr.yaw) % 360,
			pr.held and " held" or "", pr.pinned and (" pinned:" .. tostring(pr.quality)) or "", onBoard(pr.pos) and " board" or "",
			dn, up / math.max(1, #pr.cook))
	end
	return table.concat(out, " | ")
end

local lastScreen, lastTouch
UIS.InputBegan:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
		lastTouch = io.UserInputType == Enum.UserInputType.Touch
		lastScreen = if lastTouch then Vector2.new(io.Position.X, io.Position.Y) else UIS:GetMouseLocation()
		if not S.at then -- walking: a click on a station steps up to it (first person: the aim dot, not the hidden mouse)
			local name = API.stationUnder(if lastTouch then lastScreen else API.aimPoint(), lastTouch) -- an item: its station
			if name then API.enter(name) end
			return
		end
		API.down(pointOnPlane(lastScreen, lastTouch), lastScreen)
	end
end)
UIS.InputChanged:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then
		lastTouch = io.UserInputType == Enum.UserInputType.Touch
		lastScreen = if lastTouch then Vector2.new(io.Position.X, io.Position.Y) else UIS:GetMouseLocation()
		API.move(pointOnPlane(lastScreen, lastTouch), lastScreen)
	end
end)
UIS.InputEnded:Connect(function(io)
	if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then API.up() end
end)

-- stations: walk up, left click it, the camera zooms in looking down at 45 degrees and the player stands still there
local STAND_Y = lab.Counter:GetPivot().Y + hum.HipHeight + hrp.Size.Y / 2
local STATION = {
	board = {
		spot = CFrame.new(BC.X, STAND_Y, BC.Z + 2.0),
		cam = CFrame.lookAt(Vector3.new(BC.X - 0.2, TOP + 3.6, BC.Z + 3.4), Vector3.new(BC.X - 0.4, TOP - 0.2, BC.Z + 0.3)),
		at = Vector3.new(BC.X, TOP, BC.Z),
	},
	grill = {
		spot = CFrame.new(G.mid.X, STAND_Y, G.hi.Z + 2.0),
		cam = CFrame.lookAt(Vector3.new(G.mid.X + T.GrillCamX, G.top + 3.6, G.mid.Z + 3.4),
			Vector3.new(G.mid.X + T.GrillCamX, G.top - 0.2, G.mid.Z + 0.3)),
		at = Vector3.new(G.mid.X, G.top, G.mid.Z),
	},
	serve = { -- the pass, no zoom: a plate in hand goes onto the tray; empty hands take the tray
		spot = CFrame.new(SERVE_AT.X, STAND_Y, SERVE_AT.Z + 2.0),
		at = SERVE_AT,
	},
	table = { -- the customer table, no zoom: the tray is set down here
		spot = CFrame.new(TABLE_AT.X, STAND_Y, TABLE_AT.Z + 3.0),
		at = TABLE_AT,
	},
	plate = {
		spot = CFrame.new(PB.mid.X, STAND_Y, PB.mid.Z + 2.0),
		cam = CFrame.lookAt(PB.mid + Vector3.new(0.45, 3.6, 3.4), PB.mid + Vector3.new(0.35, -0.2, 0.3)), -- plate + sauce
		at = Vector3.new(PB.mid.X, PB.bed, PB.mid.Z),
	},
}
local savedCamMode, savedFov = player.CameraMode, cam.FieldOfView
local armSide = { RightUpperArm = "R", RightLowerArm = "R", RightHand = "R", LeftUpperArm = "L", LeftLowerArm = "L", LeftHand = "L" }
-- the counter is furniture, not part of the board (user 2026-12-14: "โตีะกับเขืองเป็นอุปกรณ์แยกจากันนะไม่ใช่ชิ้นเดียวกัน"):
-- only the board itself is clicked and glows
STATION.board.models = { board }
STATION.grill.models = { GRILL }
STATION.plate.models = { PLATE }
STATION.serve.models = { SERVE_COUNTER }
STATION.table.models = { CUSTOMER_TABLE }
-- look-at glow, same as the game's (Config Icons.Glow: white, fill 0.88, outline 0.1): the station and what belongs to it
local GLOW = { Color = Color3.fromRGB(255, 255, 255), Fill = 0.88, Outline = 0.1 }
local glows = {}
local function glowSet(models)
	for i, m in models do
		local h = glows[i]
		if not h then
			h = Instance.new("Highlight")
			h.FillColor, h.OutlineColor = GLOW.Color, GLOW.Color
			h.FillTransparency, h.OutlineTransparency = GLOW.Fill, GLOW.Outline
			h.DepthMode = Enum.HighlightDepthMode.Occluded
			h.Parent = cam
			glows[i] = h
		end
		h.Adornee, h.Enabled = m, true
	end
	for i = #models + 1, #glows do glows[i].Enabled = false end
	local names = {}
	for _, m in models do table.insert(names, m.Name) end
	S.lit = table.concat(names, ",")
end
local function skewerAt() -- which station the skewer (and the prawns on it) belongs to now; "hand" while carried
	if S.mode == "plated" then return "plate" end
	if S.mode == "dish" then return "dish" end
	if S.mode == "hover" then return S.at or "grill" end
	if S.mode == "grill" or S.mode == "flip" then return "grill" end
	if S.mode == "hand" then return "hand" end
	return "board"
end
local function related(name) -- the station's own model, then its food and tools
	local list = { STATION[name].models[1] }
	local where = skewerAt()
	local withSkewer = where == name or (where == "hand" and name ~= "board") -- held: it glows with where it can go
	if name == "serve" then table.insert(list, TRAY) end -- the tray and the plates on it
	if name == "table" and S.tray == "held" and #trayDishes > 0 then -- the one plate a click takes (user "เลือกต้อง highlight")
		table.insert(list, S.pick or trayDishes[#trayDishes])
	end
	if where == "dish" then -- the whole plate goes with the skewer
		if name == "serve" or name == "plate" then
			table.insert(list, PLATE)
			table.insert(list, DIP)
			withSkewer = true
		end
	elseif name == "plate" and S.dipT then
		table.insert(list, DIP)
	end
	if withSkewer then table.insert(list, skewer) end
	for _, pr in prawns do
		if (pr.pinned and withSkewer) or (not pr.pinned and name == "board" and not pr.fall) then table.insert(list, pr.m) end
	end
	return list
end
-- model boxes are CanQuery off (built that way to keep the place light): pick by the ray against each station's bounding box
for _, st in STATION do
	st.boxes = {}
	for _, m in st.models do
		local cf, size = m:GetBoundingBox()
		table.insert(st.boxes, { cf = cf, half = size / 2 })
	end
end
local function rayBox(origin, dir, box) -- distance along the ray to an oriented box, or nil
	local o, d = box.cf:PointToObjectSpace(origin), box.cf:VectorToObjectSpace(dir)
	local tmin, tmax = 0, math.huge
	for _, ax in { "X", "Y", "Z" } do
		local h, oa, da = box.half[ax], o[ax], d[ax]
		if math.abs(da) < 1e-6 then
			if math.abs(oa) > h then return nil end
		else
			local t1, t2 = (-h - oa) / da, (h - oa) / da
			if t1 > t2 then t1, t2 = t2, t1 end
			tmin, tmax = math.max(tmin, t1), math.min(tmax, t2)
			if tmin > tmax then return nil end
		end
	end
	return tmin
end
local function skewerSet() -- the skewer with whatever is on it
	local list = { skewer }
	for _, pr in prawns do if pr.pinned then table.insert(list, pr.m) end end
	return list
end
-- walking: food and tools glow on their own when pointed at (user 2026-12-14: "ชี้ไปที่กุเงยังไม่เรืองแสงอะ วัตถุดิบด้วย");
-- returns the station a click there steps up to, and what glows
local function itemUnder(ray)
	local best, bestT, glow = nil, 40, nil
	local function try(m, station, set)
		local cf, size = m:GetBoundingBox()
		local t = rayBox(ray.Origin, ray.Direction, { cf = cf, half = size / 2 })
		if t and t < bestT then best, bestT, glow = station, t, set end
	end
	for _, pr in prawns do
		if not pr.pinned and not pr.fall then try(pr.m, "board", { pr.m }) end
	end
	if S.mode ~= "hand" and S.mode ~= "hover" and S.mode ~= "dish" then try(skewer, skewerAt(), skewerSet()) end
	return best, glow
end
-- what a click on a station can do with what is in the hands now
function canUse(name)
	if S.tray == "held" then -- the pass takes the tray back; the table takes the plates off it one at a time
		return name == "serve" or (name == "table" and #trayDishes > 0 and #tableDishes < #T.TraySlot)
	end
	if S.mode == "dish" then return name == "plate" or (name == "serve" and #trayDishes < 4) end
	if name == "table" then return false end
	if name == "serve" then return S.mode ~= "hand" and #trayDishes > 0 end -- empty hands: take the loaded tray
	return true
end
local function stationUnder(screen, isTouch) -- the station the pointer is on, if the player is close enough to use it
	local ray = if isTouch then cam:ScreenPointToRay(screen.X, screen.Y) else cam:ViewportPointToRay(screen.X, screen.Y)
	local function near(name)
		local at = STATION[name].at
		return Vector2.new(hrp.Position.X - at.X, hrp.Position.Z - at.Z).Magnitude < T.ClickRange
	end
	S.pick = nil
	if S.tray == "held" and near("table") and canUse("table") then -- aiming at a plate on the tray picks that one
		-- where the ray meets the tray (the plates' bounding boxes take in their hidden parts, so not those): the plate
		-- whose spot is nearest that point
		local floor = TRAY:GetPivot() * TRAY_FLOOR * CFrame.new(0, 0.25, 0)
		local bestD = nil
		if ray.Direction.Y < -1e-3 then
			local hit = ray.Origin + ray.Direction * ((floor.Y - ray.Origin.Y) / ray.Direction.Y)
			local l = floor:PointToObjectSpace(hit)
			if math.abs(l.X) < 3.15 and math.abs(l.Z) < 2.3 then
				local bd = math.huge
				for _, d in trayDishes do
					local c = slotOffset(T.TraySlot[d:GetAttribute("Slot")]).Position
					local dd = (Vector2.new(l.X, l.Z) - Vector2.new(c.X, c.Z)).Magnitude
					if dd < bd and dd < 1.6 then bestD, bd = d, dd end -- on an empty spot: none
				end
			end
		end
		if bestD then
			S.pick = bestD
			return "table", { bestD, STATION.table.models[1] }
		end
	end
	local item, glow = itemUnder(ray)
	if item then
		if near(item) and canUse(item) then return item, glow end
		return nil, nil
	end
	local best, bestT = nil, 40
	for name, st in STATION do
		for _, box in st.boxes do
			local t = rayBox(ray.Origin, ray.Direction, box)
			if t and t < bestT then best, bestT = name, t end
		end
	end
	if not best or not near(best) or not canUse(best) then return nil, nil end
	return best, related(best)
end
API.stationUnder = stationUnder
function API.aimPoint() -- first person locks the mouse to the middle of the screen: aim from the dot
	return if UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then cam.ViewportSize / 2 else UIS:GetMouseLocation()
end

function API.enter(name)
	if S.at then return end
	if not canUse(name) then return end
	if S.tray == "held" then -- no zoom
		if name == "table" then -- the aimed plate (else the nearest) onto the table's next spot; the tray stays in the hands
			local d = table.remove(trayDishes, table.find(trayDishes, S.pick) or #trayDishes)
			S.pick = nil
			local k, j = T.TraySlot[d:GetAttribute("Slot")], T.TraySlot[#tableDishes + 1]
			d.WorldPivot = TRAY:GetPivot() * TRAY_FLOOR * slotOffset(k)
			d:PivotTo(CFrame.new(TABLE_AT) * slotOffset(j))
			d.Parent = lab
			table.insert(tableDishes, d)
			if #trayDishes == 0 then S.trayT = 0 end -- the whole group is on the table
		else -- back on the pass
			TRAY:PivotTo(TRAY_BASE)
			S.tray = "pass"
		end
		return
	end
	if S.mode == "dish" then -- no zoom: set the plate down where it was clicked
		if name == "serve" then
			dishOntoTray()
		elseif name == "plate" then
			setDish(CFrame.new(PB.mid.X, PB.bed, PB.mid.Z))
			S.mode = "plated"
		end
		return
	end
	if name == "serve" then -- empty hands at the pass: the loaded tray comes up
		S.tray, S.trayYaw = "held", nil
		return
	end
	S.at = name
	glowSet({})
	hrp.Anchored = true
	hrp.CFrame = STATION[name].spot
	if (name == "grill" or name == "plate") and S.mode == "hand" then -- bring what is in the hand over the grate / plate
		S.mode, S.carry = "hover", STATION[name].at
	elseif name == "board" and S.mode == "hand" then -- put it down on the counter by the board
		local cooked = false
		for _, pr in prawns do for _, c in pr.cook do if c.d > 0.1 then cooked = true end end end
		S.tip = Vector3.new(restTip.X, COUNTER + T.PierceY, restTip.Z)
		if cooked then S.mode, S.t = "result", 0 else S.mode = "loaded" end -- cooked: show it, then a new round
	end
end
function leaveStation()
	if not S.at then return end
	local from = STATION[S.at]
	S.at = nil
	press = nil
	if S.mode == "hover" then S.mode = "hand" end -- walked off still holding it
	hrp.CFrame = from.spot * CFrame.new(0, 0, T.StepBack)
	hrp.Anchored = false
	-- first person hides the own body; the camera module only re-applies that when it changes, so put it back here
	local hide = if savedCamMode == Enum.CameraMode.LockFirstPerson then 1 else 0
	for _, p in char:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = hide end end
	player.CameraMode = savedCamMode
	cam.FieldOfView = savedFov
	cam.CameraType = Enum.CameraType.Custom
end

local function placeSkewer(cf) -- the skewer and the prawns on it
	skewer:PivotTo(cf)
	for _, pr in prawns do if pr.pinned then pr.m:PivotTo(cf * pr.pinned) end end
	return cf
end
-- the finished plate moves as one: plate, sauce bowl, skewer and prawns, kept where they sat relative to the plate bed
local dishRel
local function dishRoot() return CFrame.new(PB.mid.X, PB.bed, PB.mid.Z) end
function takeDish()
	local inv = dishRoot():Inverse()
	dishRel = { plate = inv * PLATE_BASE, dip = inv * DIP_BASE, skew = inv * skewerCF(S.tip, S.rollShown) }
	S.mode = "dish"
end
function setDish(cf)
	PLATE:PivotTo(cf * dishRel.plate)
	DIP:PivotTo(cf * dishRel.dip)
	placeSkewer(cf * dishRel.skew)
end
-- what the carried plate must ride over: counter tops, the grill. Held low it would sink into a counter when the player
-- walks up to one, so it rises to just above whatever is under it (and eases back down after)
local DISH_OVER = {}
for _, it in { { "Counter", COUNTER }, { "PlateCounter", COUNTER }, { "ServeCounter", COUNTER }, { "Grill" } } do
	local m = lab:FindFirstChild(it[1])
	if m then
		local cf, size = m:GetBoundingBox()
		table.insert(DISH_OVER, { lo = cf.Position - size / 2, hi = cf.Position + size / 2, y = it[2] or (cf.Y + size.Y / 2) })
	end
end
do -- the customer table: its top only (the whole model's box takes in the chairs and kept lifting the tray)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in CUSTOMER_TABLE:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 then
			local e = b.CFrame:VectorToWorldSpace(b.Size / 2)
			e = Vector3.new(math.abs(e.X), math.abs(e.Y), math.abs(e.Z))
			if math.abs(b.Position.Y + e.Y - TABLE_AT.Y) < 0.06 then lo, hi = lo:Min(b.Position - e), hi:Max(b.Position + e) end
		end
	end
	table.insert(DISH_OVER, { lo = lo, hi = hi, y = TABLE_AT.Y })
end
-- carried level in front of the eye, turning with the view, never inside a counter: `hold` from the eye, `r` its reach,
-- `under` how far its lowest point sits below the returned centre
local function heldCF(dt, hold, r, under)
	local look = cam.CFrame.LookVector
	local cf = CFrame.new(cam.CFrame.Position) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0) * hold
	local need = 0
	for _, o in DISH_OVER do
		local p = cf.Position
		local dx = math.max(o.lo.X - p.X, 0, p.X - o.hi.X)
		local dz = math.max(o.lo.Z - p.Z, 0, p.Z - o.hi.Z)
		if dx * dx + dz * dz < r * r then need = math.max(need, o.y + under + 0.03 - p.Y) end
	end
	S.dishLift = (S.dishLift or 0) + (need - (S.dishLift or 0)) * math.min(1, dt * T.DishLiftSpeed)
	return cf + Vector3.new(0, math.max(S.dishLift, 0), 0)
end
local function dishHeldCF(dt) return heldCF(dt, T.DishHold, T.DishR, PB.bed - PB.top) end
-- the tray stays low: in front of a table or counter it is first pulled in toward the body so it stops at the edge (the
-- plates on the table stay in view); only when that is not enough does it rise over the top like a plate does
local function trayHeldCF(dt)
	local look = cam.CFrame.LookVector
	local yaw = math.atan2(-look.X, -look.Z)
	local off = (yaw - (S.trayYaw or yaw) + math.pi) % (2 * math.pi) - math.pi
	if math.abs(off) > T.TrayTurn then S.trayYaw = yaw - math.sign(off) * T.TrayTurn end
	S.trayYaw = S.trayYaw or yaw
	local base = CFrame.new(cam.CFrame.Position) * CFrame.Angles(0, S.trayYaw, 0) * T.TrayHold
	local hx, hz = 3.15, 2.3 -- half the tray's footprint
	local function clear(cf)
		for _, o in DISH_OVER do
			if o.y > cf.Y - 0.4 then -- only what stands as high as the tray
				for _, u in { -1, 0, 1 } do
					for _, v in { -1, 0, 1 } do
						local q = cf:PointToWorldSpace(Vector3.new(u * hx, 0, v * hz))
						if q.X > o.lo.X and q.X < o.hi.X and q.Z > o.lo.Z and q.Z < o.hi.Z then return false end
					end
				end
			end
		end
		return true
	end
	local want = nil
	for d = 0, T.TrayBack + 0.01, 0.1 do
		if clear(base * CFrame.new(0, 0, d)) then want = d; break end
	end
	S.trayBack = (S.trayBack or 0) + ((want or 0) - (S.trayBack or 0)) * math.min(1, dt * T.DishLiftSpeed)
	if want then
		S.dishLift = (S.dishLift or 0) * math.max(0, 1 - dt * T.DishLiftSpeed)
		return base * CFrame.new(0, 0, S.trayBack) + Vector3.new(0, math.max(S.dishLift, 0), 0)
	end
	return heldCF(dt, T.TrayHold, T.TrayR, TRAY_BASE.Y - COUNTER) -- too close: over the top
end

-- the plate in hand goes onto the tray's next free slot: a still copy stays there, the station's own plate, bowl, skewer
-- and prawns go back for the next round
-- a 2 x 2 spot from the centre of a surface (the tray floor or the table top, both hold 4 plates), at the plate's bed
function slotOffset(k)
	return CFrame.new(k.X * (PLATE_SIZE.X + 0.12) / 2, PB.bed - PB.top, k.Z * (PLATE_SIZE.Z + 0.12) / 2)
end
function dishOntoTray()
	local slot = TRAY:GetPivot() * TRAY_FLOOR * slotOffset(T.TraySlot[#trayDishes + 1])
	setDish(slot)
	local copy = Instance.new("Model")
	copy.Name = "TrayDish" .. (#trayDishes + 1)
	copy:SetAttribute("Slot", #trayDishes + 1)
	for _, m in { PLATE, DIP, skewer } do m:Clone().Parent = copy end
	for _, pr in prawns do if pr.pinned then pr.m:Clone().Parent = copy end end
	for _, d in copy:GetDescendants() do
		if d:IsA("ParticleEmitter") or d:IsA("Highlight") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery = true, false, false end
	end
	copy.Parent = TRAY
	table.insert(trayDishes, copy)
	PLATE:PivotTo(PLATE_BASE)
	for _, b in DIP:GetChildren() do b.Transparency = 1 end
	DIP:PivotTo(DIP_BASE)
	S.mode, S.roll, S.rollShown, S.dipT = "rest", 0, 0, nil
	S.tip = Vector3.new(restTip.X, COUNTER + 0.05, restTip.Z)
	resetRound()
end
local function handCF() return cam.CFrame * T.HandTip * CFrame.Angles(S.rollShown, 0, 0) * CFrame.new(-T.TipLocal, 0, 0) end

RunService:BindToRenderStep("SkewerPlayCam", Enum.RenderPriority.Last.Value, function(dt)
	if S.at then
		local st = STATION[S.at]
		if (hrp.Position - st.spot.Position).Magnitude > 0.05 then hrp.CFrame = st.spot end
		player.CameraMode = Enum.CameraMode.Classic
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = 62
		cam.CFrame = cam.CFrame:Lerp(st.cam, math.min(1, dt * T.ZoomSpeed))
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
		for _, p in char:GetDescendants() do
			if p:IsA("BasePart") then local side = armSide[p.Name]
				local on = (side == "R" and ikR and ikR.Enabled) or (side == "L" and ikL and ikL.Enabled)
				p.LocalTransparencyModifier = if on then 0 else 1 end
		end
		-- walking while zoomed in: leave the station (not while dragging something)
		if not press and hum.MoveDirection.Magnitude > 0.1 and (S.mode == "rest" or S.mode == "loaded" or S.mode == "grill" or S.mode == "hover" or S.mode == "plated") then
			leaveStation()
		end
	end
	if not S.at then -- the station or item under the aim dot glows (touch has no hover)
		local under, set = stationUnder(API.aimPoint(), false)
		S.under = under
		glowSet(set or {})
	else -- zoomed in: what the mouse is on, or what is being dragged
		local set = {}
		if press and press.pr then
			set = { press.pr.m }
		elseif press or S.mode == "hover" or S.mode == "aim" then
			set = skewerSet()
		elseif not UIS.TouchEnabled or UIS.MouseEnabled then
			local p = pointOnPlane(UIS:GetMouseLocation(), false)
			S.hoverP = p
			if S.at == "board" then
				local best, bd = nil, 0.6
				for _, pr in prawns do
					if not pr.pinned and not pr.fall then
						local d = Vector2.new(p.X - pr.pos.X, p.Z - pr.pos.Z).Magnitude
						if d < bd then best, bd = pr, d end
					end
				end
				if best then
					set = { best.m }
				elseif (S.mode == "rest" or S.mode == "loaded") and nearStick(p) then
					set = skewerSet()
				end
			elseif S.at == "grill" and S.mode == "grill" and nearStick(p) then
				set = skewerSet()
			elseif S.at == "plate" and S.mode == "plated" and overPlate(p) then
				set = related("plate")
			end
		end
		glowSet(set)
	end
	-- held: after the camera has moved this frame, so it sticks to the view
	if S.mode == "hand" then placeSkewer(handCF()) end
	if S.mode == "dish" then setDish(dishHeldCF(dt)) end
	if S.tray == "held" then TRAY:PivotTo(trayHeldCF(dt)) end
end)

local function ease(t) return t * t * (3 - 2 * t) end
local function lerp(a, b, t) return a + (b - a) * t end

resetRound()
hrp.CFrame = STATION.board.spot * CFrame.new(0, 0, 2.5) -- start free, a few steps back from the board
RunService.RenderStepped:Connect(function(dt)
	-- skewer
	local aimTip = Vector3.new(BC.X + T.AimTipX, TOP + T.PierceY, S.aimZ)
	if S.mode == "rest" then
		S.tip = S.tip:Lerp(restTip, math.min(1, dt * 12))
	elseif S.mode == "aim" then
		S.tip = S.tip:Lerp(aimTip, math.min(1, dt * 18))
	elseif S.mode == "thrust" then
		S.t += dt
		local u = ease(math.min(1, S.t / T.ThrustTime))
		S.tip = Vector3.new(lerp(BC.X + T.AimTipX, BC.X + T.ThrustTipX, u), TOP + T.PierceY, S.aimZ)
		if not S.stuck then
			S.stuck = {}
			for _, pr in prawns do
				local q = wouldHit(pr, S.aimZ)
				if q then
					table.insert(S.stuck, pr)
					pr.quality = q
				end
			end
		end
		if u >= 1 then
			local cf = skewerCF(S.tip)
			for _, pr in S.stuck do
				pr.pinned = cf:ToObjectSpace(pr.m:GetPivot())
				pr.hl.Enabled = true
				pr.hl.OutlineColor = if pr.quality == "good" then Color3.fromRGB(80, 230, 110) else Color3.fromRGB(250, 205, 60)
				pr.hl.FillColor = pr.hl.OutlineColor
				pr.hl.FillTransparency = 0.8
			end
			S.mode, S.t = if #S.stuck > 0 then "lift" else "back", 0
		end
	elseif S.mode == "lift" then
		S.t += dt
		local u = ease(math.min(1, S.t / T.LiftTime))
		S.tip = Vector3.new(BC.X + T.ThrustTipX + 0.3 * u, TOP + T.PierceY + 1.0 * u, S.aimZ + 0.8 * u)
		if S.t > T.LiftTime + T.ShowTime then -- back down onto the counter, loaded, ready to carry to the grill
			S.mode, S.stuck = "loaded", nil
			for _, pr in prawns do pr.hl.Enabled = false; pr.hl.FillTransparency = 1 end
		end
	elseif S.mode == "back" then -- missed everything: slide back out
		S.t += dt
		S.tip = S.tip:Lerp(aimTip, math.min(1, dt * 10))
		if S.t > 0.35 then S.mode, S.stuck = "rest", nil end
	elseif S.mode == "loaded" then
		S.tip = S.tip:Lerp(Vector3.new(restTip.X, COUNTER + T.PierceY, restTip.Z), math.min(1, dt * 10))
	elseif S.mode == "carry" or S.mode == "hover" then
		local p = S.carry
		local base = if S.at == "plate" then PB.bed elseif overGrill(p) then G.top else COUNTER
		S.tip = S.tip:Lerp(Vector3.new(p.X - 1.3, base + T.PierceY + T.CarryLift, p.Z), math.min(1, dt * 18))
	elseif S.mode == "flip" then
		S.t += dt
		local u = math.min(1, S.t / T.FlipTime)
		S.rollShown = S.rollFrom + (S.roll - S.rollFrom) * ease(u)
		S.hop = math.sin(math.pi * u) * T.FlipHop
		if u >= 1 then S.mode, S.hop = "grill", 0 end
	elseif S.mode == "result" then
		S.t += dt
		if S.t > T.ResultTime then
			S.mode, S.roll, S.rollShown = "rest", 0, 0
			S.tip = Vector3.new(restTip.X, COUNTER + 0.05, restTip.Z)
			resetRound()
		end
	elseif S.mode == "drop" then
		S.t += dt
		S.vy -= T.Gravity * dt
		S.tip = Vector3.new(S.tip.X, math.max(FLOOR + 0.2, S.tip.Y + S.vy * dt), S.tip.Z)
		if S.t > 1.4 then
			S.mode, S.roll, S.rollShown = "rest", 0, 0
			S.tip = Vector3.new(restTip.X, COUNTER + 0.05, restTip.Z)
			resetRound()
		end
	end
	if #tableDishes > 0 and #trayDishes == 0 then -- the whole group is on the table: eaten, then cleared
		S.trayT += dt
		if S.trayT > T.EatTime then
			for _, d in tableDishes do d:Destroy() end
			table.clear(tableDishes)
		end
	end
	if S.dipT and S.dipT < T.DipPopTime then -- the seafood sauce drops in beside the plate
		if S.dipT == 0 then for _, b in DIP:GetChildren() do b.Transparency = b:GetAttribute("Shown") or 0 end end
		S.dipT = math.min(T.DipPopTime, S.dipT + dt)
		local u = S.dipT / T.DipPopTime
		local h = T.DipDrop * (1 - u) ^ 2 + math.sin(math.pi * u) * 0.08 -- falls, a small hop as it lands
		DIP:PivotTo(DIP_BASE + Vector3.new(0, if u >= 1 then 0 else h, 0))
	end
	if S.mode ~= "flip" then S.rollShown = S.roll end
	local hopTip = S.tip + Vector3.new(0, S.hop or 0, 0)
	local cf = if S.mode == "hand" then handCF() else skewerCF(hopTip, S.rollShown)
	local carried = S.mode == "hand" or S.mode == "dish"
	if not carried then skewer:PivotTo(cf) end -- held: placed after the camera (SkewerPlayCam)

	-- cooking: every part of a skewered prawn on the grate cooks by how close it is to the coals
	local onGrate = S.mode == "grill" or S.mode == "flip"
	for _, pr in prawns do
		if pr.pinned and onGrate then
			local downDone, n = 0, 0
			for _, c in pr.cook do
				local h = c.b.Position.Y - G.top
				local heat = math.clamp(1 - h / T.HeatFalloff, T.HeatMin, 1) ^ 2
				c.d = math.min(T.BurnFull + 0.2, c.d + T.CookBase * heat * dt)
				if h < T.HeatFalloff * 0.4 then downDone += c.d; n += 1 end
			end
			local dd = if n > 0 then downDone / n else 0
			-- orange creeps up the edges: thin parts on the top side follow the underside (cue to flip)
			for _, c in pr.cook do
				local target = math.min(1, dd) * (T.Rim[c.code] or T.RimShell)
				if c.d < target then c.d += (target - c.d) * math.min(1, dt * 1.5) end
			end
			-- smoke: thin white -> thick warm grey -> dark
			local w = math.clamp(dd, 0, 1)
			local burn = math.clamp((dd - T.BurnStart) / (T.BurnFull - T.BurnStart), 0, 1)
			local col = Color3.fromRGB(240, 240, 236):Lerp(Color3.fromRGB(196, 176, 150), w):Lerp(Color3.fromRGB(52, 46, 42), burn)
			pr.smoke.Color = ColorSequence.new(col)
			pr.smoke.Rate = 6 + 18 * w + 22 * burn
		else
			pr.smoke.Rate = 0
		end
		for _, c in pr.cook do
			if c.d > 0 then
				local cooked = Color3.fromHex(COOK.cooked[c.code])
				local col = if c.d <= 1 then c.raw:Lerp(cooked, c.d)
					else cooked:Lerp(Color3.fromHex(COOK.burnt[c.code]), math.clamp((c.d - T.BurnStart) / (T.BurnFull - T.BurnStart), 0, 1))
				c.b.Color = col
			end
		end
	end

	-- aim dashes + preview outlines
	local aiming = S.mode == "aim"
	for i, d in dashes do
		local x = S.tip.X - 0.22 * i
		d.Transparency = if aiming and x > BC.X + T.ThrustTipX then 0.15 else 1
		d.CFrame = CFrame.new(x, TOP + T.PierceY, S.aimZ) -- floats at skewer height: the line the tip will travel
	end

	-- prawns
	for _, pr in prawns do
		if pr.fall then
			local f = pr.fall
			local floorY = FLOOR + pr.seat
			if f.y > floorY then
				f.vy -= T.Gravity * dt
				f.y = math.max(floorY, f.y + f.vy * dt)
				f.spin += T.FallSpin * dt
				if f.y == floorY then f.vy = 0 end
			else
				f.t += dt
				if f.t > T.LieTime then -- back to its place in the tray
					local i = table.find(prawns, pr)
					pr.fall, pr.lift = nil, 0
					pr.pos = Vector3.new(BC.X + T.TrayX, 0, BC.Z + T.TrayDZ[i])
				end
			end
			if pr.fall then
				pr.m:PivotTo(CFrame.new(pr.pos.X, f.y, pr.pos.Z) * CFrame.Angles(f.spin * 0.6, pr.shown, f.spin) * pr.base)
			end
		elseif pr.pinned then
			if not carried then pr.m:PivotTo(cf * pr.pinned) end
		else
			pr.shown = lerp(pr.shown, pr.yaw, math.min(1, dt * 16))
			pr.lift = lerp(pr.lift, if pr.held then T.HeldLift else 0, math.min(1, dt * 14))
			local surf = if pr.held then math.max(surfaceAt(pr.pos), COUNTER) else surfaceAt(pr.pos) -- held: stays at hand height past the edge
			local y = surf + pr.seat + pr.lift
			pr.m:PivotTo(CFrame.new(pr.pos.X, y, pr.pos.Z) * CFrame.Angles(0, pr.shown, 0) * pr.base)
			if aiming then
				local q = wouldHit(pr, S.aimZ)
				pr.hl.Enabled = q ~= nil
				pr.hl.OutlineColor, pr.hl.FillTransparency = Color3.fromRGB(255, 255, 255), 1
			elseif S.mode == "rest" then
				pr.hl.Enabled = false
			end
		end
	end

	-- hands: right on the skewer handle while it is in use, left on a held prawn or pressing the board while aiming
	ikR.Enabled = S.mode ~= "rest"
	gripR.WorldPosition = (cf * CFrame.new(T.HandleLocal - 0.75, 0, 0)).Position
	local held
	for _, pr in prawns do if pr.held then held = pr end end
	if held then
		ikL.Enabled = true
		gripL.WorldPosition = held.m:GetPivot().Position + Vector3.new(0, 0.25, 0.1)
	elseif S.mode == "aim" or S.mode == "thrust" then
		ikL.Enabled = true
		gripL.WorldPosition = Vector3.new(BC.X - 1.25, TOP + 0.15, BC.Z + 0.2)
	elseif S.mode == "lift" then
		ikL.Enabled = true
		gripL.WorldPosition = (cf * CFrame.new(T.TipLocal + 0.35, 0, 0)).Position
	else
		ikL.Enabled = false
	end
	if not T.Hands then ikR.Enabled, ikL.Enabled = false, false end
end)
