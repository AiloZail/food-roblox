--!strict
-- Every tunable in the game lives here: edit this file by hand. It was first generated from design/game.json, which is
-- now out of date: do NOT run gen_config.py, it would overwrite newer rules (storeroom, losing, kitchen).

local GameConfig = {
	Phases = {
		MorningMaxSeconds = 120,
		MorningEndsWhenAllReady = true,
		DiveSeconds = 0, -- paused (user 2026-12-16 "ซื้อทุกอย่าง พักดำน้ำ"): no dive phase, fish, oxygen or dive shop; was 240
		ServiceSeconds = 300,
		CloseSeconds = 30,
	},
	Run = {
		DaysPerRun = 15,
		CardEveryDays = 3,
		FranchiseKeepCards = 3,
		StartMoney = 100,
	},
	-- how a run is lost (user 2026-12-16): guests out of patience over the whole run, or no money left (RunStateService:Broke)
	Lose = {
		Walkouts = 3,
		PracticeDays = 1, -- "ฝึกวันเดียว": walkouts on these days do not count
	},
	Oxygen = {
		Tank = 100,
		DrainPerSecond = 1,
		WarnFractions = {
			0.3,
			0.1,
		},
		ZoneDrainMultiplier = {
			Shallow = 1,
			Reef = 1.5,
			Deep = 2.2,
		},
	},
	Zones = {
		Shallow = {
			MinDepth = 0,
			MaxDepth = 30,
		},
		Reef = {
			MinDepth = 30,
			MaxDepth = 70,
		},
		Deep = {
			MinDepth = 70,
			MaxDepth = 120,
		},
	},
	Carry = {
		BagCapacityKg = 10,
		BoatHoldKg = 30,
		OverweightSpeedMultiplier = 0.6,
		SwimSpeed = 16,
	},
	SeaItems = {
		Shrimp = {
			WeightKg = 0.5,
			Zone = "Shallow",
			MaxAlive = 24,
		},
		SeaBass = {
			WeightKg = 2,
			Zone = "Reef",
			MaxAlive = 12,
		},
		Squid = {
			WeightKg = 1,
			Zone = "Reef",
			MaxAlive = 16,
		},
	},
	Garden = {
		Plots = 0, -- cut (user 2026-12-16): nothing is grown, everything is bought; was 6
		Crops = {
			HolyBasil = {
				GrowSeconds = 60,
				Yield = 3,
			},
			Chili = {
				GrowSeconds = 90,
				Yield = 2,
			},
			Lime = {
				GrowSeconds = 120,
				Yield = 2,
			},
		},
	},
	-- every ingredient is bought, in the morning only; prices are drafts except rice and salt
	Market = {
		Shrimp = 7,
		SeaBass = 15,
		Squid = 12,
		HolyBasil = 3,
		Chili = 2,
		Lime = 3,
		Rice = 5,
		Salt = 3,
		Garlic = 1,
		Lemongrass = 2,
		Mushroom = 3,
		Paste = 3,
		Milk = 2,
	},
	-- the basket that carries things from the storeroom to the kitchen (Core.Store), pieces; drafts
	Storeroom = {
		PerClick = 4,
		BasketHolds = 12,
	},
	Recipes = {
		GrilledShrimp = {
			Ingredients = {
				"Shrimp",
			},
			Station = "CharcoalGrill",
			Price = 20,
		},
		SaltCrustedSeaBass = {
			Ingredients = {
				"SeaBass",
				"Salt",
			},
			Station = "CharcoalGrill",
			Price = 45,
			RiceChance = 0.4, -- a guest who orders this also orders steamed rice this often (kitchen-steps ✅ "ใช้ตามนี้")
		},
		BasilSquid = {
			Ingredients = {
				"Squid",
				"HolyBasil",
				"Chili",
			},
			-- Extras: not picked by hand, the board takes one of each from the kitchen stock
			Extras = {
				"Garlic",
			},
			Station = "Wok",
			Price = 50,
			RiceChance = 0.8,
			RequiresAppliance = "WokBurner",
		},
		TomYumGoong = {
			Ingredients = {
				"Shrimp",
				"Lime",
				"Chili",
			},
			Extras = {
				"Lemongrass",
				"Mushroom",
				"Paste",
				"Milk",
			},
			Station = "Pot",
			Price = 70, -- draft (GDD: "แพง"), the owner has not set it
			RiceChance = 0.8, -- draft, as the basil squid
		},
		-- a side: nobody orders it alone, it comes with another dish (RiceChance)
		SteamedRice = {
			Ingredients = {
				"Rice",
			},
			Station = "RiceCooker",
			Price = 10, -- draft, the owner has not set it
			Side = true,
		},
	},
	-- the stir-fry wok (Core.Wok, kitchen-steps ผัดกะเพราหมึก ✅): what goes in, in order, and how many tosses each needs
	Wok = {
		Steps = {
			{
				Add = "Paste",
				Toss = 1,
			},
			{
				Add = "Squid",
				Toss = 2,
			},
			{
				Add = "Sauce",
				Toss = 1,
			},
			{
				Add = "Basil",
				Toss = 1,
			},
		},
		-- how fast the handle is flicked up, screen heights per second
		FlickMin = 0.8, -- slower: the food only slides, no toss
		FlickMax = 2.8, -- faster: some of it flies out of the wok
		FlickWild = 6, -- from here a toss loses SpillMost
		SpillMost = 0.3, -- share of the food one wild toss loses
		RedoAt = 0.4, -- lost this much: it goes to the trash and is cooked again
		TossSeconds = 0.45, -- shortest time between two tosses
		BurnStart = 12, -- seconds without a toss: the food starts to darken
		BurnSeconds = 20, -- and here it is burnt
	},
	-- tom yum goong (Core.Pot, design/prompts/41-tom-yum.md ✅ steps B): what is done, in order; Boil = seconds before the next
	Pot = {
		Steps = {
			{ Add = "Heads", Boil = 5 }, -- heads and shells, until the water is orange
			{ Add = "Scoop" }, -- and out again
			{ Add = "Herbs", Boil = 4 },
			{ Add = "Paste" }, -- roasted chilli paste and bruised fresh chillies
			{ Add = "Mushroom" },
			{ Add = "Prawn", Boil = 5 },
			{ Add = "Milk" },
			{ Add = "Off" }, -- the gas
			{ Add = "Fish" }, -- fish sauce, from the condiment rack
			{ Add = "Lime" },
		},
		FoamStart = 8, -- seconds it boils on before it foams up
		RuinSeconds = 18, -- and here it has boiled over
	},
	-- grilled prawns, ported from the kitchen lab (design/kitchen-port.md): doneness per side, 1 = cooked
	Grill = {
		SkewerPrawns = 3, -- prawns on one skewer
		DownPerSecond = 0.2, -- the side on the grate: cooked ~5 s, starts browning ~7.5 s, black ~11 s
		UpPerSecond = 0.004, -- the side facing up barely cooks: it has to be flipped
		Cooked = 1,
		BurnStart = 1.5, -- browning from here (still served)
		Burnt = 2.2, -- black: only the trash takes it
		-- skewering on the board (kitchen lab): how far off a prawn's middle the stick may pass, as a share of its half
		-- depth across the stick line; all prawns must go on in one stab
		HitFrac = 0.9, -- under this it sticks
		GoodFrac = 0.4, -- under this, and lying across the stick, it is a clean stab
	},
	-- salt-crusted fish on the same grill (kitchen-steps ปลาเผาเกลือ ✅ "นานกว่ากุ้งเท่าครึ่ง"): the prawn's rates / 1.5,
	-- so a side is cooked ~7.5 s, starts browning ~11 s, black ~16.5 s; flipped once
	GrillFish = {
		DownPerSecond = 0.1333,
		UpPerSecond = 0.0027,
		Cooked = 1,
		BurnStart = 1.5,
		Burnt = 2.2,
		RubStuds = 2, -- salting on the board: mouse travel that covers one of the fish's six stretches
	},
	-- plates are limited and washed to be used again (Core.Plates, GDD 6); drafts
	Plates = {
		PerSet = 6, -- the shop starts with one set, the stall sells more (Shop.Appliances.PlateSet)
	},
	Customers = {
		-- seconds a greeted group will follow the player before giving up and walking out (no pay, counts as a walkout)
		LeadSeconds = 20,
		-- share of the full patience a guest loses (drafts)
		WrongDish = 0.2,
		ShortPlate = 0.2, -- food lost out of the wok, when the guest minds (Core.Wok.upset)
		-- seated, the group looks at the menu before it asks to order (user 2026-12-14 "ให้นั่งไปสักแป๊บ
		-- เหมือนเลือกเมนูก่อนค่อยขออีกที"); patience does not run meanwhile
		Browse = {
			Seconds = 5, -- after they have sat down (draft from the menu-think brief, 4-8 s)
			MaxWait = 20, -- from the click, if the seater's screen never says they sat (left the game, lag)
		},
		PatienceSecondsPerStage = {
			60,
			45,
			35,
			35,
		},
		Stages = {
			"WaitTable",
			"WaitOrder",
			"WaitFood",
		},
		MaxTipFraction = 0.5,
		GroupsDay1 = 4,
		GroupsDay15 = 14,
		GroupSizeMaxByDay = {
			{
				FromDay = 1,
				Max = 2,
			},
			{
				FromDay = 6,
				Max = 3,
			},
			{
				FromDay = 11,
				Max = 4,
			},
		},
		PlayerCountMultiplier = {
			1,
			1.5,
			2,
			2.5,
		},
		ForecastVariancePerDish = 1,
	},
	RewardMultiplier = {
		1,
		1.5,
		2,
		2,
	},
	ShopLevels = {
		{
			Level = 1,
			Tables = 2,
			ApplianceSlots = 3,
			UpgradeCost = 0,
		},
		{
			Level = 2,
			Tables = 4,
			ApplianceSlots = 5,
			UpgradeCost = 150,
		},
		{
			Level = 3,
			Tables = 6,
			ApplianceSlots = 7,
			UpgradeCost = 400,
		},
		{
			Level = 4,
			Tables = 8,
			ApplianceSlots = 9,
			UpgradeCost = 900,
		},
		{
			Level = 5,
			Tables = 10,
			ApplianceSlots = 12,
			UpgradeCost = 1800,
		},
	},
	ChefXp = {
		PerDaySurvived = 50,
		PerDishServed = 5,
		PerRareItem = 20,
		XpToNextLevelPerLevel = 100,
		MaxLevel = 20,
		FranchiseXpMultiplier = 1.5,
		CriticXpMultiplier = 2,
	},
	StarterKit = {
		Appliances = {
			"CharcoalGrill",
			"CuttingBoard",
			"RiceCooker",
			"Fridge",
			"ServingCounter",
		},
		Recipes = {
			"GrilledShrimp",
			"SaltCrustedSeaBass",
		},
	},
	Shop = {
		Appliances = {
			WokBurner = {
				Tiers = {
					80,
				},
				Effect = "unlocks BasilSquid",
			},
			CharcoalGrillExtra = {
				Tiers = {
					60,
					150,
					300,
				},
				Effect = "+1 grill slot per tier",
			},
			RiceCookerBig = {
				Tiers = {
					50,
					120,
				},
				Effect = "rice portions per cook 4 -> 8 -> 12",
			},
			Tray = {
				Tiers = {
					70,
					180,
				},
				Effect = "carry 2 -> 3 plates",
			},
			DoorBell = {
				Tiers = {
					40,
					100,
				},
				Effect = "+10 / +20 seconds WaitTable patience",
			},
			SharpKnife = {
				Tiers = {
					45,
					110,
					220,
				},
				Effect = "chop 15% / 30% / 45% faster",
			},
			PlateSet = { -- always in the seller's pool (MarketService:Restock), never a card
				Tiers = { -- drafts
					40,
					80,
					140,
				},
				Effect = "+1 set of plates per tier",
			},
			FridgeByStove = {
				Tiers = {
					40,
				},
				Effect = "a fridge next to the stove",
			},
		},
		DiveUpgrades = {
			OxygenTank = {
				Tiers = {
					60,
					150,
					300,
				},
				Effect = "+15% oxygen per tier",
			},
			Bag = {
				Tiers = {
					50,
					120,
					250,
				},
				Effect = "+3 kg per tier",
			},
			BoatHold = {
				Tiers = {
					40,
					100,
					200,
				},
				Effect = "+15 kg per tier",
			},
			Fins = {
				Tiers = {
					55,
					130,
					260,
				},
				Effect = "+10% swim speed per tier",
			},
		},
		ShopLevelCost = {
			0,
			150,
			400,
			900,
			1800,
		},
		-- the morning cart, drawn anew every morning: equipment the seller was paid to bring (cards) and any decoration
		-- not owned yet, mixed in one row (user 2026-12-16)
		StallSlots = 4,
		-- the dearer a thing, the rarer on the cart: weight of the first tier its price is under (all drafts)
		Rarity = {
			{ Below = 50, Weight = 6 },
			{ Below = 100, Weight = 3 },
			{ Weight = 1 },
		} :: { { Below: number?, Weight: number } },
	},
	-- shop decorations (GDD 12, user 2026-12-16 A): bought with run money on the morning stall, one of each, gone with the
	-- shop at Game Over; every piece owned adds a little to the tip. Footprints in Layout.Shop.Sizes, pictures prompt 52
	Decor = {
		TipPerPiece = 0.02, -- draft
		TipMax = 0.2, -- draft
		-- Mount: Floor stands on the floor, Hang hangs under the beams (Wall, Table, Sand stand on the floor for now)
		Items = { -- Price drafts
			DecorCoconutPalm = { Price = 60, Mount = "Floor" },
			DecorGlassFloats = { Price = 50, Mount = "Hang" },
			DecorOarNet = { Price = 50, Mount = "Wall" },
			DecorShellJar = { Price = 30, Mount = "Table" },
			DecorRopeLantern = { Price = 70, Mount = "Floor" },
			DecorLongtail = { Price = 90, Mount = "Sand" },
			DecorFrangipani = { Price = 60, Mount = "Floor" },
			DecorFishMobile = { Price = 50, Mount = "Hang" },
			DecorTeakPanel = { Price = 50, Mount = "Wall" },
			DecorOrchidVase = { Price = 30, Mount = "Table" },
			DecorWaterJar = { Price = 70, Mount = "Floor" },
			DecorBench = { Price = 90, Mount = "Sand" },
			DecorBirdOfParadise = { Price = 60, Mount = "Floor" },
			DecorOrchidBasket = { Price = 50, Mount = "Hang" },
			DecorFernWall = { Price = 50, Mount = "Wall" },
			DecorCactus = { Price = 30, Mount = "Table" },
			DecorLotusBowl = { Price = 70, Mount = "Floor" },
			DecorArch = { Price = 90, Mount = "Sand" },
		} :: { [string]: { Price: number, Mount: string } },
	},
	-- deals on the morning stall, one roll per offer each morning (user 2026-12-16): a real sale, buy one and get a
	-- decoration free, or a sale tag whose price is not lower at all. Clients only ever see "Sale" or "Gift" (all drafts)
	Promo = {
		Weights = { None = 80, Sale = 7, Gift = 10, Fake = 3 }, -- sale tags rare (user 2026-12-16: "โอกาสให้น้อยๆ")
		SaleMul = 0.7,
		FakeMuls = { 1, 1.2 }, -- the fake sale's price: the same, or dearer
	},
	Cards = {
		-- every Run.CardEveryDays: three rounds, one card from each (user 2026-12-16)
		Rounds = { "Special", "Equipment", "Menu" },
		ResultSeconds = 2.4, -- the winning card stays up this long
		Shown = 2, -- cards to pick from in a round (draft)
		EquipmentFee = 20, -- pays the seller to bring it to the stall, where it still has to be bought (draft)
		-- the wok burner is not among them: it comes with its recipe (Core.Cards.seller). Nor FridgeByStove: it does nothing yet
		Equipment = {
			"CharcoalGrillExtra",
			"DoorBell",
			"RiceCookerBig",
			"SharpKnife",
			"ShopLevel",
			"Tray",
		},
		Menu = {
			"BasilSquid",
			"TomYumGoong",
			"PapayaCrabSalad",
			"ShrimpFriedRice",
			"FriedMackerel",
		},
		Event = {
			TouristSeason = {
				CustomerMul = 1.3,
				PatienceMul = 0.85,
				MoneyMul = 1.2,
			},
			Monsoon = {
				SeaVisibilityMul = 0.6,
				HotDishMoneyMul = 1.2,
			},
			NeighbourAuntie = {
				FreeRice = true,
				RequiresRecipe = "RiceSoup",
			},
			-- OnlineReviewer gave and took stars: needs a new effect
			LongHoliday = {
				GroupSizeBonus = 1,
				TipMul = 1.5,
			},
			MorningMarket = {
				MarketPriceMul = 0.7,
				MorningSecondsDelta = -30,
			},
			-- HighTide { OxygenDrainMul = 1.1, RareSpawnMul = 2 } waits for the dive to come back
			MakeUp = {
				Forgive = 1, -- takes back this many walkouts, at once
			},
			RegularGuest = {
				InfinitePatienceGroups = 1,
				SameOrder = true,
			},
		},
	},
	ChefUnlocks = {
		"",
		"",
		"Lemongrass",
		"Recipe:TomYumGoong",
		"Cosmetic:ChefOutfitColor",
		"Zone:Deep",
		"Crab+Papaya",
		"Recipe:PapayaCrabSalad",
		"Egg+FishSauce",
		"Recipe:ShrimpFriedRice",
		"Mussel",
		"Cosmetic:Lanterns",
		"Card:FriedMackerel",
		"Cosmetic:Apron",
		"Card:Monsoon",
		"Cosmetic:ShopSign",
		"Card:HighTide",
		"Cosmetic:Hat",
		"Card:RegularGuest",
		"Cosmetic:BoatPaint",
		"Cosmetic:GoldenWok",
	},
	Critic = {
		Day = 15,
		OrdersMostExpensive = true,
		PatienceMul = 0.5,
	},
	Endless = {
		ExtraGroupsPerDay = 1,
		PatienceMulPerDay = 0.98,
		FranchiseAnyTime = true,
		FranchiseKeepCards = 3,
	},
	CookingMiniGame = {
		StepSeconds = {
			2,
			3,
		},
		Kinds = {
			Chop = "tap to the beat",
			Flip = "press when the colour is right",
			Stir = "circle the stick",
		},
		GoodSpeedMul = 0.7,
		GoodTipBonus = 0.1,
		FailBurns = false,
		FailStars = 0,
		Skippable = true,
	},
	Tuning = {
		HandCapacity = 4,
		EatSeconds = 10,
		ServiceSpawnFraction = 0.8,
		CardChoiceSeconds = 20,
		SurfaceRefillPerSecond = 25,
		FishRespawnSeconds = 8,
		PromptDistance = 14,
		TickSeconds = 0.25,
		GrillSlotsBase = 1,
		PassSlots = 4,
		SummarySeconds = 30, -- the receipt stays up until everyone ticks it, at most this long (draft)
		LoseSeconds = 60, -- the losing scene (17 s) waits this long for every player to press play again
	},
	UpgradeEffects = {
		OxygenTankPerTier = 0.15,
		BagKgPerTier = 3,
		BoatHoldKgPerTier = 15,
		FinsSpeedPerTier = 0.1,
		SharpKnifeCookFasterPerTier = 0.15,
		DoorBellSecondsPerTier = 10,
		TrayPlatesByTier = {
			1,
			2,
			3,
		},
		RicePortionsByTier = {
			4,
			8,
			12,
		},
	},
}

return GameConfig
