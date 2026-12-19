--!strict
-- The start lobby: host hand-over, seat limits, when the host's go starts the run.
local Lobby = require("../src/shared/Core/Lobby")

return {
	["the host stays, and the next in join order takes over when the host leaves"] = function()
		assert(Lobby.host({ 1, 2, 3 }, nil) == 1)
		assert(Lobby.host({ 1, 2, 3 }, 2) == 2)
		assert(Lobby.host({ 2, 3 }, 1) == 2)
		assert(Lobby.host({}, 1) == nil)
	end,
	["seats are whole, 1..4, and never below the players here"] = function()
		assert(Lobby.seats(3, 1, 1, 4) == 3)
		assert(Lobby.seats(1, 3, 1, 4) == 3)
		assert(Lobby.seats(9, 1, 1, 4) == 4)
		assert(Lobby.seats(-5, 0, 1, 4) == 1)
		assert(Lobby.seats(2.7, 1, 1, 4) == 2)
		assert(Lobby.seats(1, 6, 1, 4) == 4)
		assert(Lobby.seats(math.huge, 1, 1, 4) == 4)
	end,
	["solo: one seat, the host's go starts"] = function()
		assert(Lobby.canStart(1, { 7 }, {}, 7))
	end,
	["go waits for a full truck"] = function()
		assert(not Lobby.canStart(3, { 1, 2 }, { [2] = true }, 1))
	end,
	["go waits for everyone else to be ready"] = function()
		assert(not Lobby.canStart(2, { 1, 2 }, {}, 1))
		assert(Lobby.canStart(2, { 1, 2 }, { [2] = true }, 1))
		-- a host who left the ready list still needs the others
		assert(not Lobby.canStart(3, { 1, 2, 3 }, { [1] = true, [2] = true }, 1))
	end,
}
