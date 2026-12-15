--!strict
-- The soup pot (design/prompts/41-tom-yum.md ✅ steps B, each taken from real recipes): the steps are done in order and some
-- have to boil before the next. Left on the fire too long after that it boils over and is thrown away. Off the fire it waits.

export type Step = { Add: string, Boil: number? }
export type Cfg = { Steps: { Step }, FoamStart: number, RuinSeconds: number }
export type Pot = { step: number, ruined: boolean } -- step: how many are done

local Pot = {}

local function boil(pot: Pot, cfg: Cfg): number
	local s = cfg.Steps[pot.step]
	return s and s.Boil or 0
end

--- "ruined" (only fit to pour away), "done" (ladle it out), else "cooking".
function Pot.state(pot: Pot, cfg: Cfg): string
	return if pot.ruined then "ruined" elseif pot.step >= #cfg.Steps then "done" else "cooking"
end

--- 0..1: how far the last thing put in is cooked, `t` seconds after it.
function Pot.cooked(pot: Pot, t: number, cfg: Cfg): number
	local need = boil(pot, cfg)
	return if need > 0 then math.clamp(t / need, 0, 1) else 1
end

--- What it waits for: a step's name, "Wait" (it has to boil first), or nil (done, or ruined).
function Pot.next(pot: Pot, t: number, cfg: Cfg): string?
	if Pot.state(pot, cfg) ~= "cooking" then
		return nil
	end
	return if t < boil(pot, cfg) then "Wait" else cfg.Steps[pot.step + 1].Add
end

--- Do `what`; nil when it is not its turn.
function Pot.add(pot: Pot, what: string, t: number, cfg: Cfg): Pot?
	if what == "Wait" or Pot.next(pot, t, cfg) ~= what then
		return nil
	end
	return { step = pot.step + 1, ruined = false }
end

--- Is the fire on? From the first thing in until the step "Off".
function Pot.hot(pot: Pot, cfg: Cfg): boolean
	if pot.step == 0 then
		return false
	end
	for i = 1, pot.step do
		if cfg.Steps[i].Add == "Off" then
			return false
		end
	end
	return true
end

--- 0..1: how near it is to boiling over (1 = ruined), `t` seconds after the last step.
function Pot.foam(pot: Pot, t: number, cfg: Cfg): number
	if not Pot.hot(pot, cfg) then
		return 0
	end
	local over = t - boil(pot, cfg)
	return math.clamp((over - cfg.FoamStart) / (cfg.RuinSeconds - cfg.FoamStart), 0, 1)
end

return Pot
