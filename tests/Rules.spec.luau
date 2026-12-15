--!strict
-- Specs for the rules the designer argued about. Paths are relative to tests/.
local C = require("../src/shared/Config/GameConfig")
local Stars = require("../src/shared/Core/Stars")
local Dive = require("../src/shared/Core/Dive")
local Recipes = require("../src/shared/Core/Recipes")
local Forecast = require("../src/shared/Core/Forecast")
local Economy = require("../src/shared/Core/Economy")

local function fixed(v: number): (number, number) -> number
	return function(lo: number, hi: number): number
		return math.clamp(v, lo, hi)
	end
end

local all = { GrilledShrimp = true, SaltCrustedSeaBass = true, BasilSquid = true }

return {
	-- Stars ---------------------------------------------------------------
	["day 3 is protected: a walkout at 0 stars stays at 0"] = function()
		local s = Stars.apply(0, C.Stars.Walkout, 3, C.Stars)
		assert(s == 0, `got {s}`)
		assert(not Stars.isGameOver(s, 3, C.Stars))
	end,
	["day 4: a walkout at 0 stars goes negative and ends the run"] = function()
		local s = Stars.apply(0, C.Stars.Walkout, 4, C.Stars)
		assert(s < 0, `got {s}`)
		assert(Stars.isGameOver(s, 4, C.Stars))
	end,
	["exactly 0 stars on day 4 is still alive"] = function()
		assert(not Stars.isGameOver(0, 4, C.Stars))
	end,
	["stars cap at max"] = function()
		assert(Stars.apply(4.8, 1, 9, C.Stars) == C.Stars.Max)
	end,
	["quota rounds up: 60% of 5 customers is 3, of 6 is 4"] = function()
		assert(Stars.quotaRequired(5, 1, C.QuotaServedFraction) == 3)
		assert(Stars.quotaRequired(6, 1, C.QuotaServedFraction) == 4)
	end,
	["quota steps to 70% on day 6 and 80% on day 11"] = function()
		assert(Stars.quotaFraction(5, C.QuotaServedFraction) == 0.6)
		assert(Stars.quotaFraction(6, C.QuotaServedFraction) == 0.7)
		assert(Stars.quotaFraction(11, C.QuotaServedFraction) == 0.8)
	end,
	["close: met quota with no walkouts is +1, missed with walkouts is -1"] = function()
		assert(Stars.closeDelta(3, 3, 0, C.Stars) == 1)
		assert(Stars.closeDelta(2, 3, 1, C.Stars) == -1)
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
	["two players get 1.5x groups"] = function()
		assert(Forecast.groupCount(1, 2, C.Customers, C.Endless, 15) == 6)
	end,
	["endless day 16 adds a group and shortens patience"] = function()
		local g15 = Forecast.groupCount(15, 1, C.Customers, C.Endless, 15)
		assert(Forecast.groupCount(16, 1, C.Customers, C.Endless, 15) == g15 + 1)
		assert(Forecast.patience(1, 16, C.Customers, C.Endless, 15) < 60)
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
	["xp: 100 at level 1 reaches level 2 with 0 left"] = function()
		local lv, xp = Economy.addXp(1, 0, 100, 100, 20)
		assert(lv == 2 and xp == 0, `{lv} {xp}`)
	end,
	["xp carries over multiple levels"] = function()
		local lv, xp = Economy.addXp(1, 0, 350, 100, 20) -- 100 + 200, 50 left
		assert(lv == 3 and xp == 50, `{lv} {xp}`)
	end,
	["card multipliers stack"] = function()
		local m = Economy.cardMul({ "TouristSeason", "TouristSeason" }, C.Cards.Event, "MoneyMul")
		assert(math.abs(m - 1.44) < 1e-9)
	end,
	["offer never includes a card needing a missing recipe or one already held"] = function()
		local o = Economy.offer({ "Monsoon" }, C.Cards, C.Recipes, fixed(1))
		assert(#o == 2)
		for _, n in o do
			assert(n ~= "NeighbourAuntie" and n ~= "Monsoon", n)
		end
	end,
}
