--!strict
-- How customers look and move in the world (section 3). Gameplay numbers stay in GameConfig.

return {
	-- models in ReplicatedStorage.Shared.Models (<Kind>Data / <Kind>Clips); people and seaside animals drawn evenly
	-- shortcut: even draw, people-to-animals ratio is still undecided in GDD (❓); weight this list once it is
	Kinds = {
		"CustTourist",
		"CustFisher",
		"CustStudent",
		"CustGranny",
		"CustOtter",
		"CustMonkey",
		"CustGull",
		"CustTurtle",
	},
	WalkSpeed = 9, -- studs/s
	-- a guest more than CatchUpDistance studs (along its route) from where it is going hurries at CatchUpSpeed:
	-- a led group fell 15-25 studs behind the player and then took ~7 s to reach its seats (2026-12-13)
	CatchUpDistance = 5,
	CatchUpSpeed = 16,
	TurnSpeed = 10, -- yaw lerp rate while walking
	-- leaving guests walk off to the side of the queue, never through it (user 2026-12-13 "แก้เลย": they used to walk to
	-- the door + 6, right on the first waiting group). From the line: straight out sideways along their own row. From
	-- the shop: down the steps, straight out to a line between the steps and the queue, then sideways. They vanish there.
	-- The -x side is open sand (checked 2026-12-13: the +x side has the A-frame board, a palm and the swing tree)
	Exit = {
		Side = -11, -- studs across the queue line from the door to where they vanish (queue reaches stay within +-7.1)
		MinWalk = 4, -- studs a group already out past Side still walks on before it is gone (no vanishing on the spot)
		Out = -2, -- studs along the queue line from the door to the row shop guests walk off on (steps end at -6.4,
		-- the first group's reach starts at about +2)
		Spread = 3.5, -- studs further along that row for each next guest from the shop (the walk clip needs 3.45);
		-- guests from the line already walk off on rows of their own. The row is clear out to 25 studs (checked)
	},
	-- waiting queue (approved mock design/refs/greet/queue-loose-B.jpg): a line of loose huddles straight out from the steps
	QueueStart = 8, -- studs from the door to the first group's centre (just past the foot of the front steps)
	QueueGroupClear = 1, -- studs of open ground between one waiting group's reach and the next (Core.Huddle.depth)
	Huddle = { -- Core.Huddle: friends stand at uneven spots and turn part-way toward each other, not in a grid
		Spacing = 2.55, -- studs per shape unit
		Shapes = { -- per group size: {side, toward the door} in shape units
			{ { 0, 0 } },
			{ { -0.5, 0.05 }, { 0.45, -0.3 } },
			{ { -0.55, 0 }, { 0.5, 0.15 }, { 0.05, -0.85 } },
			{ { -0.6, 0 }, { 0.45, 0.2 }, { -0.3, -0.95 }, { 0.7, -0.75 } },
			{ { -0.6, 0.05 }, { 0.5, 0.2 }, { -0.95, -0.85 }, { 0.15, -0.9 }, { 1.1, -0.65 } },
			{
				{ -0.6, 0.05 },
				{ 0.5, 0.2 },
				{ -0.95, -0.85 },
				{ 0.15, -0.9 },
				{ 1.1, -0.65 },
				{ -0.4, -1.8 },
			},
		},
		Jitter = { 0.35, 0.3 }, -- studs of random nudge {side, forward}
		Drift = 0.6, -- studs each group sits off the line, alternating sides
		Turn = { 0.25, 0.6 }, -- share of the angle toward the rest of the group each guest turns
		YawJitter = 12, -- degrees of extra random turn
		Ring = 2.8, -- shape units a second ring of guests stands behind the first
		-- each kind's reach from its feet, flat, at any facing (studs): its farthest part at rest and in the Rest clips
		-- (measured from <Kind>Data / <Kind>Wait 2026-12-13). Friends are pushed apart until every two stand at least
		-- reach + reach apart (user 2026-12-13 "ระวังเรื่อง texture ซ้อนกันด้วย")
		Radius = {
			CustTourist = 2.55, -- straw-hat brim, tipped in BoredRest
			CustFisher = 2.2, -- hat brim
			CustStudent = 2.0,
			CustGranny = 2.65, -- walking stick in her left hand
			CustOtter = 2.6, -- tail
			CustMonkey = 2.6, -- tail tip
			CustGull = 2.0, -- beak
			CustTurtle = 1.9, -- shell
		},
		ApartPasses = 20, -- most push-apart passes (any 4 guests settle within 10)
		-- acts that swing past the kind's Radius (flat reach from the feet, studs, measured from <Kind>Wait 2026-12-13).
		-- A guest plays one only when every other guest stands at least this reach + their Radius away; otherwise it
		-- rests (user 2026-12-13 "ห้ามเมื่อมีคนใกล้"). Acts not listed stay inside Radius and always play.
		ActReach = {
			CustTourist = {
				BoredWatch = 2.7,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryTurn = 2.75,
			},
			CustFisher = {
				HappyLook = 2.45,
				HappySway = 2.3,
				HappyHat = 2.6,
				BoredWatch = 2.35,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryTurn = 2.4,
				AngryPoint = 2.45,
			},
			CustStudent = {
				HappyLook = 2.45,
				HappyChat = 2.05,
				HappyPoint = 2.15,
				HappySway = 2.3,
				HappyHat = 2.6,
				BoredWatch = 2.25,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryTurn = 2.25,
				AngryPoint = 2.45,
			},
			CustGranny = {
				HappyChat = 3.05,
				HappySway = 3.3,
				BoredWatch = 2.8,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryStomp = 2.95,
			},
			CustOtter = {
				BoredSigh = 2.65,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryPoint = 2.65,
			},
			CustMonkey = {
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryStomp = 2.8,
				AngryTurn = 2.8,
			},
			CustGull = {
				HappyLook = 2.55,
				HappyChat = 2.15,
				HappyPoint = 2.3,
				HappySway = 2.3,
				HappyHat = 2.7,
				BoredWatch = 2.1,
				BoredYawn = 3.15,
				Worry = 3.05,
				AngryFist = 3.05,
				AngryPoint = 2.5,
			},
			CustTurtle = {
				HappyLook = 2.45,
				HappyChat = 2.05,
				HappyPoint = 2.15,
				HappySway = 2.3,
				HappyHat = 2.6,
				BoredWatch = 2.0,
				BoredYawn = 3.0,
				Worry = 2.9,
				AngryFist = 2.85,
				AngryStomp = 1.95,
				AngryTurn = 2.0,
				AngryPoint = 2.45,
			},
		},
	},
	-- seats around a table: one per side, facing the table centre
	SeatRadius = 5, -- studs from table centre (4.4 put the feet inside the 6-stud table)
	-- the red plastic stool (prompt 34, user chose A; shape as the ref: about as wide at the feet as it is tall,
	-- models/stool.py built with STOOL_H = SeatHeight)
	SeatHeight = 2.3, -- stool top above the floor (hips at 1.65 when standing)
	StoolSize = Vector3.new(2.2, 2.3, 2.2),
	LegSitAngle = 75, -- degrees the legs swing forward when seated
	-- sitting down (night-greet step 6, user 2026-12-14 "เอา A"): walk to beside the stool, crouch, hop over onto it,
	-- a small rebound up off it. Side and Lift were measured per kind in design/mock/sit_lab.luau (oriented-box test
	-- every 0.03 s: nothing goes into the table, any stool, the room or another guest)
	-- the table's bar once everyone has sat down: pops up, refills from where it was while they followed, a burst
	-- behind it (night-greet step 6, option A chosen 2026-12-14; tuned in design/mock/patience_lab.luau)
	Refill = {
		Pop = 0.3, -- seconds of the pop
		PopFrom = 0.6, -- size it pops from
		PopOver = 1.15, -- size at the top of the pop
		Fill = 0.9, -- seconds to refill after the pop
		BurstAt = 0.8, -- the burst starts this far through the refill
		BurstPixels = 150, -- burst size on screen
		BurstTime = 0.6, -- seconds the burst grows and fades
	},
	Sit = {
		Crouch = 0.14, -- seconds
		HopTime = 0.36, -- seconds in the air
		Bounce = 0.32, -- seconds of the landing rebound
		Hop = 1.25, -- studs over the straight line at the top (a hanging bag or basket clears the stool)
		Dip = 0.25, -- studs the crouch dips
		Squash = 0.14, -- studs the body rebounds up off the stool (a dip would go into it)
		CrouchLean = 12, -- degrees forward at the crouch
		LandLean = 10, -- degrees back at the landing
		HopArms = 40, -- degrees both arms swing forward at the top of the hop
		LandArms = 18,
		LeanLift = 1.2, -- studs from the hips to the front or back of the body: a seated lean lifts it this x sin
		-- studs beside the stool to stand before the hop: the stool's half (0.8) + this kind's reach toward it + air;
		-- measured on a 1.6-stud stool, so a wider stool adds its extra half (SideStoolHalf)
		SideStoolHalf = 0.8,
		-- the walk to beside the stool ends with a straight step in from this many studs behind it (away from the
		-- table), so the last leg never cuts past the next stool (the 2.3 stool clipped granny 0.6 without it)
		BackOut = 4,
		-- studs square the walk grid keeps clear round a table (its arrange footprint is 12): the 2.2 stools reach 6.1
		-- from its centre and granny's skirt skimmed them 0.15 on a walk along its edge
		RouteTable = 13,
		Side = {
			CustTourist = 2.81,
			CustFisher = 2.58,
			CustStudent = 2.58,
			CustGranny = 3.11, -- basket
			CustOtter = 2.66,
			CustMonkey = 2.58,
			CustGull = 2.58,
			CustTurtle = 2.5,
		},
		-- studs the seated pose sits above SeatHeight - legY, so skirt, trousers, fur or shell rest on the stool top
		-- (the hips alone on it left them 0.7-1.1 studs inside it); +0.07 over the lab's idle-only measure for the seated
		-- mood clips (in game: granny's skirt 0.06, the fisher's trousers 0.04 into the stool)
		Lift = {
			CustTourist = 0.68,
			CustFisher = 0.67,
			CustStudent = 0.66,
			CustGranny = 1.23, -- long skirt (1.33 lifted her basket off the 2.3 stool but 0.11 into the table cloth)
			CustOtter = 0.89, -- +0.08 on the 2.3 red stool (fur 0.08 into the seat top)
			CustMonkey = 0.71, -- +0.06 on the 2.3 red stool (0.05 into the seat top)
			CustGull = 0.76, -- +0.1 on the 2.3 red stool (wing 0.09 into the seat top, box test 2026-12-14)
			CustTurtle = 1.11, -- shell; +0.08 on the 2.3 red stool (0.07 into the seat top)
		},
	},
	StepsOut = 6, -- studs from the top of the shop's front steps to their foot (guests walk in and out this way)
	PromptHeight = 3, -- "รับลูกค้า" prompt above the first guest's feet
	FollowGap = 4, -- studs behind the player to the first row of a led group
	FollowStep = 1.5, -- studs the player must move before followers get a new spot
	-- a led group walks single file along the player's trail (user 2026-12-13 "คนมันเดินติดกันไปอะมันซ้อนกันละ")
	FollowSpacing = 4, -- studs along the trail between one guest and the next (otter tail 2.5 + gull beak 1.4 = 3.9)
	TrailStep = 0.75, -- studs the player moves before a new trail point is dropped
	-- where the trail folds back (the player turns round), two spots FollowSpacing apart along it can stand almost on
	-- top of each other: a guest's spot then moves on back along the trail, a step at a time, until it is at least the
	-- two WalkRadius apart from every guest ahead of it, and clear of every guest of the other groups (their Huddle
	-- Radius), so a led group never stops inside the line when the player walks through it (user 2026-12-13 "แก้ต่อ")
	FollowClearStep = 0.5, -- studs per step back
	FollowClearMax = 12, -- studs at most a spot moves back (a tight knot of trail: it stands where it got to)
	-- two walking guests are pushed apart until they are at least their two walk reaches apart (flat, studs): each kind's
	-- farthest part through the Walk clip, measured from <Kind>Data/Clips 2026-12-13 (user "แก้ต่อ": walkers used to be
	-- kept only 2.6 apart while every body is 2.9 wide)
	WalkRadius = {
		CustTourist = 2.15,
		CustFisher = 1.85,
		CustStudent = 1.85,
		CustGranny = 2.65, -- the stick swings
		CustOtter = 2.55, -- tail
		CustMonkey = 2.2, -- tail
		CustGull = 1.85,
		CustTurtle = 1.85,
	},
	CornerRadius = 1.5, -- studs: a waypoint on the way counts as passed this close (the last one must be reached)
	LabelHeight = 7.2, -- order/patience card above the feet
	LabelStack = 2.1, -- a guest's second card (rice) stands this much above the first
	TableLabelHeight = 4.5, -- a seated group's card, above the middle of the table (studs over the table box centre)
	LeaveSeconds = 14, -- server keeps a leaving guest this long so they can walk out
	-- patience fraction -> mood clip
	MoodHappy = 0.5, -- above: Happy
	MoodBored = 0.2, -- above: Bored, else Angry
	-- waiting acts (design/refs/customers/moods-*.jpg, approved 2026-12-13): per mood a calm Rest clip and acts picked at
	-- random, never the same act twice running; Enter plays once when the guest comes into this mood from Happy
	MoodActs = {
		Happy = {
			Rest = "HappyRest",
			Acts = { "HappyLook", "HappyChat", "HappyPoint", "HappySway", "HappyHat" },
		},
		Bored = {
			Rest = "BoredRest",
			Acts = { "BoredWatch", "BoredSigh", "BoredCross", "BoredYawn" },
			Enter = "Worry",
		},
		Angry = {
			Rest = "AngryRest",
			Acts = { "AngryFist", "AngryStomp", "AngryTurn", "AngryPoint" },
		},
	},
	-- acts that move the legs or turn the whole body: skipped on a stool (seated legs are posed by the controller)
	StandOnlyActs = { HappySway = true, AngryStomp = true, AngryTurn = true },
	RestSeconds = { 1.2, 3.5 }, -- calm pause between acts (random in range); the first pause also staggers new guests
	ActLoops = { 1, 2 }, -- an act plays this many times through before the next pause
	ActFade = 0.3, -- seconds to blend between clips
	SpeedJitter = 0.1, -- each guest plays clips at 1 +- this, so a group never moves in step
	-- mood effects over the head (built-in particle textures, no upload). Rate = steady puffs/s while in the mood;
	-- Burst = puffs on the acts listed in BurstOn
	MoodFx = {
		Happy = {
			Texture = "rbxasset://textures/particles/sparkles_main.dds",
			Colors = { Color3.fromRGB(255, 240, 150), Color3.fromRGB(255, 200, 90) },
			Size = { 0.8, 0 },
			Transparency = { 0, 1 },
			Rate = 1.2,
			Life = { 0.8, 1.2 },
			Speed = { 1.5, 2.5 },
			Spread = 70,
			Burst = 6,
			BurstOn = { HappySway = true, HappyPoint = true, HappyChat = true },
		},
	},
	-- cartoon mood marks beside the head, block style B (user 2026-12-13 "แบบ B", mock design/refs/greet/mood-marks-AB.gif):
	-- Angry = anger mark that throbs, Bored = sweat drop that slides and fades, Happy = twinkle star that bobs.
	-- Each cell is a block with a darker block behind it (the outline). Marks always turn to face the camera.
	MoodMarks = {
		Cell = 0.2, -- studs per pixel
		Depth = 0.2, -- fill block thickness
		Edge = 0.1, -- outline: extra studs round each cell
		EdgeDepth = 0.16,
		EdgeBack = 0.08, -- studs the outline sits behind the fill
		Pixels = { -- rows top to bottom: # fill, o highlight, . empty
			Angry = { "..#.#..", "..#.#..", "###.###", ".......", "###.###", "..#.#..", "..#.#.." },
			Bored = { "...#...", "..###..", "..###..", ".#####.", ".##o##.", "..###..", "......." },
			Happy = { "...#...", "...#...", "..###..", "#######", "..###..", "...#...", "...#..." },
		},
		Colors = { -- { fill, outline }
			Angry = { Color3.fromRGB(255, 40, 45), Color3.fromRGB(120, 10, 20) },
			Bored = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(30, 70, 140) },
			Happy = { Color3.fromRGB(255, 225, 70), Color3.fromRGB(170, 100, 10) },
		},
		Highlight = Color3.fromRGB(255, 255, 255),
		Spot = { -- {side, up} studs from the guest's feet, side as seen from the camera (+ = the camera's left)
			Angry = Vector2.new(1.7, 6.4),
			Bored = Vector2.new(1.3, 4.7),
			Happy = Vector2.new(1.6, 6.4),
		},
		Tilt = -12, -- degrees the mark leans
		MaxDistance = 70, -- studs from the camera; farther marks are taken out of the world
		Angry = { Beat = 0.9, BeatLength = 0.45, Pop = 0.28, Shake = 0.05, ShakeHz = 60, Tilt = 8 }, -- two throbs, a rest
		Bored = { Cycle = 1.8, Grow = 0.15, Fall = 0.9, FadeFrom = 0.7 }, -- forms, slides down, fades
		Happy = { Bob = 0.18, BobHz = 2, Spin = 25, SpinHz = 1.3, Twinkle = 0.25, TwinkleHz = 3 },
	},
	FxHeight = 2.9, -- studs above the head bone's pivot (the neck): just over the hat brim
	-- the player takes the group (night-greet step 4, user 2026-12-13 "B ไหว้" + "อนุมัติ แยกตามอารมณ์"): each guest turns
	-- to the player and greets with a Thai wai in its current mood, one after another, then follows. A mood with no clip
	-- here only turns to the player (bored / angry wai wait for their approved picture, design/prompts/26-greet-wai-moods.md)
	Greet = {
		Clips = { Happy = "GreetHappy" },
		Stagger = 0.16, -- seconds between one guest's greeting and the next (Guest1 first)
		Fade = 0.1, -- seconds to blend into the greeting clip
		TurnOnly = 0.5, -- seconds a guest with no greeting clip stays facing the player
	},
	-- leading a group in (night-greet step 5, user 2026-12-13 "Mock ค + ข" -> design/refs/greet/follow/follow-CB-ingame-th.jpg):
	-- every free table breathes a white outline from across the room (C); walk up to one and it gets set for the group,
	-- one place per guest dropping onto the cloth, stools sliding out (B), and the outline gives way to the usual
	-- "click me" glow of a prompt in range. The setting stays while that group sits there. TableCueController.
	TableCue = {
		Near = 13, -- studs (flat) from the table centre where it gets set: just inside GameConfig.Tuning.PromptDistance
		Far = 17, -- studs: walk back out past this before the group sits and the setting is taken away again
		Fade = 0.4, -- seconds for the outline to come up or go
		Fill = { 0.94, 0.84 }, -- Highlight fill transparency, breathing between these
		Outline = { 0.55, 0.2 }, -- Highlight outline transparency, breathing between these
		Breath = 1.6, -- seconds per breath
		SeatStagger = 0.1, -- seconds between one guest's place and the next
		ItemStagger = 0.06, -- seconds between the things of one place
		Drop = 1.2, -- studs a thing falls onto the cloth
		Fall = 0.16, -- seconds of the fall
		Bounce = 0.14, -- studs of the one small bounce
		BounceEnd = 0.28, -- seconds after landing start when the bounce is over
		Gap = 0.02, -- studs between the cloth and anything set on it (no flicker)
		Tol = 0.02, -- studs of overlap forgiven against the table's own things (touching faces)
		ClothSpot = { 0.9, 1.0 }, -- a bare spot on the cloth (table frame x, z) to read the cloth height
		ClothFallback = 3.93, -- studs above the table pivot if no cloth is found there
		PullOut = 0.9, -- studs a stool slides out from the table
		PullYaw = 18, -- degrees it turns as it slides
		PullTime = 0.25, -- seconds
		-- what goes on the cloth for one guest, in the table frame: n = out toward the diner, r = the diner's right.
		-- Long side (local +-z): plate in front, glass right, spoon-and-fork left. End (local +-x): glass and
		-- spoon-and-fork only (laid out when a chopstick cup stood there; the cloth is bare since 2026-12-13).
		Places = {
			Long = {
				{ Kind = "PlateRound", Scale = 0.75, N = 1.0, R = -0.25 },
				{ Kind = "Cutlery", Scale = 0.55, N = 0.95, R = -1.35, Along = true },
				{ Kind = "WaterGlass", Scale = 0.9, N = 1.05, R = 0.8 },
			},
			End = {
				{ Kind = "WaterGlass", Scale = 0.9, N = 2.1, R = 0.6 },
				{ Kind = "Cutlery", Scale = 0.55, N = 2.08, R = -0.6, Along = true },
			},
		},
	},
	-- served dishes on the table, until the group leaves (CustomerService:_setDown). Table frame: x along the table, z out
	-- to seat 1's side. Spot k is guest k's corner, the nearest to their stool; the rice goes outside of it at the end
	-- of the table. Four of any dish and four rice fit the cloth without touching.
	TableFood = {
		Y = 3.97, -- studs above the table pivot: just over the cloth
		X = 0.87,
		RiceX = 2.1,
		Z = 0.78,
		Corner = { { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } },
		Scale = {
			GrilledShrimp = 0.75,
			SaltCrustedSeaBass = 0.6,
			BasilSquid = 0.8,
			BasilPork = 0.8, -- as the squid's plate
			BasilChicken = 0.8, -- as the squid's plate
			BasilBeef = 0.8, -- as the squid's plate
			BasilShrimp = 0.8, -- as the squid's plate
			BasilCrispy = 0.8, -- as the squid's plate
			TomYumGoong = 0.65,
			SteamedRice = 0.48,
		},
		DirtyScale = 0.75, -- a plate left behind, as the empty setting's (PlateRound above)
		Turn = { SaltCrustedSeaBass = 90 }, -- degrees: the long plate lies along the table
	},
	-- a new group joins the queue (night-greet step 2, user 2026-12-13 "เอานี่แหละ"): the counter bell on the host
	-- stand rings and the lucky cat in the kitchen waves with star eyes and a warm glow, so the cook knows
	Arrival = {
		Clips = { CounterBell = "Ding", LuckyCat = "Wave" }, -- played once on each greeter model
		WaveSeconds = 2, -- the cat's Wave, the star eyes and the glow, then back to Idle
		FadeIn = 0.05, -- seconds to blend into the greet clip (fast: it is a reaction)
		FadeOut = 0.2, -- seconds to blend back to the loop
		StarKey = "SP", -- colour key of the hidden star-eye parts in LuckyCatData
		GlowColor = { 255, 214, 140 },
		GlowBrightness = 4,
		GlowRange = 9,
		GlowRise = 6, -- the glow reaches full in 1/GlowRise of the wave, then fades to 0 by its end
		GlowFlicker = 0.2, -- +- share of the brightness
		GlowFlickerRate = 40, -- radians per wave
	},
}
