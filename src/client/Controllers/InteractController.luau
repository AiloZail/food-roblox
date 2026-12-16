--!strict
-- InteractController - input only. World actions are ProximityPrompts handled on
-- the server; this controller owns the one choice that needs buttons: the
-- franchise offer. It sends requests; the server validates them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local Receipt = require(script.Parent.Parent.Ui.Receipt)

local InteractController = Knit.CreateController({ Name = "InteractController" })

function InteractController:KnitStart()
	local player = Players.LocalPlayer
	-- no jumping in this game (user 2026-12-11: "คือเราต้องกระโดดไม่ได้สิ"); the owning client runs the humanoid,
	-- so the state is switched off here. Swimming up in water is the Swimming state and still works.
	local function noJump(char: Model)
		local hum = char:WaitForChild("Humanoid", 10) :: Humanoid?
		if hum then
			hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		end
	end
	player.CharacterAdded:Connect(noJump)
	if player.Character then
		task.spawn(noJump, player.Character)
	end
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	local franchise = Net.client("Franchise")
	if not gs or not franchise then
		return -- fail inert: the server picks the default after its timeout
	end
	-- the day 15 bill: keep going, or open a new branch (prompt 59, Ui/Receipt)
	local up = false
	local function refresh()
		if gs:GetAttribute("FranchiseOffer") then
			up = true
			Receipt.showBranch(gs:GetAttribute("Day") or 0, function()
				franchise:FireServer(false)
			end, function()
				franchise:FireServer(true)
			end)
		elseif up then
			up = false
			Receipt.close() -- time ran out: the server picked
		end
	end
	gs:GetAttributeChangedSignal("FranchiseOffer"):Connect(refresh)
	refresh()
end

return InteractController
