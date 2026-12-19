--!strict
-- The start lobby (design/lobby-balance.md, user 2026-12-18): 1-4 players per shop, the host picks
-- the seats on the truck, everyone ticks ready, the host's go starts day 1.

local Lobby = {
	MinSeats = 1,
	MaxSeats = 4, -- also set the place's max players to this (Game Settings), a script cannot
	DefaultSeats = 1, -- raised to the player count as people join
	RideMaxSeconds = 40, -- Phase "Departing": day 1 waits for GameState.RideDone (truck cutscene), at most this long
}

return Lobby
