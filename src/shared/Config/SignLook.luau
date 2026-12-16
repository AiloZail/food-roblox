--!strict
-- The sign in front of the shop that the players paint themselves, anything they like (user 2026-12-16). Free drawing other
-- players see = the game is for 16 and over on Roblox, and the content questionnaire has to say so before publishing.

local C = Color3.fromRGB

return {
	Pixels = { 768, 288 }, -- the picture, 8 : 3 as the board
	Board = { 16, 6 }, -- studs
	Thick = 0.4,
	Edge = 0.6, -- the frame
	Style = "Hang", -- Stand | Hang | Roof: waiting for the user's pick
	Places = { -- the board's middle; Box: the paint box on the sand whose click starts the drawing
		Stand = { At = { -46, 5, 37.5 }, Box = { -56.5, 0, 38 } },
		Hang = { At = { -82.5, 14.6, 37.6 }, Box = { -71, 0, 38.5 } },
		Roof = { At = { -82.5, 22.4, 33.5 }, Box = { -71, 0, 38.5 } },
	} :: { [string]: { At: { number }, Box: { number } } },
	Bare = C(246, 236, 214),
	Sponge = { C(250, 206, 72), C(86, 160, 92) }, -- the eraser on the shelf
	Paints = {
		C(46, 36, 32),
		C(255, 255, 255),
		C(222, 52, 48),
		C(242, 130, 38),
		C(250, 206, 56),
		C(104, 184, 70),
		C(28, 122, 78),
		C(72, 190, 220),
		C(36, 92, 186),
		C(130, 78, 176),
		C(242, 132, 170),
		C(140, 88, 52),
	},
	Brushes = { 3, 7, 14, 28 }, -- pixels to each side of the middle
	Reach = 30, -- studs from the board or its paint box a painter may stand
	SendEvery = 0.08, -- seconds
	MaxPoints = 64, -- in one packet
	PointsPerSecond = 400, -- a painter may send
	MinStep = 2, -- pixels the mouse moves before a new point
	Fov = 45,
	Margin = 1.12, -- room round the board and the paint shelf in the close-up
	Shelf = { -- under the board while painting
		Drop = 1.3, -- from the board's lower edge to the pots' feet
		Pot = { 0.8, 0.75 }, -- width, height
		Gap = 0.93,
		Lift = 0.35, -- the one in use stands higher
		BrushScale = 0.018, -- studs per brush pixel, for the size dots
		BrushGap = 1.05,
	},
	Lamp = { Range = 14, Brightness = 1.2 },
}
