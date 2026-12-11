--!strict
-- Pictures that replace every word in the game (GDD 4: no text, numbers only). Screen look B: nothing floats on
-- the screen but the aim dot; the thing you look at glows, and facts sit on small paper tags stuck to things,
-- sized in studs so they shrink with distance like real objects.
-- Images come from design/mock/make_icons.py: act_<Action>.png, item_<Key>.png.
-- shortcut: Base is a local Studio path (owner: preview locally first), upload and swap Base for asset ids before publish.

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

return {
	Base = "rbxasset://textures/KruaIcons/",
	Tag = {
		Studs = Vector2.new(1.8, 1.35), -- a paper tag in the world
		Pixels = Vector2.new(84, 63), -- a toast with no thing to sit on, top edge of the screen
		FrontStuds = 1, -- a board tag is pulled this far toward the camera so the board does not hide it
		MaxDistance = 40,
		ToastSeconds = 2.5,
		ToastY = 0.07, -- of screen height, tag centre
		PressedSeconds = 1, -- a toast this soon after a press sits on the thing pressed
		Paper = rgb(246, 236, 212),
		Ink = rgb(60, 45, 35),
		InkThickness = 2,
		Corner = 6,
		ItemSize = 0.8, -- of tag height
		BadgeSize = 0.45,
		NumberSize = 0.4,
		HoleSize = 0.12,
		BarHeight = 0.1,
		PunchScale = 1.15,
		PunchSeconds = 0.12,
	},
	Glow = {
		Color = rgb(255, 255, 255),
		Fill = 0.88, -- transparency
		Outline = 0.1,
		No = rgb(235, 70, 60), -- a refused press flashes the thing red
	},
}
