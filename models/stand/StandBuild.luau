-- StandBuild: lays out the land showcase (section 3) in Edit: one pedestal per item, Thai labels, rows by category,
-- the stud models (ModelBuild) and their B-style effect emitters. Run once from the command bar / MCP:
--   require(game.ReplicatedStorage.StandKit.StandBuild)()                    -- at ORIGIN, off the map
--   require(game.ReplicatedStorage.StandKit.StandBuild)(nil, { clearOld = true }) -- also removes the old test stands
-- Every pedestal is sized from its own model (footprint + MARGIN), pedestals keep GAP between their edges, a row
-- wraps onto a new line past MAX_LINE, and lines keep an AISLE to walk in (user 2026-12-13: "model มันต้องมี stand
-- สิวางของให้แยกกันหน่อย"). StandDemo (LocalScript) animates it in Play and plays the sounds on click.
local RS = game:GetService("ReplicatedStorage")
local Models = RS.Shared.Models
local ModelBuild = require(Models.ModelBuild)
local Items = require(script.Parent.StandItems)

local PED = Vector3.new(6.5, 1.2, 6.5) -- smallest pedestal (game-scale models: small items x2, big x1.5, user 2026-12-10)
local MARGIN = 1.5 -- pedestal rim round the model footprint
local GAP = 4 -- between pedestal edges in a line
local AISLE = 14 -- walkway between lines (front plate side)
local MAX_LINE = 180 -- a row longer than this wraps onto another line
-- the map (Layout.luau) is land x -220..0, sea x 0..240, z -120..120, decor out to z +160 and x +345; the stand
-- starts 140 studs south of the land and grows further south (-z), clear of all of it
local ORIGIN = CFrame.new(-110, 0, -260)
-- test stands earlier sessions left in the open place (HANDOFF section 3), removed with opts.clearOld
local OLD = { "^ShopTest$", "^LandStand", "^EquipStand", "^PierStand", "^IdleCheck$" }
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SQUARE = "rbxasset://textures/particles/SquareParticle.png"
local FONT = Font.fromName("BuilderSans", Enum.FontWeight.Heavy)

local function ns(a, b)
	return NumberSequence.new(a, b)
end
local function fade(peak) -- in, hold, out
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, peak),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	for k, v in props do
		p[k] = v
	end
	return p
end

-- Effect areas sit on the model's own bounding box (rel: x/z -0.5..0.5 across, y 0 = floor .. 1 = top), so they
-- follow any rescale. K = model height / the height the kit was tuned at; particle size and speed scale with it.
local K = 1
local function area(model, name, rel, relSize)
	local cf, size = model:GetBoundingBox()
	local base = model.Root.CFrame.Rotation + Vector3.new(cf.X, cf.Y - size.Y / 2, cf.Z)
	local a = part({
		Name = name,
		Size = Vector3.new(
			math.max(size.X * relSize.X, 0.2),
			math.max(size.Y * relSize.Y, 0.2),
			math.max(size.Z * relSize.Z, 0.2)
		),
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CFrame = base * CFrame.new(size.X * rel.X, size.Y * rel.Y, size.Z * rel.Z),
	})
	a.Parent = model:FindFirstChild("Fx")
		or (function()
			local f = Instance.new("Folder")
			f.Name = "Fx"
			f.Parent = model
			return f
		end)()
	return a
end

local function emitter(parent, name, t)
	local e = Instance.new("ParticleEmitter")
	e.Name = name
	e.Shape = Enum.ParticleEmitterShape.Box
	e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	e.EmissionDirection = Enum.NormalId.Top
	for k, v in t do
		e[k] = v
	end
	e.Parent = parent
	return e
end

local function sparks(a, name, rate, burst)
	local e = emitter(a, name, {
		Texture = SPARK,
		LightEmission = 1,
		Rate = rate,
		Color = ColorSequence.new(Color3.fromRGB(255, 205, 90), Color3.fromRGB(255, 90, 30)),
		Size = ns(0.3 * K, 0),
		Lifetime = NumberRange.new(0.8, 1.5),
		Speed = NumberRange.new(3 * K, 6 * K),
		SpreadAngle = Vector2.new(25, 25),
		Acceleration = Vector3.new(0, -2, 0),
		Drag = 1,
	})
	if burst then
		e:SetAttribute("Burst", burst)
	end
	return e
end

local function puff(a, name, color, size, life, speed, accel, peak, burst, rate)
	local e = emitter(a, name, {
		Texture = SMOKE,
		Color = ColorSequence.new(color),
		Size = ns(size * 0.4 * K, size * K),
		Transparency = fade(peak),
		Lifetime = NumberRange.new(life * 0.8, life),
		Rate = rate or 0,
		Speed = NumberRange.new(speed * 0.6 * K, speed * K),
		SpreadAngle = Vector2.new(20, 20),
		Acceleration = accel,
		Drag = 0.6,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
	})
	if burst then
		e:SetAttribute("Burst", burst)
	end
	return e
end

local function squares(a, name, c0, c1, size, burst, rate, accel, speed)
	local e = emitter(a, name, {
		Texture = SQUARE,
		Color = ColorSequence.new(c0, c1),
		Size = ns(size * K, size * 0.6 * K),
		Transparency = ns(0, 1),
		Lifetime = NumberRange.new(0.6, 1.2),
		Rate = rate or 0,
		Speed = NumberRange.new(speed * 0.5 * K, speed * K),
		SpreadAngle = Vector2.new(45, 45),
		Acceleration = accel,
		Drag = 0.5,
		Rotation = NumberRange.new(0, 90),
		RotSpeed = NumberRange.new(-90, 90),
	})
	if burst then
		e:SetAttribute("Burst", burst)
	end
	return e
end

local FX = {}
-- model height (studs) each kit's particle sizes were tuned for (STUDS at tuning time x real height)
local TUNED = {
	grill = 4,
	board = 1.6,
	ricecooker = 3.2,
	garden = 2.6,
	water = 1.6,
	fridge = 7,
	counter = 4.2,
	sea = 2.6,
	squid = 2.6,
}
function FX.grill(m)
	local a = area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.85, 0, 0.8))
	puff(
		a,
		"smoke",
		Color3.fromRGB(225, 225, 225),
		2.2,
		3.6,
		2,
		Vector3.new(0.4, 0.3, 0),
		0.6,
		nil,
		5
	)
	sparks(a, "embers", 6)
	sparks(a, "burst", 0, 18).Speed = NumberRange.new(6, 10)
	local l = Instance.new("PointLight")
	l.Name = "Coals"
	l.Color = Color3.fromRGB(255, 140, 50)
	l.Range = 9
	l.Brightness = 2
	l.Parent = a
end
function FX.board(m)
	local a = area(m, "Top", Vector3.new(0, 0.45, 0), Vector3.new(0.6, 0, 0.6))
	squares(
		a,
		"chips",
		Color3.fromRGB(240, 205, 150),
		Color3.fromRGB(200, 150, 90),
		0.22,
		8,
		0,
		Vector3.new(0, -25, 0),
		9
	)
end
function FX.ricecooker(m)
	local a = area(m, "Top", Vector3.new(0, 0.95, 0), Vector3.new(0.7, 0, 0.7))
	puff(a, "steam", Color3.fromRGB(250, 250, 250), 2.4, 1.8, 5, Vector3.new(0, 1.5, 0), 0.35, 14)
	puff(
		a,
		"wisp",
		Color3.fromRGB(250, 250, 250),
		1,
		2.5,
		1.5,
		Vector3.new(0, 0.6, 0),
		0.75,
		nil,
		1
	)
end
function FX.fridge(m)
	local a = area(m, "Front", Vector3.new(0, 0.55, -0.5), Vector3.new(0.9, 0.6, 0))
	local e = puff(
		a,
		"mist",
		Color3.fromRGB(205, 235, 255),
		2.6,
		2.2,
		2,
		Vector3.new(0, -2.5, 0),
		0.45,
		10
	)
	e.EmissionDirection = Enum.NormalId.Front
end
function FX.counter(m)
	local a = area(m, "Floor", Vector3.new(0, 0.03, 0), Vector3.new(1, 0, 1))
	local e =
		puff(a, "dust", Color3.fromRGB(230, 215, 190), 1.4, 0.9, 4, Vector3.new(0, -1, 0), 0.5, 12)
	e.SpreadAngle = Vector2.new(80, 80)
end
local function bubbles(m)
	local a = area(m, "Body", Vector3.new(0, 0.5, 0), Vector3.new(0.8, 0.4, 0.8))
	squares(
		a,
		"bubbles",
		Color3.fromRGB(215, 245, 255),
		Color3.fromRGB(170, 220, 245),
		0.16,
		nil,
		1.5,
		Vector3.new(0, 2.5, 0),
		1
	).Lifetime =
		NumberRange.new(1.5, 2.5)
	squares(
		a,
		"burst",
		Color3.fromRGB(225, 248, 255),
		Color3.fromRGB(170, 220, 245),
		0.2,
		16,
		0,
		Vector3.new(0, 4, 0),
		6
	)
	return a
end
function FX.sea(m)
	bubbles(m)
end
function FX.squid(m)
	local a = bubbles(m)
	local e = puff(a, "ink", Color3.fromRGB(25, 22, 40), 3, 1.6, 3, Vector3.new(0, 0, 0), 0.15, 22)
	e.EmissionDirection = Enum.NormalId.Back
end

function FX.wokstove(m)
	local a = area(m, "Top", Vector3.new(0, 0.85, 0), Vector3.new(0.5, 0, 0.5))
	sparks(a, "burst", 0, 14).Speed = NumberRange.new(4 * K, 7 * K)
	local f =
		puff(a, "flare", Color3.fromRGB(255, 150, 60), 1.4, 0.5, 4, Vector3.new(0, 3, 0), 0.3, 6)
	f.LightEmission = 1
	puff(a, "smoke", Color3.fromRGB(230, 230, 230), 1.6, 2.4, 1.5, Vector3.new(0.2, 0.4, 0), 0.7, 4)
	local l = Instance.new("PointLight")
	l.Name = "Flame"
	l.Color = Color3.fromRGB(90, 150, 255)
	l.Range = 6
	l.Brightness = 1.5
	l.Parent = a
end
function FX.longgrill(m)
	local a = area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.9, 0, 0.7))
	puff(
		a,
		"smoke",
		Color3.fromRGB(225, 225, 225),
		2.2,
		3.6,
		2,
		Vector3.new(0.4, 0.3, 0),
		0.6,
		nil,
		8
	)
	sparks(a, "embers", 9)
	local l = Instance.new("PointLight")
	l.Name = "Coals"
	l.Color = Color3.fromRGB(255, 140, 50)
	l.Range = 10
	l.Brightness = 2
	l.Parent = a
end
function FX.garden(m) -- leaves shaken off a plant, crumbs of soil kicked up from a bed
	local a = area(m, "Body", Vector3.new(0, 0.6, 0), Vector3.new(0.8, 0.5, 0.8))
	squares(
		a,
		"leaves",
		Color3.fromRGB(110, 200, 70),
		Color3.fromRGB(70, 150, 50),
		0.22,
		7,
		0,
		Vector3.new(0, -6, 0),
		4
	)
	squares(
		a,
		"dirt",
		Color3.fromRGB(110, 75, 45),
		Color3.fromRGB(80, 55, 30),
		0.18,
		10,
		0,
		Vector3.new(0, -20, 0),
		6
	)
end
function FX.water(m) -- drops from the rose of the watering can (the spout is at the model front, -Z)
	local a = area(m, "Spout", Vector3.new(0, 0.75, -0.5), Vector3.new(0.15, 0.1, 0.15))
	squares(
		a,
		"drops",
		Color3.fromRGB(150, 215, 245),
		Color3.fromRGB(90, 170, 230),
		0.14,
		10,
		0,
		Vector3.new(0, -30, 0),
		2
	)
end
function FX.glint(m)
	local a = area(m, "Body", Vector3.new(0, 0.6, 0), Vector3.new(0.8, 0.4, 0.8))
	local e = sparks(a, "glint", 0, 4)
	e.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 225, 255))
	e.Size = ns(0.5 * K, 0)
	e.Speed = NumberRange.new(0, 0.3)
	e.Acceleration = Vector3.zero
	e.Lifetime = NumberRange.new(0.4, 0.7)
end
function FX.bell(m)
	local a = area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.3, 0, 0.3))
	local e = puff(a, "ring", Color3.fromRGB(255, 250, 225), 1.2, 0.45, 0.2, Vector3.zero, 0.5, 2)
	e.LightEmission = 0.6
	e.Size = NumberSequence.new(0.2 * K, 1.6 * K) -- grows outward like a sound ring
end
function FX.tank(m)
	local a = area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.3, 0, 0.3))
	local e =
		puff(a, "air", Color3.fromRGB(240, 248, 255), 0.6, 0.6, 6, Vector3.new(0, 1, 0), 0.4, 8)
	e.EmissionDirection = Enum.NormalId.Right -- out of the valve outlet
end
function FX.boat(m)
	area(m, "Top", Vector3.new(0, 0.5, 0), Vector3.new(0.3, 0, 0.3)) -- sound source for the idling engine
	-- prop wash at the far end of the shaft (model-local +Z, measured in Studio)
	local a = area(m, "Wash", Vector3.new(0, 0.05, 0.48), Vector3.new(0.3, 0.1, 0.06))
	squares(
		a,
		"wash",
		Color3.fromRGB(225, 248, 255),
		Color3.fromRGB(170, 220, 245),
		0.3,
		24,
		0,
		Vector3.new(0, 3, 0),
		6
	)
	squares(
		a,
		"bubbles",
		Color3.fromRGB(215, 245, 255),
		Color3.fromRGB(170, 220, 245),
		0.2,
		nil,
		2,
		Vector3.new(0, 2.5, 0),
		1
	)
end
function FX.shop(m) -- buildings: warm light in the lanterns, thin smoke over any coals (CO), a sparkle on click
	area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.3, 0, 0.3))
	local a = area(m, "Body", Vector3.new(0, 0.45, 0), Vector3.new(0.8, 0.5, 0.8))
	local e = sparks(a, "burst", 0, 14)
	e.Color = ColorSequence.new(Color3.fromRGB(255, 244, 210), Color3.fromRGB(255, 210, 120))
	local lit = 0
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") and p.Name == "LT" and p.Size.X > 0.4 and lit < 6 then
			local l = Instance.new("PointLight")
			l.Color = Color3.fromRGB(255, 200, 120)
			l.Range = 10
			l.Brightness = 1.2
			l.Parent = p
			lit += 1
		elseif p:IsA("BasePart") and p.Name == "CO" and not m.Fx:FindFirstChild("Smoke") then
			local s = area(m, "Smoke", Vector3.zero, Vector3.new(0.05, 0, 0.05))
			s.CFrame = p.CFrame + Vector3.new(0, p.Size.Y, 0)
			puff(
				s,
				"smoke",
				Color3.fromRGB(225, 225, 225),
				1.6,
				3,
				2,
				Vector3.new(0.3, 0.3, 0),
				0.5,
				nil,
				4
			)
		end
	end
end
function FX.conveyor(m)
	area(m, "Top", Vector3.new(0, 1, 0), Vector3.new(0.5, 0, 0.5)) -- sound source for the motor hum
end

local function label(parent, text, face)
	local g = Instance.new("SurfaceGui")
	g.Face = face
	g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	g.PixelsPerStud = 50
	g.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Text = text
	t.TextScaled = true
	t.FontFace = FONT
	t.TextColor3 = Color3.fromRGB(28, 28, 34)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft, pad.PaddingRight = UDim.new(0.06, 0), UDim.new(0.06, 0)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0.12, 0), UDim.new(0.12, 0)
	pad.Parent = t
	t.Parent = g
	g.Parent = parent
	return g
end

-- the model's world-axis box (GetBoundingBox is in the model's own, possibly turned, frame)
local function worldBox(m: Model): (Vector3, Vector3)
	local cf, size = m:GetBoundingBox()
	local r = cf.Rotation
	local ext = (r.RightVector * size.X):Abs()
		+ (r.UpVector * size.Y):Abs()
		+ (r.LookVector * size.Z):Abs()
	return cf.Position, ext
end

local function clearOld()
	for _, c in workspace:GetChildren() do
		for _, pat in OLD do
			if c.Name:find(pat) then
				c:Destroy()
				break
			end
		end
	end
end

return function(origin: CFrame?, opts: { clearOld: boolean? }?)
	origin = origin or ORIGIN
	if opts and opts.clearOld then
		clearOld()
	end
	local old = workspace:FindFirstChild("Stand")
	if old then
		old:Destroy()
	end
	local stand = Instance.new("Model")
	stand.Name = "Stand"
	stand.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- always fully on every client (StreamingEnabled is on)
	local itemsF = Instance.new("Folder")
	itemsF.Name = "Items"
	itemsF.Parent = stand
	-- rows run along X; the viewer stands on +Z looking -Z, so models are turned 180 to face them
	local face = CFrame.Angles(0, math.pi, 0)
	local count = 0
	local zFront = 0 -- front edge (+z side) of the next line, origin-relative, grows towards -z
	local minX, maxX = 0, 0

	for _, row in Items.Rows do
		-- 1. build every model of the row at the origin and measure it
		local list = {}
		for _, it in Items.Items do
			if it.row == row.key then
				local data = Models:FindFirstChild(it.id .. "Data")
				if not data then
					warn(`[Stand] no model data for {it.id}`)
					continue
				end
				local turn = face * CFrame.Angles(0, math.rad(it.yaw or 0), 0)
				local ok, m = pcall(ModelBuild, require(data), origin * turn, "Model")
				if not ok then
					warn(`[Stand] {it.id} failed: {m}`)
					continue
				end
				local centre, ext = worldBox(m)
				local w = math.max(it.pedW or 0, ext.X + 2 * MARGIN, PED.X)
				local d = math.max(row.depth or 0, ext.Z + 2 * MARGIN, PED.Z)
				table.insert(list, { it = it, m = m, centre = centre, ext = ext, w = w, d = d })
			end
		end
		if #list == 0 then
			continue
		end
		-- 2. split into lines no longer than MAX_LINE
		local lines, cur, run = {}, {}, 0
		for _, e in list do
			if #cur > 0 and run + GAP + e.w > MAX_LINE then
				table.insert(lines, cur)
				cur, run = {}, 0
			end
			run += (if #cur > 0 then GAP else 0) + e.w
			table.insert(cur, e)
		end
		table.insert(lines, cur)

		for li, line in lines do
			local run2, D = 0, 0
			for i, e in line do
				run2 += (if i > 1 then GAP else 0) + e.w
				D = math.max(D, e.d)
			end
			local z = zFront - D / 2
			local x = -run2 / 2
			minX, maxX = math.min(minX, x - GAP), math.max(maxX, -x)
			-- floor pad of the line (studded), reaching half an aisle each side so the walkway is one surface
			part({
				Name = "Pad_" .. row.key,
				Size = Vector3.new(run2 + 2 * GAP, 0.4, D + AISLE),
				Color = Color3.fromRGB(236, 228, 210),
				Material = Enum.Material.Plastic,
				TopSurface = Enum.SurfaceType.Studs,
				CFrame = origin * CFrame.new(0, 0.2, z),
			}).Parent =
				stand
			if li == 1 then -- header sign at the left end of the row's first line
				local sx, sz = x - GAP / 2 - 3.5, zFront + 1
				local sign = part({
					Name = "Sign_" .. row.key,
					Size = Vector3.new(7, 3, 0.6),
					Color = Color3.new(1, 1, 1),
					CFrame = origin * CFrame.new(sx, 4.5, sz),
					TopSurface = Enum.SurfaceType.Studs,
				})
				local edge = part({
					Name = "SignEdge",
					Size = Vector3.new(7.6, 3.6, 0.5),
					Color = row.color,
					CFrame = sign.CFrame * CFrame.new(0, 0, -0.1),
				})
				local post = part({
					Name = "SignPost",
					Size = Vector3.new(0.8, 3, 0.8),
					Color = Color3.fromRGB(40, 40, 46),
					CFrame = origin * CFrame.new(sx, 1.5, sz - 0.2),
				})
				label(sign, row.th, Enum.NormalId.Back)
				sign.Parent, edge.Parent, post.Parent = stand, stand, stand
				minX = math.min(minX, sx - 4)
			end
			for _, e in line do
				local it, m = e.it, e.m
				local at = origin * CFrame.new(x + e.w / 2, 0, z)
				x += e.w + GAP
				local pedSize = Vector3.new(e.w, PED.Y, e.d)
				local ped = part({
					Name = "Pedestal",
					Size = pedSize,
					Color = row.color,
					CFrame = at * CFrame.new(0, 0.4 + PED.Y / 2, 0),
					Material = Enum.Material.Plastic,
					TopSurface = Enum.SurfaceType.Studs,
				})
				local rim = part({
					Name = "Rim",
					Size = pedSize + Vector3.new(0.6, -1, 0.6),
					Color = Color3.fromRGB(40, 40, 46),
					CFrame = at * CFrame.new(0, 0.7, 0),
				})
				local plate = part({
					Name = "Plate",
					Size = Vector3.new(math.clamp(e.w, PED.X + 1.5, 14), 1.2, 0.3),
					Color = Color3.new(1, 1, 1),
					CFrame = at * CFrame.new(0, PED.Y - 0.3, e.d / 2 + 0.45),
					CanQuery = false,
				})
				label(plate, it.th, Enum.NormalId.Back)
				local holder = Instance.new("Model")
				holder.Name = it.id
				ped.Parent, rim.Parent, plate.Parent = holder, holder, holder
				-- footprint centred on the pedestal, lowest point on its top
				local top = at.Position + Vector3.new(0, 0.4 + PED.Y + (it.lift or 0), 0)
				local bottom = e.centre - Vector3.new(0, e.ext.Y / 2, 0)
				m:PivotTo(m:GetPivot() + (top - bottom))
				m.Parent = holder
				K = e.ext.Y / (TUNED[it.fx] or e.ext.Y)
				local fx = FX[it.fx]
				if fx then
					fx(m, it)
				end
				-- click target: pedestal + an invisible box round the model
				local cf, size = m:GetBoundingBox()
				local hit = part({
					Name = "Hit",
					Size = size + Vector3.new(0.5, 0.5, 0.5),
					CFrame = cf,
					Transparency = 1,
					CanCollide = false,
					CanTouch = false,
				})
				hit.Parent = holder
				for _, p in { ped, hit } do
					local cd = Instance.new("ClickDetector")
					cd.MaxActivationDistance = 60
					cd.Parent = p
				end
				holder:SetAttribute("Row", row.key)
				holder.Parent = itemsF
				count += 1
			end
			zFront -= D + AISLE
		end
	end
	-- arrival spot in front of the first line (StandDemo's T key teleports here)
	local arrive = part({
		Name = "Arrive",
		Size = Vector3.new(maxX - minX + 2 * GAP, 0.4, 24),
		Color = Color3.fromRGB(236, 228, 210),
		Material = Enum.Material.Plastic,
		TopSurface = Enum.SurfaceType.Studs,
		CFrame = origin * CFrame.new((minX + maxX) / 2, 0.2, AISLE / 2 + 12),
	})
	arrive.Parent = stand
	stand.PrimaryPart = arrive
	stand.Parent = workspace
	print(`[Stand] {count} models on {#Items.Rows} rows, from z {origin.Z} to {origin.Z + zFront}`)
	return count
end
