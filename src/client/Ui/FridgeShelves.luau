--!strict
-- What is in the fridge, drawn on its shelves for the fridge close-up (design/prompts/37-fridge-pick.md, user picked A):
-- one model per item in stock (KitchenService puts each count on the fridge part as an attribute), scaled into its
-- spot, with the count under it; the fridge doors are hidden on this client while it is open. Display only.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Look = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local FridgeShelves = {}

export type Shelves = {
	items: { [string]: Model },
	hits: { [string]: { cf: CFrame, size: Vector3 } }, -- what a click must hit: the visible parts only (world box)
	doors: { BasePart },
	gui: { [string]: BillboardGui }, -- each item's count, hidden until it is pointed at (user: "เอาไปชี้ค่อยโชว์เลขสิ")
}

-- top row first, from the left: low things on the short top rows, tall ones at the bottom
local ROWS = {
	{ "Shrimp", "Squid", "SeaBass", "Pork", "Chicken" }, -- and the basil meats (prompt 62)
	{ "Garlic", "Mushroom", "Chili", "Lime" },
	{ "Lemongrass", "HolyBasil", "Salt", "Beef", "CrispyPork" },
	{ "Paste", "Milk", "Rice" },
}

local function box(m: Model): (Vector3, Vector3)
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 then
			local r, h = b.CFrame, b.Size / 2
			local e = Vector3.new(
				math.abs(r.RightVector.X) * h.X
					+ math.abs(r.UpVector.X) * h.Y
					+ math.abs(r.LookVector.X) * h.Z,
				math.abs(r.RightVector.Y) * h.X
					+ math.abs(r.UpVector.Y) * h.Y
					+ math.abs(r.LookVector.Y) * h.Z,
				math.abs(r.RightVector.Z) * h.X
					+ math.abs(r.UpVector.Z) * h.Y
					+ math.abs(r.LookVector.Z) * h.Z
			)
			lo, hi = lo:Min(r.Position - e), hi:Max(r.Position + e)
		end
	end
	return lo, hi
end

--- An item model standing in its spot: long side across, scaled down to fit `room`, bottom at `at`. Not parented.
function FridgeShelves.put(item: string, at: CFrame, room: Vector3): Model?
	local kind, bone = string.match(Icons.built(Icons.ItemModel[item] or ""), "^([^/]+)/?(.*)$")
	local data = kind and Models:FindFirstChild(kind .. "Data")
	if not data then
		return nil
	end
	local m = ModelBuild(require(data :: ModuleScript) :: any, CFrame.new(), item) :: Model
	if bone ~= "" then -- "TomYumBits/can": only that bone of it
		local head = m:FindFirstChild("B_" .. bone) :: BasePart
		for _, b in m:GetChildren() do
			local w = b:FindFirstChildOfClass("Weld")
			if w and w.Part0 ~= head then
				b:Destroy()
			end
		end
		m.PrimaryPart = head
		-- more of them, fanned out (a lone lemongrass stalk is too thin to see)
		local fan = Look.FridgeFan[item] or {}
		local one = m:GetChildren()
		for _, deg in fan do
			local turn = head.CFrame * CFrame.Angles(0, math.rad(deg), 0) * head.CFrame:Inverse()
			for _, b in one do
				if b:IsA("BasePart") and b.Transparency < 1 then
					local c = b:Clone()
					c:ClearAllChildren()
					c.Anchored, c.CFrame = true, turn * b.CFrame
					c.Parent = m
				end
			end
		end
	end
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") then
			b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = false, false, false, false
		end
	end
	local lo, hi = box(m)
	local size = hi - lo
	local function fit(w: number, d: number): number
		return math.min(room.X / w, room.Y / size.Y, room.Z / d)
	end
	local turn = size.Z > size.X -- the long side across, so the item shows its side, not its end
	local s = math.min(1, if turn then fit(size.Z, size.X) else fit(size.X, size.Z))
	m:ScaleTo(s)
	lo, hi = box(m)
	local base = Vector3.new((lo.X + hi.X) / 2, lo.Y, (lo.Z + hi.Z) / 2)
	local spin = if turn then CFrame.Angles(0, math.pi / 2, 0) else CFrame.identity
	m:PivotTo(at * spin * CFrame.new(m:GetPivot().Position - base))
	return m
end

-- the count on the shelf edge in front of the item (its root sits on the shelf, which would hide it)
local function count(n: number, adornee: Model, front: Vector3): BillboardGui
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.fromScale(0.7, 0.45)
	g.StudsOffsetWorldSpace = front * Look.FridgeCountOut + Vector3.new(0, 0.12, 0)
	g.AlwaysOnTop = true
	g.LightInfluence = 0
	g.Adornee = adornee.PrimaryPart
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Text = tostring(n) -- numbers only (GDD 4)
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.2
	t.Parent = g
	return g
end

--- Fill the fridge's shelves from the stock on `part`, hide its doors. Parented under the camera (this client only).
function FridgeShelves.open(part: BasePart, fridge: Model): Shelves
	local s: Shelves = { items = {}, hits = {}, doors = {}, gui = {} }
	local frame = fridge:GetPivot()
	local i = 0
	for r, names in ROWS do
		local row, wide = Look.FridgeRows[r], Look.FridgeWide / #names
		for c, item in names do
			i += 1
			local n = part:GetAttribute(item)
			if type(n) ~= "number" or n <= 0 then
				continue
			end
			local col = Look.FridgeWide / 2 - (c - 0.5) * wide -- +X is on the left as seen from the front
			local mess, rng = Look.FridgeMess, Random.new(i) -- seeded by spot: the same mess every time
			local at = frame
				* CFrame.new(
					col + rng:NextNumber(-mess.Shift, mess.Shift),
					row[1],
					Look.FridgeZ + rng:NextNumber(-mess.Shift, mess.Shift)
				)
				* CFrame.Angles(0, math.rad(rng:NextNumber(-mess.Turn, mess.Turn)), 0)
			local m = FridgeShelves.put(
				item,
				at,
				Vector3.new(wide - Look.FridgeGap, row[2], Look.FridgeDeep)
			)
			if m then
				m.Parent = workspace.CurrentCamera
				s.items[item] = m
				local lo, hi = box(m)
				s.hits[item] = { cf = CFrame.new((lo + hi) / 2), size = hi - lo }
				local g = count(n, m, frame.LookVector)
				g.Parent = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") -- not drawn under the camera
				g.ResetOnSpawn = false
				g.Enabled = false
				s.gui[item] = g
			end
		end
	end
	-- hidden on this client while open: the door boxes (welded to the door bones B_doorTop / B_doorBot) and the
	-- model's own food inside (it would stand in the stock's spots); lining, lights, shelves and the divider stay
	local inside = Look.FridgeInside
	for _, w in fridge:GetDescendants() do
		if w:IsA("Weld") and w.Part0 and w.Part1 then
			local bone, b = w.Part0 :: BasePart, w.Part1 :: BasePart
			local hide = string.match(bone.Name, "^B_door") ~= nil
			if not hide and not table.find(inside.Keep, b.Name) then
				local l = frame:PointToObjectSpace(b.Position)
				hide = math.abs(l.X) < inside.Half.X
					and math.abs(l.Z - inside.Mid.Z) < inside.Half.Z
					and l.Y > inside.Mid.Y - inside.Half.Y
					and l.Y < inside.Mid.Y + inside.Half.Y
					and math.max(b.Size.X, b.Size.Y, b.Size.Z) < inside.Shelf
			end
			if hide then
				b.LocalTransparencyModifier = 1
				table.insert(s.doors, b)
			end
		end
	end
	return s
end

function FridgeShelves.close(s: Shelves)
	for _, m in s.items do
		m:Destroy()
	end
	for _, g in s.gui do
		g:Destroy()
	end
	table.clear(s.gui)
	for _, b in s.doors do
		b.LocalTransparencyModifier = 0
	end
	table.clear(s.items)
	table.clear(s.hits)
	table.clear(s.doors)
end

return FridgeShelves
