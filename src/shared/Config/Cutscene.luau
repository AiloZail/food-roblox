--!strict
-- The opening ride (user 2026-12-18 "ขับรถไปที่ร้านผ่านทะเล lobby อยู่บนรถ", storyboard design/prompts/67):
-- the lobby waits on a vehicle at the far end of the shore road, the host's go drives it along the sea to the
-- shop front, everyone hops off and walks up the front steps. World studs (Layout: land x < 0, sea x > 0, water y = 0).
-- The vehicle look is not picked yet: `Vehicle` is an invisible anchored box the real model will be welded to.
-- Every number here is a first guess, tune in Play.

local Cutscene = {
	-- invisible stand-in: { width, height, length } studs, its bottom on the path (the path is the ground line)
	VehicleSize = { 6, 3, 12 },
	-- ground points the vehicle's middle passes, in order. Start: far south end of the beach (lobby),
	-- then north along the sand between the shop's kitchen wall (x -14.5) and the pier bank (x -8),
	-- round the shop's corner, and west to stop beside the front steps (Layout.Shop.Build.Steps, z 33)
	Path = {
		{ 12, 0.5, -105 }, -- the lobby waits here, ~10 studs from the water so the sea fills the window (user 2026-12-18)
		{ 6, 0.5, -72 }, -- the curve here kept 9 studs off the water (at 14 the truck drove into the sea)
		{ -10, 0.5, -40 },
		-- 5 studs seaward of the old x -10 at the ReadyBell (Layout.ReadyBell -12, 22, 2 wide): the truck is 6.9 wide and
		-- drove through it (QA 2026-12-18). One point, so the curve stays smooth
		{ -10, 0.5, 4 }, -- still x -10 past the pier's sand ramp (|z| <= 9 rises from x -8)
		{ -5, 0.5, 24 },
		{ -24, 0.5, 52 },
		{ -74, 0.5, 56 },
	},
	Legs = { 3, 4, 4, 1.9, 4.4, 5 }, -- seconds per gap between points (sum = the drive)
	-- where riders sit, from the vehicle's middle in its own space (-z = forward, +z = the open back):
	-- { x, y, z, yaw degrees }; two benches facing in. One per lobby seat (Config.Lobby.MaxSeats)
	Seats = {
		-- riders fill the sea-side bench first, so the shared shot sees them with the sea behind (user 2026-12-18
		-- "ให้มีคนเข้าไปนั่งด้วยหลังข้างหลังเป็นวิว", like 72 panel 2); the land bench takes riders 3 and 4
		{ -1.8, 3, 1.5, -90 },
		{ -1.8, 3, 4, -90 },
		{ 1.8, 3, 1.5, 90 },
		{ 1.8, 3, 4, 90 },
	},
	-- height of the invisible Roblox Seat on each bench (vehicle space): a real seat plays the sit pose, so legs
	-- bend over the bench instead of standing through the floor (user 2026-12-18 "ขาจมรถ")
	SeatTop = 1.8,
	-- where riders land after the stop (world, root part height), one each, then they walk to
	-- Layout.Shop.Entries.Dining (top of the front steps)
	HopOff = {
		{ -80, 3, 50 },
		{ -77, 3, 50 },
		{ -74, 3, 50 },
		{ -71, 3, 50 },
	},
	SkipRide = true, -- user 2026-12-19: cut the opening drive for now, the host's go lands everyone at the shop
	StandUpSeconds = 0.3, -- after leaving the seat, before the hop-off teleport (the client lets go of the seat first)
	WalkSeconds = 4, -- after the stop: hop off and walk up; then GameState.RideDone = true
	Shots = {
		Smooth = 6, -- per second: how fast the camera eases toward each shot (cuts become short glides)
		-- 1. pull away: behind and above, in the vehicle's own space, for the first DepartSeconds
		DepartSeconds = 3,
		Depart = { 0, 8, 18 },
		-- 2. tracking along the sea: world offset from the vehicle, on the sea side (+x)
		Track = { 16, 7, 0 },
		-- 3. arrival: a fixed world camera in front of the shop for the last ArriveSeconds of the drive
		ArriveSeconds = 4,
		Arrive = { -58, 12, 78 },
		-- 4. hop off: world offset from the last rider (the farthest from the steps), looking at them
		Follow = { 0, 5, 10 },
		LookUp = 1.5, -- aim this far above the vehicle middle / rider
	},

	-- the red songthaew is the stud model SongthaewData (Lib/Truck); its origin is the ground under the truck's middle,
	-- this far below the vehicle's centre
	TruckGround = -1.5,

	-- Waiting for friends on the parked truck (user 2026-12-18 "เหมือนรถที่กำลังวิ่งและเรามองออกไปที่หน้าต่าง",
	-- picked 72 panel 1): the truck stays at Path[1]; the client slides the outside past the sea-side window.
	-- Vehicle space as above. All first guesses, tune in Play.
	Wait = {
		Speed = 26, -- studs a second the outside slides back
		Span = 140, -- the props loop over this length of road, centred on the truck
		-- the camera, the same shot for everyone: high on the land side of the bed, looking across at the sea bench
		-- and its riders with the sea behind them. Eye / Look in vehicle space { x, y, z }
		-- z between the loop rows (z 0.9 / 2.7 / 4.4): the sight lines to both faces pass between the loops
		Eye = { 2.5, 3.7, 2.7 }, -- 2-player test 2026-12-19: z 4.6 put the z 4.4 loop across a face
		Look = { -4, 3.3, 3.0 }, -- across at the middle of the two riders
		Fov = 68,
		-- bumps: two steady wobbles { amplitude studs, Hz } and a random jolt every BumpEvery seconds
		Wobble = { { 0.09, 2.3 }, { 0.04, 5.1 } },
		BumpEvery = { 1.6, 3.4 },
		Bump = 0.35,
		BumpDecay = 7, -- per second
		Roll = 0.5, -- degrees of sway
		-- what passes (user 2026-12-18 "ต้นไม้วนลูปอะมันน่าเบื่อ"): a pool of built models; each time one leaves at the back
		-- a random free one comes in at the front, at a random distance out, gap and turn. scale per model
		Pool = {
			{ model = "PalmTall", scale = 0.7 },
			{ model = "PalmLean", scale = 0.7 },
			{ model = "PalmShort", scale = 0.8 },
			{ model = "PalmTwin", scale = 0.55 },
			{ model = "IsletPalmB", scale = 0.5 },
			{ model = "DragonTree", scale = 0.6 },
			{ model = "BeachBush", scale = 0.35 },
			{ model = "BeachBush", scale = 0.5 },
			{ model = "CoconutsFallen", scale = 1 },
		},
		Copies = 2, -- of each pool entry, so two of a kind can be out at once
		PropX = { -6, -10 }, -- distance out on the sea side (the sand runs ~10 studs to the water)
		-- nothing that passes may come closer to the truck's middle than this (QA 2026-12-18: palms and stones slid
		-- through the bed): truck half-width 3.45 + road sway (1.5 x Sway.x) + the turn over the truck's length + slack
		Clear = 6.8,
		ClearTop = 7, -- only parts lower than this (vehicle space) count: palm crowns above the roof may overhang
		PropGap = { 6, 20 }, -- studs between one prop and the next
		-- the road winds: the outside drifts sideways and turns a little, and the camera leans with it
		Sway = { x = 1.6, turn = 4, hz = 0.11, hz2 = 0.27 }, -- studs, degrees, two slow waves
		Lean = 1.6, -- degrees the camera rolls into each bend
		GroundY = -1.5,
		-- rough ground running past (user 2026-12-18 "พื้นไม่ต้องเรียบเสมอก็ได้ให้มันขยับขรุขระบ้าง"): sand mounds and stones,
		-- stud boxes placed at random along the road; { count, x range out, size range { w, h, l } min / max, colour }
		Rough = {
			{
				count = 14,
				x = { -6, -9.5 },
				min = { 2, 0.3, 2 },
				max = { 5, 1.1, 6 },
				color = { 222, 206, 160 },
			},
			{
				count = 10,
				x = { -6, -9 },
				min = { 0.6, 0.4, 0.6 },
				max = { 1.4, 0.9, 1.4 },
				color = { 150, 146, 140 },
			},
		},
		-- the road under the truck and the white dashes that run past
		Road = { width = 9, x = -1, y = -1.45 },
		RoadColor = { 70, 72, 78 },
		Dash = { length = 3, gap = 5, width = 0.35, x = -4.4 },
		DashColor = { 236, 236, 228 },
		-- gulls flying alongside: x out, height, a start z; each drifts a little and flaps
		Gulls = {
			{ x = -16, y = 9, z = -6, drift = 1.5, flap = 3.2 },
			{ x = -22, y = 12, z = 8, drift = -1.1, flap = 2.6 },
		},
		GullColors = { Body = { 245, 245, 242 }, Wing = { 168, 174, 182 }, Beak = { 238, 176, 48 } },
		-- empty seats glow until someone sits there (picture: a yellow outline on the bench)
		Glow = { 255, 214, 90 },
		GlowSize = { 1.3, 0.3, 1.8 },
		GlowY = 1.8,
		SeatReach = 1.6, -- a rider within this many studs of a seat (bed plane) has it
	},
}

return Cutscene
