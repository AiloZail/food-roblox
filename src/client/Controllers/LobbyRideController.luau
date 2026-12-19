--!strict
-- LobbyRideController - waiting for friends on the truck (Config/Cutscene.Wait, picked design/refs/ui/lobby/
-- 72-lobby-ride-123.jpg panels 1-2): while GameState.Phase == "Lobby" everyone sees the same shot from the land side
-- of the bed: the riders on the sea bench with the sea behind them. Outside, a random stream of palms, bushes,
-- mounds and road dashes slides back along a winding road, gulls fly alongside, the truck bumps and leans.
-- The truck itself stays parked at the road's start (CutsceneService), so everything moving here is local only.
-- Empty seats (up to LobbySeats) glow until a rider sits there. Phase "Departing": CutsceneController takes over.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Cfg = require(ReplicatedStorage.Shared.Config.Cutscene)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local LobbyRideController = Knit.CreateController({ Name = "LobbyRideController" })

local STEP = "LobbyRide"
local W = Cfg.Wait
local HALF = W.Span / 2

local function rgb(t: { number }): Color3
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function box(parent: Instance, size: Vector3, colour: Color3): Part
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Size, p.Color = size, colour
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- along-the-road position that keeps sliding back (+z) and wraps inside the span
local function slide(start: number, t: number): number
	return (start + t * W.Speed + HALF) % W.Span - HALF
end

-- a simple gull: body, head, beak, tail, two wings that flap about their inner edge
local function gull(parent: Instance): ({ Part }, { CFrame })
	local C = W.GullColors
	local parts = { box(parent, Vector3.new(0.7, 0.6, 1.6), rgb(C.Body)) }
	local offs = { CFrame.identity }
	for _, b in
		{
			{ Vector3.new(0.55, 0.5, 0.55), CFrame.new(0, 0.2, -0.9), C.Body },
			{ Vector3.new(0.2, 0.15, 0.45), CFrame.new(0, 0.15, -1.35), C.Beak },
			{ Vector3.new(0.3, 0.12, 0.6), CFrame.new(0, 0.05, 0.95), C.Wing },
		} :: { { any } }
	do
		table.insert(parts, box(parent, b[1], rgb(b[3])))
		table.insert(offs, b[2])
	end
	for _, side in { 1, -1 } do
		table.insert(parts, box(parent, Vector3.new(1.8, 0.12, 0.8), rgb(C.Wing)))
		table.insert(offs, CFrame.new(side * 0.35, 0.15, 0)) -- the wing hinge; the swing is added per frame
	end
	return parts, offs
end

function LobbyRideController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	if not gs then
		return
	end
	local stop: (() -> ())? = nil

	local function vehicle(): BasePart?
		local v = workspace:FindFirstChild("Vehicle", true)
		return if v and v:IsA("BasePart") then v else nil
	end

	local function play(v: BasePart)
		local cam = workspace.CurrentCamera
		local fov = cam.FieldOfView
		local rng = Random.new()
		local folder = Instance.new("Folder")
		folder.Name = "LobbyRide"
		folder.Parent = workspace

		-- the road and the dashes that run past
		local R, D = W.Road, W.Dash
		local road = box(folder, Vector3.new(R.width, 0.1, W.Span), rgb(W.RoadColor))
		road.Material = Enum.Material.Asphalt
		local dashes: { { p: Part, z: number } } = {}
		for z = -HALF, HALF - 1, D.length + D.gap do
			local d = box(folder, Vector3.new(D.width, 0.12, D.length), rgb(W.DashColor))
			table.insert(dashes, { p = d, z = z })
		end

		-- the pool: every model built once (moved by its anchored root, ModelBuild chains the rest to it)
		local idle: { BasePart } = {}
		local low: { [BasePart]: { Vector2 } } = {}
		for _, def in W.Pool do
			local data = Models:FindFirstChild(def.model .. "Data")
			for _ = 1, if data then W.Copies else 0 do
				local m =
					ModelBuild(require(data :: ModuleScript), CFrame.identity, def.model) :: Model
				if def.scale ~= 1 then
					m:ScaleTo(def.scale)
				end
				for _, d in m:GetDescendants() do
					if d:IsA("BasePart") then
						d.CanCollide, d.CanQuery, d.CanTouch = false, false, false
					end
				end
				m.Parent = folder
				local root = m.PrimaryPart :: BasePart
				-- the low parts' corners around the root (x, z): bring() keeps them all outside W.Clear
				local pts = {}
				for _, d in m:GetDescendants() do
					if d:IsA("BasePart") then
						local rel = root.CFrame:ToObjectSpace(d.CFrame)
						local h = d.Size / 2
						if rel.Position.Y - h.Magnitude + W.GroundY < W.ClearTop then
							for _, c in
								{
									Vector3.new(h.X, 0, h.Z),
									Vector3.new(-h.X, 0, h.Z),
									Vector3.new(h.X, 0, -h.Z),
									Vector3.new(-h.X, 0, -h.Z),
								}
							do
								local p = rel * c
								table.insert(pts, Vector2.new(p.X, p.Z))
							end
						end
					end
				end
				low[root] = pts
				root.CFrame = CFrame.new(0, -500, 0) -- parked out of sight while idle
				table.insert(idle, root)
			end
		end
		-- out on the road: position z (sliding back), distance out, turn
		local out: { { root: BasePart, x: number, z: number, turn: number } } = {}
		local function bring(z: number)
			if #idle == 0 then
				return
			end
			local root = table.remove(idle, rng:NextInteger(1, #idle)) :: BasePart
			local turn = rng:NextNumber(0, math.pi * 2)
			-- CFrame.Angles(0, turn, 0) sends (x, z) to x*cos + z*sin: the low corner nearest the truck sets how far out
			local c, s, inner = math.cos(turn), math.sin(turn), -math.huge
			for _, p in low[root] do
				inner = math.max(inner, p.X * c + p.Y * s)
			end
			table.insert(out, {
				root = root,
				x = math.min(rng:NextNumber(W.PropX[2], W.PropX[1]), -W.Clear - inner),
				z = z,
				turn = turn,
			})
		end
		local z = -HALF
		while z < HALF do
			bring(z)
			z += rng:NextNumber(W.PropGap[1], W.PropGap[2])
		end
		local front = z - HALF * 2 -- where the next one comes in, in road space (moves with the road)

		-- rough ground: stud boxes; each gets a new spot and size when it comes round again
		local rough: { { p: Part, def: any, x: number, z: number } } = {}
		local function shape(r)
			local d = r.def
			r.p.Size = Vector3.new(
				rng:NextNumber(d.min[1], d.max[1]),
				rng:NextNumber(d.min[2], d.max[2]),
				rng:NextNumber(d.min[3], d.max[3])
			)
			r.x = math.min(rng:NextNumber(d.x[2], d.x[1]), -W.Clear - r.p.Size.X / 2)
		end
		for _, d in W.Rough do
			for _ = 1, d.count do
				local b = box(folder, Vector3.one, rgb(d.color))
				for _, f in
					{ "TopSurface", "FrontSurface", "BackSurface", "LeftSurface", "RightSurface" }
				do
					(b :: any)[f] = Enum.SurfaceType.Studs
				end
				b.Material = Enum.Material.Plastic
				local r = { p = b, def = d, x = 0, z = rng:NextNumber(-HALF, HALF) }
				shape(r)
				table.insert(rough, r)
			end
		end

		local gulls = {}
		for _, g in W.Gulls do
			local parts, offs = gull(folder)
			table.insert(gulls, { def = g, parts = parts, offs = offs })
		end

		-- the glow on each empty seat, up to the lobby's seat count
		local glows: { Part } = {}
		for i, s in Cfg.Seats do
			local p =
				box(folder, Vector3.new(W.GlowSize[1], W.GlowSize[2], W.GlowSize[3]), rgb(W.Glow))
			p.Transparency = 1
			p.CFrame = v.CFrame * CFrame.new(s[1], W.GlowY, s[3])
			local h = Instance.new("Highlight")
			h.FillTransparency, h.OutlineColor, h.OutlineTransparency = 0.85, rgb(W.Glow), 0
			h.FillColor = rgb(W.Glow)
			h.Adornee, h.Parent = p, p
			glows[i] = p
		end

		local t, travelled, bump, nextBump = 0, 0, 0, W.BumpEvery[1]
		cam.CameraType = Enum.CameraType.Scriptable
		cam.FieldOfView = W.Fov

		stop = function()
			stop = nil
			RunService:UnbindFromRenderStep(STEP)
			folder:Destroy()
			cam.FieldOfView = fov
			-- the ride's cutscene owns the camera next, unless the drive is skipped
			if gs:GetAttribute("Phase") ~= "Departing" or Cfg.SkipRide then
				cam.CameraType = Enum.CameraType.Custom
			end
		end

		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Camera.Value + 1, function(dt)
			t += dt
			travelled += dt * W.Speed
			local base = v.CFrame
			-- the winding road: the outside drifts sideways and turns a little about the truck
			local S = W.Sway
			local wave = math.sin(t * S.hz * math.pi * 2) + 0.5 * math.sin(t * S.hz2 * math.pi * 2)
			local road0 = base
				* CFrame.new(S.x * wave, 0, 0)
				* CFrame.Angles(0, math.rad(S.turn) * wave, 0)

			road.CFrame = road0 * CFrame.new(R.x, R.y, 0)
			for _, d in dashes do
				d.p.CFrame = road0 * CFrame.new(D.x, R.y + 0.06, slide(d.z, t))
			end

			-- props slide back; one past the back goes idle, and a new random one comes in at the front
			for i = #out, 1, -1 do
				local o = out[i]
				local zz = o.z + travelled
				if zz > HALF then
					o.root.CFrame = CFrame.new(0, -500, 0)
					table.insert(idle, o.root)
					table.remove(out, i)
				else
					o.root.CFrame = road0
						* CFrame.new(o.x, W.GroundY, zz)
						* CFrame.Angles(0, o.turn, 0)
				end
			end
			while front + travelled > -HALF do
				front -= rng:NextNumber(W.PropGap[1], W.PropGap[2])
				bring(front)
			end

			for _, r in rough do
				local before = r.z
				r.z = slide(r.z, dt)
				if r.z < before then -- came round to the front again: a new spot and size
					shape(r)
				end
				r.p.CFrame = road0 * CFrame.new(r.x, W.GroundY + r.p.Size.Y / 2 - 0.1, r.z)
			end

			for _, g in gulls do
				local d = g.def
				local at = base
					* CFrame.new(
						d.x,
						d.y + math.sin(t * 0.9 + d.z) * 0.6,
						d.z + math.sin(t * 0.3) * d.drift * 4
					)
				local swing = math.sin(t * d.flap * math.pi * 2) * 0.6
				for k, part in g.parts do
					local o = g.offs[k]
					if k == 5 then
						o = o * CFrame.Angles(0, 0, swing) * CFrame.new(0.9, 0, 0)
					elseif k == 6 then
						o = o * CFrame.Angles(0, 0, -swing) * CFrame.new(-0.9, 0, 0)
					end
					part.CFrame = at * o
				end
			end

			-- who sits where: a rider's root close to a seat (bed plane) takes it; the rest glow up to LobbySeats
			local seats = gs:GetAttribute("LobbySeats") or 1
			local taken = {}
			for _, p in Players:GetPlayers() do
				local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r and r:IsA("BasePart") then
					local lp = base:PointToObjectSpace(r.Position)
					for i, s in Cfg.Seats do
						if Vector2.new(lp.X - s[1], lp.Z - s[3]).Magnitude < W.SeatReach then
							taken[i] = true
						end
					end
				end
			end
			for i, g in glows do
				g.Parent = if i <= seats and not taken[i] then folder else nil
			end

			-- bumps: steady wobble plus a jolt now and then; the camera leans into the bends
			nextBump -= dt
			if nextBump <= 0 then
				bump = W.Bump
				nextBump = W.BumpEvery[1] + math.random() * (W.BumpEvery[2] - W.BumpEvery[1])
			end
			bump *= math.exp(-W.BumpDecay * dt)
			local y = bump * math.abs(math.sin(t * 18))
			for _, w in W.Wobble do
				y += math.sin(t * w[2] * math.pi * 2) * w[1]
			end
			local roll = math.rad(W.Roll) * math.sin(t * 1.7) + math.rad(W.Lean) * wave

			local eye = base * CFrame.new(W.Eye[1], W.Eye[2] + y, W.Eye[3])
			local look = base * CFrame.new(W.Look[1], W.Look[2], W.Look[3])
			cam.CFrame = CFrame.lookAt(eye.Position, look.Position) * CFrame.Angles(0, 0, roll)
			cam.Focus = look
			-- the first-person camera (CameraController) hid our own head and body; this shot shows us sitting
			local me = Players.LocalPlayer.Character
			for _, d in if me then me:GetDescendants() else {} do
				if d:IsA("BasePart") or d:IsA("Decal") then
					(d :: any).LocalTransparencyModifier = 0
				end
			end
		end)
	end

	local refresh
	function refresh()
		local waiting = gs:GetAttribute("Phase") == "Lobby"
		if waiting and not stop then
			local v = vehicle()
			if v then
				play(v)
			else
				task.delay(1, refresh) -- the truck has not reached this client yet
			end
		elseif not waiting and stop then
			stop()
		end
	end
	gs:GetAttributeChangedSignal("Phase"):Connect(refresh)
	refresh()
end

return LobbyRideController
