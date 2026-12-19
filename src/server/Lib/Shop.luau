--!strict
-- The shop building (design/prompts/49 B, plan C): deck, rails, two-tier roof, the kitchen room with its door, serving hatch
-- and storeroom. Positions from Layout.Shop, looks from Config.ShopLook.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local S = require(ReplicatedStorage.Shared.Config.Layout).Shop
local K = require(ReplicatedStorage.Shared.Config.ShopLook)
local Piece = require(script.Parent.Piece)
local Storeroom = require(script.Parent.Storeroom)

local SIDES =
	{ "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }

local B, R = S.Build, K.Roof
local V, N = Vector3.new, CFrame.new
local FLOOR = S.FloorY
local TAN = math.tan(math.rad(R.Slope))

local X0, Z0, X1, Z1 = B.Deck[1], B.Deck[2], B.Deck[3], B.Deck[4]
local MID = V((X0 + X1) / 2, 0, (Z0 + Z1) / 2)
local HX, HZ = (X1 - X0) / 2 + R.Over, (Z1 - Z0) / 2 + R.Over -- half the lower eave
local UPPER = R.Eave + R.UpperIn * TAN + R.UpperUp -- the upper tier's eave

-- an opening in a wall: from, to, bottom, top
type Gap = { number }

local Shop = {}

local model: Model

local function part(
	name: string,
	cf: CFrame,
	size: Vector3,
	color: Color3,
	studs: boolean?,
	shape: Enum.PartType?
): Part
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.CanTouch = name, true, false
	p.Shape = shape or Enum.PartType.Block
	p.Size, p.CFrame, p.Color = size, cf, color
	p.Material = if studs then Enum.Material.Plastic else Enum.Material.SmoothPlastic
	for _, side in SIDES do
		(p :: any)[side] = if studs then Enum.SurfaceType.Studs else Enum.SurfaceType.Smooth
	end
	p.Parent = model
	return p
end

local function box(name: string, a: Vector3, b: Vector3, color: Color3, studs: boolean?): Part
	return part(name, N((a + b) / 2), (b - a):Abs(), color, studs)
end

-- a beam from `a` to `b`
local function beam(name: string, a: Vector3, b: Vector3, w: number, h: number, color: Color3): Part
	return part(name, CFrame.lookAt((a + b) / 2, b), V(w, h, (b - a).Magnitude), color)
end

local function pick(list: { Color3 }, i: number): Color3
	return list[i % #list + 1]
end

-- how far under the roof a board may stand at (x, z)
local function roofAt(x: number, z: number): number
	local dx, dz = HX - math.abs(x - MID.X), HZ - math.abs(z - MID.Z)
	local y = if dz > R.UpperIn + R.UpperWall and dx > R.GableIn + R.UpperWall
		then UPPER + (dz - R.UpperIn) * TAN
		else R.Eave + math.min(dx, dz) * TAN
	return y - R.Tile.Thick
end

-- a wall of upright boards from `a` to `b` (along x or z) up to the roof, with gaps
local function wall(a: Vector3, b: Vector3, bottom: (number, number) -> number, gaps: { Gap })
	local dir = (b - a).Unit
	local alongX = dir.X > 0.5
	for i = 1, math.round((b - a).Magnitude / K.Plank) do
		local c = a + dir * (i - 0.5) * K.Plank
		local at = if alongX then c.X else c.Z
		local size = if alongX then V(K.Plank, 0, K.Wall) else V(K.Wall, 0, K.Plank)
		local color = pick(K.Planks, i + i // 3)
		local function board(y0: number, y1: number)
			if y1 - y0 > 0.05 then
				part("Wall", N(c.X, (y0 + y1) / 2, c.Z), size + V(0, y1 - y0, 0), color)
			end
		end
		local y = bottom(c.X, c.Z)
		for _, g in gaps do
			if at > g[1] and at < g[2] then
				board(y, g[3])
				y = g[4]
			end
		end
		board(y, roofAt(c.X, c.Z))
	end
end

-- the smooth cream boards inside the kitchen: the same gaps, in as few parts as it takes
local function lining(a: Vector3, b: Vector3, gaps: { Gap })
	local alongX = math.abs(b.X - a.X) > 0.5
	local at = if alongX then a.X else a.Z
	local function piece(from: number, to: number, y0: number, y1: number)
		if to - from < 0.05 or y1 - y0 < 0.05 then
			return
		end
		local mid, y, long = (from + to) / 2, (y0 + y1) / 2, to - from
		part(
			"Lining",
			if alongX then N(mid, y, a.Z) else N(a.X, y, mid),
			if alongX then V(long, y1 - y0, K.Lining) else V(K.Lining, y1 - y0, long),
			K.Cream
		)
	end
	for _, g in gaps do
		piece(at, g[1], FLOOR, K.Ceiling)
		piece(g[1], g[2], FLOOR, g[3])
		piece(g[1], g[2], g[4], K.Ceiling)
		at = g[2]
	end
	piece(at, if alongX then b.X else b.Z, FLOOR, K.Ceiling)
end

-- one slope of tiles: `yaw` turns the front (+Z) to its side, `half` from the middle to its eave, `long` half its width there
local function slope(
	yaw: number,
	half: number,
	long: number,
	eave: number,
	rows: number,
	hipped: boolean
)
	local T = R.Tile
	local turn = N(MID) * CFrame.Angles(0, math.rad(yaw), 0)
	for r = 0, rows - 1 do
		local inset = (r + 0.5) * T.Run
		-- on a gable every row would end level with the one it laps: odd rows stick out K.FacePush (z-fighting)
		local w = long - (if hipped then inset else -(r % 2) * K.FacePush)
		local cf = turn
			* N(0, eave + inset * TAN, half - inset)
			* CFrame.Angles(math.rad(R.Slope - T.Tilt), 0, 0)
		local x, i = -w - (if r % 2 == 1 then T.W / 2 else 0), r
		while x < w - 0.01 do
			local from, to = math.max(x, -w), math.min(x + T.W, w)
			part(
				"Tile",
				cf * N((from + to) / 2, 0, 0),
				V(to - from, T.Thick, T.Run / math.cos(math.rad(R.Slope)) + T.Lap),
				pick(K.Tiles, i * 2 + r),
				true
			)
			x += T.W
			i += 1
		end
	end
end

local function roof()
	local T = R.Tile
	for side = 0, 3 do
		local half, long = if side % 2 == 0 then HZ else HX, if side % 2 == 0 then HX else HZ
		slope(side * 90, half, long, R.Eave, R.Rows, true)
		-- the board along the eave
		local out = N(MID)
			* CFrame.Angles(0, side * math.pi / 2, 0)
			* N(0, R.Eave - 0.4, half - 0.3)
		part("Eave", out, V(long * 2 - 0.4, 0.7, 0.4), K.Trim)
	end
	local deep = HZ - R.UpperIn
	local long = HX - R.GableIn
	local ridge = UPPER + deep * TAN
	for _, side in { 0, 2 } do
		slope(side * 90, deep, long, UPPER, deep // T.Run, false)
		local out = N(MID) * CFrame.Angles(0, side * math.pi / 2, 0) * N(0, UPPER - 0.4, deep - 0.3)
		part("Eave", out, V(long * 2, 0.6, 0.4), K.Trim)
	end
	box(
		"Ridge",
		MID + V(-long - 0.3, ridge - 0.5, -0.9),
		MID + V(long + 0.3, ridge + 0.4, 0.9),
		K.Cap
	)
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			local inset = R.Rows * T.Run
			beam( -- the hip over the corner of the lower tier
				"Hip",
				MID + V(sx * (HX + 0.2), R.Eave + 0.3, sz * (HZ + 0.2)),
				MID + V(sx * (HX - inset), R.Eave + inset * TAN + 0.5, sz * (HZ - inset)),
				1.3,
				0.7,
				K.Cap
			)
			beam( -- the board along the gable
				"Gable",
				MID + V(sx * long, UPPER - 0.1, sz * deep),
				MID + V(sx * long, ridge + 0.1, 0),
				0.5,
				1.1,
				K.Trim
			)
		end
	end
	-- a flat wooden ceiling on the beams, out to the eaves: from inside, the back of the tiles was a busy dark red with light
	-- between the rows (user 2026-12-16 "หลังคามันแปลกๆ")
	local S2 = K.Soffit
	local sx, sz = HX - S2.In, HZ - S2.In
	local count = math.round(sx * 2 / S2.Board)
	local w = sx * 2 / count
	for i = 1, count do
		local x = MID.X - sx + (i - 0.5) * w
		local cut = MID.Z + (if i % 2 == 0 then 10 else -14)
		for j, z in { { MID.Z - sz, cut }, { cut, MID.Z + sz } } do
			box(
				"Soffit",
				V(x - w / 2, K.Beam + 1, z[1]),
				V(x + w / 2, K.Beam + 1.2, z[2]),
				pick(S2.Colors, i * 2 + j)
			)
		end
	end
	-- the walls between the two tiers
	local x, z = long - R.UpperWall, deep - R.UpperWall
	z -= z % K.Plank
	x -= x % K.Plank
	local function onLower(px: number, pz: number): number
		return R.Eave + math.min(HX - math.abs(px - MID.X), HZ - math.abs(pz - MID.Z)) * TAN
	end
	for _, s in { -1, 1 } do
		wall(MID + V(-x, 0, s * z), MID + V(x, 0, s * z), onLower, {})
		wall(MID + V(s * x, 0, -z), MID + V(s * x, 0, z), onLower, {})
	end
end

local function deck()
	local n = math.round((X1 - X0) / K.Plank)
	for i = 1, n do
		local x = X0 + (i - 1) * K.Plank
		local cut = Z0 + (if i % 3 == 0 then 24 elseif i % 3 == 1 then 42 else 34)
		for j, z in { { Z0, cut }, { cut, Z1 } } do
			box(
				"Deck",
				V(x, FLOOR - K.DeckThick, z[1]),
				V(x + K.Plank, FLOOR, z[2]),
				pick(K.Floor, i * 2 + j),
				true
			)
		end
	end
	local y0, y1 = FLOOR - K.DeckThick - 0.8, FLOOR - K.DeckThick
	for _, z in { Z0 + 0.5, Z1 - 0.5 } do
		box("Skirt", V(X0, y0, z - 0.4), V(X1, y1, z + 0.4), K.Trim)
	end
	for _, x in { X0 + 0.5, X1 - 0.5 } do
		box("Skirt", V(x - 0.4, y0, Z0), V(x + 0.4, y1, Z1), K.Trim)
	end
	local a, b = B.Steps[1], B.Steps[2]
	for i = 1, math.ceil(FLOOR / K.StepRise) - 1 do
		local top = FLOOR - i * K.StepRise
		box(
			"Step",
			V(a, math.max(top - K.StepRise, 0), Z1 + (i - 1) * K.StepRun),
			V(b, top, Z1 + i * K.StepRun + 0.2),
			pick(K.Floor, i),
			true
		)
	end
end

local function rail(a: Vector3, b: Vector3)
	local dir, long = (b - a).Unit, (b - a).Magnitude
	local n = math.round(long / K.RailStep)
	beam("Rail", a + V(0, K.Rail, 0), b + V(0, K.Rail, 0), 0.7, 0.35, K.Post)
	beam("Rail", a + V(0, 0.5, 0), b + V(0, 0.5, 0), 0.35, 0.3, K.Post)
	for i = 1, n - 1 do
		local p = part(
			"Baluster",
			N(a + dir * (long * i / n) + V(0, K.Rail / 2 + 0.2, 0)),
			V(0.35, K.Rail - 0.6, 0.35),
			K.Planks[3]
		)
		p.CastShadow = false
	end
end

local function pavilion()
	local post = B.Posts
	local left, right = post[1], post[#post]
	local spots = {}
	for _, z in { Z0 + 1, Z1 - 1 } do
		for _, x in post do
			table.insert(spots, { x, z })
		end
	end
	for _, z in B.PostsZ do
		table.insert(spots, { left, z })
	end
	for _, s in spots do
		box("Post", V(s[1] - 0.5, 0.4, s[2] - 0.5), V(s[1] + 0.5, K.Beam, s[2] + 0.5), K.Post)
		box("Foot", V(s[1] - 0.8, 0, s[2] - 0.8), V(s[1] + 0.8, 0.7, s[2] + 0.8), K.Stone)
	end
	local y = K.Beam + 0.5
	for _, z in { Z0 + 1, Z1 - 1 } do
		beam("Beam", V(left - 1, y, z), V(right, y, z), 0.8, 1, K.Trim)
	end
	beam("Beam", V(left, y, Z0), V(left, y, Z1), 0.8, 1, K.Trim)
	for _, z in B.Lamps.Dining.z do -- the lamps hang from these
		beam("Beam", V(left, y, z), V(B.Kitchen[1], y, z), 0.6, 0.8, K.Trim)
	end
	local f = FLOOR
	rail(V(left, f, Z1 - 1), V(B.Steps[1] - 0.5, f, Z1 - 1))
	rail(V(B.Steps[2] + 0.5, f, Z1 - 1), V(right, f, Z1 - 1))
	rail(V(left, f, Z0 + 1), V(right, f, Z0 + 1))
	rail(V(left, f, Z0 + 1), V(left, f, Z1 - 1))
	-- a rolled bamboo blind in every bay but the one over the steps
	local L = K.Blind
	local function blind(a: Vector3, b: Vector3)
		local dir = (b - a).Unit
		local from, to = a + dir * L.Inset, b - dir * L.Inset
		local at = CFrame.lookAt((from + to) / 2, to)
		local long = (to - from).Magnitude
		local drop = part("Blind", at * N(0, -L.Drop / 2, 0), V(0.12, L.Drop, long), K.Bamboo)
		local roll = part(
			"Blind",
			at * N(0, -L.Drop, 0) * CFrame.Angles(0, math.pi / 2, 0),
			V(long + 0.4, L.Roll, L.Roll),
			K.Rattan[1],
			false,
			Enum.PartType.Cylinder
		)
		drop.CanCollide, roll.CanCollide = false, false
	end
	for i = 1, #post - 1 do
		if post[i + 1] < B.Steps[1] or post[i] > B.Steps[2] then
			blind(V(post[i], K.Beam, Z1 - 1), V(post[i + 1], K.Beam, Z1 - 1))
		end
	end
	local zs = { Z0 + 1, B.PostsZ[1], B.PostsZ[2], B.PostsZ[3], Z1 - 1 }
	for i = 1, #zs - 1 do
		blind(V(left, K.Beam, zs[i]), V(left, K.Beam, zs[i + 1]))
	end
end

-- the host stand by the steps, under the counter bell (GreetService)
local function host()
	local at, size =
		V(S.Host[1], S.Host[2], S.Host[3]), V(S.HostSize[1], S.HostSize[2], S.HostSize[3])
	local top = at.Y + size.Y / 2
	part(
		"Host",
		N(at.X, (FLOOR + top) / 2, at.Z),
		V(size.X - 0.5, top - FLOOR, size.Z - 0.5),
		K.Planks[1]
	)
	part("Host", N(at.X, top - 0.2, at.Z), V(size.X, 0.4, size.Z), K.Counter)
	part("Host", N(at.X, FLOOR + 0.2, at.Z), V(size.X - 0.2, 0.4, size.Z - 0.2), K.Trim)
end

-- a frame round an opening; `x` runs along the wall, `cf` is the middle of its floor line
local function frame(cf: CFrame, g: Gap)
	local w, t = 0.5, K.Wall + 0.4
	for _, x in { g[1] - w / 2, g[2] + w / 2 } do
		part("Frame", cf * N(x, (g[3] + g[4]) / 2, 0), V(w, g[4] - g[3], t), K.Trim)
	end
	part("Frame", cf * N((g[1] + g[2]) / 2, g[4] + w / 2, 0), V(g[2] - g[1] + w * 2, w, t), K.Trim)
end

local function kitchen(): { [string]: Storeroom.Home }
	local k = B.Kitchen
	local x0, z0, x1, z1 = k[1], k[2], k[3], k[4]
	local function ground(): number
		return FLOOR
	end
	local hatch, back = B.Hatch :: Gap, { B.BackDoor[1], B.BackDoor[2], FLOOR, B.BackDoor[3] }
	local door = { B.Door[1], B.Door[2], FLOOR, B.Door[3] }
	local function windows(list: { { number } }): { Gap }
		local out = {}
		for _, w in list do
			table.insert(out, { w[1], w[2], 10, 12 })
		end
		return out
	end
	local right, front = windows(B.Windows.Right), windows(B.Windows.Front)
	local t = K.Wall / 2 + K.Lining / 2
	for _, w in
		{
			{ V(x0, 0, z0), V(x0, 0, z1), V(t, 0, 0), { hatch, door } },
			{ V(x1, 0, z0), V(x1, 0, z1), V(-t, 0, 0), right },
			{ V(x0, 0, z0), V(x1, 0, z0), V(0, 0, t), { back } },
			{ V(x0, 0, z1), V(x1, 0, z1), V(0, 0, -t), front },
		} :: { { any } }
	do
		wall(w[1], w[2], ground, w[4])
		lining(w[1] + w[3], w[2] + w[3], w[4])
	end
	box("Ceiling", V(x0, K.Ceiling, z0), V(x1, K.Ceiling + 0.3, z1), K.Cream)
	for _, x in { x0, x1 } do
		for _, z in { z0, z1 } do
			box("Post", V(x - 0.45, FLOOR, z - 0.45), V(x + 0.45, K.Beam, z + 0.45), K.Post)
		end
	end
	local side = CFrame.Angles(0, -math.pi / 2, 0) -- x along the wall runs to +Z
	frame(N(x0, 0, 0) * side, door)
	frame(N(x0, 0, 0) * side, hatch)
	frame(N(0, 0, z0), back)
	for i, set in { right, front } do
		for _, g in set do
			local cf = if i == 1 then N(x1, 0, 0) * side else N(0, 0, z1)
			frame(cf, g)
			for s = 1, K.Slats do
				local y = g[3] + (s - 0.5) * (g[4] - g[3]) / K.Slats
				part(
					"Slat",
					cf * N((g[1] + g[2]) / 2, y, 0) * CFrame.Angles(math.rad(35), 0, 0),
					V(g[2] - g[1], 0.12, 0.6),
					K.Post
				)
			end
		end
	end
	box( -- the pass shelf, both sides of the wall
		"PassShelf",
		V(x0 - 1.5, hatch[3], hatch[1]),
		V(x0 + 1, S.Pass.y - 0.2, hatch[2]),
		K.Counter
	)
	return Storeroom.build(N((back[1] + back[2]) / 2, FLOOR, z0 - K.Wall / 2), model)
end

local function lamp(x: number, y: number, z: number, from: number)
	local P = K.Lamp
	part("LampRod", N(x, (from + y) / 2, z), V(0.12, from - y, 0.12), K.Trim).CanCollide = false
	local upright = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder lies along x
	local at = y
	for i, ring in P.Rings do
		at -= ring[2] / 2
		local p = part(
			"Lamp",
			N(x, at, z) * upright,
			V(ring[2], ring[1], ring[1]),
			pick(K.Rattan, i),
			false,
			Enum.PartType.Cylinder
		)
		p.CanCollide, p.CanQuery, p.CastShadow = false, false, false
		at -= ring[2] / 2
	end
	local bulb =
		part("Lamp", N(x, at - 0.1, z), Vector3.one * P.Bulb, K.Glow, false, Enum.PartType.Ball)
	bulb.Material = Enum.Material.Neon
	bulb.CanCollide, bulb.CanQuery, bulb.CastShadow = false, false, false
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Shadows = S.Lamp.Range, S.Lamp.Brightness, false
	l.Color = Color3.fromRGB(S.Lamp.Color[1], S.Lamp.Color[2], S.Lamp.Color[3])
	CollectionService:AddTag(l, "ShopLamp") -- LightController dims it at night (Config.Atmosphere)
	l.Parent = bulb
end

-- Z-fighting: two boards whose faces lie level, facing the same way and overlapping, flicker (rails through balusters,
-- walls on frames). Like ModelBuild, each later axis-aligned board moves a clashing face K.FacePush outward.
local function unfight()
	local CELL, AX = 8, { "X", "Y", "Z" }
	local boxes, grid = {}, {}
	-- every board of the shop and its storeroom; the stud models (ModelBuild, with Joints) solve their own
	for _, p in model:GetDescendants() do
		local owner = p:FindFirstAncestorOfClass("Model")
		if not p:IsA("Part") or (owner ~= model and owner and owner:FindFirstChild("Joints")) then
			continue
		end
		local r = p.CFrame.Rotation
		local up, right = r.UpVector:Abs(), r.RightVector:Abs()
		if
			p.Shape == Enum.PartType.Block
			and math.max(up.X, up.Y, up.Z) > 0.9999
			and math.max(right.X, right.Y, right.Z) > 0.9999
		then
			local w = r:VectorToWorldSpace(p.Size):Abs()
			table.insert(boxes, {
				p = p,
				own = if owner and owner:GetAttribute("Piece") then owner else nil,
				lo = {
					X = p.Position.X - w.X / 2,
					Y = p.Position.Y - w.Y / 2,
					Z = p.Position.Z - w.Z / 2,
				},
				hi = {
					X = p.Position.X + w.X / 2,
					Y = p.Position.Y + w.Y / 2,
					Z = p.Position.Z + w.Z / 2,
				},
			})
		end
	end
	local function cells(b, f)
		for x = math.floor(b.lo.X / CELL), math.floor(b.hi.X / CELL) do
			for y = math.floor(b.lo.Y / CELL), math.floor(b.hi.Y / CELL) do
				for z = math.floor(b.lo.Z / CELL), math.floor(b.hi.Z / CELL) do
					f(((x + 512) * 1024 + y + 512) * 1024 + z + 512)
				end
			end
		end
	end
	local push = K.FacePush
	for j, bj in boxes do
		if j % 300 == 0 then
			task.wait() -- the map is built in KnitInit: a long stretch with no yield hits Script timeout
		end
		for _ = 1, 4 do -- a moved face can meet a new neighbour: again until nothing moves
			local moved, seen = false, {}
			cells(bj, function(key)
				for _, i in grid[key] or {} do
					local bi = boxes[i]
					-- piece against piece is skipped: ModelBuild parts its own boards, and thousands of voxels made this pass take ~45 s
					if not seen[i] and not (bj.own and bi.own) then
						seen[i] = true
						for k, a in AX do
							local o1, o2 = AX[k % 3 + 1], AX[(k + 1) % 3 + 1]
							if
								math.min(bi.hi[o1], bj.hi[o1])
										- math.max(bi.lo[o1], bj.lo[o1])
									> 1e-3
								and math.min(bi.hi[o2], bj.hi[o2])
										- math.max(bi.lo[o2], bj.lo[o2])
									> 1e-3
							then
								if math.abs(bj.hi[a] - bi.hi[a]) < push - 1e-3 then
									bj.hi[a], moved = bi.hi[a] + push, true
								end
								if math.abs(bj.lo[a] - bi.lo[a]) < push - 1e-3 then
									bj.lo[a], moved = bi.lo[a] - push, true
								end
							end
						end
					end
				end
			end)
			if not moved then
				break
			end
		end
		local lo, hi = V(bj.lo.X, bj.lo.Y, bj.lo.Z), V(bj.hi.X, bj.hi.Y, bj.hi.Z)
		local r = bj.p.CFrame.Rotation
		bj.p.Size = r:VectorToObjectSpace(hi - lo):Abs()
		bj.p.CFrame = N((lo + hi) / 2) * r
		cells(bj, function(key)
			grid[key] = grid[key] or {}
			table.insert(grid[key], j)
		end)
	end
end

--- Builds the shop; returns where each ingredient is taken from in its storeroom.
function Shop.build(parent: Instance): { [string]: Storeroom.Home }
	model = Instance.new("Model")
	model.Name = "Shop"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	deck()
	pavilion()
	host()
	task.wait()
	local homes = kitchen()
	task.wait()
	roof()
	task.wait()
	local D, Q = B.Lamps.Dining, B.Lamps.Kitchen
	for _, z in D.z do
		for _, x in D.x do
			lamp(x, K.Lamp.Y, z, K.Beam)
		end
	end
	for _, z in Q.z do
		for _, x in Q.x do
			lamp(x, K.Lamp.KitchenY, z, K.Ceiling)
		end
	end
	for _, at in B.Pots do
		Piece.put("PottedPlant", N(at[1], 0, at[2]), model, K.PotScale)
	end
	task.wait()
	unfight()
	model.Parent = parent
	return homes
end

return Shop
