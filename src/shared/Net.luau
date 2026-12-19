--!strict
-- Net - the ONLY networking transport for gameplay and cross-client paths.
--
-- Knit's auto-generated remotes are deliberately NOT used here. When play-mode
-- introspection is unreachable, the most primitive debuggable transport wins:
-- one folder of plain RemoteEvents, created server-side, awaited client-side,
-- every name declared in this file and nowhere else.
--
-- Server: Net.server("EventName") -> RemoteEvent (creates on first use)
-- Client: Net.client("EventName") -> RemoteEvent? (nil on timeout - callers
--         must fail inert, never error)

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "KruarimleNet"
local CLIENT_WAIT_TIMEOUT = 120 -- the server builds the whole map in KnitInit before any remote exists: wait it out

-- Every remote in the game is declared here. A name not on this list is a bug.
export type EventName =
	"Franchise" -- client -> server: (yes: boolean) open a new branch, or keep playing
	| "ChooseCard" -- client -> server: (name: string) vote for a card on the card screen, or "Skip"
	| "PlayAgain" -- client -> server: () the losing scene was seen, start over
	| "ArrangeDone" -- client -> server: () leave arrange mode
	| "Arrange" -- client -> server: (id: string, x: number, z: number, rot: number) move a shop item (morning, arranging)
	| "Unbox" -- client -> server: () put the item in your hands back in its box at your feet (shop-unbox ✅ 11)
	| "GuestArrived" -- server -> all clients: () a new group joined the door queue (bell + lucky cat)
	| "GuestsSat" -- client -> server: (tableIndex: number) every guest of that table is down on its stool
	| "KitchenZoom" -- server -> client: (slot: BasePart) empty hands clicked a grill or board with food on it: close-up on it
	| "Kitchen" -- client -> server: (action: "Flip" | "Take", slot: BasePart) in the close-up: tap flips, drag takes
	| "Sign" -- client -> server: (stroke: buffer, or nil for the whole picture); server -> clients: ("Stroke" | "All", buffer)
	| "SignOpen" -- server -> client: () the paint box was clicked: start painting the shop sign
	| "Lobby" -- client -> server: ({ seats = n } | { ready = bool } | { go = true }) the start lobby (LobbyService); seats/go host-only
	| "RideSkip" -- client -> server: () skip the opening ride (CutsceneService); the ride ends when every rider pressed
	| "Settings" -- client -> server: (settings: table) the player's settings changed (cleaned by Core/Settings, saved with the profile)
	| "ReceiptDone" -- client -> server: () the day's receipt was read (the tick)
	| "Dev" -- client -> server, Studio only: ("Stock" | "Clear" | "Lab") food into the fridge / empty board and hands / the kitchen lab (DevLabController)

local Net = {}

local function serverFolder(): Folder
	assert(RunService:IsServer(), "Net.server is server-only")
	local folder = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
	end
	return folder :: Folder
end

--- Server side: get (or create) the RemoteEvent for `name`.
function Net.server(name: EventName): RemoteEvent
	local folder = serverFolder()
	local existing = folder:FindFirstChild(name)
	if existing and existing:IsA("RemoteEvent") then
		return existing
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
	return remote
end

--- Client side: wait for the RemoteEvent for `name`. Returns nil rather than
--- erroring, so a missing remote degrades one feature instead of the client.
function Net.client(name: EventName): RemoteEvent?
	local folder = ReplicatedStorage:WaitForChild(FOLDER_NAME, CLIENT_WAIT_TIMEOUT)
	if not folder then
		warn(`[Net] no {FOLDER_NAME} folder after {CLIENT_WAIT_TIMEOUT}s`)
		return nil
	end
	local remote = folder:WaitForChild(name, CLIENT_WAIT_TIMEOUT)
	if not remote or not remote:IsA("RemoteEvent") then
		warn(`[Net] remote {name} never arrived`)
		return nil
	end
	return remote
end

return Net
