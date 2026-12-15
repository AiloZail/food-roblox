--!strict
-- The storeroom behind the kitchen (design/refs/kitchen/storeroom-2.webp, user picked "1 + 3"): a plank room, a tall
-- wooden rack of boxes on the back wall, a low shelf of baskets on the left. `at` is the middle of its doorway on the
-- floor, the room lying toward -Z. Loose pieces come from Models.StoreroomData, the food from its own models.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local S = require(ReplicatedStorage.Shared.Config.StoreroomLook)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local SIDES =
	{ "TopSurface", "BottomSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }

local Storeroom = {}

-- where an item is taken from: what a click hits, the model that glows, and what is seen of it from how many pieces on
export type Home = { part: BasePart, steps: { { from: number, m: Instance, parent: Instance } } }

local built: { [string]: Model } = {}

-- one thing, standing on its pivot: a whole model, or one bone of it ("TomYumBits/can")
local function thing(name: string): Model
	if not built[name] then
		local kind, bone = string.match(name, "^([^/]+)/?(.*)$")
		local whole = ModelBuild(
			require(Models:FindFirstChild(kind .. "Data") :: ModuleScript),
			CFrame.identity,
			name
		) :: Model
		local m = Instance.new("Model")
		m.Name = name
		local from = if bone ~= "" then whole:FindFirstChild("B_" .. bone) :: BasePart else nil
		for _, p in whole:GetChildren() do
			local w = p:FindFirstChildOfClass("Weld")
			if p:IsA("BasePart") and w and (not from or w.Part0 == from) then
				w:Destroy()
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
				p.Parent = m
			end
		end
		m.WorldPivot = if from then from.CFrame else CFrame.identity
		whole:Destroy()
		built[name] = m
	end
	return built[name]:Clone()
end

local function put(name: string, cf: CFrame, parent: Instance, scale: number?): Model
	local m = thing(name)
	if scale then
		m:ScaleTo(scale)
	end
	m:PivotTo(cf)
	m.Parent = parent
	return m
end

-- the food's picture on the front (-Z) of a closed box (GDD 4: no words)
local function picture(box: Model, item: string)
	local face = Instance.new("Part")
	face.Name = "Picture"
	face.Size = Vector3.new(S.Picture, S.Picture, 0.02)
	face.CFrame = box:GetPivot() * CFrame.new(0, S.PictureY, S.PictureZ)
	face.Transparency = 1
	face.Anchored, face.CanCollide, face.CanTouch, face.CanQuery = true, false, false, false
	local d = Instance.new("Decal")
	d.Texture = Icons.Base .. "box_" .. item .. ".png" -- design/mock/box_stamps.py
	d.Face = Enum.NormalId.Front
	d.Parent = face
	face.Parent = box
end

--- How much of an item is there: only what stands for that many pieces is shown.
function Storeroom.show(home: Home, n: number)
	for _, s in home.steps do
		local to = if n >= s.from then s.parent else nil
		if s.m.Parent ~= to then
			s.m.Parent = to
		end
	end
end

-- a container filled with loose food: `S.Food[item].heap` = where each piece lies {x, y, z, turn}; `from` = the stock its
-- first piece stands for, the last one for S.Holds - 1 more
local function fill(home: Home, box: Model, item: string, floor: number, wide: number, from: number)
	local food = S.Food[item]
	local cf = box:GetPivot()
	for i, h in food.heap do
		local m = put(
			food.model,
			cf
				* CFrame.new(h[1] * wide, floor + h[2], h[3] * wide)
				* CFrame.Angles(math.rad(h[5] or 0), math.rad(h[4] or 0), 0),
			box,
			food.scale
		)
		local at = from + math.ceil((i - 1) / #food.heap * S.Holds)
		table.insert(home.steps, { from = at, m = m, parent = box })
	end
end

function Storeroom.build(at: CFrame, parent: Instance): { [string]: Home }
	local room = Instance.new("Model")
	room.Name = "Storeroom"
	local function part(name: string, pos: Vector3, size: Vector3, color: Color3): Part
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color = name, size, at * CFrame.new(pos), color
		p.Anchored = true
		for _, side in SIDES do
			(p :: any)[side] = Enum.SurfaceType.Studs
		end
		p.Parent = room
		return p
	end
	local w, d, h, t = S.Width / 2, S.Depth, S.Height, S.Wall
	-- floor: boards running to the back
	local n = math.round(S.Width / S.Board)
	for i = 1, n do
		local x = -w + (i - 0.5) * S.Width / n
		part(
			"Floor",
			Vector3.new(x, S.FloorLift - S.FloorThick / 2, -d / 2),
			Vector3.new(S.Width / n, S.FloorThick, d),
			S.Floor[i % #S.Floor + 1]
		)
	end
	-- walls: rows of planks, the joints staggered
	local rows = math.round(h / S.Plank)
	local high = h / rows
	for i = 1, rows do
		local y = (i - 0.5) * high
		local function wall(a: Vector3, b: Vector3, cut: number, k: number)
			local long = (b - a).Magnitude
			local mid = a + (b - a).Unit * math.round(long * cut) -- whole studs
			for j, ends in { { a, mid }, { mid, b } } do
				local v = ends[2] - ends[1]
				local size =
					Vector3.new(math.max(math.abs(v.X), t), high, math.max(math.abs(v.Z), t))
				part(
					"Wall",
					(ends[1] + ends[2]) / 2 + Vector3.yAxis * y,
					size,
					S.Planks[(i * 2 + j + k) % #S.Planks + 1]
				)
			end
		end
		local cut = S.Joints[i % #S.Joints + 1]
		wall(Vector3.new(-w, 0, -d - t / 2), Vector3.new(w, 0, -d - t / 2), cut, 0)
		wall(Vector3.new(-w - t / 2, 0, 0), Vector3.new(-w - t / 2, 0, -d), 1 - cut, 1)
		wall(Vector3.new(w + t / 2, 0, 0), Vector3.new(w + t / 2, 0, -d), cut, 2)
	end
	local roof = part(
		"Roof",
		Vector3.new(0, h + 0.25, -d / 2),
		Vector3.new(S.Width + t * 2, 0.5, d + t),
		S.Floor[1]
	)
	for _, x in { -w - t / 2, w + t / 2 } do
		for _, z in { 0, -d - t / 2 } do
			part("Post", Vector3.new(x, h / 2, z), Vector3.new(0.7, h, 0.7), S.Post)
		end
	end
	roof.CastShadow = false

	local homes: { [string]: Home } = {}
	for item, box in S.Home do
		local p = part("Store_" .. item, box[1], box[2], S.Post)
		p.Transparency, p.CanCollide, p.CanTouch = 1, false, false
		homes[item] = { part = p, steps = {} }
	end
	local function glows(item: string, m: Model)
		local drawn = Instance.new("ObjectValue")
		drawn.Name = "Drawn"
		drawn.Value = m
		drawn.Parent = homes[item].part
	end

	local turn = CFrame.Angles(0, math.pi, 0) -- the models' front is -Z; the rack looks at the door (+Z)
	local rack = at * CFrame.new(S.Rack) * turn
	put("Storeroom/rack", rack, room)
	for level, row in S.Boxes do
		for i, item in row do
			local spot = rack * CFrame.new(S.BoxX[i], S.Levels[level], 0)
			put("Storeroom/pallet", spot * CFrame.new(0, 0, 0), room, 1)
			if item ~= "" then
				local open = level == 1
				local from = S.BoxFrom[level][i]
				local home = homes[item]
				local box = put(
					if open then "Storeroom/open" else "Storeroom/box",
					spot * CFrame.new(0, S.PalletTop, 0),
					room
				)
				if open then
					fill(home, box, item, S.OpenFloor, 1, from)
				else
					picture(box, item)
				end
				if from > 1 then
					table.insert(home.steps, { from = from, m = box, parent = room })
				else
					glows(item, box)
				end
			end
		end
	end
	local shelf = at * CFrame.new(S.Shelf) * CFrame.Angles(0, -math.pi / 2, 0)
	put("Storeroom/shelf", shelf, room)
	for i, item in S.Baskets do
		local b = S.BasketAt[i]
		local basket = put("Storeroom/basket", shelf * CFrame.new(b[1], b[2], b[3]), room)
		fill(homes[item], basket, item, S.BasketFloor, S.BasketWide, 1)
		glows(item, basket)
	end
	for _, s in S.Stand do
		local m = put(
			s.model,
			at * CFrame.new(s.at) * CFrame.Angles(0, math.rad(s.turn), math.rad(s.roll or 0)),
			room,
			s.scale
		)
		if s.mid then -- `at` is its middle, not its pivot (the fish on the ice)
			local shift = (at * CFrame.new(s.at)).Position - m:GetBoundingBox().Position
			m:PivotTo(m:GetPivot() + shift)
		end
		if s.item and s.from then
			table.insert(homes[s.item].steps, { from = s.from, m = m, parent = room })
			if s.from == 1 and not table.find(S.IceItems, s.item) then
				glows(s.item, m)
			end
		end
	end
	for _, item in S.IceItems do
		glows(item, room:FindFirstChild("FoamCooler") :: Model)
	end
	local ice = part("Ice", S.Ice.at, S.Ice.size, S.Ice.color)
	ice.Material = Enum.Material.Ice
	for _, side in SIDES do
		(ice :: any)[side] = Enum.SurfaceType.Smooth
	end
	-- what stops the feet: the rack, the shelf, the sacks and the ice box
	for _, b in S.Solid do
		local p = part("Solid", b[1], b[2], S.Post)
		p.Transparency = 1
		p.CanTouch, p.CanQuery = false, false -- a click goes through to the baskets
	end
	local lamp = part("LampLight", S.Light.at, Vector3.one * 0.4, S.Post)
	lamp.Transparency, lamp.CanCollide, lamp.CanQuery = 1, false, false
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = S.Light.range, S.Light.bright, S.Light.color, false
	l.Parent = lamp
	room.Parent = parent
	return homes
end

return Storeroom
