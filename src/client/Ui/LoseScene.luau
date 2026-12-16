-- LoseScene - the losing cutscene (design/prompts/51-game-over.md, the user passed it 2026-12-16). Run by LoseController.
-- A small bomb lands, fizzles out, the cooks relax, then the giant one arrives. Client only, display only.
-- Everything is a function of the time t, so any frame can be frozen: set(t).
-- Everything is in the game's own look: stepped boxes with studs (no smooth balls), the customers' people, the walkout
-- board and the stool that are already in the shop. The picture on the bombs and the board says why the run was lost.
-- shortcut: always two cooks, however many play; one each when the players' own characters have a stud look.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Tokens = require(ReplicatedStorage.Shared.Config.CardLook).Tokens
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild)

local V, N, A = Vector3.new, CFrame.new, CFrame.Angles
local rgb = Color3.fromRGB
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local AWAY = N(0, -900, 0)
local SIDES =
	{ "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }

local MID = V(-62.5, 0, 0) -- the shop's middle on the sand
local CORE = V(-62.5, 6, 0) -- where it blows up
local REST = V(-82, 2.6, 50) -- where the small bomb stops

local T = {
	Hit = 1.15, -- the small bomb on the roof
	Close = 3.1, -- cut to the cooks
	Fizzle = 4.5,
	Shrug = 4.9,
	Shadow = 5.7,
	Giant = 6.2, -- cut: the giant one over the roof
	Drop = 6.95,
	White = 7.3, -- contact: black shop on white
	Boom = 7.65,
	Fall = 10.4, -- slow motion ends
	Ruin = 11.9, -- cut to what is left
	Board = 12.3,
	Stamp = 12.9,
	StampStep = 0.28,
	Tag = 13.8,
	Stool = 14.5, -- one last stool comes down
	Button = 14.9,
	Length = 17,
}

local LoseScene = { T = T }

local function span(t: number, a: number, b: number): number
	return math.clamp((t - a) / (b - a), 0, 1)
end
local function smooth(u: number): number
	return u * u * (3 - 2 * u)
end
local function backOut(u: number): number
	local k = u - 1
	return 1 + 2.7 * k * k * k + 1.7 * k * k
end

-- an empty purse, for a run that ended without money
local PURSE = {
	"...##.##...",
	"..#######..",
	".#.......#.",
	"#...###...#",
	"#...#.#...#",
	"#...#.#...#",
	"#...###...#",
	".#.......#.",
	"..#######..",
}

export type Cause = "Angry" | "Money"

function LoseScene.build(cause: Cause, dayNumber: number)
	local rng = Random.new(7)
	local folder = Instance.new("Folder")
	folder.Name = "LoseScene"

	local function part(
		size: Vector3,
		color: Color3,
		material: Enum.Material?,
		shape: Enum.PartType?
	): Part
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Shape = shape or Enum.PartType.Block
		p.Size, p.Color, p.Material = size, color, material or SMOOTH
		p.CFrame = AWAY
		p.Parent = folder
		return p
	end

	local cast = Instance.new("Model")
	cast.Parent = folder

	local function studs(p: Part): Part
		p.Material = Enum.Material.Plastic
		for _, side in SIDES do
			(p :: any)[side] = Enum.SurfaceType.Studs
		end
		return p
	end

	-- a set of parts moved together; sq squashes it
	local function rig()
		local list: { { p: BasePart, at: CFrame, size: Vector3 } } = {}
		local r = { list = list }
		function r.take(p: BasePart, at: CFrame)
			table.insert(list, { p = p, at = at, size = p.Size })
		end
		function r.add(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
			local p = part(size, color, material)
			r.take(p, at)
			return p
		end
		function r.put(cf: CFrame, sq: number?)
			local k = if sq and sq > 0 then V(1 + sq * 0.5, 1 - sq, 1 + sq * 0.5) else nil
			for _, e in list do
				e.p.CFrame = cf * (if k then e.at.Rotation + e.at.Position * k else e.at)
				if sq then
					e.p.Size = if k then e.size * k else e.size
				end
			end
		end
		return r
	end

	-- one of the game's own stud models (or one bone of it) as a rig standing on that bone
	local function fromModel(data: any, bone: string?, scale: number)
		local m = ModelBuild(data, N(), "Piece")
		local r = rig()
		local base = if bone then (m:FindFirstChild(`B_{bone}`) :: BasePart).CFrame else N()
		for _, p in m:GetChildren() do
			local w = p:FindFirstChildOfClass("Weld")
			if w and (not bone or (w.Part0 :: BasePart).Name == `B_{bone}`) then
				local at = base:ToObjectSpace((p :: BasePart).CFrame)
				w:Destroy()
				local b = p :: BasePart
				b.Anchored, b.Size = true, b.Size * scale
				b.Parent = folder
				r.take(b, at.Rotation + at.Position * scale)
			end
		end
		m:Destroy()
		return r
	end

	-- a ball in steps: rows of boxes, n cells across
	local function steps(R: number, n: number, each: (Vector3, CFrame) -> ())
		local c = 2 * R / n
		for i = 1, n do
			for j = 1, n do
				local y, z = (i - 0.5) * c - R, (j - 0.5) * c - R
				local half = R * R - y * y - z * z
				local w = if half > 0 then math.round(2 * math.sqrt(half) / c) else 0
				if w > 0 then
					w += (n - w) % 2 -- stays on the grid
					each(V(w * c, c, c), N(0, y, z))
				end
			end
		end
	end
	-- a flat round patch in steps, on the ground
	local function patch(R: number, n: number, color: Color3)
		local r, c = rig(), 2 * R / n
		for j = 1, n do
			local z = (j - 0.5) * c - R
			r.add(V(2 * math.round(math.sqrt(R * R - z * z) / c) * c, 0.1, c), N(0, 0, z), color)
		end
		return r
	end
	-- a puff of fire, smoke or sand: three crossed boxes
	local PUFF = { V(1, 0.55, 0.8), V(0.8, 0.55, 1), V(0.72, 1, 0.72) }
	local function blob(color: Color3, glows: boolean)
		local list = {}
		for i in PUFF do
			local p = part(V(1, 1, 1), color, if glows then NEON else nil)
			p.CastShadow = false
			list[i] = if glows then p else studs(p)
		end
		return function(cf: CFrame, size: number, tone: Color3?)
			for i, p in list do
				p.CFrame = cf
				p.Size = PUFF[i] * math.max(size, 0.1)
				if tone then
					p.Color = tone
				end
			end
		end
	end

	---------------------------------------------------------------- the bombs
	local RED = rgb(255, 62, 40)
	local function bomb(R: number, color: Color3)
		local r = rig()
		steps(R, 9, function(size, at)
			studs(r.add(size, at, color))
		end)
		studs(r.add(V(0.72, 0.4, 0.72) * R, N(0, 1.08 * R, 0), rgb(70, 70, 82)))
		for y, line in if cause == "Money" then PURSE else {} do
			for x = 1, #line do
				if string.sub(line, x, x) == "#" then
					local at = V((x - 6) * 0.125, (5 - y) * 0.125, 0.9) * R
					r.add(V(0.125, 0.125, 0.3) * R, N(at), RED, NEON)
				end
			end
		end
		for side = -1, if cause == "Money" then -2 else 1, 2 do -- an angry face on the front, in squares
			local function dot(x: number, y: number, w: number, h: number)
				r.add(V(w, h, 0.3) * R, N(side * x * R, y * R, 0.9 * R), RED, NEON)
			end
			dot(0.6, 0.5, 0.17, 0.15)
			dot(0.44, 0.4, 0.17, 0.15)
			dot(0.28, 0.3, 0.17, 0.15)
			dot(0.42, 0.12, 0.24, 0.2)
			dot(0.09, -0.28, 0.18, 0.13)
			dot(0.26, -0.36, 0.17, 0.13)
			dot(0.4, -0.47, 0.13, 0.14)
		end
		-- the fuse: short rope pieces bending over, burnt away from the end
		local fuse, at = {}, N(0, 1.25 * R, 0)
		for i = 1, 9 do
			at = at * A(0, 0, -0.17)
			local p = r.add(
				V(0.13, 0.17, 0.13) * R,
				at,
				if i % 2 == 0 then rgb(206, 160, 96) else rgb(176, 130, 74)
			)
			table.insert(fuse, { p = p, at = at * N(0, 0.08 * R, 0) })
			at = at * N(0, 0.14 * R, 0)
		end
		local spark = {}
		for i = 1, 5 do
			spark[i] = part(
				V(0.1, 0.7, 0.1) * R,
				if i % 2 == 0 then rgb(255, 250, 220) else rgb(255, 180, 60),
				NEON
			)
		end
		local light = Instance.new("PointLight")
		light.Color, light.Range = rgb(255, 190, 110), math.min(6 * R, 60)
		light.Parent = spark[1]
		if R < 5 then
			for _, e in r.list do
				e.p.Parent = cast
			end
		end
		-- burnt 0..1, lit: is there still a spark, sq: squash of the body
		return function(cf: CFrame?, burnt: number, lit: boolean, t: number, sq: number)
			r.put(cf or AWAY, sq)
			local left = math.max(1, math.ceil(#fuse * (1 - burnt)))
			for i, f in fuse do
				f.p.Transparency = if i <= left then 0 else 1
			end
			light.Enabled = cf ~= nil and lit
			light.Brightness = 0.9 + 0.5 * math.sin(t * 47)
			for i, s in spark do
				s.CFrame = if cf and lit
					then cf * fuse[left].at * A(0, 0, i * 2.2 + math.floor(t * 24) * 1.3) * A(
						i * 1.1,
						0,
						0
					) * N(0, 0.2 * R, 0)
					else AWAY
			end
		end
	end
	local small, giant = bomb(2.6, rgb(44, 44, 54)), bomb(16, rgb(72, 72, 92))

	-- the trail of sparks behind a falling bomb
	local trail = {}
	for i = 1, 26 do
		local color = if i < 8
			then rgb(255, 240, 190)
			elseif i < 16 then rgb(255, 176, 60)
			else rgb(240, 100, 30)
		trail[i] = part(V(1, 1, 1), color, NEON)
	end

	---------------------------------------------------------------- the cooks
	-- the tourist's body in a cook's clothes, so they are the same people as the customers
	local SOOT = rgb(56, 48, 46)
	local NOT_A_COOK =
		{ HB = 1, HC = 1, HD = 1, FR = 1, FW = 1, FG = 1, FY = 1, CM = 1, CL = 1, CS = 1, BL = 1 }
	local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
	local function cook(skin: string, skin2: string, hair: string)
		local base = require(Models.CustTouristData) :: any
		local data = table.clone(base)
		data.Colors = table.clone(base.Colors)
		for k, v in
			{
				SK = skin,
				S2 = skin2,
				HR = hair,
				SH = "f6f2e8",
				S3 = "dcd6c8",
				PA = "3c4660",
				P2 = "323a50",
				FF = "2c2a30",
				FS = "201e24",
				HW = "fbf9f2",
				AP = "96603c",
				AQ = "7c4c2e",
			}
		do
			data.Colors[k] = v
		end
		data.Boxes = {}
		for _, b in base.Boxes do
			if not NOT_A_COOK[b[2]] then
				table.insert(data.Boxes, b)
			end
		end
		for _, b in
			{
				{ "head", "HW", V(2.06, 0.6, 2.06), V(0, 5.2, 0) }, -- the hat
				{ "head", "HW", V(2.5, 0.75, 2.5), V(0, 5.85, 0) },
				{ "head", "HW", V(2, 0.35, 2), V(0, 6.38, 0) },
				{ "hips", "AP", V(1.3, 1.1, 0.16), V(0, 2.6, -0.64) }, -- the apron
				{ "hips", "AP", V(1.64, 1.2, 0.2), V(0, 1.5, -0.64) },
				{ "hips", "AQ", V(0.7, 0.4, 0.1), V(0, 1.6, -0.78) },
			}
		do
			table.insert(data.Boxes, { b[1], b[2], b[3], b[4], X, Y, Z })
		end
		local m = ModelBuild(data, N(), "Cook")
		local rest: { [string]: Vector3 } = {}
		for _, b in data.Bones do
			rest[b[1]] = b[3]
		end
		local parts = {}
		for _, p in m:GetChildren() do
			local w = p:FindFirstChildOfClass("Weld")
			if w and p:IsA("BasePart") then
				local joint = string.sub((w.Part0 :: BasePart).Name, 3)
				local up = p.CFrame:VectorToObjectSpace(Y)
				table.insert(parts, {
					p = p,
					joint = joint,
					at = w.C0,
					key = p.Name,
					clean = p.Color,
					size = p.Size,
					up = V(math.abs(up.X), math.abs(up.Y), math.abs(up.Z)),
					face = string.match(joint, "^face(.)$"),
				})
				w:Destroy()
				p.Anchored = true
				p.Parent = cast
			end
		end
		m:Destroy()
		-- which of the customers' faces: N plain, H happy, B bored, A angry
		return function(at: CFrame?, face: string, o: { [string]: number })
			if not at then
				for _, e in parts do
					e.p.CFrame = AWAY
				end
				return
			end
			local J = { root = at * A(0, math.pi, 0) } -- the models look down -Z
			local function joint(name: string, parent: string, turn: CFrame)
				J[name] = J[parent] * N(rest[name] - rest[parent]) * turn
			end
			local arms, fore = o.arms or 0, o.fore or 0
			joint("hips", "root", A(-(o.lean or 0), 0, 0))
			joint("head", "hips", A(0, o.yaw or 0, 0) * A(o.pitch or 0, 0, o.tilt or 0))
			joint("arm.L", "hips", A(0, 0, -arms))
			joint("arm.R", "hips", A(0, 0, arms))
			joint("fore.L", "arm.L", A(fore, 0, 0))
			joint("fore.R", "arm.R", A(fore, 0, 0))
			joint("leg.L", "root", N())
			joint("leg.R", "root", N())
			joint("face" .. face, "head", N())
			local open = (1 - 0.85 * (o.blink or 0)) * (1 + (o.wide or 0))
			for _, e in parts do
				local j = J[e.joint]
				e.p.CFrame = if j then j * e.at else AWAY
				if e.face == face then
					local k = if e.key == "EY" or e.key == "GL"
						then open
						elseif e.key == "MO" then 1 + 3 * (o.gasp or 0)
						else 1
					e.p.Size = e.size * (V(1, 1, 1) + e.up * (k - 1))
				end
				e.p.Color = if not o.soot
					then e.clean
					elseif e.key == "EY" then rgb(252, 252, 252)
					elseif e.key == "GL" then rgb(20, 18, 20)
					else e.clean:Lerp(SOOT, 0.72)
			end
		end
	end
	local cookA, cookB = cook("f2bf98", "d89c76", "3a2a22"), cook("c68a5e", "a8704a", "1e1a1c")

	---------------------------------------------------------------- the shop, in pieces
	local map = workspace:WaitForChild("KruaMap")
	local shop = map:WaitForChild("Shop")
	local hide: { Instance } = {}
	-- guests, marks and table cues that other scripts draw: out of the picture from the start
	local away: { Instance } = {}
	for _, o in workspace:GetChildren() do
		local ours = o == map or o:IsA("Terrain") or o:IsA("Camera")
		if not ours and not (o:IsA("Model") and Players:GetPlayerFromCharacter(o)) then
			table.insert(away, o)
		end
	end
	type Unit = {
		p: BasePart,
		from: CFrame,
		hang: Vector3,
		dir: Vector3,
		axis: Vector3,
		spin: number,
		slow: number,
		land: CFrame,
		late: number,
		fall: number,
	}
	local units: { Unit } = {}

	local function unit(p: BasePart, size: Vector3, low: number)
		local from = p.CFrame
		local out = from.Position - CORE
		local dir = (out * V(1, 0.75, 1.15) + rng:NextUnitVector() * 12 + V(0, 8, 0)).Unit
		local bulk = size.Magnitude
		local hang = CORE + dir * V(1.12, 0.85, 1) * rng:NextNumber(36, 80)
		hang = V(hang.X, math.max(hang.Y, 2 + bulk * 0.35 + rng:NextNumber(0, 8)), hang.Z)
		-- where it lies at the end: most on the heap, the rest thrown about on the sand
		local thick = math.min(size.X, size.Y, size.Z)
		local flat = if size.Y == thick
			then N()
			elseif size.X == thick then A(0, 0, math.pi / 2)
			else A(math.pi / 2, 0, 0)
		local a, d = rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber())
		local y, tip = rng:NextNumber(0, 1) * 9 * (1 - d) ^ 1.1 + low, 0.5
		if rng:NextNumber() > 0.8 then
			d, y, tip = rng:NextNumber(1, 1.75), low, 0.05
		end
		local x, z = MID.X + math.cos(a) * d * 42, math.sin(a) * d * 25 - 2
		-- the cooks, the posts and the board keep the middle front clear
		if z > 26 and math.abs(x - MID.X) < 26 then
			z -= 26
		end
		table.insert(units, {
			p = p,
			from = from,
			hang = hang,
			dir = dir,
			axis = rng:NextUnitVector(),
			spin = rng:NextNumber(0.6, 2.6),
			slow = rng:NextNumber(0.1, 0.45),
			land = N(x, y, z) * A(
				rng:NextNumber(-tip, tip),
				rng:NextNumber(0, math.pi * 2),
				rng:NextNumber(-tip, tip)
			) * flat,
			late = rng:NextNumber(0, 0.25),
			fall = 0.45 + hang.Y * 0.008,
		})
	end

	local function copy(src: BasePart): BasePart
		local p = src:Clone()
		for _, d in p:GetDescendants() do
			if not (d:IsA("DataModelMesh") or d:IsA("Decal")) then
				d:Destroy()
			end
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
		p.CastShadow = src.Size.Magnitude > 5
		p.Parent = folder
		return p
	end

	-- a long board breaks: no piece longer than this
	local LONG = 9
	local function single(src: BasePart)
		local s = src.Size
		local n = V(math.ceil(s.X / LONG), math.ceil(s.Y / LONG), math.ceil(s.Z / LONG))
		if not src:IsA("Part") or src.Shape ~= Enum.PartType.Block or n.X * n.Y * n.Z > 80 then
			n = V(1, 1, 1)
		end
		local each = s / n
		for i = 1, n.X do
			for j = 1, n.Y do
				for k = 1, n.Z do
					local p = copy(src)
					p.Size = each
					p.CFrame = src.CFrame * N(V(i - 0.5, j - 0.5, k - 0.5) * each - s / 2)
					unit(p, each, math.min(each.X, each.Y, each.Z) / 2)
				end
			end
		end
	end
	-- a pan, a lamp, a table: one unit, its parts welded to the first
	local function whole(m: Model, list: { BasePart })
		local cf, size = m:GetBoundingBox()
		if math.max(size.X, size.Y, size.Z) > 13 then -- the storeroom, the big sign: these break too
			for _, src in list do
				single(src)
			end
			return
		end
		local base = part(V(1, 1, 1), rgb(0, 0, 0))
		base.Transparency, base.CFrame, base.CastShadow = 1, N(cf.Position), false
		for _, src in list do
			local p = copy(src)
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = base, p, base.CFrame:ToObjectSpace(src.CFrame)
			w.Parent = p
			p.Anchored, p.Massless = false, true
		end
		unit(base, size, math.min(size.X, size.Y, size.Z) * 0.45)
	end

	local groups: { [Model]: { BasePart } } = {}
	local function gather(root: Instance)
		for _, d in root:GetDescendants() do
			if d:IsA("BasePart") and d.Transparency < 1 then
				local m = d:FindFirstAncestorOfClass("Model")
				if m == nil or m == shop then
					single(d)
				else
					groups[m] = groups[m] or {}
					table.insert(groups[m], d)
				end
			end
		end
	end
	gather(shop)
	table.insert(hide, shop)
	for _, c in map:GetChildren() do
		if c ~= shop and c.Name ~= "Land" and c:IsA("PVInstance") then
			local at = if c:IsA("Model") then c:GetBoundingBox().Position else c:GetPivot().Position
			if math.abs(at.X - MID.X) < 50 and math.abs(at.Z) < 50 and at.Y > 0.5 then
				if c:IsA("Model") then
					gather(c)
				end
				table.insert(hide, c)
			end
		end
	end
	for m, list in groups do
		whole(m, list)
	end
	local bps, cfs = table.create(#units), table.create(#units, AWAY)
	for i, u in units do
		bps[i] = u.p
	end

	-- a few roof tiles jump where the small bomb bounces
	local chips = {}
	for i = 1, 16 do
		local a = i / 16 * math.pi * 2
		chips[i] = {
			p = part(V(1.6, 0.4, 1.2), if i % 2 == 0 then rgb(184, 92, 62) else rgb(172, 82, 54)),
			v = V(
				math.cos(a) * rng:NextNumber(5, 12),
				rng:NextNumber(12, 24),
				math.sin(a) * rng:NextNumber(4, 9) + 5
			),
			w = rng:NextUnitVector() * rng:NextNumber(5, 12),
		}
	end

	---------------------------------------------------------------- the blast
	local puffs = {}
	local function puffLayer(
		n: number,
		color: Color3,
		dark: Color3,
		material: Enum.Material,
		reach: number,
		size: number
	)
		for _ = 1, n do
			local d = rng:NextUnitVector()
			table.insert(puffs, {
				put = blob(color, material == NEON),
				at = V(d.X * 1.25, math.abs(d.Y) * 0.95, d.Z) * reach * rng:NextNumber(0.75, 1.1),
				size = size * rng:NextNumber(0.7, 1.25),
				color = color,
				dark = dark,
				up = rng:NextNumber(0.5, 1.4),
			})
		end
	end
	puffLayer(12, rgb(255, 252, 235), rgb(255, 214, 110), NEON, 9, 24)
	puffLayer(26, rgb(255, 214, 92), rgb(255, 140, 40), NEON, 21, 19)
	puffLayer(34, rgb(255, 140, 38), rgb(196, 62, 24), NEON, 31, 16)
	puffLayer(34, rgb(96, 66, 56), rgb(44, 38, 42), SMOOTH, 37, 15)

	local streaks = {}
	for i = 1, 70 do
		local d = rng:NextUnitVector()
		streaks[i] = {
			p = part(
				V(0.35, 0.35, 1),
				if i % 3 == 0 then rgb(255, 250, 225) else rgb(255, 178, 70),
				NEON
			),
			d = V(d.X, math.abs(d.Y) + 0.08, d.Z).Unit,
			r = rng:NextNumber(38, 78),
			len = rng:NextNumber(5, 16),
		}
	end
	local RING = 72
	local ring, dust = {}, {}
	for i = 1, RING do
		ring[i] = part(V(1, 0.5, 1), rgb(255, 238, 200), NEON)
		ring[i].CastShadow = false
		dust[i] = {
			put = blob(rgb(222, 206, 172), false),
			k = rng:NextNumber(0.8, 1),
			s = rng:NextNumber(3, 7.5),
		}
	end
	local lamp = part(V(1, 1, 1), rgb(255, 255, 255))
	lamp.Transparency = 1
	local glow = Instance.new("PointLight")
	glow.Range, glow.Color, glow.Shadows = 60, rgb(255, 205, 150), false
	glow.Parent = lamp
	local wall = part(V(500, 260, 1), rgb(226, 84, 20), NEON)
	local sun = patch(50, 25, rgb(255, 232, 190))
	for _, e in sun.list do
		e.p.Material = NEON
	end
	local rays = {}
	for i = 1, 18 do
		rays[i] = part(V(if i % 2 == 0 then 5 else 9, 150, 1), rgb(255, 150, 50), NEON)
	end
	local shadow = patch(46, 23, rgb(8, 8, 16))
	local scorch = patch(54, 36, rgb(84, 72, 66))

	local black = {}
	local sign = map:FindFirstChild("ShopSign")
	for i, o in { shop, cast, sign } do
		local h = Instance.new("Highlight")
		h.FillColor, h.OutlineTransparency, h.FillTransparency = rgb(12, 8, 10), 1, 0
		h.DepthMode, h.Enabled, h.Adornee = Enum.HighlightDepthMode.Occluded, false, o
		h.Parent = folder
		black[i] = h
	end

	---------------------------------------------------------------- what is left
	local WOOD, DARK, CORD = rgb(206, 154, 100), rgb(92, 56, 34), rgb(196, 160, 104)
	local postL = part(V(1.6, 22, 1.6), rgb(112, 70, 42))
	local postR = part(V(1.6, 20, 1.6), rgb(112, 70, 42))
	local BIG = 4 -- times the board in the kitchen
	local board = fromModel(require(Models.WoodCardData), "board", BIG)
	for _, e in board.list do
		e.at = N(0, -3.2, 0) * A(0, math.pi, 0) * e.at
	end
	for side = -1, 1, 2 do
		board.add(V(0.25, 5, 0.25), N(side * 6, 2.6, 0), CORD)
	end
	local rope = part(V(0.3, 0.3, 1), CORD)
	local tokens = {}
	for i = 1, 3 do
		local face = part(V(1, 1, 0.01) * Tokens.Size * 0.8 * BIG, rgb(255, 255, 255))
		face.Transparency = 1
		local d = Instance.new("Decal")
		d.Face, d.Texture =
			Enum.NormalId.Back,
			`{Icons.Base}{if cause == "Money" then "purse_empty" else "face_angry"}.png`
		d.Parent = face
		tokens[i] = {
			disc = part(
				V(0.16, Tokens.Size, Tokens.Size) * BIG,
				Tokens.Angry,
				nil,
				Enum.PartType.Cylinder
			),
			face = face,
		}
	end
	local tag = rig()
	tag.add(V(3.4, 2.8, 0.45), N(0, -2.2, 0), DARK)
	tag.add(V(0.2, 1.2, 0.2), N(0, -0.4, 0), CORD)
	local tagFace = tag.add(V(3, 2.4, 0.55), N(0, -2.2, 0), WOOD)
	local sg = Instance.new("SurfaceGui")
	sg.Face, sg.SizingMode, sg.PixelsPerStud =
		Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60
	local day = Instance.new("TextLabel")
	day.BackgroundTransparency, day.Size, day.Text = 1, UDim2.fromScale(1, 1), tostring(dayNumber)
	day.Font, day.TextScaled, day.TextColor3 = Enum.Font.FredokaOne, true, DARK
	day.Parent = sg
	sg.Parent = tagFace

	local stool = fromModel(require(Models.StoolData), nil, 1)
	local flames, smokes, embers, fizz = {}, {}, {}, {}
	for i = 1, 9 do
		flames[i] = {
			a = part(V(1, 1, 1), rgb(255, 128, 30), NEON),
			b = part(V(1, 1, 1), rgb(255, 226, 120), NEON),
			at = V(MID.X + rng:NextNumber(-30, 30), rng:NextNumber(1.5, 5), rng:NextNumber(-4, 20)),
			s = rng:NextNumber(1, 2.2),
			k = rng:NextNumber(0, 9),
		}
	end
	for i = 1, 36 do
		smokes[i] = {
			put = blob(rgb(86, 82, 92), false),
			at = flames[(i - 1) % 5 + 1].at + V(0, 1, -3),
			k = (i - 1) // 5 / 7 + rng:NextNumber(0, 0.06),
			s = rng:NextNumber(0.7, 1.2),
		}
	end
	for i = 1, 40 do
		embers[i] = {
			p = part(V(0.22, 0.22, 0.22), rgb(255, 160, 60), NEON),
			at = V(MID.X + rng:NextNumber(-36, 36), 0, rng:NextNumber(-12, 34)),
			k = rng:NextNumber(),
			sp = rng:NextNumber(0.12, 0.3),
		}
	end
	for i = 1, 6 do
		fizz[i] = blob(rgb(206, 202, 208), false)
	end

	---------------------------------------------------------------- screen
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "LoseScene", true, -20, false -- under the mouse dot (CameraController)
	local function bar(y: number): Frame
		local f = Instance.new("Frame")
		f.BackgroundColor3, f.BorderSizePixel = rgb(0, 0, 0), 0
		f.AnchorPoint, f.Position = Vector2.new(0, y), UDim2.fromScale(0, y)
		f.ZIndex = 2
		f.Parent = gui
		return f
	end
	local top, bottom = bar(0), bar(1)
	local flash = Instance.new("Frame")
	flash.Size, flash.BackgroundColor3, flash.BorderSizePixel =
		UDim2.fromScale(1, 1), rgb(255, 252, 240), 0
	flash.Parent = gui
	-- Modal frees the mouse from first person; it also keeps clicks off the shop behind
	local cover = Instance.new("TextButton")
	cover.Text, cover.AutoButtonColor, cover.Modal = "", false, true
	cover.Size, cover.BackgroundTransparency, cover.ZIndex = UDim2.fromScale(1, 1), 1, 1
	cover.Parent = gui
	local function corner(art: string, size: number): ImageButton
		local b = Instance.new("ImageButton")
		b.Name, b.BackgroundTransparency, b.Image = art, 1, `{Icons.Base}{art}.png`
		b.AnchorPoint, b.Position = Vector2.one / 2, UDim2.fromScale(0.9, 0.84)
		b.Size, b.SizeConstraint = UDim2.fromScale(size, size), Enum.SizeConstraint.RelativeYY
		b.ZIndex = 3
		b.Parent = gui
		return b
	end
	local button, skip = corner("btn_again", 0.2), corner("btn_skip", 0.13)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local tint = Instance.new("ColorCorrectionEffect")
	tint.Parent = Lighting
	folder.Parent = workspace
	for _, o in away do
		o.Parent = nil
	end

	---------------------------------------------------------------- moves
	-- the small bomb's way down: {time, place, height of the hop into it}
	local PATH = {
		{ T.Hit, V(-80, 29.3, 12), 0 },
		{ T.Hit + 0.62, V(-81, 21.6, 28), 6 },
		{ T.Hit + 1.25, V(-82, 2.6, 44.5), 3 },
		{ T.Hit + 1.6, V(-82, 2.6, 48.6), 1.6 },
		{ T.Hit + 1.8, REST, 0.4 },
	}
	local SKY = V(-18, 150, -70)
	local function smallAt(t: number): (Vector3, number)
		if t < T.Hit then
			return SKY:Lerp(PATH[1][2], span(t, 0, T.Hit) ^ 1.5), 0
		end
		for i = 2, #PATH do
			local a, b = PATH[i - 1], PATH[i]
			if t < b[1] then
				local u = span(t, a[1], b[1])
				local edge = math.max(0, 1 - math.min(t - a[1], b[1] - t) / 0.07)
				return a[2]:Lerp(b[2], u) + V(0, 4 * b[3] * u * (1 - u), 0), 0.28 * edge
			end
		end
		return REST, 0
	end
	local TOP = V(-66, 46, 0)
	local function giantAt(t: number): Vector3
		local y = 88 - 14 * span(t, T.Giant - 0.1, T.Drop)
		return V(TOP.X, y + (TOP.Y - y) * span(t, T.Drop, T.White) ^ 2, TOP.Z)
	end

	local function shake(t: number, at: number, power: number, last: number): CFrame
		if t < at or t > at + last then
			return N()
		end
		local k = power * (1 - (t - at) / last) ^ 2
		return N(math.noise(t * 17, 1.5) * k, math.noise(t * 17, 5.5) * k, 0)
			* A(0, 0, math.noise(t * 14, 9.5) * k * 0.05)
	end

	local function camera(t: number): (CFrame, number)
		if t < T.Close then -- wide, then down with the bomb
			local u = smooth(span(t, T.Hit - 0.1, T.Hit + 1.5))
			local eye = V(-88, 9, 116):Lerp(V(-85, 6, 88), u)
			local look = V(-64, 24, 0):Lerp(V(-80, 8, 44), u)
			return CFrame.lookAt(eye, look) * shake(t, T.Hit, 1.4, 0.4), 52
		elseif t < T.Giant then -- dead serious push in on the bomb and the two cooks
			local u = span(t, T.Close, T.Shrug)
			return CFrame.lookAt(V(-82, 3.6, 72 - 5.5 * u), V(-82, 4.4, 50)), 46
		elseif t < T.White then
			local u = span(t, T.Giant, T.White)
			return CFrame.lookAt(V(-92, 3, 96 - 3 * u), V(-70, 40 - 6 * u, 0)) * shake(
				t,
				T.Drop,
				0.8,
				0.6
			),
				76
		elseif t < T.Boom then
			return CFrame.lookAt(V(-66, 7, 112), V(-62, 15, 0)), 52 - 3 * span(t, T.White, T.Boom)
		elseif t < T.Ruin then
			local u = span(t, T.Boom, T.Fall)
			local a = math.rad(8 - 62 * smooth(u))
			local r = 96 + 22 * (1 - math.exp(-(t - T.Boom) * 8))
			local eye = MID + V(math.sin(a) * r, 8 + 10 * u, math.cos(a) * r)
			local falling = smooth(span(t, T.Fall + 0.3, T.Ruin))
			return CFrame.lookAt(eye, MID + V(0, 25 - 9 * falling, 0))
				* shake(t, T.Boom, 5, 0.9)
				* shake(t, T.Fall + 0.55, 2, 0.9),
				66
		end
		local u = smooth(span(t, T.Ruin, T.Length))
		local c = CFrame.lookAt(V(-66, 7, 88 - 5 * u), V(-64, 11, 30))
			* shake(t, T.Stool, 0.5, 0.25)
		for i = 0, 2 do
			c = c * shake(t, T.Stamp + i * T.StampStep, 0.9, 0.22)
		end
		return c, 43
	end

	local function blinkAt(t: number, off: number): number
		return if (t + off) % 1.7 < 0.14 then 1 else 0
	end

	local function bringBack(list: { Instance }, parent: Instance)
		for _, o in list do
			pcall(function() -- the server may have destroyed it meanwhile
				o.Parent = parent
			end)
		end
	end

	local blown: boolean? = nil
	local scene = { Button = button, Skip = skip, Pressed = false }

	function scene.set(t: number)
		local after = t >= T.Boom
		if after ~= blown then
			blown = after
			if after then
				for _, o in hide do
					o.Parent = nil
				end
			else
				bringBack(hide, map)
			end
			for i in cfs do
				cfs[i] = AWAY
			end
			workspace:BulkMoveTo(bps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end

		-- bombs
		local at, sq = smallAt(t)
		local turn = A((1 - span(t, 0.1, T.Hit + 1.8)) * -math.pi * 6, 0, 0)
		small(if after then nil else N(at) * turn, span(t, T.Close, T.Fizzle), t < T.Fizzle, t, sq)
		local big = t >= T.Giant - 0.1 and t < T.White
		local g = giantAt(t)
		giant(if big then N(g) * A(0.3, -0.15, 0.06 * math.sin(t * 9)) else nil, 0.2, true, t, 0)
		for i, p in trail do
			local back = t - i * 0.018
			if t < T.Hit + 0.05 and back > 0 then
				local q = smallAt(math.min(back, T.Hit))
				p.Size = V(1, 1, 1) * 2.6 * (1 - i / 30)
				p.CFrame = N(
					q
						+ V(
							math.noise(i * 0.7, 1.5) * i * 0.12,
							math.noise(i * 0.7, 4.5) * i * 0.12,
							0
						)
				) * A(i, i * 2 + t * 5, 0)
			elseif t >= T.Drop and t < T.White then
				p.Size = V(1, 2.5, 1) * 3 * (1 - i / 34)
				p.CFrame = N(g + V(math.cos(i * 2.4) * 11, 10 + i * 2.2, math.sin(i * 2.4) * 11))
			else
				p.CFrame = AWAY
			end
		end
		for _, c in chips do
			local u = t - T.Hit
			local p = V(-80, 27, 12) + c.v * u - V(0, 32 * u * u, 0)
			c.p.CFrame = if u > 0
					and u < 1.5
					and p.Y > 0.3
				then N(p) * A(c.w.X * u, c.w.Y * u, c.w.Z * u)
				else AWAY
		end
		for i, put in fizz do
			local u = span(t, T.Fizzle, T.Fizzle + 0.9 + i * 0.05)
			put(
				if u > 0 and u < 1
					then N(REST + V(1.4 + math.sin(i * 2) * 0.5 * u, 3.4 + i * 0.35 + u * 2.6, 0))
					else AWAY,
				(0.5 + 1.1 * u) * (1 - u ^ 3)
			)
		end

		-- cooks
		if not after then
			local lean = 0.22
				* smooth(span(t, T.Close, T.Fizzle - 0.2))
				* (1 - span(t, T.Fizzle, T.Fizzle + 0.12))
			local start = math.sin(span(t, T.Fizzle, T.Fizzle + 0.25) * math.pi) * 0.7 -- the fizzle makes them jump
			local shrug = math.sin(span(t, T.Shrug, T.Shadow) * math.pi)
			local up = smooth(span(t, T.Shadow + 0.12, T.Shadow + 0.45))
			local gasp = span(t, T.Shadow + 0.3, T.Shadow + 0.5)
			local scared = t > T.Fizzle and t < T.Fizzle + 0.3
			local face = 1.15 - 0.75 * smooth(span(t, T.Fizzle + 0.15, T.Shrug)) -- from the bomb to us
			for i, put in { cookA, cookB } do
				local s = if i == 1 then 1 else -1
				put(
					N(-82 - s * 6, start, 49.5) * A(0, s * face, 0),
					if shrug > 0.05 then "H" else "N",
					{
						lean = lean,
						pitch = -0.3 * (1 - span(t, T.Fizzle, T.Fizzle + 0.2)) + 0.75 * up,
						yaw = s * 0.75 * shrug,
						tilt = s * 0.12 * shrug,
						arms = 0.9 * shrug + (if scared then 1.6 else 0) + 0.25 * gasp,
						fore = 1.3 * shrug,
						blink = if up > 0 then 0 else blinkAt(t, i * 0.35),
						wide = 0.45 * gasp + (if scared then 0.5 else 0),
						gasp = gasp,
					}
				)
			end
		elseif t >= T.Ruin then
			local look = smooth(span(t, T.Stool + 0.25, T.Stool + 0.5)) -- both look at the stool, then at us
				* (1 - smooth(span(t, T.Stool + 1.1, T.Stool + 1.4)))
			for i, put in { cookA, cookB } do
				local s = if i == 1 then 1 else -1
				put(N(-64 - s * 6.2, 0, 49) * A(0, s * 0.12, 0), "N", {
					soot = 1,
					yaw = s * 0.9 * look,
					pitch = -0.35 * look,
					blink = blinkAt(t, i * 0.06),
					arms = 0.08,
					wide = 0.35,
				})
			end
		else
			cookA(nil, "N", {})
			cookB(nil, "N", {})
		end

		-- its shadow over everything
		local sh = span(t, T.Shadow, T.Shadow + 0.5)
		shadow.put(if t > T.Shadow and t < T.White then N(-78, 0.07, 52) else AWAY)
		for _, e in shadow.list do -- it opens from the middle
			local far = math.abs(e.at.Z) / 46
			e.p.Size = V(math.max(0.1, e.size.X * math.max(0, sh - far * (1 - sh))), 0.1, e.size.Z)
			e.p.Transparency = 0.45
		end

		-- black on white
		local sil = t >= T.White and not after
		for _, h in black do
			h.Enabled = sil
		end
		local su = span(t, T.White, T.Boom)
		wall.CFrame = if sil then N(MID.X, 100, -92) else AWAY
		sun.put(if sil then N(MID.X, 16, -80) * A(math.pi / 2, 0, 0) else AWAY)
		for i, p in rays do
			p.CFrame = if sil
				then N(MID.X, 16, -86) * A(0, 0, i / #rays * math.pi * 2 + su * 0.2) * N(0, 95, 0)
				else AWAY
		end

		-- the shop flies apart, hangs, comes down
		local b = t - T.Boom
		if after then
			local a = 1 - math.exp(-b * 9)
			local float = math.min(b, T.Fall - T.Boom)
			for i, u in units do
				local f = span(t, T.Fall + u.late, T.Fall + u.late + u.fall)
				if f >= 1 then
					cfs[i] = u.land
					continue
				end
				local hang = u.from.Position:Lerp(u.hang, a) + u.dir * 2 * float
				local turned = CFrame.fromAxisAngle(u.axis, u.spin * a + u.slow * float)
					* u.from.Rotation
				if f <= 0 then
					cfs[i] = turned + hang
				else
					local to = u.land.Position
					cfs[i] = turned:Lerp(u.land.Rotation, f)
						+ V(
							hang.X + (to.X - hang.X) * f,
							hang.Y + (to.Y - hang.Y) * f * f,
							hang.Z + (to.Z - hang.Z) * f
						)
				end
			end
			workspace:BulkMoveTo(bps, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		end
		local burst = after and t < T.Ruin
		local open = 1 - math.exp(-math.max(b, 0) * 8)
		local age = span(t, T.Boom + 0.3, T.Fall + 0.4) ^ 1.6
		local gone = span(t, T.Fall + 0.1, T.Ruin - 0.2)
		for _, f in puffs do
			f.put(
				if burst and gone < 1
					then N(
						CORE
							+ f.at * (open * (1 + 0.28 * age))
							+ V(0, f.up * (3 * age + 16 * gone), 0)
					)
					else AWAY,
				f.size * open * (1 + 0.25 * age) * (1 - gone),
				f.color:Lerp(f.dark, age)
			)
		end
		for _, s in streaks do
			local r = s.r * open + 3 * math.max(b, 0)
			s.p.CFrame = if burst and gone < 0.5
				then CFrame.lookAt(CORE + s.d * r, CORE + s.d * (r + 1))
				else AWAY
			s.p.Size =
				V(0.35, 0.35, math.max(0.3, s.len * (1 - 0.75 * open) * (1 - age * 0.8) + 0.5))
		end
		local rr = 12 + 62 * (1 - math.exp(-math.max(b, 0) * 5)) + 5 * math.max(b, 0)
		for i, p in ring do
			local w = i / RING * math.pi * 2
			local out = V(math.sin(w), 0, math.cos(w))
			p.CFrame = if burst and age < 1
				then CFrame.lookAt(MID + out * rr + V(0, 3, 0), MID + V(0, 3, 0))
				else AWAY
			p.Size = V(rr * 2 * math.pi / RING * 1.04, 0.35, 1.8 * (1 - age) + 0.2)
			p.Transparency = 0.15 + 0.85 * age
			local d = dust[i]
			local s = d.s * open * (1 + 0.5 * age) * (1 - gone)
			d.put(
				if burst and gone < 1
					then N(MID + out * rr * d.k * 0.93 + V(0, s * 0.25, 0))
					else AWAY,
				s
			)
		end
		lamp.CFrame = if t < T.Ruin then N(CORE + V(0, 14, 24)) else N(-66, 28, 62) -- high, or it glares on the tokens
		glow.Enabled = t >= T.White
		glow.Brightness = if t < T.Ruin then 2.8 * (1 - 0.4 * age) else 0.9 + 0.1 * math.sin(t * 13)
		scorch.put(if after then N(MID.X, 0.02, 0) else AWAY)
		Lighting.Ambient, Lighting.OutdoorAmbient = rgb(74, 78, 112), rgb(112, 124, 176) -- readable, still night
		Lighting.ExposureCompensation = 0.35
		Lighting.ClockTime, Lighting.GeographicLatitude = 2.5, -50 -- the night's own moon, behind the shop

		-- what is left
		local ruin = t >= T.Ruin
		postL.CFrame = if ruin then N(-79, 10.4, 37) * A(0, 0, 0.06) else AWAY
		postR.CFrame = if ruin then N(-48.5, 9.4, 37) * A(0, 0, -0.09) else AWAY
		local hangL, hangR = V(-79.6, 20.4, 37), V(-47.7, 18.4, 37)
		rope.Size = V(0.3, 0.3, (hangR - hangL).Magnitude)
		rope.CFrame = if ruin then CFrame.lookAt((hangL + hangR) / 2, hangR) else AWAY
		local du = span(t, T.Board, T.Board + 0.3)
		local since = math.max(t - T.Board - 0.3, 0)
		local swing = 0.2 * math.exp(-since * 2.2) * math.cos(since * 7) - 0.06
		local B = N(-64, 19.4 + 40 * (1 - du) ^ 2, 37) * A(0, 0, swing) * N(0, -5, 0)
		board.put(if ruin and du > 0 then B else AWAY)
		for i, k in tokens do
			local hit = T.Stamp + (i - 1) * T.StampStep
			local u = span(t, hit - 0.14, hit)
			local cf = B
				* N(
					(i - 2) * Tokens.Step * BIG,
					-3.2 + Tokens.Drop * BIG,
					Tokens.Out * BIG + 9 * (1 - u)
				)
				* A(0, 0, (i - 2) * -0.07)
			k.disc.CFrame = if u > 0 then cf * A(0, math.pi / 2, 0) else AWAY
			k.face.CFrame = if u > 0 then cf * N(0, 0, 0.1 * BIG) else AWAY
		end
		local tu = span(t, T.Tag, T.Tag + 0.2)
		local ts = math.max(t - T.Tag - 0.2, 0)
		tag.put(
			if tu > 0
				then B * N(0, -6.2 + 2 * (1 - tu), 0.3) * A(
					0,
					0,
					0.5 * math.exp(-ts * 2.5) * math.cos(ts * 9)
				)
				else AWAY
		)
		local uu = t - T.Stool
		local hop = if uu > 0 and uu < 0.35 then 40 * uu * (0.35 - uu) else 0
		stool.put(
			if uu > -0.6 then N(-64, math.max(0, -uu) * 60 + hop, 50.5) * A(0, 0.4, 0) else AWAY
		)
		for _, f in flames do
			local k = math.noise(t * 5, f.k) * 0.6 + 1
			f.a.CFrame = if ruin then N(f.at) * A(0, math.pi / 4 + f.k, 0) else AWAY
			f.a.Size = V(f.s, f.s * 1.5 * k, f.s)
			f.b.CFrame = if ruin
				then N(f.at + V(0, f.s * (0.75 * k + 0.3), 0)) * A(0, math.pi / 4 + f.k, 0)
				else AWAY
			f.b.Size = V(f.s, f.s * 1.6 * k, f.s) * 0.6
		end
		for _, s in smokes do
			local u = (t * 0.16 + s.k) % 1
			s.put(
				if ruin
					then N(s.at + V(math.sin(u * 5 + s.k * 9) * 2 + u * 5, u * 34, -u * 4))
					else AWAY,
				s.s * (1.2 + 5 * u) * (1 - u ^ 3)
			)
		end
		for _, e in embers do
			local u = (t * e.sp + e.k) % 1
			e.p.CFrame = if ruin
				then N(e.at + V(math.sin(u * 9 + e.k * 20) * 1.5, u * 30, 0)) * A(u * 9, u * 7, 0)
				else AWAY
			e.p.Transparency = u * u
		end

		-- screen
		local bars = 0.1 * smooth(span(t, 0, 0.5)) * (1 - smooth(span(t, T.Button - 0.3, T.Button)))
		top.Size, bottom.Size = UDim2.fromScale(1, bars), UDim2.fromScale(1, bars)
		flash.BackgroundTransparency = if t >= T.White and t < T.White + 0.16
			then (t - T.White) / 0.16
			elseif after and b < 0.14 then b / 0.14
			elseif ruin and t < T.Ruin + 0.25 then 0.4 + 0.6 * (t - T.Ruin) / 0.25
			else 1
		local bu = span(t, T.Button, T.Button + 0.35)
		button.Visible = bu > 0
		-- pops in, then breathes; pressed: small and dark until every player has pressed theirs
		local bs = if scene.Pressed then 0.16 else 0.2 * backOut(bu) * (1 + 0.03 * math.sin(t * 5))
		button.Size = UDim2.fromScale(bs, bs)
		button.ImageColor3 = if scene.Pressed then rgb(130, 130, 130) else rgb(255, 255, 255)
		skip.Visible = t > 0.8 and t < T.Ruin
		tint.Contrast = if burst then 0.06 else 0

		local cam = workspace.CurrentCamera
		local cf, fov = camera(t)
		cam.CameraType = Enum.CameraType.Scriptable
		cam.CFrame, cam.FieldOfView = cf, fov
		cam.Focus = cf * N(0, 0, -60)
		for _, pl in Players:GetPlayers() do
			for _, d in if pl.Character then pl.Character:GetDescendants() else {} do
				if d:IsA("BasePart") or d:IsA("Decal") then
					(d :: any).LocalTransparencyModifier = 1
				end
			end
		end
	end

	local latitude = Lighting.GeographicLatitude
	function scene.destroy()
		bringBack(hide, map)
		bringBack(away, workspace)
		folder:Destroy()
		gui:Destroy()
		tint:Destroy()
		Lighting.GeographicLatitude = latitude -- the rest of the light is LightController's
	end
	return scene
end

return LoseScene
