--!strict
-- BillLook - the lobby bill and the settings bill (user 2026-12-18, version 1 of
-- design/refs/ui/lobby/67-lobby-truck-123-r2.jpg): the day's receipt paper on its spike (Config/ReceiptLook) at the
-- left of the screen. Pixels are on ReceiptLook's 1280x720 stage. Images are files under Icons.Base without ".png".

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

return {
	LobbyX = 175, -- the spike's x on the stage: hard left as in 72 panel 1, the window stays in view
	SettingsX = 250,
	LobbyOrder = -15, -- ScreenGui DisplayOrder: under the receipt (-14), the settings bill on top
	SettingsOrder = -13,
	LobbyDim = 1, -- no dim in the lobby (the truck and the sea stay bright)
	SettingsDim = 0.45,
	Gear = Vector2.new(48, 48),
	GearInset = 28, -- from the paper's top-right corner
	Avatar = 60, -- round headshot or empty seat
	Badge = 26, -- the crown and the ready tick on an avatar
	Pick = Vector2.new(56, 56), -- minus / plus (big enough to tap)
	Person = 44,
	Off = 0.6, -- ImageTransparency of buttons that do nothing for this player
	Row = 56, -- settings: icon size, and the height every control is tapped in
	Slider = { Width = 150, Line = 4, Knob = 30, KnobStroke = 3 },
	Toggle = Vector2.new(78, 44),
	Bars = { Width = 22, Heights = { 18, 30, 44 }, Gap = 12, Stroke = 3 },
	Ink = rgb(52, 40, 30), -- the pencil line, the knob's ring, the graphics bars
	Images = {
		Gear = "lobby_Gear",
		Mouse = "lobby_Mouse",
		CameraBob = "lobby_CameraBob",
		Music = "lobby_Music",
		Sfx = "lobby_Sfx",
		Graphics = "lobby_Graphics",
		Seat = "lobby_Seat",
		Person = "lobby_Person",
		Minus = "lobby_Minus",
		Plus = "lobby_Plus",
		Crown = "lobby_Crown",
		Cross = "lobby_Cross",
		Tick = "rcpt_BtnDone", -- the green tick, big (go / ready / close) and small (ready mark, camera bob on)
	},
}
