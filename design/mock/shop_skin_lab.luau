-- Lab: one corner of the new shop (modern-thai-real-ABC.webp row B) in three skins, to choose how studded it is.
-- Run in Play, Server. A = smooth, B = studs on the roof and the floor only, C = studs on everything.
local Piece = require(game.ServerScriptService.Server.Lib.Piece)
local old = workspace:FindFirstChild("Lab_ShopSkin")
if old then old:Destroy() end
local lab = Instance.new("Model")
lab.Name = "Lab_ShopSkin"
local rgb = Color3.fromRGB
local SIDES = { "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
local TILE = { rgb(184, 92, 62), rgb(172, 82, 54), rgb(196, 102, 70) }
local PLANK = { rgb(150, 98, 60), rgb(140, 89, 53), rgb(160, 107, 67) }
local FLOOR = { rgb(186, 130, 82), rgb(175, 120, 74), rgb(195, 139, 90) }
local POST, TRIM, CREAM = rgb(112, 70, 42), rgb(92, 56, 34), rgb(240, 222, 186)

local function corner(at: CFrame, skin: string)
	local function part(kind: string, cf: CFrame, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Anchored, p.Size, p.CFrame, p.Color = true, size, at * cf, color
		p.Material = Enum.Material.SmoothPlastic
		local on = skin == "C" or (skin == "B" and (kind == "roof" or kind == "floor"))
		if on then p.Material = Enum.Material.Plastic end
		for _, s in SIDES do
			(p :: any)[s] = if on then Enum.SurfaceType.Studs else Enum.SurfaceType.Smooth
		end
		p.Parent = lab
		return p
	end
	local V, N = Vector3.new, CFrame.new
	local F = 2.7
	for i = 1, 14 do -- deck boards
		part("floor", N(-15 + 2 * i, F - 0.5, -6), V(2, 1, 16), FLOOR[i % 3 + 1])
	end
	part("trim", N(0, F - 1.3, 1.6), V(28, 0.8, 0.8), TRIM)
	for _, x in { -13, 0, 13 } do
		for _, z in { 1, -13 } do
			part("post", N(x, 7, z), V(1, 14, 1), POST)
			part("post", N(x, 0.3, z), V(1.6, 0.6, 1.6), rgb(196, 188, 174))
		end
	end
	for s = 1, 3 do
		part("floor", N(4.5, F - 0.5 - s * 0.68, 2 + s * 1.2), V(7, 0.6, 1.4), FLOOR[s])
	end
	part("rail", N(-6.5, F + 3, 1), V(12, 0.5, 0.6), POST) -- railing
	for i = 0, 11 do
		part("rail", N(-12 + i, F + 1.5, 1), V(0.3, 2.6, 0.3), PLANK[3])
	end
	for _, z in { 1, -13 } do
		part("post", N(0, 13.6, z), V(30, 1, 1), TRIM)
	end
	-- kitchen wall with its serving window, behind the right bay
	for i = 0, 6 do
		local x = 1 + 2 * i
		local window = i >= 1 and i <= 5
		if window then
			part("wall", N(x, F + 1.8, -6), V(2, 3.6, 0.6), PLANK[i % 3 + 1])
			part("wall", N(x, F + 9, -6), V(2, 2.6, 0.6), PLANK[i % 3 + 1])
		else
			part("wall", N(x, F + 5.2, -6), V(2, 10.4, 0.6), PLANK[i % 3 + 1])
		end
	end
	part("wall", N(7, F + 3.8, -5.4), V(11, 0.4, 2.4), rgb(206, 154, 100))
	part("wall", N(7, F + 5.5, -12), V(14, 11, 0.4), CREAM)
	local glow = part("wall", N(7, F + 7.5, -7.4), V(9, 0.3, 0.5), rgb(255, 214, 140))
	glow.Material = Enum.Material.Neon
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = rgb(255, 206, 140), 18, 1.6
	light.Parent = glow
	-- two-tier terracotta roof: overlapping rows, the upper tier lifted
	local slope = math.rad(24)
	local function tier(z0: number, y0: number, rows: number, w: number)
		for r = 0, rows - 1 do
			local c = N(0, y0 + r * 2 * math.sin(slope), z0 - r * 2 * math.cos(slope))
				* CFrame.Angles(slope - math.rad(4), 0, 0)
			for k = 0, w / 4 - 1 do
				part("roof", c * N(-w / 2 + 2 + 4 * k, 0, 0), V(4, 0.5, 2.3), TILE[(k + r) % 3 + 1])
			end
		end
	end
	tier(4.5, 13.2, 5, 32)
	part("post", N(0, 17.6, -4.9), V(28, 1.4, 0.5), PLANK[2])
	tier(-3.6, 18.6, 4, 28)
	part("trim", N(0, 13.1, 5.6), V(32, 0.7, 0.5), TRIM)
	part("trim", N(0, 18.5, -2.5), V(28, 0.6, 0.5), TRIM)
	for _, x in { -9.5, -4 } do -- round lamps
		part("trim", N(x, 12.2, -3), V(0.12, 2.4, 0.12), TRIM)
		local b = part("lamp", N(x, 10.4, -3), V(1.9, 1.6, 1.9), rgb(232, 176, 104))
		local l = Instance.new("PointLight")
		l.Color, l.Range, l.Brightness = rgb(255, 206, 140), 14, 1
		l.Parent = b
	end
	Piece.put("ShopTable", at * N(-6.5, F, -5), lab, 1.2)
	Piece.put("PottedPlant", at * N(-0.2, 0, 4.4), lab)
end

for i, skin in { "A", "B", "C" } do
	corner(CFrame.new(-112 + (i - 1) * 40, 0.2, 84), skin)
end
lab.Parent = workspace
return #lab:GetDescendants()
