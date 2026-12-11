--!strict
-- Placeholder-part helpers shared by every service. Boxes are the correct look
-- for section 2; section 3 swaps the art, not these anchors.

local CollectionService = game:GetService("CollectionService")
local Toast = require(game:GetService("ReplicatedStorage").Shared.Core.Toast)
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
