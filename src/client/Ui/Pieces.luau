--!strict
-- Stud models for the kitchen close-ups: a whole one (`prop`), or one bone of it as a loose piece that moves, tosses and
-- falls alone (`piece`). Each model is built once (ModelBuild is slow), then cloned under the camera, on this client only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local KitchenLook = require(ReplicatedStorage.Shared.Config.KitchenLook)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any
local BoardGame = require(script.Parent.BoardGame)

local Pieces = {}

local whole: { [string]: Model } = {}
local split: { [string]: { [string]: Model } } = {}

local function build(name: string): Model
	if not whole[name] then
		local data = require(Models:FindFirstChild(Icons.built(name) .. "Data") :: ModuleScript)
		whole[name] = ModelBuild(data, CFrame.new(), name)
	end
	return whole[name]
end

local function boneOf(b: Instance): string?
	local w = b:FindFirstChildOfClass("Weld")
	return if w and w.Part0 then string.sub(w.Part0.Name, 3) else nil -- "B_ring1" -> "ring1"
end

--- A whole model, under the camera.
function Pieces.prop(name: string): Model
	local m = build(name):Clone()
	m.Parent = workspace.CurrentCamera
	return m
end

--- One bone of a model as its own model; its pivot is the bone's head (or KitchenLook.PiecePivot), upright as built. Under the camera.
function Pieces.piece(name: string, bone: string): Model
	if not split[name] then
		local list: { [string]: Model } = {}
		local source = build(name):Clone()
		for _, b in source:GetChildren() do
			local of = b:IsA("BasePart") and boneOf(b)
			if not of then
				continue
			end
			local weld = b:FindFirstChildOfClass("Weld") :: Weld
			local m = list[of]
			if not m then
				m = Instance.new("Model")
				m.Name = of
				local root = Instance.new("Part")
				root.Name = "Root"
				root.Size = Vector3.one * 0.2
				root.Transparency = 1
				root.Anchored = true
				root.CanCollide, root.CanQuery, root.CanTouch = false, false, false
				root.CFrame = (weld.Part0 :: BasePart).CFrame
				root.Parent = m
				m.PrimaryPart = root
				list[of] = m
			end
			weld.Part0 = m.PrimaryPart
			b:SetAttribute("Raw", b.Color)
			b.CastShadow = false
			b.Parent = m
		end
		for of, cf in KitchenLook.PiecePivot[name] or {} do
			(list[of].PrimaryPart :: BasePart).PivotOffset = cf
		end
		split[name] = list
	end
	local m = split[name][bone]:Clone()
	m.Parent = workspace.CurrentCamera
	return m
end

--- Take `bone` out of a whole model made by `prop` (its place is then filled by a `piece`).
function Pieces.strip(m: Model, bone: string)
	for _, b in m:GetChildren() do
		if b:IsA("BasePart") and boneOf(b) == bone then
			b:Destroy()
		end
	end
end

--- Hide (or show again) `bone` of a model the server built, on this client.
function Pieces.hide(m: Model, bone: string, on: boolean)
	for _, b in m:GetChildren() do
		if b:IsA("BasePart") and boneOf(b) == bone then
			b.LocalTransparencyModifier = if on then 1 else 0
		end
	end
end

--- Let a piece go: it falls and bounces by itself (past `through`), then is gone.
function Pieces.fling(m: Model, velocity: Vector3, through: BasePart?)
	local root = m.PrimaryPart :: BasePart
	if through then
		local pass = Instance.new("NoCollisionConstraint")
		pass.Part0, pass.Part1 = root, through
		pass.Parent = root
	end
	root.Anchored, root.CanCollide = false, true
	root.AssemblyLinearVelocity = velocity
	root.AssemblyAngularVelocity =
		Vector3.new(math.random(-12, 12), math.random(-12, 12), math.random(-12, 12))
	game:GetService("Debris"):AddItem(m, KitchenLook.Basil.FallSeconds)
end

--- The highlight on what to touch next; off until the close-up opens.
function Pieces.glow(): Highlight
	local glow = Instance.new("Highlight")
	glow.FillColor, glow.OutlineColor = Icons.Glow.Color, Icons.Glow.Color
	glow.FillTransparency, glow.OutlineTransparency = Icons.Glow.Fill, Icons.Glow.Outline
	glow.DepthMode = Enum.HighlightDepthMode.Occluded
	glow.Enabled = false
	glow.Parent = workspace.CurrentCamera
	return glow
end

--- A station's frame, `y` above its part's top: x right and z toward the cook (Ui/BoardGame.frameOf).
function Pieces.frame(part: BasePart, toward: Vector3?, y: number): CFrame
	return BoardGame.frameOf(part, toward) * CFrame.new(0, y - KitchenLook.BoardTop, 0)
end

--- How far a point in the world is from the pointer, in screen heights.
function Pieces.reach(at: Vector3, screen: Vector2): number
	local cam = workspace.CurrentCamera
	local p = cam:WorldToViewportPoint(at)
	return (Vector2.new(p.X, p.Y) - screen).Magnitude / cam.ViewportSize.Y
end

--- Colour a piece part of the way (`t`) from one look to another: tables of part code -> hex, nil = its raw colours.
function Pieces.paint(m: Model, from: { [string]: string }?, to: { [string]: string }?, t: number)
	for _, b in m:GetChildren() do
		local raw = b:GetAttribute("Raw")
		if b:IsA("BasePart") and raw then
			local code = string.sub(b.Name, 1, -2) -- PrawnRaw's part names end in a side letter
			local old = from and (from[b.Name] or from[code] or from["*"]) -- "*": every part
			local new = to and (to[b.Name] or to[code] or to["*"])
			local a = if old then Color3.fromHex(old) else raw
			local c = if new then Color3.fromHex(new) else raw
			b.Color = (a :: Color3):Lerp(c :: Color3, t)
		end
	end
end

local MEATS = KitchenLook.Basil.Meats :: any

--- Recolour every part of `m` and make that its raw look (Pieces.paint starts from it).
local function dye(m: Instance, hex: string)
	for _, b in m:GetDescendants() do
		if b:IsA("BasePart") and b.Transparency < 1 then
			b.Color = Color3.fromHex(hex)
			b:SetAttribute("Raw", b.Color)
		end
	end
end

--- One cut piece (1..6) of a stir-fry's meat (KitchenLook.Basil.Meats), raw: its own model's, or a squid ring dyed its
--- colour while that is not built. Under the camera.
function Pieces.meat(dish: string, i: number): Model
	local M = MEATS[dish]
	if Icons.built(M.Food) == M.Food then
		return Pieces.piece(M.Food, `meat{i}`)
	end
	local m = Pieces.piece("BasilFood", `ring{i}`)
	m:ScaleTo(MEATS.StandIn)
	dye(m, M.Tint)
	return m
end

--- The meat as bought, on the board: its own model, or a plain block with a top layer (fat, crackling). Under the camera.
function Pieces.slab(dish: string): Model
	local M = MEATS[dish]
	if Icons.built(M.Raw) == M.Raw then
		return Pieces.prop(M.Raw)
	end
	local m = Instance.new("Model")
	local function block(size: Vector3, y: number, hex: string): Part
		local b = Instance.new("Part")
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow =
			true, false, false, false, false
		b.Size, b.Color, b.Material = size, Color3.fromHex(hex), Enum.Material.SmoothPlastic
		b.TopSurface = Enum.SurfaceType.Studs
		b.CFrame = CFrame.new(0, y, 0)
		b.Parent = m
		return b
	end
	local top = if M.TopTint then MEATS.Top else 0
	m.PrimaryPart = block(M.Block - Vector3.yAxis * top, (M.Block.Y - top) / 2, M.Tint)
	if M.TopTint then
		block(Vector3.new(M.Block.X, top, M.Block.Z), M.Block.Y - top / 2, M.TopTint)
	end
	m.WorldPivot = CFrame.identity -- standing on the board
	m.Parent = workspace.CurrentCamera
	return m
end

--- A small loose bit (a crumb, a shred of mince) to fling: one block. Under the camera.
function Pieces.crumb(hex: string, size: number, at: Vector3): Model
	local m = Instance.new("Model")
	local b = Instance.new("Part")
	b.Anchored, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false
	b.Size, b.Color, b.Material =
		Vector3.one * size, Color3.fromHex(hex), Enum.Material.SmoothPlastic
	b.CFrame = CFrame.new(at)
	b.Parent = m
	m.PrimaryPart = b
	m.Parent = workspace.CurrentCamera
	return m
end

return Pieces
