--!strict
-- How the shop looks (Lib/Shop): the long Thai timber pavilion of design/prompts/49 B. Studs on the roof and the floor only,
-- the rest smooth (user 2026-12-16 "2 ผสม"). Where it stands is Config/Layout Shop.Build. Sizes in studs, heights world y.

local C = Color3.fromRGB

return {
	-- a later board whose face lies level with an earlier one's, facing the same way, is pushed this far out (z-fighting)
	FacePush = 0.02,
	Plank = 2, -- wall and floor boards, so no stud is cut
	Wall = 0.5,
	Lining = 0.15, -- the kitchen walls inside
	DeckThick = 1,
	StepRise = 0.675,
	StepRun = 1.2,
	Rail = 2.9, -- height above the deck
	RailStep = 2, -- between the balusters
	Beam = 14.4, -- underside of the beams on the posts
	Ceiling = 14.6, -- of the kitchen

	Roof = {
		Slope = 20, -- degrees
		Eave = 15.8, -- of the lower tier, over the storeroom behind the kitchen
		Over = 4, -- past the deck
		Tile = { W = 8, Run = 2, Thick = 0.5, Lap = 0.2, Tilt = 4 }, -- Tilt: degrees each row lies flatter, so its edge shows
		Rows = 9, -- rows of the lower tier, all round
		UpperIn = 15, -- where the upper tier starts, in from the lower eave
		UpperUp = 1.8, -- over the lower tier there
		UpperWall = 2.5, -- its walls stand this far inside its eave
		GableIn = 14, -- its ends, in from the lower eave
	},

	-- the wooden ceiling under the roof: board width, how far in from the eave, light teak so the room is not dark
	Soffit = {
		Board = 4,
		In = 0.5,
		Colors = { C(204, 170, 134), C(190, 155, 120), C(214, 182, 148) },
	},

	Lamp = { -- woven rattan: {width, height} of each ring from the top
		Y = 13.4, -- its bulb clears the card over the middle of a table (CustomerLook.TableLabelHeight)
		KitchenY = 12.4,
		Rings = { { 1.2, 0.4 }, { 2, 0.5 }, { 2.6, 0.6 }, { 2.3, 0.4 } },
		Bulb = 1,
	},
	Blind = { Roll = 0.8, Drop = 1.6, Inset = 1.2 }, -- rolled bamboo under the eaves
	Slats = 4, -- of a kitchen window
	PotScale = 1.6,

	Tiles = { C(184, 92, 62), C(172, 82, 54), C(196, 102, 70) },
	Cap = C(140, 62, 42), -- ridges and hips
	Planks = { C(150, 98, 60), C(140, 89, 53), C(160, 107, 67) },
	Floor = { C(186, 130, 82), C(175, 120, 74), C(195, 139, 90) },
	Post = C(112, 70, 42),
	Trim = C(92, 56, 34),
	Cream = C(240, 226, 198),
	Counter = C(206, 154, 100),
	Stone = C(196, 188, 174),
	Rattan = { C(222, 170, 104), C(204, 148, 84) },
	Bamboo = C(214, 180, 122),
	Glow = C(255, 224, 160),
}
