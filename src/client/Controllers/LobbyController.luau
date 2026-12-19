--!strict
-- LobbyController - the start lobby as a bill on the spike (user 2026-12-18, version 1 of
-- design/refs/ui/lobby/67-lobby-truck-123-r2.jpg, Config/BillLook). Up while GameState.Phase == "Lobby".
-- One row per seat (headshot with crown / ready tick, or an empty seat), the seat picker (host only), the green tick:
-- host = go (dimmed until Core/Lobby.canStart), others = ready on / off. The gear opens Ui/SettingsBill.
-- State from LobbyService's GameState attributes LobbySeats, LobbyHost, LobbyReady; sends Net "Lobby".

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local BL = require(ReplicatedStorage.Shared.Config.BillLook)
local K = require(ReplicatedStorage.Shared.Config.ReceiptLook)
local LC = require(ReplicatedStorage.Shared.Config.Lobby)
local Lobby = require(ReplicatedStorage.Shared.Core.Lobby)
local Net = require(ReplicatedStorage.Shared.Net)
local Bill = require(script.Parent.Parent.Ui.Bill)
local SettingsBill = require(script.Parent.Parent.Ui.SettingsBill)

local LobbyController = Knit.CreateController({ Name = "LobbyController" })

local me = Players.LocalPlayer
local thumbs: { [number]: string } = {}

function LobbyController:KnitStart()
	local gs = ReplicatedStorage:WaitForChild("GameState")
	local remote = Net.client("Lobby")
	local function send(msg: { [string]: any })
		if remote then
			remote:FireServer(msg)
		end
	end

	local sg: ScreenGui? = nil
	local paper: Frame

	local function state()
		local host = gs:GetAttribute("LobbyHost") or 0
		local seats = gs:GetAttribute("LobbySeats") or 1
		local ok, list =
			pcall(HttpService.JSONDecode, HttpService, gs:GetAttribute("LobbyReady") or "[]")
		local ready: { [number]: boolean } = {}
		for _, u in if ok and type(list) == "table" then list else {} do
			ready[u] = true
		end
		-- host first, then the rest in the order Roblox lists them (close to join order)
		local order: { number } = {}
		for _, p in Players:GetPlayers() do
			if p.UserId == host then
				table.insert(order, 1, p.UserId)
			else
				table.insert(order, p.UserId)
			end
		end
		return host, seats, ready, order
	end

	local function avatar(parent: Instance, userId: number): ImageLabel
		local face = Bill.image(parent, BL.Images.Seat, Vector2.new(BL.Avatar, BL.Avatar))
		face.Image = thumbs[userId] or Bill.url(BL.Images.Person)
		face.BackgroundColor3 = K.PaperEdge
		face.BackgroundTransparency = 0
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0.5, 0)
		c.Parent = face
		if not thumbs[userId] then
			task.spawn(function()
				local ok, url = pcall(
					Players.GetUserThumbnailAsync,
					Players,
					userId,
					Enum.ThumbnailType.HeadShot,
					Enum.ThumbnailSize.Size100x100
				)
				if ok then
					thumbs[userId] = url
					face.Image = url
				end
			end)
		end
		return face
	end

	local function badge(face: ImageLabel, name: string, corner: Vector2)
		local b = Bill.image(face, name, Vector2.new(BL.Badge, BL.Badge))
		b.AnchorPoint = Vector2.one / 2
		b.Position = UDim2.fromScale(corner.X, corner.Y)
		b.ZIndex = 3
	end

	local function refresh()
		if not sg then
			return
		end
		local host, seats, ready, order = state()
		local isHost = me.UserId == host
		for _, c in paper:GetChildren() do
			if c:IsA("GuiObject") then
				c:Destroy()
			end
		end
		-- top to bottom as in the picked pictures (71 / 72 panel 1): gear, dashes, one row per seat, dashes,
		-- the seat picker, the big tick, all inside the paper
		Bill.button(Bill.row(paper, 0), BL.Images.Gear, BL.Gear, nil, SettingsBill.open)
		Bill.dashes(paper, 1)
		for i = 1, seats do
			local r = Bill.row(paper, i + 1)
			local u = order[i]
			if u then
				local face = avatar(r, u)
				if u == host then
					badge(face, BL.Images.Crown, Vector2.new(0.1, 0.1))
				elseif ready[u] then
					badge(face, BL.Images.Tick, Vector2.new(0.9, 0.9))
				end
			else
				Bill.image(r, BL.Images.Seat, Vector2.new(BL.Avatar, BL.Avatar))
			end
		end
		Bill.dashes(paper, seats + 2)
		local r = Bill.row(paper, seats + 3)
		for _, part in
			{ { BL.Images.Minus, -1 }, { BL.Images.Person, 0 }, { BL.Images.Plus, 1 } } :: { { any } }
		do
			if part[2] == 0 then
				Bill.image(r, part[1], Vector2.new(BL.Person, BL.Person)).LayoutOrder = 2
				local n = Bill.text(r, tostring(seats))
				n.LayoutOrder = 3
				continue
			end
			local want = seats + part[2]
			local b = Bill.button(r, part[1], BL.Pick, nil, function()
				send({ seats = want })
			end)
			b.LayoutOrder = if part[2] < 0 then 1 else 4
			local can = isHost and Lobby.seats(want, #order, LC.MinSeats, LC.MaxSeats) == want
			b.Active = can
			b.ImageTransparency = if can then 0 else BL.Off
		end
		-- the big tick: go for the host (dim until it can start), ready on / off (cross while ready) for everyone else
		local go = Bill.button(Bill.row(paper, seats + 4), BL.Images.Tick, K.Button, nil, function()
			local h, n, rd, o = state()
			if me.UserId == h then
				if Lobby.canStart(n, o, rd, h) then
					send({ go = true })
				end
			else
				send({ ready = not rd[me.UserId] })
			end
		end)
		if isHost then
			go.Image = Bill.url(BL.Images.Tick)
			go.ImageTransparency = if Lobby.canStart(seats, order, ready, host) then 0 else BL.Off
		else
			go.Image = Bill.url(if ready[me.UserId] then BL.Images.Cross else BL.Images.Tick)
			go.ImageTransparency = 0
		end
	end

	local function show()
		if sg then
			return refresh()
		end
		local s, _, p = Bill.stage("LobbyBill", BL.LobbyOrder, BL.LobbyX, BL.LobbyDim)
		sg, paper = s, p
		refresh()
	end

	local function hide()
		if sg then
			sg:Destroy()
			sg = nil
		end
	end

	local function sync()
		if gs:GetAttribute("Phase") == "Lobby" then
			show()
		else
			hide()
		end
	end
	for _, a in { "Phase", "LobbySeats", "LobbyHost", "LobbyReady" } do
		gs:GetAttributeChangedSignal(a):Connect(sync)
	end
	Players.PlayerAdded:Connect(sync)
	Players.PlayerRemoving:Connect(function()
		task.defer(sync) -- after the player has left the list
	end)
	sync()
end

return LobbyController
