--!strict
-- Light by time of day (LightController blends between these on every client when GameState.Phase changes).
-- User 2026-12-13 "อย่าลืมเรื่องไฟมันสว่างไปนะ" / "เรื่องไฟสว่าง" → A/B/C in the real game
-- (design/refs/night-light/night-light-ABC-ingame.jpg) → picked **B "แสงใต้โคม"**: one deep-blue night sky
-- like the approved shop ref (design/refs/shop/I-shop5-night.jpeg), warm pools under each lantern, darker between.
-- Lesson from round 1: the light inside the shop comes from the 17 lanterns (Layout.Shop.Lamp) overlapping in a
-- small room, not from the sky; a long lamp range with a low bloom threshold blew the room out.
-- Colours are {r, g, b} 0-255; Bloom is {intensity, threshold}; Lamp multiplies Layout.Shop.Lamp.Brightness;
-- LampRange in studs (left out = Layout.Shop.Lamp.Range).

return {
	BlendSeconds = 6, -- day to night (and back) fades over this long; the clock always runs forward
	NightPhases = { Service = true, Close = true }, -- the shop opens in the evening; everything else is day
	-- user 2026-12-15 "แสงแบบนี้มันปวดตาไป": the lanterns at full power by day washed the white kitchen out yellow. By day
	-- the room is lit by soft white ambient and the lanterns only tint it
	Day = {
		ClockTime = 14.5,
		Brightness = 2.5,
		Ambient = { 156, 158, 164 },
		OutdoorAmbient = { 100, 102, 106 },
		Exposure = 0,
		Bloom = { 0.4, 2 },
		Bulb = { 128, 116, 98 }, -- of the neon bulb: unlit by day (user 2026-12-16 "ไฟตอนนี้เหมือนมันปวดตาและมืดไป")
		Lamp = 0.1, -- range: Layout.Shop.Lamp.Range
	},
	Night = { -- option B
		ClockTime = 20.5,
		Brightness = 0.4,
		Ambient = { 40, 42, 65 },
		OutdoorAmbient = { 70, 80, 125 },
		Exposure = -0.1,
		Bloom = { 0.6, 1.2 },
		Bulb = { 255, 224, 160 },
		Lamp = 0.5,
		LampRange = 11,
	},
}
