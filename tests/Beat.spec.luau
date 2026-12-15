--!strict
-- Tapping on the beat: steady taps count, hammering never does, one early tap costs one beat.
local Beat = require("../src/shared/Core/Beat")

local CFG = { Period = 0.75, Window = 0.15 }

local function play(times: { number }): (number, number)
	local b = Beat.new()
	local hits, misses = 0, 0
	for _, t in times do
		b.t = t
		local r = Beat.tap(b, CFG)
		hits += if r == "hit" then 1 else 0
		misses += if r == "miss" then 1 else 0
	end
	return hits, misses
end

return {
	["a tap on every beat counts every time, also a little off"] = function()
		local hits, misses = play({ 0.75, 1.6, 2.15, 3.0 })
		assert(hits == 4 and misses == 0, `{hits} {misses}`)
	end,
	["hammering never counts"] = function()
		for _, every in { 0.05, 0.1, 0.17, 0.25 } do
			local times = {}
			for t = every, 20, every do
				table.insert(times, t)
			end
			local hits = play(times)
			assert(hits == 0, `every {every}: {hits}`)
		end
	end,
	["an early tap loses the next beat only"] = function()
		local hits = play({ 0.4, 0.75, 1.5 })
		assert(hits == 1, tostring(hits))
	end,
	["two taps on one beat count once and are no miss"] = function()
		local hits, misses = play({ 0.7, 0.8 })
		assert(hits == 1 and misses == 0)
	end,
	["nothing counts before the first beat comes near"] = function()
		local b = Beat.new()
		assert(not Beat.open(b, CFG) and Beat.ring(b, CFG) == 1)
	end,
	["the ring is red only while the coming beat is lost"] = function()
		local b = Beat.new()
		b.t = 0.3
		Beat.tap(b, CFG)
		assert(Beat.lost(b, CFG))
		b.t = 1.1
		assert(not Beat.lost(b, CFG))
	end,
}
