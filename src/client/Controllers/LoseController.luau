--!strict
-- LoseController - plays Ui/LoseScene when the server says the run is lost (GameState.Lost = "Angry" | "Money") until it
-- takes the word back, which is when every player pressed play again. Display only.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local LoseScene = require(script.Parent.Parent.Ui.LoseScene)

local LoseController = Knit.CreateController({ Name = "LoseController" })

local STEP = "LoseScene"
-- these stay: our own picture, and the dot that shows where the mouse is
local KEEP = { LoseScene = true, CamVignette = true }

function LoseController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	local again = Net.client("PlayAgain")
	if not gs or not again then
		return -- fail inert: the server goes on by itself after LoseSeconds
	end
	local player = Players.LocalPlayer
	local light = Knit.GetController("LightController")
	local stop: (() -> ())? = nil

	local function play(cause: string)
		local cam = workspace.CurrentCamera
		local fov = cam.FieldOfView
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local hidden: { ScreenGui } = {}
		local edges: { GuiObject } = {} -- the walking camera's dark corners
		for _, g in player:WaitForChild("PlayerGui"):GetChildren() do
			if g:IsA("ScreenGui") and g.Enabled and not KEEP[g.Name] then
				g.Enabled = false
				table.insert(hidden, g)
			end
		end
		local vignette = player.PlayerGui:FindFirstChild("CamVignette")
		for _, f in if vignette then vignette:GetChildren() else {} do
			if f:IsA("GuiObject") and f:FindFirstChildOfClass("UIGradient") then
				f.Visible = false
				table.insert(edges, f)
			end
		end
		if root and root:IsA("BasePart") then
			root.Anchored = true -- the keys must not walk the body about meanwhile
		end
		GuiService.TouchControlsEnabled = false
		local ok, scene: any = pcall(LoseScene.build, cause, gs:GetAttribute("Day") or 1)

		stop = function()
			stop = nil
			pcall(RunService.UnbindFromRenderStep, RunService, STEP)
			if ok then
				scene.destroy()
			end
			for _, g in hidden do
				g.Enabled = true
			end
			for _, f in edges do
				f.Visible = true
			end
			if root and root:IsA("BasePart") then
				root.Anchored = false
			end
			GuiService.TouchControlsEnabled = true
			ProximityPromptService.Enabled = true
			for _, p in Players:GetPlayers() do -- CameraController hides our own head again on its next frame
				for _, d in if p.Character then p.Character:GetDescendants() else {} do
					if d:IsA("BasePart") or d:IsA("Decal") then
						(d :: any).LocalTransparencyModifier = 0
					end
				end
			end
			cam.CameraType = Enum.CameraType.Custom
			cam.FieldOfView = fov
			if light.Restore then
				light.Restore()
			end
		end

		if not ok then
			warn(`[Lose] no scene: {scene}`)
			again:FireServer()
			return
		end
		local T = LoseScene.T
		local start = os.clock()
		scene.Skip.Activated:Connect(function()
			start = math.min(start, os.clock() - T.Ruin) -- to what is left: why, and which day
		end)
		scene.Button.Activated:Connect(function()
			scene.Pressed = true
			again:FireServer()
		end)
		RunService:BindToRenderStep(STEP, Enum.RenderPriority.Last.Value + 1, function()
			ProximityPromptService.Enabled = false -- the cooking close-ups turn it back on when they end
			local fine, err = pcall(scene.set, os.clock() - start)
			if not fine then
				warn(`[Lose] {err}`)
				again:FireServer()
				if stop then
					stop()
				end
			end
		end)
	end

	local function refresh()
		if stop then
			stop()
		end
		local cause = gs:GetAttribute("Lost")
		if type(cause) == "string" then
			play(cause)
		end
	end
	gs:GetAttributeChangedSignal("Lost"):Connect(refresh)
	refresh()
end

return LoseController
