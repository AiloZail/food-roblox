--!strict
-- DevLabController - Studio only: a small panel with one button per lab in the Workspace (a model whose name starts
-- with "Lab"), which warps the character there, and one back to where it stood before. Walking locks the mouse, so
-- each has a number key too: 1-9 the labs in name order, 0 back. K turns the real kitchen into the lab for every dish (KitchenService:_lab), P puts food in the fridge, C clears the board and the hands (KitchenService). A tool for us that never
-- runs in a published game, so the buttons carry the labs' names (the no-text rule is for players).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)

local DevLabController = Knit.CreateController({ Name = "DevLabController" })

local function root(): BasePart?
	local c = Players.LocalPlayer.Character
	return if c then c:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

-- standing on whatever is under the lab's middle (lab parts often have CanQuery off: then its lowest point)
local function spotOf(lab: Model): CFrame
	local cf, size = lab:GetBoundingBox()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { lab }
	local hit = workspace:Raycast(
		cf.Position + Vector3.yAxis * (size.Y / 2 + 5),
		-Vector3.yAxis * (size.Y + 10),
		params
	)
	local floor = if hit then hit.Position else cf.Position - Vector3.yAxis * size.Y / 2
	return CFrame.new(floor + Vector3.yAxis * 4)
end

function DevLabController:KnitStart()
	if not RunService:IsStudio() then
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "DevLabs"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 100
	local list = Instance.new("Frame")
	list.AnchorPoint = Vector2.new(0, 1)
	list.Position = UDim2.new(0, 8, 1, -8)
	list.Size = UDim2.fromOffset(150, 0)
	list.AutomaticSize = Enum.AutomaticSize.Y
	list.BackgroundTransparency = 1
	list.Parent = gui
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.Name
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Parent = list

	local home: CFrame? = nil -- where the character stood before the first warp
	local keys: { [Enum.KeyCode]: () -> () } = {}
	local digits = { "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine" }
	local function button(name: string, text: string, go: () -> ())
		local b = Instance.new("TextButton")
		b.Name = name
		b.Size = UDim2.new(1, 0, 0, 26)
		b.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
		b.BackgroundTransparency = 0.25
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 14
		b.Text = text
		b.Parent = list
		b.Activated:Connect(go)
	end
	local function refresh()
		for _, b in list:GetChildren() do
			if b:IsA("TextButton") then
				b:Destroy()
			end
		end
		table.clear(keys)
		local function back()
			local r = root()
			if r and home then
				r.CFrame, home = home, nil
			end
		end
		button("~Back", "0  < Shop", back)
		keys[Enum.KeyCode.Zero] = back
		local function dev(action: string): () -> ()
			return function()
				task.spawn(function()
					local r = Net.client("Dev")
					if r then
						r:FireServer(action)
					end
				end)
			end
		end
		button("!Lab", "K  Kitchen lab", dev("Lab")) -- first in the list
		keys[Enum.KeyCode.K] = dev("Lab")
		button("~Stock", "P  + Food", dev("Stock"))
		keys[Enum.KeyCode.P] = dev("Stock")
		button("~~Clear", "C  Clear board", dev("Clear"))
		keys[Enum.KeyCode.C] = dev("Clear")
		local labs = {}
		for _, lab in workspace:GetChildren() do
			if lab:IsA("Model") and string.sub(lab.Name, 1, 3) == "Lab" then
				table.insert(labs, lab)
			end
		end
		table.sort(labs, function(a, b)
			return a.Name < b.Name
		end)
		for i, lab in labs do
			local function go()
				local r = root()
				if r then
					home = home or r.CFrame
					r.AssemblyLinearVelocity = Vector3.zero
					r.CFrame = spotOf(lab)
				end
			end
			local digit = digits[i]
			button(string.format("%02d", i), (if digit then i .. "  " else "") .. lab.Name, go)
			if digit then
				keys[(Enum.KeyCode :: any)[digit]] = go
			end
		end
	end
	UserInputService.InputBegan:Connect(function(io: InputObject, processed: boolean)
		local go = keys[io.KeyCode]
		if go and not processed then
			go()
		end
	end)
	local function maybe(c: Instance)
		if string.sub(c.Name, 1, 3) == "Lab" then
			refresh()
		end
	end
	workspace.ChildAdded:Connect(maybe)
	workspace.ChildRemoved:Connect(maybe)
	refresh()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

return DevLabController
