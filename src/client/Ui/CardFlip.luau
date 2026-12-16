--!strict
-- CardFlip - turns a face-down card over as a real wooden slab: a ViewportFrame over the card with its own camera, so it has
-- thickness and depth. The moves are keys in Config/CardLook Screen.Flip. Display only.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Look = require(ReplicatedStorage.Shared.Config.CardLook)

local F = Look.Screen.Flip
local PX = 100 -- card pixels in a stud
local ROOM = 2 -- the viewport, in card sizes: space for a lifted card
local NEAR = 0.9 -- the picture floats this far along the line from your eye, so it always sorts over the frame
local WHITE = Color3.new(1, 1, 1)

local CardFlip = {}

export type Key = {
	T: number,
	Yaw: number?,
	Pitch: number?,
	Roll: number?,
	Z: number?, -- towards you, studs
	Y: number?,
	Ease: Enum.EasingStyle?,
	Dir: Enum.EasingDirection?,
}

local function block(parent: Instance, size: Vector3, at: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.Material = Enum.Material.SmoothPlastic
	p.Size, p.CFrame, p.Color = size, at, color
	p.Parent = parent
	return p
end

local function plate(parent: Instance, art: string, size: Vector3, at: CFrame): Decal
	local p = block(parent, size, at, WHITE)
	p.Transparency = 1
	local d = Instance.new("Decal")
	d.Face = Enum.NormalId.Back
	d.Texture = `{Icons.Base}{art}.png`
	d.Parent = p
	return d
end

local function cover(root: GuiObject, art: string, size: UDim2, z: number): ImageLabel
	local im = Instance.new("ImageLabel")
	im.BackgroundTransparency = 1
	im.Image = `{Icons.Base}{art}.png`
	im.AnchorPoint = Vector2.one / 2
	im.Position = UDim2.fromScale(0.5, 0.5)
	im.ImageTransparency = 1
	im.Size, im.ZIndex = size, z
	im.Parent = root
	return im
end

--- where the card is at time t
local function pose(keys: { Key }, t: number): (CFrame, number, number, number)
	local a, b = keys[1], keys[#keys]
	for i = 2, #keys do
		if t < keys[i].T then
			a, b = keys[i - 1], keys[i]
			break
		end
	end
	local k = math.clamp((t - a.T) / math.max(b.T - a.T, 1e-3), 0, 1)
	k = TweenService:GetValue(
		k,
		b.Ease or Enum.EasingStyle.Sine,
		b.Dir or Enum.EasingDirection.InOut
	)
	local function at(name: string): number
		local from, to = (a :: any)[name] or 0, (b :: any)[name] or 0
		return from + (to - from) * k
	end
	local z = at("Z")
	local yaw, pitch = math.rad(at("Yaw")), math.rad(at("Pitch"))
	local turn = CFrame.Angles(0, 0, math.rad(at("Roll")))
		* CFrame.Angles(pitch, 0, 0)
		* CFrame.Angles(0, yaw, 0)
	return CFrame.new(0, at("Y"), z) * turn, z, math.abs(math.cos(yaw)), math.abs(math.cos(pitch))
end

--- Cover `root` (a card lying face down) with its slab. Returns the turn: call it once, it yields until the card has
--- landed face up, and calls `opened` the moment it hits the table (put the real face on `root` there).
function CardFlip.new(root: GuiObject, kind: string, picture: string): (opened: () -> ()) -> ()
	local px = (Look.Screen.Sizes :: any)[kind] :: Vector2
	local P = (Look.Screen.Picture :: any)[kind]
	local w, h = px.X / PX, px.Y / PX

	local shadow = cover(root, "card_glow", UDim2.fromScale(1, 1), root.ZIndex - 2)
	shadow.ImageColor3 = Color3.new()

	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.AnchorPoint = Vector2.one / 2
	view.Position = UDim2.fromScale(0.5, 0.5)
	view.Size = UDim2.fromScale(ROOM, ROOM)
	view.ZIndex = root.ZIndex + 2
	view.Ambient, view.LightColor = WHITE, Color3.new() -- unlit: the shade is ours, so the flat card that follows matches
	local camera = Instance.new("Camera")
	camera.CFrame = CFrame.new(0, 0, F.Eye + F.Thick / 2)
	camera.FieldOfView = math.deg(2 * math.atan(h * ROOM / 2 / F.Eye)) -- a resting card is exactly its 2D size
	camera.Parent = view
	view.CurrentCamera = camera
	view.Parent = root

	-- the slab: two crossed boxes make the stepped corners, a wood core between two ink lines
	local slab = Instance.new("Model")
	local n = F.Notch * w
	local paint: { { o: any, color: Color3 } } = {}
	for _, s in { Vector2.new(w - 2 * n, h), Vector2.new(w, h - 2 * n) } do
		local ink = Vector3.new(s.X - 0.02, s.Y - 0.02, F.Thick)
		local wood = Vector3.new(s.X, s.Y, F.Thick * 0.72)
		for _, part in { { ink, Look.Screen.Ink }, { wood, F.Wood } } :: { any } do
			local p = block(slab, part[1], CFrame.new(), part[2])
			table.insert(paint, { o = p, color = part[2] })
		end
	end
	local full = Vector3.new(w, h, 0.01)
	local out = CFrame.new(0, 0, F.Thick / 2)
	local front = CFrame.Angles(0, math.pi, 0)
	local wide = P.Size * w
	local onFace = front * out * CFrame.new(0, (0.5 - P.Y) * h, 0.012)
	local eye = camera.CFrame.Position
	local pictureDecal = plate(view, picture, Vector3.new(wide * NEAR, wide * NEAR, 0.01), onFace)
	local art = pictureDecal.Parent :: Part
	for _, d in
		{
			plate(slab, `card_boat_{kind}`, full, out),
			plate(slab, `card_wood_{kind}`, full, front * out),
			pictureDecal,
		}
	do
		table.insert(paint, { o = d, color = WHITE })
	end
	slab.WorldPivot = CFrame.new()
	slab.Parent = view

	return function(opened)
		local start, last = os.clock(), F.Keys[#F.Keys].T
		local hit = false
		local shine: ImageLabel?
		local sweep: UIGradient?
		while root.Parent do
			local t = os.clock() - start
			local at, z, across, along = pose(F.Keys, t)
			local flat = across * along
			slab:PivotTo(at)
			local face = at * onFace
			art.CFrame = face - face.Position + eye:Lerp(face.Position, NEAR)
			local light = F.Dark + (1 - F.Dark) * flat -- edge-on is darkest
			for _, p in paint do
				local c = Color3.new(p.color.R * light, p.color.G * light, p.color.B * light)
				if p.o:IsA("Decal") then
					p.o.Color3 = c
				else
					p.o.Color = c
				end
			end
			-- the shadow slides away and fades as the card comes up
			local lift = math.max(z, 0)
			shadow.ImageTransparency = if lift > 0.02 then 0.5 + 0.12 * lift else 1
			shadow.Position = UDim2.new(0.5, 8 * lift, 0.5, 34 * lift)
			shadow.Size = UDim2.fromScale(
				math.max(across, 0.25) * (1 + 0.06 * lift),
				math.max(along, 0.25) * (1 + 0.06 * lift)
			)
			if not hit and t >= F.Hit then
				hit = true
				opened()
				local s = cover(root, "card_glow", UDim2.fromScale(1, 1), root.ZIndex + 5)
				s.ScaleType = Enum.ScaleType.Stretch
				s.ImageTransparency = 0
				local g = Instance.new("UIGradient")
				g.Rotation = 25
				g.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.38, 1),
					NumberSequenceKeypoint.new(0.5, 0.15),
					NumberSequenceKeypoint.new(0.62, 1),
					NumberSequenceKeypoint.new(1, 1),
				})
				g.Parent = s
				shine, sweep = s, g
			end
			if sweep then
				sweep.Offset = Vector2.new(-1 + 2 * math.min((t - F.Hit) / F.Shine, 1), 0)
			end
			if t >= last then
				view.Visible = false -- the flat card under it takes over
				shadow.Visible = false
			end
			if t >= math.max(last, F.Hit + F.Shine) then
				break
			end
			RunService.RenderStepped:Wait()
		end
		for _, o in { view, shadow, shine :: any } do
			o:Destroy()
		end
	end
end

return CardFlip
