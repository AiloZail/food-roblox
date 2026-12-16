--!strict
-- CardFacts - what a card does, as pictures and numbers from the real config (GDD 4: no words): the sign under the card you
-- point at. A fact = the pictures `a` (assets/icons), the number `t`, and whether it helps (1), hurts (-1) or is plain (0).

local CardFacts = {}

export type Fact = { a: { string }, t: string, g: number }

local GUEST, COIN, CLOCK, SHOP = "ev_guest3", "ev_coin", "act_Wait", "card_MorningMarket"

local function signed(n: number, unit: string?): string
	return `{if n < 0 then "-" else "+"}{math.abs(n)}{unit or ""}`
end

local function percent(mul: number): string
	return signed(math.round((mul - 1) * 100), "%")
end

-- key in Cards.Event, its pictures, how its value reads, and whether more of it is good
type Reading = { key: string, a: { string }, read: (number) -> string, good: (number) -> boolean }
local function more(n: number): boolean
	return n > 0
end
local function over(n: number): boolean
	return n > 1
end
local EVENT: { Reading } = {
	{ key = "CustomerMul", a = { GUEST }, read = percent, good = over },
	{ key = "GroupSizeBonus", a = { "item_Table", GUEST }, read = signed :: any, good = more },
	{ key = "MoneyMul", a = { COIN }, read = percent, good = over },
	{ key = "HotDishMoneyMul", a = { "card_TomYumGoong", COIN }, read = percent, good = over },
	{ key = "TipMul", a = { "ev_heart", COIN }, read = percent, good = over },
	{ key = "PatienceMul", a = { GUEST, CLOCK }, read = percent, good = over },
	{
		key = "MarketPriceMul",
		a = { SHOP, COIN },
		read = percent,
		good = function(n)
			return n < 1
		end,
	},
	{ key = "MorningSecondsDelta", a = { "ev_sun", CLOCK }, read = signed :: any, good = more },
	{
		key = "InfinitePatienceGroups",
		a = { GUEST, CLOCK },
		read = function()
			return "∞"
		end,
		good = more,
	},
	{
		key = "Forgive",
		a = { "ev_cloud" },
		read = function(n)
			return signed(-n)
		end,
		good = more,
	},
}

function CardFacts.event(event: { [string]: any }): { Fact }
	local out = {}
	for _, r in EVENT do
		local v = event[r.key]
		if v then
			table.insert(out, { a = r.a, t = r.read(v), g = if r.good(v) then 1 else -1 })
		end
	end
	return out
end

--- One more tier of `key` (now at `tier`; for ShopLevel the level), and what it costs at the stall.
function CardFacts.equipment(key: string, tier: number, cost: number, cfg: any): { Fact }
	local E = cfg.UpgradeEffects
	local a, t
	if key == "ShopLevel" then
		a = { "item_Table" }
		t = signed(cfg.ShopLevels[tier + 1].Tables - cfg.ShopLevels[tier].Tables)
	elseif key == "Tray" then
		a = { "card_Tray" }
		t = signed(E.TrayPlatesByTier[tier + 2] - E.TrayPlatesByTier[tier + 1])
	elseif key == "RiceCookerBig" then
		a = { "item_SteamedRice" }
		t = signed(E.RicePortionsByTier[tier + 2] - E.RicePortionsByTier[tier + 1])
	elseif key == "DoorBell" then
		a, t = { GUEST, CLOCK }, signed(E.DoorBellSecondsPerTier)
	elseif key == "SharpKnife" then
		a, t = { "card_SharpKnife" }, signed(math.round(E.SharpKnifeCookFasterPerTier * 100), "%")
	else
		a, t = { "item_CharcoalGrill" }, "+1"
	end
	return { { a = a, t = t, g = 1 }, { a = { SHOP, COIN }, t = tostring(cost), g = 0 } }
end

--- A new dish: what it sells for, all that goes in it, and the stove it needs when the shop has none (`stove` = its price).
function CardFacts.dish(recipe: any, stove: number?): { Fact }
	local goods = {}
	for _, list in { recipe.Ingredients, recipe.Extras or {} } do
		for _, item in list do
			table.insert(goods, `item_{item}`)
		end
	end
	local out: { Fact } = {
		{ a = { COIN }, t = signed(recipe.Price), g = 1 },
		{ a = goods, t = "", g = 0 },
	}
	if stove then
		table.insert(
			out,
			{ a = { SHOP, `item_{recipe.RequiresAppliance}` }, t = tostring(stove), g = 0 }
		)
	end
	return out
end

--- What one more of `key` from the morning stall does (the big card you read there, prompt 58): a decoration adds to
--- the tip, a plate set adds plates, a card's equipment says what its card says, anything else is one more of it.
function CardFacts.stall(key: string, tier: number, cfg: any): { Fact }
	if cfg.Decor.Items[key] then
		return {
			{
				a = { "ev_heart", COIN },
				t = signed(math.round(cfg.Decor.TipPerPiece * 100), "%"),
				g = 1,
			},
		}
	elseif key == "PlateSet" then
		return { { a = { "item_PlateSet" }, t = signed(cfg.Plates.PerSet), g = 1 } }
	elseif table.find(cfg.Cards.Equipment, key) then
		return { CardFacts.equipment(key, tier, 0, cfg)[1] }
	end
	return { { a = { `item_{key}` }, t = "+1", g = 1 } }
end

return CardFacts
