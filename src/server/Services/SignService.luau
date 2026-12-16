--!strict
-- SignService - the shop sign the players paint (GDD 12): its wooden board, and the one true copy of the picture. A painter's
-- strokes come in over Net "Sign", are checked, painted here and sent on to everyone; whoever joins gets the whole picture.
-- What is drawn is not judged. shortcut: the picture lives until the server closes, save it with the run when PLAN 3 is built.

local EncodingService = game:GetService("EncodingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local K = require(ReplicatedStorage.Shared.Config.SignLook)
local Net = require(ReplicatedStorage.Shared.Net)
local SignCanvas = require(ReplicatedStorage.Shared.Core.SignCanvas)
local ShopSign = require(script.Parent.Parent.Lib.ShopSign)
local World = require(script.Parent.Parent.Lib.World)

local SignService = Knit.CreateService({ Name = "SignService" })

function SignService:KnitStart()
	local canvas = SignCanvas.new(K.Pixels[1], K.Pixels[2])
	local remote, open = Net.server("Sign"), Net.server("SignOpen")
	local budget: { [Player]: { left: number, at: number } } = {}
	local asked: { [Player]: boolean } = {}

	local board, box = ShopSign.build(K.Style, World.root())
	box:SetAttribute("NoTag", true) -- it glows when you look at it, no card over it
	World.prompt(box, "Paint", nil, function(p)
		open:FireClient(p)
	end)

	local function near(p: Player): boolean
		local root = World.rootPart(p)
		return root ~= nil
			and math.min(
					(root.Position - board.Position).Magnitude,
					(root.Position - box.Position).Magnitude
				)
				< K.Reach
	end

	remote.OnServerEvent:Connect(function(p: Player, data: unknown)
		if data == nil then -- just joined: the picture so far, once
			if not asked[p] then
				asked[p] = true
				remote:FireClient(
					p,
					"All",
					EncodingService:CompressBuffer(canvas.px, Enum.CompressionAlgorithm.Zstd)
				)
			end
			return
		end
		local s = SignCanvas.unpack(data, canvas, #K.Paints, #K.Brushes, K.MaxPoints)
		if not s or not near(p) then
			return
		end
		local b = budget[p] or { left = K.PointsPerSecond, at = os.clock() }
		local now = os.clock()
		b.left = math.min(K.PointsPerSecond, b.left + (now - b.at) * K.PointsPerSecond)
		b.at = now
		budget[p] = b
		if b.left < #s.points / 2 then
			return
		end
		b.left -= #s.points / 2
		SignCanvas.paint(canvas, s, K.Brushes[s.brush])
		remote:FireAllClients("Stroke", data) -- the painter too: everyone ends with the server's order
	end)
	Players.PlayerRemoving:Connect(function(p)
		budget[p], asked[p] = nil, nil
	end)
end

return SignService
