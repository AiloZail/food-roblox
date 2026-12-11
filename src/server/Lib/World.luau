--!strict
-- Placeholder-part helpers shared by every service. Boxes are the correct look
-- for section 2; section 3 swaps the art, not these anchors.

local CollectionService = game:GetService("CollectionService")
local Toast = require(game:GetService("ReplicatedStorage").Shared.Core.Toast)
local GameConfig = require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig)
local Icons = require(game:GetService("ReplicatedStorage").Shared.Config.Icons)

local World = {}

local root: Folder? = nil

function World.root(): Folder
	if root == nil then
		local f = Instance.new("Folder")
		f.Name = "KruaMap"
		f.Parent = workspace
		root = f
	end
	return root :: Folder
end

function World.v(t: { number }): Vector3
	return Vector3.new(t[1], t[2], t[3])
end

function World.part(
	name: string,
	pos: Vector3,
	size: Vector3,
	color: Color3,
	parent: Instance?
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = pos
	p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or World.root()
	return p
end

--- A picture card floating over a part (GDD 4: no text). Returns the holder; set what it shows with
--- World.setLabel. PromptController draws every holder tagged "Status".
function World.label(part: BasePart, height: number?): Configuration
	local h = Instance.new("Configuration")
	h.Name = "Status"
	h:SetAttribute("Height", height or 3)
	h.Parent = part
	CollectionService:AddTag(h, "Status")
	return h
end

-- a sign welded to `part` (so it moves when the part moves); `at` is its frame in the part's frame. Returns the
-- model and a function that adds one piece at a CFrame in that frame.
local function signKit(
	part: BasePart,
	at: CFrame
): (Model, (string, Vector3, CFrame, Color3) -> Part)
	local model = Instance.new("Model")
	model.Name = "Sign"
	local origin = part.CFrame * at
	return model,
		function(name: string, size: Vector3, cf: CFrame, color: Color3): Part
			local p = World.part(name, Vector3.zero, size, color, model)
			p.CFrame = origin * cf
			p.Anchored, p.Massless = false, true
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1 = part, p
			w.Parent = p
			return p
		end
end

-- the holder PromptController paints on a board ("Sign" tag); `oneSide` paints only the front (+X) face
local function painted(
	model: Model,
	part: BasePart,
	board: BasePart,
	oneSide: boolean
): Configuration
	model.Parent = part
	local h = Instance.new("Configuration")
	h.Name = "Paint"
	h:SetAttribute("OneSide", oneSide)
	h.Parent = board
	CollectionService:AddTag(h, "Sign")
	return h
end

--- A wooden sign hanging from a post behind it (GDD 4 look C: garden plots only).
--- `offset` is the board centre in the part's frame; the board faces the part's X axis turned by `yaw`, painted on
--- both faces. Returns a holder like World.label (set it with World.setLabel); PromptController paints holders
--- tagged "Sign" on their board, and shows no prompt tag on a thing that has a sign.
function World.sign(part: BasePart, offset: Vector3, yaw: number?): Configuration
	local S = Icons.Sign
	local model, piece = signKit(part, CFrame.new(offset) * CFrame.Angles(0, yaw or 0, 0))
	local b, t = S.Board, S.Post
	local board = piece("Board", b, CFrame.identity, S.Wood)
	local armY = b.Y / 2 + S.Chain + t / 2
	local reach = S.PostBack + b.X / 2
	-- the arm runs from the post top forward over the board; the post goes down to the part's floor
	piece("Arm", Vector3.new(reach + t / 2, t, t), CFrame.new(-reach / 2, armY, 0), S.PostWood)
	local floorY = -(offset.Y + part.Size.Y / 2)
	piece("Bar", Vector3.new(t, t, b.Z), CFrame.new(0, armY, 0), S.PostWood) -- the chains hang from this
	local postH = armY + t / 2 - floorY
	piece("Post", Vector3.new(t, postH, t), CFrame.new(-reach, floorY + postH / 2, 0), S.PostWood)
	for _, z in { -b.Z * 0.35, b.Z * 0.35 } do
		piece(
			"Chain",
			Vector3.new(0.12, S.Chain, 0.12),
			CFrame.new(0, b.Y / 2 + S.Chain / 2, z),
			S.Iron
		)
	end
	return painted(model, part, board, false)
end

--- A standing A-frame chalkboard (GDD 4: everything but garden plots). `foot` is the floor point under its top
--- edge, in the part's frame; it faces the part's X axis turned by `yaw`. `board` is its width and height, `stand`
--- lifts it on a wooden block (a back-row fridge crate shows over the front row). Returns a holder like World.sign.
function World.chalk(
	part: BasePart,
	foot: Vector3,
	yaw: number?,
	board: Vector2,
	stand: number?
): Configuration
	local S = Icons.Sign
	local lift = stand or 0
	local model, piece = signKit(part, CFrame.new(foot) * CFrame.Angles(0, yaw or 0, 0))
	if lift > 0 then
		piece(
			"Stand",
			Vector3.new(S.ChalkDepth * 2, lift, board.X * 0.6),
			CFrame.new(0, lift / 2, 0),
			S.PostWood
		)
	end
	local f, th = S.ChalkFrame, S.ChalkTilt
	local len = board.Y + f * 2
	local d, h = len * math.sin(th), len * math.cos(th)
	-- front panel leans back to the top edge; a plain back panel mirrors it
	local front = CFrame.new(d / 2, lift + h / 2, 0) * CFrame.Angles(0, 0, th)
	piece("Frame", Vector3.new(0.2, len, board.X + f * 2), front, S.PostWood)
	piece(
		"Back",
		Vector3.new(0.2, len, board.X + f * 2),
		CFrame.new(-d / 2, lift + h / 2, 0) * CFrame.Angles(0, 0, -th),
		S.PostWood
	)
	local face =
		piece("Board", Vector3.new(0.1, board.Y, board.X), front * CFrame.new(0.15, 0, 0), S.Chalk)
	local holder = painted(model, part, face, true)
	holder:SetAttribute("Chalk", true)
	return holder
end

--- Turns an existing flat part into a chalkboard: chalk-green face and a wooden frame round it.
function World.chalkboard(board: BasePart, color: Color3?)
	local S = Icons.Sign
	board.Color = color or S.Chalk
	local model, piece = signKit(board, CFrame.identity)
	local thin = board.Size.Z -- the board stands with its thin axis on Z
	local f = S.ChalkFrame * 2
	piece(
		"Frame",
		Vector3.new(board.Size.X + f * 2, board.Size.Y + f * 2, thin * 0.6),
		CFrame.identity,
		S.PostWood
	)
	model.Parent = board
end

--- Dress the kitchen menu board (user picked A + D, 2026-12-11): chalk doodles round its front (-Z) face and a
--- wall lamp over it shining down onto the board.
function World.menuDress(board: BasePart)
	local S = Icons.Sign.MenuLamp
	local deco = Instance.new("Decal")
	deco.Name = "ChalkBorder"
	deco.Texture = Icons.Base .. "chalk_border.png"
	deco.Face = Enum.NormalId.Front
	deco.Parent = board
	local paper = Icons.Sign.MenuPaperSize
	local face = -board.Size.Z / 2 -- the front (-Z) face
	local notes, note = signKit(board, CFrame.identity)
	notes.Name = "MenuPapers"
	for i, p in Icons.Sign.MenuPapers do
		local at = CFrame.new(p.x, p.y, face - 0.02 - i * 0.01)
			* CFrame.Angles(0, 0, math.rad(p.tilt))
		note("Paper", Vector3.new(paper.X, paper.Y, 0.02), at, p.color)
		local tape = note(
			"Tape",
			Vector3.new(paper.X * 0.5, 0.14, 0.02),
			at * CFrame.new(0, paper.Y / 2, -0.02),
			Icons.Sign.Tape
		)
		tape.Transparency = 0.25
		local pic = note(
			"Pic",
			Vector3.new(paper.X * 0.85, paper.X * 0.85, 0.01),
			at * CFrame.new(0, 0, -0.02),
			p.color
		)
		pic.Transparency = 1
		local d = Instance.new("Decal")
		d.Texture = Icons.Base .. "item_" .. p.item .. ".png"
		d.Face = Enum.NormalId.Front
		d.Parent = pic
	end
	notes.Parent = board
	local model, piece = signKit(board, CFrame.new(0, board.Size.Y / 2 + S.up, 0))
	model.Name = "MenuLamp"
	local iron = Icons.Sign.Iron
	piece("Plate", Vector3.new(0.8, 0.5, 0.2), CFrame.identity, iron)
	piece("Arm", Vector3.new(0.2, 0.2, S.out), CFrame.new(0, 0, -S.out / 2), iron)
	local shadeAt = CFrame.new(0, 0, -S.out) * CFrame.Angles(S.tilt, 0, 0) -- bottom turned toward the board
	piece("Shade", Vector3.new(2.2, 0.6, 1), shadeAt, iron)
	local bulb =
		piece("Bulb", Vector3.new(1.4, 0.15, 0.6), shadeAt * CFrame.new(0, -0.35, 0), S.Color)
	bulb.Material = Enum.Material.Neon
	local light = Instance.new("SpotLight")
	light.Face = Enum.NormalId.Bottom
	light.Color, light.Range, light.Brightness, light.Angle =
		S.Color, S.Range, S.Brightness, S.Angle
	light.Shadows = true
	light.Parent = bulb
	model.Parent = board
end

--- One picture-and-number in a row of `count` painted across a chalkboard (World.chalkboard); `index` from 1.
function World.chalkRow(board: BasePart, index: number, count: number): Configuration
	local h = Instance.new("Configuration")
	h.Name = "Paint"
	h:SetAttribute("Chalk", true)
	h:SetAttribute("Slot", index)
	h:SetAttribute("Slots", count)
	h.Parent = board
	CollectionService:AddTag(h, "Sign")
	return h
end

--- Shows or hides a part and the sign hanging from it.
function World.show(part: BasePart, on: boolean)
	part.Transparency = if on then 0 else 1
	part.CanCollide, part.CanQuery = on, on
	local sign = part:FindFirstChild("Sign")
	if sign then
		for _, p in sign:GetChildren() do
			if p:IsA("BasePart") then
				p.Transparency = if on then 0 else 1
			end
		end
		local paint = sign:FindFirstChild("Paint", true)
		if paint then
			paint:SetAttribute("Hidden", not on)
		end
	end
end

--- What a status card shows: `act` an act_ icon key (make_icons.py ACTIONS), `item` an icon key, `num` a number; all nil hides it.
function World.setLabel(h: Configuration, act: string?, item: string?, num: number?)
	h:SetAttribute("Act", act)
	h:SetAttribute("Item", item)
	h:SetAttribute("Num", num)
end

--- Picture-only prompt (GDD 4: no text). `act` is an act_ icon key (make_icons.py ACTIONS), `item` an icon key (Names keys plus Table,
--- Boat, Buoy, Guest), `num` an optional number; PromptController draws the card from these attributes.
function World.setPrompt(p: ProximityPrompt, act: string, item: string?, num: number?)
	p.ActionText = act -- not shown (Style Custom); kept so logs and probes can read it
	p:SetAttribute("Act", act)
	p:SetAttribute("Item", item)
	p:SetAttribute("Num", num)
end

--- A ProximityPrompt; the engine enforces distance, the callback validates state.
function World.prompt(
	part: BasePart,
	act: string,
	item: string?,
	onTrigger: (Player) -> ()
): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.Style = Enum.ProximityPromptStyle.Custom
	World.setPrompt(p, act, item)
	p.MaxActivationDistance = GameConfig.Tuning.PromptDistance
	p.HoldDuration = 0
	p.RequiresLineOfSight = false
	p.Parent = part
	p.Triggered:Connect(function(player: Player)
		local ok, err = pcall(onTrigger, player)
		if not ok then
			warn(`[KruaRimLe] prompt {part.Name}/{act} failed: {err}`)
		end
	end)
	return p
end

--- A picture toast on a player (or on GameState for everyone): Core.Toast "Act:Item:Num", no words.
function World.toast(target: Instance, act: string?, item: string?, num: number?)
	target:SetAttribute("Toast", nil) -- the same toast twice still shows
	target:SetAttribute("Toast", Toast.format(act, item, num))
end

function World.rootPart(player: Player): BasePart?
	local c = player.Character
	local hrp = c and c:FindFirstChild("HumanoidRootPart")
	return if hrp and hrp:IsA("BasePart") then hrp else nil
end

function World.teleport(player: Player, pos: Vector3)
	local hrp = World.rootPart(player)
	if hrp then
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.CFrame = CFrame.new(pos + Vector3.new(math.random(-3, 3), 3, math.random(-3, 3)))
	end
end

--- Seeded integer rng in the shape Core modules expect.
function World.rng(seed: number?): (number, number) -> number
	local r = Random.new(seed)
	return function(lo: number, hi: number): number
		return r:NextInteger(lo, hi)
	end
end

return World
