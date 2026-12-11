--!strict
-- InteractController - input only. World actions are ProximityPrompts handled on
-- the server; this controller owns the two choices that need buttons: the card
-- offer and the franchise offer. It sends requests; the server validates them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local Names = require(ReplicatedStorage.Shared.Config.Names)

local InteractController = Knit.CreateController({ Name = "InteractController" })

local function button(parent: Instance, text: string, pos: UDim2, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(200, 60)
	b.Position = pos
	b.BackgroundColor3 = Color3.fromRGB(250, 200, 90)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 20
	b.TextWrapped = true
	b.Text = text
	b.Parent = parent
	b.Activated:Connect(onClick)
	return b
end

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
	local choose, franchise = Net.client("ChooseCard"), Net.client("Franchise")
	if not gs or not choose or not franchise then
		return -- fail inert: the server picks the default after its timeout
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "KruaChoices"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(440, 120)
	panel.Position = UDim2.new(0.5, -220, 0.62, 0)
	panel.BackgroundTransparency = 1
	panel.Visible = false
	panel.Parent = gui
	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 30)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 22
	title.TextColor3 = Color3.new(1, 1, 1)
	title.TextStrokeTransparency = 0.3
	title.Parent = panel

	local function clear()
		for _, c in panel:GetChildren() do
			if c:IsA("TextButton") then
				c:Destroy()
			end
		end
	end

	local function refresh()
		clear()
		local offer = gs:GetAttribute("CardOffer")
		if type(offer) == "string" and offer ~= "" then
			title.Text = "🃏 เลือกการ์ด 1 ใบ"
			for i, name in string.split(offer, ",") do
				button(
					panel,
					Names[name] or name,
					UDim2.fromOffset((i - 1) * 230 + 5, 40),
					function()
						choose:FireServer(name)
					end
				)
			end
			panel.Visible = true
		elseif gs:GetAttribute("FranchiseOffer") then
			title.Text =
				"รอดครบแล้ว! เปิดสาขาใหม่ไหม?"
			button(
				panel,
				"เปิดสาขาใหม่ (ติดการ์ด 3 ใบ)",
				UDim2.fromOffset(5, 40),
				function()
					franchise:FireServer(true)
				end
			)
			button(panel, "เล่นต่อ", UDim2.fromOffset(235, 40), function()
				franchise:FireServer(false)
			end)
			panel.Visible = true
		else
			panel.Visible = false
		end
	end
	gs:GetAttributeChangedSignal("CardOffer"):Connect(refresh)
	gs:GetAttributeChangedSignal("FranchiseOffer"):Connect(refresh)
	refresh()
end

return InteractController
