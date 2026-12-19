--!strict
-- The seafood dip at the blender (design/prompts/79-seafood-dip.md, picture refs/food/seafood-dip-blend-states-v2.jpg):
-- the steps go in order (chillies and garlic in, blend, lime, fish sauce and sugar in, a short blend, pour into the pot).
-- A blend is held: let go after `Good` and it is smooth, let go early and hold again, held to `Over` the lid pops.

export type Window = { Good: number, Over: number }
export type Cfg = { Steps: { string }, Blends: { [string]: Window } }

local Dip = {}

--- The step after `done` steps, or nil when the dip is in the pot.
function Dip.next(done: number, cfg: Cfg): string?
	return cfg.Steps[done + 1]
end

--- A held blend of `held` seconds in all: "short" (hold on), "good" (let go now), "over" (the lid pops).
function Dip.blend(held: number, w: Window): string
	return if held >= w.Over then "over" elseif held >= w.Good then "good" else "short"
end

return Dip
