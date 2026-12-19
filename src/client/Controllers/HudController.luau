--!strict
-- HudController - display only. Reads ReplicatedStorage.GameState attributes and
-- the local player's attributes; never decides anything.
-- Placeholder look for section 2; section 3 restyles it. The text panels are off (Icons.TextPanels).

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local Icons = require(ReplicatedStorage.Shared.Config.Icons)
local Toast = require(ReplicatedStorage.Shared.Core.Toast)
local Card = require(script.Parent.Parent.Ui.Card)
local Receipt = require(script.Parent.Parent.Ui.Receipt)
local Net = require(ReplicatedStorage.Shared.Net)
local OxygenGauge = require(script.Parent.Parent.Ui.OxygenGauge)
local HudCorner = require(script.Parent.Parent.Ui.HudCorner)
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local HudController = Knit.CreateController({ Name = "HudController" })

local function label(
	parent: Instance,
	name: string,
	pos: UDim2,
	size: UDim2,
	align: Enum.TextXAlignment?
): TextLabel
	local t = Instance.new("TextLabel")
	t.Name = name
	t.Position = pos
	t.Size = size
	t.BackgroundColor3 = Color3.fromRGB(20, 30, 40)
	t.BackgroundTransparency = 0.35
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Font = Enum.Font.GothamBold
	t.TextSize = 18
	t.TextWrapped = true
	t.TextXAlignment = align or Enum.TextXAlignment.Left
	t.TextYAlignment = Enum.TextYAlignment.Top
	t.Text = ""
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 6)
	pad.Parent = t
	t.Parent = parent
	return t
end

function HudController:KnitStart()
	local player = Players.LocalPlayer
	local gs = ReplicatedStorage:WaitForChild("GameState", 20) :: Folder?
	if not gs then
		warn("[Hud] no GameState")
		return
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "KruaHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = player:WaitForChild("PlayerGui")
	self.Gui = gui

	local top = label(gui, "Top", UDim2.fromOffset(10, 10), UDim2.fromOffset(330, 150))
	local held = label(
		gui,
		"Held",
		UDim2.new(0.5, -200, 1, -150),
		UDim2.fromOffset(400, 34),
		Enum.TextXAlignment.Center
	)
	local oxy = label(
		gui,
		"Oxygen",
		UDim2.new(0.5, -200, 1, -110),
		UDim2.fromOffset(400, 56),
		Enum.TextXAlignment.Center
	)
	local forecast = label(gui, "Forecast", UDim2.new(1, -310, 0, 10), UDim2.fromOffset(300, 200))
	local summary = label(
		gui,
		"Summary",
		UDim2.new(0.5, -220, 0.2, 0),
		UDim2.fromOffset(440, 230),
		Enum.TextXAlignment.Center
	)
	summary.TextSize = 22
	local textOn = Icons.TextPanels
	if not textOn then
		for _, t in { top, held, oxy, forecast, summary } do
			t.Visible = false
		end
	end
	-- toast (GDD 4, look B): a paper tag on the thing just pressed (PromptController), else a small tag at the
	-- top edge; "Act:Item:Num" from Core.Toast
	local T = Icons.Tag
	local prompts = Knit.GetController("PromptController")
	local toastFrame = Instance.new("Frame")
	toastFrame.Name = "Toast"
	toastFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	toastFrame.Position = UDim2.fromScale(0.5, T.ToastY)
	toastFrame.Size = UDim2.fromOffset(T.Pixels.X, T.Pixels.Y)
	toastFrame.BackgroundTransparency = 1
	toastFrame.Visible = false
	toastFrame.Parent = gui
	local toastCard = Card.new(toastFrame)
	toastCard.root.Active = false

	-- the day's bill (prompt 59): the server's facts
	local done = Net.client("ReceiptDone")
	local function receipt()
		local json = gs:GetAttribute("Receipt")
		local ok, f = pcall(HttpService.JSONDecode, HttpService, json or "")
		if not (ok and type(f) == "table") then
			Receipt.close()
			return
		end
		Receipt.show(f, function()
			if done then
				done:FireServer()
			end
		end)
	end
	gs:GetAttributeChangedSignal("Receipt"):Connect(receipt)
	receipt()

	local edgeGui = Instance.new("ScreenGui")
	edgeGui.Name = "KruaAirEdge"
	edgeGui.ResetOnSpawn = false
	edgeGui.IgnoreGuiInset = true
	edgeGui.Parent = gui.Parent
	local gauge = OxygenGauge.new(gui, edgeGui)

	-- money, time and day, top-left (prompt 69 look 2); the clock ring needs the phase's full length
	local corner = HudCorner.new(gui)
	local phaseSeconds = 0
	local function phaseLength()
		local endsAt = gs:GetAttribute("PhaseEndsAt") or 0
		phaseSeconds = math.max(0, endsAt - workspace:GetServerTimeNow())
	end
	gs:GetAttributeChangedSignal("PhaseEndsAt"):Connect(phaseLength)
	phaseLength()
	-- shortcut: reads TicketController's rope (the tiled ImageLabel in KruaTickets) to hang the sign at its end;
	-- move to a TicketController:RopeEnd() if that gui changes
	local function ropeEnd(): number?
		local tickets = player.PlayerGui:FindFirstChild("KruaTickets") :: ScreenGui?
		if not (tickets and tickets.Enabled) then
			return nil
		end
		for _, c in tickets:GetChildren() do
			if c:IsA("ImageLabel") and c.ScaleType == Enum.ScaleType.Tile and c.Visible then
				return c.AbsolutePosition.X + c.AbsoluteSize.X
			end
		end
		return nil
	end

	local toastUntil = 0
	local function showToast(text: any)
		if type(text) == "string" and text ~= "" then
			local a, i, n = Toast.parse(text)
			if prompts:Flash(a, i, n) then
				return
			end
			toastCard.set(a, i, n)
			toastCard.punch()
			toastUntil = os.clock() + T.ToastSeconds
		end
	end
	player:GetAttributeChangedSignal("Toast"):Connect(function()
		showToast(player:GetAttribute("Toast"))
	end)
	gs:GetAttributeChangedSignal("Toast"):Connect(function()
		showToast(gs:GetAttribute("Toast"))
	end)

	RunService.RenderStepped:Connect(function()
		toastFrame.Visible = os.clock() < toastUntil
		local inWater = player:GetAttribute("Zone")
		gauge.update(
			type(inWater) == "string" and inWater ~= "",
			player:GetAttribute("Oxygen") or 0,
			player:GetAttribute("OxygenMax") or 0,
			player:GetAttribute("OxygenWarn") or 0
		)
		local endsAt = gs:GetAttribute("PhaseEndsAt") or 0
		local left = if endsAt > 0
			then math.max(0, math.ceil(endsAt - workspace:GetServerTimeNow()))
			else nil
		corner.update({
			phase = gs:GetAttribute("Phase") or "",
			money = gs:GetAttribute("Money") or 0,
			secondsLeft = left,
			fraction = if left and phaseSeconds > 0 then left / phaseSeconds else 0,
			day = gs:GetAttribute("Day") or 1,
			days = GameConfig.Run.DaysPerRun,
			ropeEnd = ropeEnd(),
		})
		if not textOn then
			return
		end
		local phase = gs:GetAttribute("Phase") or "Morning"
		local lines = {
			`วันที่ {gs:GetAttribute("Day") or 1}  {Names[phase] or phase}{if left
				then `  เหลือ {left} วิ`
				else ""}`,
			`฿ {gs:GetAttribute("Money") or 0}   ร้าน Lv {gs:GetAttribute("ShopLevel") or 1}`,
			`เสิร์ฟ {gs:GetAttribute("Served") or 0} จาน · เดินออก {gs:GetAttribute(
				"Walkouts"
			) or 0}`,
			`สมุด {player:GetAttribute("BookCount") or 0}`,
		}
		if phase == "Morning" then
			table.insert(
				lines,
				`พร้อม {gs:GetAttribute("ReadyCount") or 0}/{gs:GetAttribute(
					"PlayerCount"
				) or 1}`
			)
		end
		local cards = gs:GetAttribute("Cards")
		if type(cards) == "string" and cards ~= "" then
			table.insert(lines, `การ์ด: {cards}`)
		end
		top.Text = table.concat(lines, "\n")

		local holding = player:GetAttribute("Holding")
		held.Visible = type(holding) == "string" and holding ~= ""
		held.Text = holding or ""

		local zone = player:GetAttribute("Zone")
		local ox, oxMax =
			player:GetAttribute("Oxygen") or 0, player:GetAttribute("OxygenMax") or 100
		oxy.Visible = phase == "Dive" or (type(zone) == "string" and zone ~= "")
		local warn = player:GetAttribute("OxygenWarn") or 0
		oxy.BackgroundColor3 = if warn >= 2
			then Color3.fromRGB(200, 30, 30)
			elseif warn == 1 then Color3.fromRGB(200, 140, 30)
			else Color3.fromRGB(20, 60, 110)
		local bag = player:GetAttribute("Bag") or ""
		oxy.Text =
			`ออกซิเจน {ox}/{oxMax}  ลึก {player:GetAttribute("Depth") or 0} ({zone or ""})\nกระเป๋า {player:GetAttribute(
				"BagKg"
			) or 0}/{player:GetAttribute("BagCap") or 10} กก. {bag}`

		forecast.Visible = phase == "Morning"
		forecast.Text = gs:GetAttribute("Forecast") or ""

		local s = gs:GetAttribute("Summary")
		summary.Visible = phase == "Close" and type(s) == "string" and s ~= ""
		summary.Text = s or ""
	end)
end

return HudController
