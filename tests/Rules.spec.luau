--!strict
-- Specs for the rules the designer argued about. Paths are relative to tests/.
local C = require("../src/shared/Config/GameConfig")
local Strikes = require("../src/shared/Core/Strikes")
local Dive = require("../src/shared/Core/Dive")
local Recipes = require("../src/shared/Core/Recipes")
local Forecast = require("../src/shared/Core/Forecast")
local Cards = require("../src/shared/Core/Cards")
local CardFacts = require("../src/shared/Core/CardFacts")
local Economy = require("../src/shared/Core/Economy")

local function fixed(v: number): (number, number) -> number
	return function(lo: number, hi: number): number
		return math.clamp(v, lo, hi)
	end
end

local all = { GrilledShrimp = true, SaltCrustedSeaBass = true, BasilSquid = true }

return {
	-- Losing --------------------------------------------------------------
	["day 1 is practice: a walkout there is not counted"] = function()
		assert(Strikes.add(0, 1, C.Lose) == 0)
		assert(Strikes.add(0, 2, C.Lose) == 1)
	end,
	["the third walkout of the run loses it"] = function()
		assert(not Strikes.lost(2, C.Lose))
		assert(Strikes.lost(3, C.Lose))
	end,
	["what the losing scene shows: angry guests before an empty purse"] = function()
		assert(Strikes.cause(3, true, C.Lose) == "Angry")
		assert(Strikes.cause(2, true, C.Lose) == "Money")
		assert(Strikes.cause(2, false, C.Lose) == nil)
	end,
	["the cheapest dish counts what is in stock, extras too"] = function()
		local function price(item: string): number
			return C.Market[item]
		end
		local menu = { "GrilledShrimp", "SaltCrustedSeaBass" }
		assert(Recipes.cheapest(menu, C.Recipes, {}, price) == 7)
		assert(Recipes.cheapest(menu, C.Recipes, { Shrimp = 1 }, price) == 0)
		assert(Recipes.cheapest(menu, C.Recipes, { Shrimp = 0, SeaBass = 2 }, price) == 3)
		assert(Recipes.cheapest({ "BasilSquid" }, C.Recipes, { Squid = 1, Chili = 1 }, price) == 4)
	end,

	-- Dive ----------------------------------------------------------------
	["zone boundaries: 29.9 shallow, 30 reef, 70 deep, below the map still deep"] = function()
		assert(Dive.zoneFor(29.9, C.Zones) == "Shallow")
		assert(Dive.zoneFor(30, C.Zones) == "Reef")
		assert(Dive.zoneFor(70, C.Zones) == "Deep")
		assert(Dive.zoneFor(500, C.Zones) == "Deep")
	end,
	["deep drains faster than shallow and never below zero"] = function()
		local s = Dive.drain(100, 1, "Shallow", C.Oxygen, 1)
		local d = Dive.drain(100, 1, "Deep", C.Oxygen, 1)
		assert(d < s)
		assert(Dive.drain(1, 10, "Deep", C.Oxygen, 1) == 0)
	end,
	["warnings fire at 30% then 10%"] = function()
		assert(Dive.warnLevel(31, 100, C.Oxygen.WarnFractions) == 0)
		assert(Dive.warnLevel(30, 100, C.Oxygen.WarnFractions) == 1)
		assert(Dive.warnLevel(10, 100, C.Oxygen.WarnFractions) == 2)
	end,
	["bag accepts exactly up to capacity"] = function()
		assert(Dive.canCarry(9.5, 0.5, 10))
		assert(not Dive.canCarry(9.5, 1, 10))
	end,
	["deposit keeps what does not fit in the hold"] = function()
		local moved, left =
			Dive.deposit({ { name = "SeaBass", kg = 2 }, { name = "Shrimp", kg = 0.5 } }, 29, 30)
		assert(#moved == 1 and moved[1].name == "Shrimp")
		assert(#left == 1 and left[1].name == "SeaBass")
	end,

	-- Recipes -------------------------------------------------------------
	["order of ingredients does not matter"] = function()
		local r = Recipes.match({ "Salt", "SeaBass" }, "CharcoalGrill", all, C.Recipes)
		assert(r == "SaltCrustedSeaBass", tostring(r))
	end,
	["a recipe is not matched at the wrong station"] = function()
		assert(Recipes.match({ "Shrimp" }, "Wok", all, C.Recipes) == nil)
	end,
	["extra ingredient breaks a match and is not a prefix"] = function()
		assert(Recipes.match({ "Shrimp", "Shrimp" }, "CharcoalGrill", all, C.Recipes) == nil)
		assert(not Recipes.isPrefix({ "Shrimp", "Shrimp" }, "CharcoalGrill", all, C.Recipes))
	end,
	["partial wok contents are a prefix"] = function()
		assert(Recipes.isPrefix({ "Squid", "Chili" }, "Wok", all, C.Recipes))
	end,
	["the board asks for what the hands are closest to"] = function()
		local needs = {
			Skewer = { "Shrimp" },
			Fish = { "SeaBass", "Salt" },
			Basil = { "Squid", "HolyBasil", "Chili" },
		}
		local function is(hand: { string }, kind: string?, lack: string?)
			local k, l = Recipes.nearest(hand, needs)
			assert(k == kind and l == lack, `{table.concat(hand, "+")}: {k} {l}`)
		end
		is({}, nil, nil)
		is({ "Lime" }, nil, nil)
		is({ "Squid" }, "Basil", "HolyBasil")
		is({ "Squid", "Chili", "Shrimp" }, "Basil", "HolyBasil")
		is({ "Chili", "HolyBasil", "Squid" }, "Basil", nil)
		is({ "Salt" }, "Fish", "SeaBass")
		is({ "Shrimp", "Shrimp" }, "Skewer", nil)
		needs.TomYum = { "Shrimp", "Lime", "Chili" }
		is({ "Shrimp" }, "Skewer", nil)
		is({ "Shrimp", "Lime" }, "TomYum", "Chili")
		is({ "Chili" }, "Basil", "Squid") -- even: by name, the same on server and client
	end,
	["basil squid is off the menu until the wok burner is owned"] = function()
		local menu = Recipes.menu(all, {}, C.Recipes)
		assert(not table.find(menu, "BasilSquid"))
		menu = Recipes.menu(all, { WokBurner = 1 }, C.Recipes)
		assert(table.find(menu, "BasilSquid"))
	end,

	-- Forecast ------------------------------------------------------------
	["day 1 solo is GroupsDay1, day 15 is GroupsDay15"] = function()
		assert(Forecast.groupCount(1, 1, C.Customers, C.Endless, 15) == C.Customers.GroupsDay1)
		assert(Forecast.groupCount(15, 1, C.Customers, C.Endless, 15) == C.Customers.GroupsDay15)
	end,
	["more players get more groups by PlayerCountMultiplier"] = function()
		local m = C.Customers.PlayerCountMultiplier
		for n = 2, 4 do
			local want = math.floor(C.Customers.GroupsDay1 * m[n] + 0.5)
			assert(Forecast.groupCount(1, n, C.Customers, C.Endless, 15) == want)
		end
	end,
	["endless day 16 adds a group and shortens patience"] = function()
		local g15 = Forecast.groupCount(15, 1, C.Customers, C.Endless, 15)
		assert(Forecast.groupCount(16, 1, C.Customers, C.Endless, 15) == g15 + 1)
		assert(
			Forecast.patience(16, C.Customers, C.Endless, 15) < C.Customers.PatienceSecondsPerStage
		)
	end,
	["waiting for food grows with every dish ordered"] = function()
		local one = Forecast.patience(1, C.Customers, C.Endless, 15, { "GrilledShrimp" }, C.Recipes)
		local two = Forecast.patience(
			1,
			C.Customers,
			C.Endless,
			15,
			{ "GrilledShrimp", "SteamedRice" },
			C.Recipes
		)
		assert(one == C.Customers.WaitFoodBaseSeconds + C.Recipes.GrilledShrimp.WaitSeconds)
		assert(two == one + C.Recipes.SteamedRice.WaitSeconds)
	end,
	["group size capped at 4 even with a bonus"] = function()
		local gs = Forecast.groups(1, 4, 1, { "GrilledShrimp" }, C.Recipes, fixed(4))
		assert(gs[1].size == 4 and #gs[1].orders == 4)
	end,
	["board never shows a negative dish count"] = function()
		local gs = Forecast.groups(1, 1, 0, { "GrilledShrimp" }, C.Recipes, fixed(1))
		local b = Forecast.board(gs, 1, fixed(-5))
		assert(b.GrilledShrimp == 0)
	end,
	["tip is zero with no patience left and half price at full"] = function()
		assert(Forecast.tip(20, 0, 0.5) == 0)
		assert(Forecast.tip(20, 1, 0.5) == 10)
	end,

	-- Economy -------------------------------------------------------------
	["next tier cost and maxed tier"] = function()
		assert(Economy.nextCost({ 60, 150 }, 0) == 60)
		assert(Economy.nextCost({ 60, 150 }, 2) == nil)
	end,
	["no chef level and no tray upgrade: the tray always carries the same plates (user 2026-12-17)"] = function()
		local G = C :: any
		assert(G.ChefUnlocks == nil and G.ChefXp == nil and G.Shop.Appliances.Tray == nil)
		assert(C.Tuning.TrayPlates == 4 and not table.find(C.Cards.Equipment, "Tray"))
	end,
	["decor adds a little tip each, up to the cap, and nothing else counts"] = function()
		local D = C.Decor
		assert(Economy.luxury({ SharpKnife = 2 }, D.Items, D.TipPerPiece, D.TipMax) == 0)
		local two =
			Economy.luxury({ DecorCactus = 1, DecorArch = 1, SharpKnife = 1 }, D.Items, 0.02, 0.2)
		assert(math.abs(two - 0.04) < 1e-9, `{two}`)
		local all = {}
		for key in D.Items do
			all[key] = 1
		end
		assert(Economy.luxury(all, D.Items, D.TipPerPiece, D.TipMax) == D.TipMax)
	end,
	["a sale is cheaper, a fake sale never is, a gift keeps the price"] = function()
		local P = C.Promo
		assert(Economy.promoPrice(70, "Sale", 1, P) < 70)
		for _, mul in P.FakeMuls do
			assert(mul >= 1 and Economy.promoPrice(70, "Fake", mul, P) >= 70)
		end
		assert(
			Economy.promoPrice(70, "Gift", 1, P) == 70
				and Economy.promoPrice(70, "None", 1, P) == 70
		)
	end,
	["card multipliers stack"] = function()
		local m = Economy.cardMul({ "TouristSeason", "TouristSeason" }, C.Cards.Event, "MoneyMul")
		assert(math.abs(m - 1.44) < 1e-9)
	end,
	["special cards: none held twice, making up only after a walkout"] = function()
		local pool = Cards.special(C.Cards.Event, { "Monsoon" }, 0, C.Recipes)
		assert(
			not pool.Monsoon and not pool.NeighbourAuntie and not pool.MakeUp and pool.LongHoliday
		)
		assert(Cards.special(C.Cards.Event, {}, 1, C.Recipes).MakeUp)
	end,
	["a draw gives different cards, fewer when the pool runs out"] = function()
		local d = Cards.draw({ A = 1, B = 1, C = 0 }, 3, fixed(1))
		assert(#d == 2 and d[1] == "A" and d[2] == "B")
		assert(Cards.draw({ A = 1, B = 3 }, 1, fixed(2))[1] == "B") -- 3 of 4 rolls
	end,
	["the seller brings what was picked and the burner a known recipe needs, not what is bought out"] = function()
		local known = { GrilledShrimp = true, BasilSquid = true }
		local pool = Cards.seller({ SharpKnife = 2, DoorBell = 1 }, known, C.Recipes, function(key)
			return key ~= "DoorBell"
		end)
		assert(pool.SharpKnife == 2 and pool.WokBurner == 1 and not pool.DoorBell)
	end,
	["the dearer a thing, the rarer on the stall"] = function()
		local R = C.Shop.Rarity
		assert(
			Cards.rarity(30, R) > Cards.rarity(70, R) and Cards.rarity(70, R) > Cards.rarity(300, R)
		)
		assert(Cards.rarity(300, R) > 0) -- nothing is never on sale
	end,
	["the market sells what the known recipes use, rice always"] = function()
		local goods = Recipes.goods({ GrilledShrimp = true }, C.Recipes)
		assert(goods.Shrimp and goods.Rice and not goods.Garlic)
		assert(Recipes.goods({ BasilSquid = true }, C.Recipes).Garlic)
	end,
	["the stall's big card says what one more does"] = function()
		local key = next(C.Decor.Items) :: string
		assert(CardFacts.stall(key, 0, C)[1].t == `+{math.round(C.Decor.TipPerPiece * 100)}%`)
		assert(CardFacts.stall("PlateSet", 1, C)[1].t == `+{C.Plates.PerSet}`)
		assert(
			CardFacts.stall("SharpKnife", 0, C)[1].t
				== CardFacts.equipment("SharpKnife", 0, 0, C)[1].t
		)
		assert(CardFacts.stall("WokBurner", 0, C)[1].t == "+1")
	end,
	["a card's sign reads the real numbers"] = function()
		local f = CardFacts.event(C.Cards.Event.TouristSeason)
		assert(#f == 3 and f[1].t == "+30%" and f[3].t == "-15%" and f[3].g == -1)
		f = CardFacts.event(C.Cards.Event.MorningMarket)
		assert(f[1].t == "-30%" and f[1].g == 1 and f[2].t == "-30" and f[2].g == -1)
		for name, event in C.Cards.Event do -- every card that can come up says something
			assert(event.FreeRice or #CardFacts.event(event) > 0, name)
		end
		for _, key in C.Cards.Equipment do
			local tiers = if key == "ShopLevel" then nil else (C.Shop.Appliances :: any)[key].Tiers
			local first, last = 0, if tiers then #tiers - 1 else #C.ShopLevels - 1
			if key == "ShopLevel" then
				first = 1
			end
			for tier = first, last do
				assert(CardFacts.equipment(key, tier, 9, C)[2].t == "9", key)
			end
		end
		f = CardFacts.dish(C.Recipes.BasilSquid, 80)
		assert(f[1].t == "+50" and #f[2].a == 4 and f[3].t == "80")
	end,
	["the most votes win, an even vote is by lot"] = function()
		assert(Cards.winner({ "A", "B", "B" }, fixed(1)) == "B")
		assert(Cards.winner({ "A", "B" }, fixed(1)) == "A")
		assert(Cards.winner({ "A", "B" }, fixed(2)) == "B")
		assert(Cards.winner({}, fixed(1)) == nil)
	end,
	["every card can be drawn from what exists"] = function()
		for _, key in C.Cards.Equipment do
			assert(key == "ShopLevel" or (C.Shop.Appliances :: any)[key], key)
		end
	end,
}
