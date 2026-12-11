--!strict
-- Placeholder-part helpers shared by every service. Boxes are the correct look
-- for section 2; section 3 swaps the art, not these anchors.

local GameConfig = require(game:GetService("ReplicatedStorage").Shared.Config.GameConfig)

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

--- A floating label above a part. Returns the TextLabel so callers can update it.
function World.label(part: BasePart, text: string, height: number?): TextLabel
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(220, 60)
	bb.StudsOffset = Vector3.new(0, height or 3, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 80
	bb.Parent = part
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.TextScaled = true
	t.Font = Enum.Font.GothamBold
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.3
	t.Text = text
	t.Parent = bb
	return t
end

--- A ProximityPrompt; the engine enforces distance, the callback validates state.
function World.prompt(
	part: BasePart,
	action: string,
	object: string?,
	onTrigger: (Player) -> ()
): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object or ""
	p.MaxActivationDistance = GameConfig.Tuning.PromptDistance
	p.HoldDuration = 0
	p.RequiresLineOfSight = false
	p.Parent = part
	p.Triggered:Connect(function(player: Player)
		local ok, err = pcall(onTrigger, player)
		if not ok then
			warn(`[KruaRimLe] prompt {part.Name}/{action} failed: {err}`)
		end
	end)
	return p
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
