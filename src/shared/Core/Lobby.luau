--!strict
-- Pure lobby rules. Players are UserIds, `players` is in join order.

local Lobby = {}

--- The host stays while in the server; otherwise the longest-staying player takes over.
function Lobby.host(players: { number }, current: number?): number?
	if current and table.find(players, current) then
		return current
	end
	return players[1]
end

--- Seats the host may pick: whole number in min..max, never below the players already here.
function Lobby.seats(want: number, playerCount: number, min: number, max: number): number
	return math.max(math.min(math.floor(want), max), math.min(playerCount, max), min)
end

--- Go works when the truck is full and every non-host is ready (the host's go is the host's ready).
function Lobby.canStart(
	seats: number,
	players: { number },
	ready: { [number]: boolean },
	host: number?
): boolean
	if #players ~= seats then
		return false
	end
	for _, u in players do
		if u ~= host and not ready[u] then
			return false
		end
	end
	return true
end

return Lobby
