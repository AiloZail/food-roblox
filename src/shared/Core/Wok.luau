--!strict
-- The stir-fry wok (kitchen-steps ผัดกะเพราหมึก ✅): ingredients go in one at a time, each needs its tosses before the next.
-- A toss is a flick of the handle: too soft and nothing turns, too hard and food flies out (lost). Lost food is paid
-- less and may upset the guest; too much lost, or left on the fire without a toss, and it has to be cooked again.

export type Step = { Add: string, Toss: number }
export type Cfg = {
	Steps: { [string]: { Step } }, -- by dish
	FlickMin: number,
	FlickMax: number,
	FlickWild: number,
	SpillMost: number,
	RedoAt: number,
	BurnStart: number,
	BurnSeconds: number,
}
-- dish: whose steps (cfg.Steps); step: ingredients put in so far; tossed: good tosses since the last one; lost: share of
-- the food flown out (0..1)
export type Pan = { dish: string, step: number, tossed: number, lost: number, burnt: boolean }

local Wok = {}

function Wok.empty(dish: string): Pan
	return { dish = dish, step = 0, tossed = 0, lost = 0, burnt = false }
end

local function ready(pan: Pan, cfg: Cfg): boolean
	return pan.step == 0 or pan.tossed >= cfg.Steps[pan.dish][pan.step].Toss
end

--- "burnt" or "spilled" (both only fit for the trash), "done", else "cooking".
function Wok.state(pan: Pan, cfg: Cfg): string
	if pan.burnt then
		return "burnt"
	elseif pan.lost >= cfg.RedoAt then
		return "spilled"
	end
	return if pan.step == #cfg.Steps[pan.dish] and ready(pan, cfg) then "done" else "cooking"
end

--- What the wok is waiting for: an ingredient's name, "Toss", or nil (done, or spoilt).
function Wok.next(pan: Pan, cfg: Cfg): string?
	if Wok.state(pan, cfg) ~= "cooking" then
		return nil
	end
	return if ready(pan, cfg) then cfg.Steps[pan.dish][pan.step + 1].Add else "Toss"
end

--- Put `what` in; nil when it is not its turn.
function Wok.add(pan: Pan, what: string, cfg: Cfg): Pan?
	if Wok.next(pan, cfg) ~= what or what == "Toss" then
		return nil
	end
	return { dish = pan.dish, step = pan.step + 1, tossed = 0, lost = pan.lost, burnt = false }
end

--- How hard a flick is: "soft" (no toss), "good", or "hard" with the share of the food it throws out.
function Wok.flick(speed: number, cfg: Cfg): (string, number)
	if speed < cfg.FlickMin then
		return "soft", 0
	elseif speed <= cfg.FlickMax then
		return "good", 0
	end
	local wild = math.min((speed - cfg.FlickMax) / (cfg.FlickWild - cfg.FlickMax), 1)
	return "hard", wild * cfg.SpillMost
end

--- A flick of the handle. A hard one turns the food too, what is left of it.
function Wok.toss(pan: Pan, speed: number, cfg: Cfg): Pan
	local how, lost = Wok.flick(speed, cfg)
	if how == "soft" or pan.step == 0 then
		return pan
	end
	return {
		dish = pan.dish,
		step = pan.step,
		tossed = pan.tossed + 1,
		lost = math.min(pan.lost + lost, 1),
		burnt = pan.burnt,
	}
end

--- 0 .. 1: how burnt the food looks after `idle` seconds on the fire without a toss (1 = burnt).
function Wok.burn(idle: number, cfg: Cfg): number
	return math.clamp((idle - cfg.BurnStart) / (cfg.BurnSeconds - cfg.BurnStart), 0, 1)
end

--- What a plate that lost some of its food is paid.
function Wok.pay(price: number, lost: number): number
	return math.floor(price * (1 - math.clamp(lost, 0, 1)) + 0.5)
end

--- Where `what` goes in a dish's steps (1..), or nil.
function Wok.stepOf(dish: string, what: string, cfg: Cfg): number?
	for i, s in cfg.Steps[dish] do
		if s.Add == what then
			return i
		end
	end
	return nil
end

--- Does the guest mind? As likely as the share that is missing; `roll` is 0..1.
function Wok.upset(lost: number, roll: number): boolean
	return roll < lost
end

return Wok
