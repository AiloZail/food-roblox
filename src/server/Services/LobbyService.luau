--!strict
-- LobbyService - the start lobby (design/lobby-balance.md): the first player is the host (crown),
-- the host picks the seats (1..4), everyone else ticks ready, the host's go starts the run.
-- DayCycleService:_lobby() opens it at server start and after a lost run; late joiners mid-run just join.
--
-- GameState attributes for the UI: LobbySeats, LobbyHost (UserId, 0 = none), LobbyReady (JSON UserIds).
-- Studio test hook: ServerStorage.DevLobby:Invoke(msg, userId?) acts as that player (default the host),
-- msg = { seats = n } | { ready = bool } | { go = true } | {} ; returns the lobby state as a table.

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Net = require(ReplicatedStorage.Shared.Net)
local LC = require(ReplicatedStorage.Shared.Config.Lobby)
local Lobby = require(ReplicatedStorage.Shared.Core.Lobby)

local LobbyService = Knit.CreateService({ Name = "LobbyService" })

function LobbyService:KnitInit()
	self.Order = {} :: { number } -- UserIds in join order
	self.Host = nil :: number?
	self.Seats = LC.DefaultSeats
	self.Ready = {} :: { [number]: boolean }
	self.Open = false
	self._go = Instance.new("BindableEvent")
end

function LobbyService:KnitStart()
	self.State = Knit.GetService("RunStateService").State :: Folder
	local function added(p: Player)
		if not table.find(self.Order, p.UserId) then
			table.insert(self.Order, p.UserId)
		end
		self:_publish()
	end
	Players.PlayerAdded:Connect(added)
	for _, p in Players:GetPlayers() do
		added(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		local i = table.find(self.Order, p.UserId)
		if i then
			table.remove(self.Order, i)
		end
		self.Ready[p.UserId] = nil
		self:_publish()
	end)
	Net.server("Lobby").OnServerEvent:Connect(function(p: Player, msg: unknown)
		self:_handle(p.UserId, msg)
	end)

	if game:GetService("RunService"):IsStudio() then
		local dev = Instance.new("BindableFunction")
		dev.Name = "DevLobby"
		dev.OnInvoke = function(msg: unknown, userId: number?)
			self:_handle(userId or self.Host or 0, msg or {})
			return {
				open = self.Open,
				seats = self.Seats,
				host = self.Host,
				players = table.clone(self.Order),
				ready = table.clone(self.Ready),
			}
		end
		dev.Parent = game:GetService("ServerStorage")
	end
end

--- One client message; every value is checked here (trust boundary).
function LobbyService:_handle(userId: number, msg: unknown)
	if not self.Open or type(msg) ~= "table" or not table.find(self.Order, userId) then
		return
	end
	local m = msg :: any
	if type(m.ready) == "boolean" then
		self.Ready[userId] = m.ready or nil
	end
	if userId == self.Host then
		local seats = m.seats
		if type(seats) == "number" and seats == seats then -- seats == seats drops NaN
			self.Seats = Lobby.seats(seats, #self.Order, LC.MinSeats, LC.MaxSeats)
		end
		if m.go == true and Lobby.canStart(self.Seats, self.Order, self.Ready, self.Host) then
			self.Open = false
			self._go:Fire()
		end
	end
	self:_publish()
end

function LobbyService:_publish()
	self.Host = Lobby.host(self.Order, self.Host)
	self.Seats = Lobby.seats(self.Seats, #self.Order, LC.MinSeats, LC.MaxSeats)
	local ready = {}
	for _, u in self.Order do
		if self.Ready[u] then
			table.insert(ready, u)
		end
	end
	self.State:SetAttribute("LobbySeats", self.Seats)
	self.State:SetAttribute("LobbyHost", self.Host or 0)
	self.State:SetAttribute("LobbyReady", HttpService:JSONEncode(ready))
end

--- Yields until the host's go starts the run. Everyone's ready is cleared on each opening.
function LobbyService:Wait()
	self.Ready = {}
	self.Open = true
	self:_publish()
	self._go.Event:Wait()
end

return LobbyService
