-- Realistic sea mock for ครัวริมเล (section 3, sea round 3). Not game code: runs in the Play CLIENT, so the terrain,
-- lighting and particles change on this client only. Owner 2026-12-09: "ทะเลสมจริง โมเดลยัง stud".
-- What changes vs round 2 (colour only): a natural seabed (sloping sand, a reef ledge, a deep drop, rock outcrops,
-- rubble patches), light and fog that get darker with depth, drifting motes and rising bubbles, a sea to the horizon.
-- Start values: LihFolk vault (Stylized Lighting Recipes §3.7 underwater, Terrain Deep Dive §Underwater effects).
--   _G.SeaReal.build()            -- reshape the seabed (once)
--   _G.SeaReal.look(tone, camY)   -- tone "A" | "B" | "C"; camY > 0 = above water, < 0 = depth of the camera
local Lighting = game:GetService("Lighting")
local terrain = workspace.Terrain
local rgb = Color3.fromRGB
local PREVIEW = "rbxasset://textures/KitPreview_TEMP/"

local BOTTOM = -135
local X0, X1, Z0, Z1 = 0, 332, -212, 212 -- wider than the swim area (walls stay at 240 / ±120) so fog hides the edge

-- Seabed as places, not a ramp (owner 2026-12-09: "เหมือนมันจะทางลงไปเรื่อยๆ"). Bands run out from the shore,
-- but every band edge wanders along z, and each band is mostly flat with its own features:
--   lagoon  (shore .. e1)   sand flat -8..-16, seagrass patches
--   reef    (e1+14 .. e2)   rubble plateau ~-38, coral heads (mounds) and sand channels cut seaward
--   wall    (e2 .. e2+6)    near-vertical drop
--   deep    (e2+6 ..)       dark silt floor ~-110 with boulders
local function smooth(a: number, b: number, t: number): number
	t = math.clamp(t, 0, 1)
	return a + (b - a) * t * t * (3 - 2 * t)
end

local function cell(x: number, z: number): (number, Enum.Material)
	local n = math.noise
	local e1 = 62 + 14 * n(z / 55, 1.1) -- lagoon edge
	local e2 = 152 + 20 * n(z / 70, 2.2) + 8 * n(z / 23, 3.3) -- reef wall
	local fine = n(x / 9, z / 9, 0.7) * 0.8
	-- lagoon: shallow bowl that deepens a little toward the reef
	local lagoon = -8 - 7 * math.clamp(x / e1, 0, 1) + n(x / 30, z / 30, 4.1) * 2.5 + fine
	-- reef plateau with channels (|noise| near 0 = a meandering groove running seaward) and coral heads
	local groove = math.abs(n(z / 38 + n(x / 90, 6.6) * 0.8, 5.5))
	local channel = if groove < 0.14 then (0.14 - groove) / 0.14 else 0
	local head = n(x / 17, z / 17, 9.9)
	local reef = -38
		+ n(x / 40, z / 40, 7.2) * 4
		- channel * 14
		+ math.max(head - 0.22, 0) * 45
		+ fine
	local deep = -110 + n(x / 35, z / 35, 8.8) * 5 + fine
	local h, mat
	if x < e1 then
		h = lagoon
		mat = if n(x / 15, z / 15, 3.1) > 0.12 then Enum.Material.Grass else Enum.Material.Sand
	elseif x < e1 + 14 then
		h = smooth(lagoon, reef, (x - e1) / 14)
		mat = Enum.Material.Sand
	elseif x < e2 then
		h = reef
		mat = if channel > 0.2
			then Enum.Material.Sand
			elseif head > 0.22 then Enum.Material.Rock
			else Enum.Material.Limestone
	elseif x < e2 + 6 then
		h = smooth(reef, deep, (x - e2) / 6)
		mat = Enum.Material.Rock
	else
		local boulder = n(x / 14, z / 14, 2.7)
		h = deep + math.max(boulder - 0.35, 0) * 30
		mat = if boulder > 0.35
			then Enum.Material.Basalt
			elseif n(x / 25, z / 25, 4.4) > 0.3 then Enum.Material.Mud
			else Enum.Material.Sand
	end
	return math.min(h, -2), mat
end

local function build()
	local cx, cz = (X0 + X1) / 2, (Z0 + Z1) / 2
	terrain:FillBlock(
		CFrame.new(cx, BOTTOM / 2, cz),
		Vector3.new(X1 - X0, -BOTTOM, Z1 - Z0),
		Enum.Material.Water
	)
	-- realistic seabed tints (wet sand, grey reef rubble, dark rock and silt)
	terrain:SetMaterialColor(Enum.Material.Sand, rgb(178, 170, 142))
	terrain:SetMaterialColor(Enum.Material.Limestone, rgb(138, 128, 106))
	terrain:SetMaterialColor(Enum.Material.Rock, rgb(118, 104, 88))
	terrain:SetMaterialColor(Enum.Material.Basalt, rgb(96, 92, 86))
	terrain:SetMaterialColor(Enum.Material.Mud, rgb(150, 140, 114))
	terrain:SetMaterialColor(Enum.Material.Grass, rgb(52, 84, 44)) -- seagrass; terrain grass blades read as seagrass
	local n = 0
	for x = X0 + 2, X1 - 2, 4 do
		for z = Z0 + 2, Z1 - 2, 4 do
			local h, mat = cell(x, z)
			terrain:FillBlock(
				CFrame.new(x, (BOTTOM + h) / 2, z),
				Vector3.new(4, h - BOTTOM, 4),
				mat
			)
			n += 1
			if n % 400 == 0 then
				task.wait()
			end
		end
	end
	-- sea to the horizon past the terrain (vault: frame the map with flat fake water, terrain only where you swim)
	local far = Instance.new("Folder")
	far.Name = "SeaRealFar"
	for i, s in
		{
			{ Vector3.new(X1 + 1000, -0.6, 0), Vector3.new(2000, 1, 2600) },
			{ Vector3.new(X1 / 2, -0.6, Z0 - 1000), Vector3.new(X1, 1, 2000) },
			{ Vector3.new(X1 / 2, -0.6, Z1 + 1000), Vector3.new(X1, 1, 2000) },
		}
	do
		local p = Instance.new("Part")
		p.Name = "Far" .. i
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
			true, false, false, false, false
		p.Material = Enum.Material.SmoothPlastic
		p.Position, p.Size = s[1], s[2]
		p.Parent = far
	end
	far.Parent = workspace
	return n .. " columns"
end

-- water tones: realistic, darker than round 2; shallow/deep = underwater fog colour near the surface / at 120 deep
local TONES = {
	-- owner 2026-12-09: "เอาทะเลบ้านเรานะสวยๆน้ำใสๆ" (Similan / Phi Phi clear water): see far, stays blue when deep
	A = {
		name = "ทะเลไทยน้ำใส",
		water = rgb(22, 135, 150),
		transparency = 0.8,
		far = rgb(62, 128, 148),
		shallow = rgb(95, 190, 200),
		deep = rgb(22, 80, 115),
		clear = true,
	},
	B = {
		name = "ทะเลลึกน้ำเงิน",
		water = rgb(12, 72, 120),
		transparency = 0.45,
		far = rgb(56, 90, 143),
		shallow = rgb(40, 115, 160),
		deep = rgb(4, 20, 48),
	},
	C = {
		name = "อ่าวไทยเขียวคราม",
		water = rgb(28, 98, 92),
		transparency = 0.5,
		far = rgb(72, 116, 115),
		shallow = rgb(70, 140, 125),
		deep = rgb(10, 36, 40),
	},
}

local function grade(): ColorCorrectionEffect
	local g = Lighting:FindFirstChild("SeaRealGrade") :: ColorCorrectionEffect?
	if not g then
		local new = Instance.new("ColorCorrectionEffect")
		new.Name = "SeaRealGrade"
		new.Parent = Lighting
		g = new
	end
	return g :: ColorCorrectionEffect
end

local fx: Part? = nil
local function particles(at: CFrame?, on: boolean)
	if not fx then
		local p = Instance.new("Part")
		p.Name = "SeaRealFx"
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency =
			true, false, false, false, 1
		p.Size = Vector3.new(60, 30, 60)
		local motes = Instance.new("ParticleEmitter")
		motes.Name = "Motes"
		motes.Texture = PREVIEW .. "sea_mote.png"
		motes.Shape, motes.ShapeStyle =
			Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		motes.Rate, motes.Lifetime, motes.Speed =
			60, NumberRange.new(6, 10), NumberRange.new(0.2, 0.6)
		motes.Size = NumberSequence.new(0.18)
		motes.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.2, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		})
		motes.SpreadAngle = Vector2.new(180, 180)
		motes.LightInfluence = 1
		motes.Parent = p
		local bubbles = Instance.new("ParticleEmitter")
		bubbles.Name = "Bubbles"
		bubbles.Texture = PREVIEW .. "sea_bubble.png"
		bubbles.Shape, bubbles.ShapeStyle =
			Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume
		bubbles.EmissionDirection = Enum.NormalId.Top
		bubbles.Rate, bubbles.Lifetime, bubbles.Speed =
			5, NumberRange.new(4, 7), NumberRange.new(3, 6)
		bubbles.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(1, 0.6),
		})
		bubbles.Transparency = NumberSequence.new(0.35)
		bubbles.LightInfluence = 0.6
		bubbles.Parent = p
		p.Parent = workspace
		fx = p
	end
	local part = fx :: Part
	if at then
		part.CFrame = at
	end
	for _, e in part:GetChildren() do
		(e :: ParticleEmitter).Enabled = on
	end
	if on then
		for _, e in part:GetChildren() do
			(e :: ParticleEmitter):Emit(if e.Name == "Motes" then 300 else 25) -- fill the box now, not in 10 s
		end
	end
end

-- Underwater, Roblox fogs neither the water/air boundary at the terrain edge nor the surface underside, so the far
-- sea reads as a hard textured box. Fake the falloff: layered see-through curtains just past the swim walls
-- (x 242, z ±122) plus a shade under the surface, all tinted the fog colour, shown only while diving.
local function curtains(color: Color3, on: boolean, clear: boolean?)
	local f = workspace:FindFirstChild("SeaRealCurtain")
	if not f then
		f = Instance.new("Folder")
		f.Name = "SeaRealCurtain"
		-- a ring around the swim box (x 0..240, z ±120, far corner 170 from its centre): a circle meets the surface
		-- in a smooth horizon line, a box shows corners. Top pokes above the surface to hide the unfogged surface beyond.
		local C, N = Vector3.new(120, 0, 0), 64
		for i = 1, 4 do
			local r = 176 + (i - 1) * 10
			local w = 2 * math.pi * r / N + 0.05 -- overlap doubles the see-through and draws seams
			for k = 0, N - 1 do
				local a = k / N * 2 * math.pi
				local pos = C + Vector3.new(math.cos(a) * r, -66, math.sin(a) * r)
				local p = Instance.new("Part")
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
					true, false, false, false, false
				p.Material, p.Size = Enum.Material.SmoothPlastic, Vector3.new(w, 140, 0.2)
				p.CFrame = CFrame.lookAt(pos, Vector3.new(C.X, -66, C.Z))
				p:SetAttribute("Layer", i)
				p.Parent = f
			end
		end
		f.Parent = workspace
	end
	local tr = if clear then { 0.75, 0.6, 0.4, 0 } else { 0.6, 0.45, 0.3, 0 }
	for _, p in f:GetChildren() do
		(p :: Part).Color = color;
		(p :: Part).Transparency = tr[p:GetAttribute("Layer")]
		p.LocalTransparencyModifier = if on then 0 else 1
	end
end

local function look(tone: string, camY: number, camAt: CFrame?)
	local T = TONES[tone]
	terrain.WaterColor, terrain.WaterTransparency = T.water, T.transparency
	terrain.WaterReflectance, terrain.WaterWaveSize, terrain.WaterWaveSpeed = 1, 0.25, 12
	for _, p in
		(if workspace:FindFirstChild("SeaRealFar") then workspace.SeaRealFar:GetChildren() else {})
	do
		(p :: Part).Color, (p :: Part).Reflectance = T.far, 0.2 -- calibrated by screenshot pixels against the real water at the horizon
	end
	-- Atmosphere barely tints terrain water from inside, so underwater it is parked and classic Fog does the falloff
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		or game.ReplicatedStorage:FindFirstChild("SeaRealAtmo")
		or Instance.new("Atmosphere")
	atmo.Name = "SeaRealAtmo"
	local g = grade()
	local far = workspace:FindFirstChild("SeaRealFar")
	for _, p in (if far then far:GetChildren() else {}) do
		(p :: Part).Transparency = if camY >= 0 then 0 else 1 -- seen from below it is a solid ceiling
	end
	if camY >= 0 then -- realistic midday on the beach
		Lighting.ClockTime, Lighting.Brightness = 13.5, 2.5
		Lighting.Ambient, Lighting.OutdoorAmbient = rgb(90, 100, 115), rgb(120, 130, 145)
		atmo.Parent = Lighting
		Lighting.FogStart, Lighting.FogEnd = 0, 100000
		atmo.Density, atmo.Offset, atmo.Color, atmo.Decay, atmo.Glare, atmo.Haze =
			0.3, 0.1, rgb(199, 220, 240), rgb(106, 140, 180), 0.2, 1.2
		g.Brightness, g.Contrast, g.Saturation, g.TintColor = 0, 0.08, 0.05, rgb(255, 255, 255)
		particles(nil, false)
		curtains(T.deep, false)
		return T.name .. " above"
	end
	local t = math.clamp(-camY / 120, 0, 1) -- 0 at the surface, 1 at the deep floor
	local fog = T.shallow:Lerp(T.deep, t)
	local dim = if T.clear then 0.6 else 1 -- clear water loses less light with depth
	Lighting.ClockTime, Lighting.Brightness = 13.5, 1.6 - 0.9 * t * dim
	Lighting.Ambient = rgb(70, 130, 140):Lerp(rgb(15, 35, 55), t)
	Lighting.OutdoorAmbient = rgb(100, 170, 180):Lerp(rgb(25, 55, 80), t)
	atmo.Parent = game.ReplicatedStorage
	Lighting.FogColor, Lighting.FogStart, Lighting.FogEnd = fog, 6, 150 - 80 * t
	g.Brightness, g.Contrast = -0.03 - 0.05 * t, 0.12
	g.Saturation, g.TintColor =
		(if T.clear then 0.12 else 0) - 0.25 * t, rgb(215, 245, 245):Lerp(rgb(170, 200, 230), t)
	particles(camAt, true)
	curtains(fog, true, T.clear)
	return T.name .. " under " .. math.floor(-camY)
end

_G.SeaReal = { build = build, look = look, cell = cell }
return true
