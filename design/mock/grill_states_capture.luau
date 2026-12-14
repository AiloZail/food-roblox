-- Edit-only helper: put one skewer of 3 PrawnRaw on the Grill in Lab_Skewer and cook it to a chosen state with the same
-- heat model as the play lab (doneness per part by height above the grate). Call with a state name; returns the camera
-- target for a screen capture. States: raw | under (underside cooked, seen from above) | flipped | both | burnt
local STATE = ...
local lab = workspace.Lab_Skewer
local COOK = {
	cooked = { B1 = "b4472d", B2 = "e67856", B3 = "8f3a24", BK = "6a2c1c", YL = "e0a188", SP = "6a2c1c", UB = "f1dbd6",
		LG = "e67856", LJ = "b4472d", AN = "e67856", AD = "b4472d" },
	burnt = { B1 = "3c271d", B2 = "614638", B3 = "201510", BK = "201510", YL = "4b3429", SP = "201510", UB = "8f7a6b",
		LG = "4b3429", LJ = "361b10", AN = "3c271d", AD = "201510" },
}
local T = { CookBase = 0.4, HeatFalloff = 0.35, HeatMin = 0.06, BurnStart = 1.5, BurnFull = 2.2, PierceY = 0.18 }

local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
for _, b in lab.Grill:GetChildren() do
	if b:IsA("BasePart") and b.Name == "GR" then
		local c, s = b.CFrame, b.Size / 2
		local e = Vector3.new(
			math.abs(c.RightVector.X) * s.X + math.abs(c.UpVector.X) * s.Y + math.abs(c.LookVector.X) * s.Z,
			math.abs(c.RightVector.Y) * s.X + math.abs(c.UpVector.Y) * s.Y + math.abs(c.LookVector.Y) * s.Z,
			math.abs(c.RightVector.Z) * s.X + math.abs(c.UpVector.Z) * s.Y + math.abs(c.LookVector.Z) * s.Z)
		lo, hi = lo:Min(c.Position - e), hi:Max(c.Position + e)
	end
end
local TOP = hi.Y
local Z = lo.Z + (hi.Z - lo.Z) * 0.5
local TIP = Vector3.new(lo.X + 0.5, TOP + T.PierceY, Z)

local old = workspace:FindFirstChild("Cap_GrillSkewer")
if old then old:Destroy() end
local g = Instance.new("Model")
g.Name = "Cap_GrillSkewer"
g.Parent = workspace
local sk = lab.Skewer:Clone()
sk.Parent = g
sk:PivotTo(CFrame.new(TIP) * CFrame.new(1.30, 0, 0))
local parts = {}
for i = 1, 3 do
	local m = lab["PrawnRaw" .. i]:Clone()
	m.Parent = g
	local list = {}
	local blo, bhi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in m:GetChildren() do
		if b:IsA("BasePart") and b.Transparency < 1 and b.Name ~= "Root" and not b.Name:find("^B_") then
			table.insert(list, b)
			blo, bhi = blo:Min(b.Position), bhi:Max(b.Position)
		end
	end
	local mid = (blo + bhi) / 2
	local want = TIP + Vector3.new(0.75 + (i - 1) * 0.55, 0, 0)
	m:PivotTo(m:GetPivot() + (want - mid))
	for _, b in list do
		local code = b.Name:sub(1, -2)
		if COOK.cooked[code] then table.insert(parts, { b = b, code = code, raw = b.Color, d = 0 }) end
	end
end
local axis = CFrame.new(TIP)
local function flip() g:PivotTo(axis * CFrame.Angles(math.pi, 0, 0) * axis:Inverse() * g:GetPivot()) end
local RIM = { LG = 0.9, LJ = 0.9, AN = 0.9, AD = 0.9, SP = 0.9, UB = 0.9 } -- thin parts: the top side follows the underside fast
local function cook(secs)
	for _ = 1, math.round(secs / 0.1) do
		local sum, n = 0, 0
		for _, c in parts do
			local h = c.b.Position.Y - TOP
			local heat = math.clamp(1 - h / T.HeatFalloff, T.HeatMin, 1) ^ 2
			c.d = math.min(T.BurnFull + 0.2, c.d + T.CookBase * heat * 0.1)
			if h < T.HeatFalloff * 0.4 then sum += c.d; n += 1 end
		end
		local dd = math.min(1, if n > 0 then sum / n else 0)
		for _, c in parts do
			local target = dd * (RIM[c.code] or 0.35)
			if c.d < target then c.d += (target - c.d) * 0.15 end
		end
	end
end
local function paint()
	for _, c in parts do
		local cooked = Color3.fromHex(COOK.cooked[c.code])
		c.b.Color = if c.d <= 1 then c.raw:Lerp(cooked, c.d)
			else cooked:Lerp(Color3.fromHex(COOK.burnt[c.code]), math.clamp((c.d - T.BurnStart) / (T.BurnFull - T.BurnStart), 0, 1))
	end
end
if STATE == "under" then cook(5)
elseif STATE == "flipped" then cook(5); flip()
elseif STATE == "both" then cook(5); flip(); cook(5)
elseif STATE == "burnt" then cook(12); flip(); cook(12) end
paint()
local c = TIP + Vector3.new(1.3, 0, 0)
return string.format("%.2f,%.2f,%.2f", c.X, c.Y, c.Z)
