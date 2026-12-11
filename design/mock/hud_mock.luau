-- HUD mock for ครัวริมเล built from the owner's Stud UI kit (section 3, UI options). Not game code:
-- run in the Play CLIENT via execute_luau. Needs the kit packed to KitPreview_TEMP/krua1.rbxmx and the PNGs copied there.
-- _G.KruaMock(theme, mode): theme 1 = Stud, 8 = Ocean, 3 = Wood · mode = Morning | DiveBoat | DiveWater | Service
-- _G.KruaMockClear() removes it and shows the old HUD again.
-- Owner 2026-12-09: "ในแต่ละโซนจะค่อยมีที่จำเป็น ... ลองลงน้ำค่อยมี o2" -> each phase/zone shows only what it needs (SHOW).
local RS = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local PREVIEW = "rbxasset://textures/KitPreview_TEMP/"

local kit = RS:FindFirstChild("KruaKit1")
if not kit then
	kit = game:GetObjects(PREVIEW .. "krua1.rbxmx")[1]
	kit.Parent = RS
end
local K = require(kit:WaitForChild("KitUI"))

local TEX =
	{ stud_square = true, rays = true, rays_light = true, sparkle = true, glow = true, ring = true }
local function I(n)
	if string.sub(n, 1, 4) == "pat_" or n == "stud_round" then
		return PREVIEW .. n .. "_r2.png"
	end
	return PREVIEW .. (if TEX[n] then n else "v6_" .. n) .. ".png"
end
local rgb = Color3.fromRGB

-- what each phase / zone shows (this table becomes the real HudController rule)
local SHOW = {
	Morning = {
		title = "เตรียมร้าน",
		time = "1:40",
		stars = true,
		money = true,
		hand = true,
		o2 = false,
		bag = false,
		pills = {
			{ "check_ink", "คืนนี้ขาย 3 จาน" },
			{ "trophy_ink", "เชฟ Lv 1" },
		},
		tiles = {
			{ "ร้านค้า", "basket_ink", "yellow" },
			{ "สมุดสะสม", "chest_ink", "green" },
			{ "การ์ด", "gift_ink", "violet" },
			{ "ตั้งค่า", "gear_ink", "red" },
		},
	},
	DiveBoat = {
		title = "ดำน้ำ",
		time = "2:10",
		stars = false,
		money = false,
		hand = false,
		o2 = false,
		bag = false,
		pills = { { "chest_ink", "คลังเรือ 3/30 กก." } },
		tiles = {
			{ "สมุดสะสม", "chest_ink", "green" },
			{ "ตั้งค่า", "gear_ink", "red" },
		},
	},
	DiveWater = {
		title = "ดำน้ำ",
		time = "1:52",
		stars = false,
		money = false,
		hand = false,
		o2 = true,
		bag = true,
		pills = {
			{ "orb_ink", "แนวปะการัง ลึก 43" },
			{ "chest_ink", "คลังเรือ 3/30 กก." },
		},
		tiles = { { "ตั้งค่า", "gear_ink", "red" } },
	},
	Service = {
		title = "เปิดร้าน",
		time = "3:38",
		stars = true,
		money = true,
		hand = true,
		o2 = false,
		bag = false,
		pills = { { "check_ink", "โควตา 1/3 จาน" } },
		tiles = { { "ตั้งค่า", "gear_ink", "red" } },
	},
}

local function clear()
	local pg = Players.LocalPlayer.PlayerGui
	local g = pg:FindFirstChild("KruaMock")
	if g then
		g:Destroy()
	end
	local old = pg:FindFirstChild("KruaHud")
	if old then
		old.Enabled = true
	end
end

local function build(theme, mode)
	clear()
	local M = SHOW[mode or "Service"]
	local pg = Players.LocalPlayer.PlayerGui
	local old = pg:FindFirstChild("KruaHud")
	if old then
		old.Enabled = false
	end
	local C = {
		red = rgb(255, 30, 60),
		orange = rgb(255, 130, 0),
		yellow = rgb(255, 200, 0),
		green = rgb(50, 215, 10),
		blue = rgb(0, 140, 255),
		cyan = rgb(0, 190, 255),
		violet = rgb(130, 50, 255),
		pink = rgb(255, 30, 120),
	}
	local changes, P = K.style(theme, C)
	C = P
	changes.texture = {
		image = I(changes.texture.pattern),
		tile = changes.texture.tile,
		transparency = changes.texture.transparency,
		rays = I("rays"),
		raysLight = I("rays_light"),
		sparkle = I("sparkle"),
		glow = I("glow"),
		burst = PREVIEW .. "m_burst.png",
	}
	changes.icon = { Money = I("cash") }
	changes.hud.tileTop = 0.3
	local S = K.use("Stud", changes)
	S.color.cyan = S.color.knob or C.cyan -- oxygen bar colour (K.bar kind)
	local barColor = (changes.title and changes.title.barColor) or C.yellow
	local gui = K.screen("KruaMock", 5)

	-- top centre: day + phase plate with the timer, stars under it
	local plate = K.make("Frame", {
		Name = "DayPlate",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 10),
		Size = UDim2.fromScale(0.34, 0.085),
		ZIndex = 5,
		Parent = gui,
	})
	K.make("UIAspectRatioConstraint", { AspectRatio = 6.2, Parent = plate })
	K.block(plate, barColor, S.hud.tileCorner, S.hud.tileStroke or S.panel.stroke)
	local day =
		K.label(plate, "วันที่ 1  " .. M.title, UDim2.fromScale(0.6, 0.62), "title")
	day.AnchorPoint = Vector2.new(0, 0.5)
	day.Position = UDim2.fromScale(0.05, 0.5)
	day.TextXAlignment = Enum.TextXAlignment.Left
	day.ZIndex = 8
	local clock = K.make("Frame", {
		Name = "Clock",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(0.97, 0.5),
		Size = UDim2.fromScale(0.3, 0.72),
		ZIndex = 8,
		Parent = plate,
	})
	K.panel(clock, 999)
	local sw = K.icon(clock, I("stopwatch_ink"), UDim2.fromScale(1.15, 1.15))
	sw.SizeConstraint = Enum.SizeConstraint.RelativeYY
	sw.AnchorPoint = Vector2.new(0.5, 0.5)
	sw.Position = UDim2.fromScale(0.08, 0.5)
	sw.ZIndex = 10
	local ct = K.label(clock, M.time, UDim2.fromScale(0.62, 0.8), "title")
	ct.AnchorPoint = Vector2.new(0, 0.5)
	ct.Position = UDim2.fromScale(0.32, 0.5)
	ct.ZIndex = 10
	if M.stars then
		local stars = K.make("Frame", {
			Name = "Stars",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 10),
			Size = UDim2.fromScale(0.2, 0.065),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = gui,
		})
		K.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 2),
			Parent = stars,
		})
		for i = 1, 5 do
			local s = K.icon(
				stars,
				I(if i <= 2 then "star_ink" else "star_empty_ink"),
				UDim2.fromScale(1, 1)
			)
			s.SizeConstraint = Enum.SizeConstraint.RelativeYY
			s.ZIndex = 6
		end
		local function place()
			stars.Position = UDim2.new(0.5, 0, 0, 14 + plate.AbsoluteSize.Y)
		end
		plate:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
		task.defer(place)
	end

	-- top right pills
	for i, p in M.pills do
		K.pill(gui, "Pill" .. i, { index = i, icon = I(p[1]), text = p[2] })
	end

	-- left tiles (icons are kit placeholders until the food/collection icons are made)
	local tiles = {}
	for i, t in M.tiles do
		table.insert(
			tiles,
			(K.tile(gui, t[1], { slot = i, icon = I(t[2]), caption = t[1], color = C[t[3]] }))
		)
	end

	if M.money then
		local setMoney = K.money(gui, { short = false, icon = I("cash"), prefix = "฿" })
		setMoney(1250)
	end

	-- bottom centre dock: oxygen + bag bars (in the water) and the hand slots (on land); hidden rows collapse
	local dock = K.make("Frame", {
		Name = "Dock",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -12),
		Size = UDim2.fromScale(0.36, 0.2),
		BackgroundTransparency = 1,
		ZIndex = 5,
		Parent = gui,
	})
	K.make("UIAspectRatioConstraint", { AspectRatio = 3.4, Parent = dock })
	K.make("UIListLayout", {
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0.05, 0),
		Parent = dock,
	})
	local function barRow(name, order, icon, kind, f, text)
		local row = K.make("Frame", {
			Name = name,
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0.2),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = dock,
		})
		local ic = K.icon(row, I(icon), UDim2.fromScale(1.35, 1.35))
		ic.SizeConstraint = Enum.SizeConstraint.RelativeYY
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.Position = UDim2.fromScale(0, 0.5)
		ic.ZIndex = 15
		local setBar = K.bar(row, UDim2.new(0.86, 0, 1, 0), kind)
		local bar = row:FindFirstChild("Bar")
		bar.AnchorPoint = Vector2.new(1, 0.5)
		bar.Position = UDim2.fromScale(1, 0.5)
		setBar(f, text)
	end
	if M.o2 then
		barRow("Oxygen", 1, "orb_ink", "cyan", 0.72, "ออกซิเจน 72%")
	end
	if M.bag then
		barRow("Bag", 2, "basket_ink", "money", 0.3, "กระเป๋า 3/10 กก.")
	end
	if M.hand then
		local slots = K.make("Frame", {
			Name = "Hand",
			LayoutOrder = 3,
			Size = UDim2.fromScale(1, 0.48),
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = dock,
		})
		K.make("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 8),
			Parent = slots,
		})
		local hold = if mode == "Service"
			then { { "กุ้งเผา", C.orange }, { "", nil }, { "", nil }, { "", nil } }
			else {
				{ "กุ้ง", C.red },
				{ "เกลือ", C.blue },
				{ "", nil },
				{ "", nil },
			}
		for _, h in hold do
			local c = K.make("Frame", {
				Size = UDim2.fromScale(1, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				ZIndex = 6,
				Parent = slots,
			})
			if h[2] then
				K.block(c, h[2], S.hud.tileCorner, S.hud.tileStroke or S.panel.stroke)
				local l = K.label(c, h[1], UDim2.fromScale(0.9, 0.36), "head")
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.Position = UDim2.fromScale(0.5, 0.5)
				l.ZIndex = 9
			else
				K.panel(c, S.hud.tileCorner)
			end
		end
	end
	K.popIn(tiles, 0.04)
	return "built theme " .. theme .. " " .. tostring(mode)
end

_G.KruaMock = build
_G.KruaMockClear = clear
return true
