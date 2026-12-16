--!strict
-- SignController - draws the picture on the shop sign, and the close-up where a player paints it: the camera straight on the
-- board, paint pots and brush sizes on a shelf under it, hold and drag to paint, walking leaves (like the kitchen's close-ups).
-- The sponge is the eraser. SignService keeps the true copy.

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local K = require(ReplicatedStorage.Shared.Config.SignLook)
local Shop = require(ReplicatedStorage.Shared.Config.ShopLook)
local Net = require(ReplicatedStorage.Shared.Net)
local SignCanvas = require(ReplicatedStorage.Shared.Core.SignCanvas)

local SignController = Knit.CreateController({ Name = "SignController" })

local player = Players.LocalPlayer
local W, H = K.Pixels[1], K.Pixels[2]
local HIDE = "SignHideBody"

type Tool = { part: BasePart, also: { BasePart }, home: CFrame, paint: number?, brush: number? }

-- one RGBA word per paint, 0 = the bare board
local words: { [number]: number } = {}
local function word(c: Color3): number
	return math.round(c.R * 255)
		+ math.round(c.G * 255) * 0x100
		+ math.round(c.B * 255) * 0x10000
		+ 0xFF000000
end
words[0] = word(K.Bare)
for i, c in K.Paints do
	words[i] = word(c)
end

function SignController:KnitStart()
	local remote, open = Net.client("Sign"), Net.client("SignOpen")
	if not (remote and open) then
		return
	end
	local canvas = SignCanvas.new(W, H)
	local ok, image = pcall(function()
		return AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
	end)
	if not ok or not image then -- the "Allow Mesh / Image APIs" switch of the experience is off
		warn(`[Sign] no picture: {image}`)
		return
	end
	local dirty: SignCanvas.Rect? = nil
	local function touch(r: SignCanvas.Rect?)
		if r and dirty then
			dirty = {
				x0 = math.min(r.x0, dirty.x0),
				y0 = math.min(r.y0, dirty.y0),
				x1 = math.max(r.x1, dirty.x1),
				y1 = math.max(r.y1, dirty.y1),
			}
		elseif r then
			dirty = r
		end
	end
	touch({ x0 = 0, y0 = 0, x1 = W - 1, y1 = H - 1 })
	local function show()
		local r = dirty
		if not r then
			return
		end
		dirty = nil
		local w, h = r.x1 - r.x0 + 1, r.y1 - r.y0 + 1
		local out = buffer.create(w * h * 4)
		for y = 0, h - 1 do
			local from, to = (r.y0 + y) * W + r.x0, y * w * 4
			for x = 0, w - 1 do
				buffer.writeu32(out, to + x * 4, words[buffer.readu8(canvas.px, from + x)])
			end
		end
		image:WritePixelsBuffer(Vector2.new(r.x0, r.y0), Vector2.new(w, h), out)
	end

	local board: BasePart? = nil
	local ring = Instance.new("Frame") -- the brush on the board
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.ZIndex, ring.Visible = 2, false
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local line = Instance.new("UIStroke")
	line.Thickness, line.Color, line.Transparency = 1.5, Color3.new(0, 0, 0), 0.4
	line.Parent = ring
	local function hang(p: Instance)
		if not p:IsA("BasePart") then
			return
		end
		board = p
		local gui = Instance.new("SurfaceGui")
		gui.Name = "Picture"
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize = Vector2.new(W, H)
		gui.LightInfluence = 1
		gui.ResetOnSpawn = false
		local label = Instance.new("ImageLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BorderSizePixel = 0
		label.BackgroundTransparency = 1
		label.ImageContent = Content.fromObject(image)
		label.Parent = gui
		ring.Parent = gui
		gui.Parent = p
	end
	for _, p in CollectionService:GetTagged("ShopSign") do
		hang(p)
	end
	CollectionService:GetInstanceAddedSignal("ShopSign"):Connect(hang)

	remote.OnClientEvent:Connect(function(kind: string, data: buffer)
		if kind == "All" then
			canvas.px = EncodingService:DecompressBuffer(data, Enum.CompressionAlgorithm.Zstd)
			touch({ x0 = 0, y0 = 0, x1 = W - 1, y1 = H - 1 })
			return
		end
		local s = SignCanvas.unpack(data, canvas, #K.Paints, #K.Brushes, K.MaxPoints)
		if s then
			touch(SignCanvas.paint(canvas, s, K.Brushes[s.brush]))
		end
	end)
	remote:FireServer()

	-- painting --------------------------------------------------------------------
	local paint, brush = 3, 2
	local tools: { Tool } = {}
	local shelf: Model? = nil
	local eye = CFrame.identity
	local saved: { mode: Enum.CameraMode, fov: number }? = nil
	local points: { number }? = nil -- of the stroke being drawn, not sent yet
	local sentAt = 0

	local function rootPart(): BasePart?
		local c = player.Character
		return c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	end

	local function setTools()
		for _, t in tools do
			local up = if t.paint == paint or t.brush == brush then K.Shelf.Lift else 0
			local move = (t.home + Vector3.yAxis * up) * t.part.CFrame:Inverse()
			t.part.CFrame = move * t.part.CFrame
			for _, p in t.also do
				p.CFrame = move * p.CFrame
			end
			if t.brush then -- the size dots wear the paint in use
				t.part.Color = if paint == 0 then K.Bare else K.Paints[paint]
			end
		end
		ring.Size = UDim2.fromOffset(K.Brushes[brush] * 2, K.Brushes[brush] * 2)
		ring.BackgroundColor3 = if paint == 0 then K.Bare else K.Paints[paint]
	end

	local function buildShelf(b: BasePart)
		local m = Instance.new("Model")
		m.Name = "SignPaints"
		local function part(
			size: Vector3,
			cf: CFrame,
			color: Color3,
			shape: Enum.PartType?
		): BasePart
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery = true, false, false, false
			p.CastShadow = false
			p.Material = Enum.Material.SmoothPlastic
			p.Shape = shape or Enum.PartType.Block
			p.Size, p.CFrame, p.Color = size, cf, color
			p.Parent = m
			return p
		end
		local S = K.Shelf
		-- x to the painter's right, y up, z toward the painter
		local face = b.CFrame
			* CFrame.Angles(0, math.pi, 0)
			* CFrame.new(0, -b.Size.Y / 2 - S.Drop, 1)
		local n = #K.Paints + 1
		local wide = n * S.Gap + #K.Brushes * S.BrushGap
		part(Vector3.new(wide + 0.6, 0.25, 1.3), face * CFrame.new(0, -0.12, 0), Shop.Counter)
		local up = CFrame.Angles(0, 0, math.pi / 2)
		for i = 0, n - 1 do
			local home = face
				* CFrame.new(-wide / 2 + (i + 0.5) * S.Gap, S.Pot[2] / 2, 0)
				* CFrame.Angles(math.rad(25), 0, 0)
				* up
			local pot = part( -- the first one is the eraser: a sponge lying on its side, not a pot
				if i == 0
					then Vector3.new(S.Pot[2] * 0.6, S.Pot[1], S.Pot[1])
					else Vector3.new(S.Pot[2], S.Pot[1], S.Pot[1]),
				home,
				if i == 0 then K.Sponge[1] else Shop.Stone,
				if i == 0 then nil else Enum.PartType.Cylinder
			)
			local top = part(
				if i == 0
					then Vector3.new(S.Pot[2] * 0.3, S.Pot[1], S.Pot[1])
					else Vector3.new(0.1, S.Pot[1] * 0.84, S.Pot[1] * 0.84),
				home * CFrame.new(if i == 0 then S.Pot[2] * 0.45 else S.Pot[2] / 2, 0, 0),
				if i == 0 then K.Sponge[2] else K.Paints[i],
				if i == 0 then nil else Enum.PartType.Cylinder
			)
			table.insert(tools, { part = pot, also = { top }, home = home, paint = i })
		end
		for i, r in K.Brushes do
			local d = math.max(0.25, r * 2 * S.BrushScale)
			local home = face
				* CFrame.new(wide / 2 - (#K.Brushes - i + 0.5) * S.BrushGap, 0.7, 0)
				* CFrame.Angles(0, math.pi / 2, 0)
			local dot = part(Vector3.new(0.2, d, d), home, Shop.Trim, Enum.PartType.Cylinder)
			table.insert(tools, { part = dot, also = {}, home = home, brush = i })
		end
		m.Parent = workspace.CurrentCamera
		shelf = m
	end

	local function flush()
		local p = points
		if not p or #p < 2 then
			return
		end
		remote:FireServer(SignCanvas.pack({ paint = paint, brush = brush, points = p }))
		points = { p[#p - 1], p[#p] } -- the next packet goes on from here
		sentAt = os.clock()
	end

	-- the pixel under a screen point, also past the board's edge
	local function pixel(at: Vector2): (number?, number?)
		local b = board
		if not b then
			return nil, nil
		end
		local ray = workspace.CurrentCamera:ViewportPointToRay(at.X, at.Y)
		local o, d =
			b.CFrame:PointToObjectSpace(ray.Origin), b.CFrame:VectorToObjectSpace(ray.Direction)
		local t = (-b.Size.Z / 2 - o.Z) / d.Z
		local hit = o + d * t
		return (0.5 - hit.X / b.Size.X) * W, (0.5 - hit.Y / b.Size.Y) * H
	end

	local function leave()
		if not saved then
			return
		end
		flush()
		points = nil
		ring.Visible = false
		table.clear(tools)
		if shelf then
			shelf:Destroy()
			shelf = nil
		end
		RunService:UnbindFromRenderStep(HIDE)
		for _, b in (player.Character and player.Character:GetDescendants() or {}) do
			if b:IsA("BasePart") or b:IsA("Decal") then
				b.LocalTransparencyModifier = 0
			end
		end
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Custom
		cam.FieldOfView = saved.fov
		player.CameraMode = saved.mode
		saved = nil
		ProximityPromptService.Enabled = true
		local root = rootPart()
		if root then
			root.Anchored = false
		end
	end

	local function enter()
		local root, b = rootPart(), board
		if saved or not root or not b then
			return
		end
		local cam = workspace.CurrentCamera
		saved = { mode = player.CameraMode, fov = cam.FieldOfView }
		player.CameraMode = Enum.CameraMode.Classic -- frees the mouse
		ProximityPromptService.Enabled = false
		root.Anchored = true
		buildShelf(b)
		setTools()
		local below = K.Shelf.Drop + 0.6
		local tall, wide = b.Size.Y + below + K.Edge * 2, b.Size.X + K.Edge * 2
		local tan = math.tan(math.rad(K.Fov / 2))
		local aspect = cam.ViewportSize.X / cam.ViewportSize.Y
		local away = math.max(tall / 2 / tan, wide / 2 / (tan * aspect)) * K.Margin
		local mid = b.CFrame * CFrame.new(0, -below / 2, 0)
		eye = CFrame.lookAt((mid * CFrame.new(0, 0, -away)).Position, mid.Position)
		RunService:BindToRenderStep(HIDE, Enum.RenderPriority.Last.Value, function()
			for _, p in (player.Character and player.Character:GetDescendants() or {}) do
				if p:IsA("BasePart") or p:IsA("Decal") then
					p.LocalTransparencyModifier = 1
				end
			end
		end)
	end
	open.OnClientEvent:Connect(enter)

	local function pointer(io: InputObject): Vector2
		return if io.UserInputType == Enum.UserInputType.Touch
			then Vector2.new(io.Position.X, io.Position.Y)
			else UserInputService:GetMouseLocation()
	end
	local function isPress(io: InputObject): boolean
		return io.UserInputType == Enum.UserInputType.MouseButton1
			or io.UserInputType == Enum.UserInputType.Touch
	end

	local finger: InputObject? = nil
	local last = Vector2.zero
	UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		if not saved or processed or not isPress(io) then
			return
		end
		local at = pointer(io)
		last = at
		local cam = workspace.CurrentCamera
		for _, t in tools do
			local p = cam:WorldToViewportPoint(t.part.Position)
			local side =
				cam:WorldToViewportPoint(t.part.Position + cam.CFrame.RightVector * K.Shelf.Gap / 2)
			if (Vector2.new(p.X, p.Y) - at).Magnitude < math.abs(side.X - p.X) then
				paint, brush = t.paint or paint, t.brush or brush
				setTools()
				return
			end
		end
		local x, y = pixel(at)
		if x and y and x >= 0 and x < W and y >= 0 and y < H then
			finger = io
			points = { math.floor(x), math.floor(y) }
		end
	end)
	UserInputService.InputChanged:Connect(function(io: InputObject)
		if saved and io.UserInputType == Enum.UserInputType.Touch then
			last = pointer(io)
		end
	end)
	UserInputService.InputEnded:Connect(function(io: InputObject)
		if finger and isPress(io) then
			flush()
			finger, points = nil, nil
		end
	end)

	RunService.RenderStepped:Connect(function()
		if saved then
			local cam = workspace.CurrentCamera -- held every frame: Roblox's camera scripts can take it back
			cam.CameraType = Enum.CameraType.Scriptable
			cam.FieldOfView = K.Fov
			cam.CFrame = eye
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if
				not hum
				or hum.Health <= 0
				or hum.MoveDirection.Magnitude > 0.1
				or ReplicatedStorage.GameState:GetAttribute("Lost")
			then
				leave()
			else
				local at = if finger and finger.UserInputType == Enum.UserInputType.Touch
					then last
					else UserInputService:GetMouseLocation()
				local x, y = pixel(at)
				if x and y then
					ring.Visible = x >= 0 and x < W and y >= 0 and y < H
					ring.Position = UDim2.fromOffset(x, y)
					local p = points
					if p then
						local px = math.clamp(math.floor(x), 0, W - 1)
						local py = math.clamp(math.floor(y), 0, H - 1)
						local ox, oy = p[#p - 1], p[#p]
						if math.max(math.abs(px - ox), math.abs(py - oy)) >= K.MinStep then
							table.insert(p, px)
							table.insert(p, py)
							touch(SignCanvas.paint( -- at once on your own screen
								canvas,
								{ paint = paint, brush = brush, points = { ox, oy, px, py } },
								K.Brushes[brush]
							))
						end
						if
							#p > 2 and (os.clock() - sentAt > K.SendEvery or #p >= K.MaxPoints * 2)
						then
							flush()
						end
					end
				end
			end
		end
		show()
	end)
end

return SignController
