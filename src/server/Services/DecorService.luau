--!strict
-- DecorService - the decorations a run has bought (GameConfig.Decor, GDD 12). Each stands where ArrangeService says,
-- is picked up in arrange mode like the lucky cat, and is built from Shared.Models.<id>Data once that model exists.
-- What a decoration does (a little more tip) is in CustomerService; this only builds and places them.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local ShopLook = require(ReplicatedStorage.Shared.Config.ShopLook)
local World = require(script.Parent.Parent.Lib.World)
local Models = ReplicatedStorage.Shared.Models
local ModelBuild = require(Models.ModelBuild) :: any

local DecorService = Knit.CreateService({ Name = "DecorService" })

local S = L.Shop
local WOOD = Color3.fromRGB(190, 155, 120) -- a soffit board colour (ShopLook.Soffit)

type Piece = { model: Model, base: CFrame, hit: BasePart, height: number }

-- the model and its pivot seen from the floor point under its middle; a plain wooden block until the model is made
local function build(id: string): (Model, CFrame)
	local data = Models:FindFirstChild(id .. "Data")
	if data then
		local m = ModelBuild(require(data :: ModuleScript), CFrame.new(), id) :: Model
		local box, size = m:GetBoundingBox()
		return m, CFrame.new(box.X, box.Y - size.Y / 2, box.Z):Inverse() * m:GetPivot()
	end
	-- shortcut: placeholder block until the stud model from prompt 52 is built
	local fp = S.Sizes[id]
	local m = Instance.new("Model")
	local p = World.part("Body", Vector3.zero, Vector3.new(fp[1], 2, fp[2]), WOOD)
	p.Parent = m
	m.PrimaryPart = p
	return m, CFrame.new(0, 1, 0)
end

function DecorService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Arrange = Knit.GetService("ArrangeService")
	self.Pieces = {} :: { [string]: Piece }
	self.Arrange.Changed:Connect(function()
		self:_place()
	end)
	self.Run.Changed:Connect(function()
		self:_place()
	end)
	self:_place()
end

function DecorService:_piece(id: string): Piece
	local m, base = build(id)
	m.Name = id
	m.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	m:SetAttribute("ArrangeId", id) -- the arrange preview copies everything with this id
	local _, size = m:GetBoundingBox()
	local fp = S.Sizes[id]
	local hit = World.part(id, Vector3.zero, Vector3.new(fp[1], size.Y, fp[2]), Color3.new(1, 1, 1))
	hit.Transparency, hit.CanCollide, hit.CanTouch = 1, false, false
	hit:SetAttribute("ArrangeId", id)
	CollectionService:AddTag(hit, "Arrangeable")
	m.Parent = World.root()
	return { model = m, base = base, hit = hit, height = size.Y }
end

-- build what was bought, drop what is gone (a new run), stand each where the layout says
function DecorService:_place()
	for id, piece in self.Pieces do
		if self.Run:Tier(id) == 0 then
			piece.model:Destroy()
			piece.hit:Destroy()
			self.Pieces[id] = nil
		end
	end
	for id, item in C.Decor.Items do
		local cf = self.Run:Tier(id) > 0 and self.Arrange:CFrameOf(id)
		if not cf then
			continue
		end
		local piece = self.Pieces[id] or self:_piece(id)
		self.Pieces[id] = piece
		-- shortcut: Wall, Table and Sand pieces stand on the floor grid; they need their own spots once the models show how
		local lift = if item.Mount == "Hang" then ShopLook.Beam - S.FloorY - piece.height else 0
		local at = cf * CFrame.new(0, lift, 0)
		piece.model:PivotTo(at * piece.base)
		piece.hit.CFrame = at * CFrame.new(0, piece.height / 2, 0)
	end
end

return DecorService
