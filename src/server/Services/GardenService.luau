--!strict
-- GardenService - plots behind the shop: plant -> water -> grow -> harvest to the fridge.
-- Each plot grows one fixed crop (its sign says which), so no picker UI is needed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local World = require(script.Parent.Parent.Lib.World)
local SIGN = require(ReplicatedStorage.Shared.Config.Icons).Sign.Garden

local GardenService = Knit.CreateService({ Name = "GardenService" })

local COLORS = {
	Empty = Color3.fromRGB(110, 80, 50),
	Dry = Color3.fromRGB(150, 120, 70),
	Growing = Color3.fromRGB(90, 160, 70),
	Ripe = Color3.fromRGB(60, 220, 60),
}

type Plot = {
	crop: string,
	state: "Empty" | "Dry" | "Growing" | "Ripe",
	readyAt: number,
	part: Part,
	prompt: ProximityPrompt,
	label: Configuration,
}

function GardenService:KnitStart()
	self.Run = Knit.GetService("RunStateService")
	self.Progress = Knit.GetService("ProgressService")
	self.Plots = {} :: { Plot }
	local crops = {}
	for name in C.Garden.Crops do
		table.insert(crops, name)
	end
	table.sort(crops)
	local g = L.Garden
	for i = 1, C.Garden.Plots do
		local col, row = (i - 1) % g.cols, (i - 1) // g.cols
		local part = World.part(
			`Plot{i}`,
			Vector3.new(g.x0 + col * g.dx, g.y, g.z0 + row * g.dz),
			Vector3.new(6, 1, 8),
			COLORS.Empty
		)
		local plot: Plot = {
			crop = crops[(i - 1) % #crops + 1],
			state = "Empty",
			readyAt = 0,
			part = part,
			-- the sign hangs over the plot's west half; the two columns hang theirs at opposite ends
			label = World.sign(
				part,
				Vector3.new(SIGN.back, SIGN.up, if col == 0 then -SIGN.side else SIGN.side)
			),
		} :: any
		plot.prompt = World.prompt(part, "Plant", plot.crop, function(p)
			self:_use(p, plot)
		end)
		table.insert(self.Plots, plot)
	end
	task.spawn(function()
		while true do
			task.wait(C.Tuning.TickSeconds)
			self:_tick()
		end
	end)
end

function GardenService:_use(p: Player, plot: Plot)
	local crop = C.Garden.Crops[plot.crop]
	if plot.state == "Empty" then
		plot.state = "Dry"
	elseif plot.state == "Dry" then
		plot.state = "Growing"
		plot.readyAt = os.clock() + crop.GrowSeconds
	elseif plot.state == "Ripe" then
		self.Run:FridgeAdd(plot.crop, crop.Yield)
		self.Progress:Collect(p, plot.crop)
		plot.state = "Empty"
	end
	self:_tick()
end

function GardenService:_tick()
	local now = os.clock()
	for _, plot in self.Plots do
		if plot.state == "Growing" and now >= plot.readyAt then
			plot.state = "Ripe"
		end
		local act, num: number? = "Plant", nil
		if plot.state == "Dry" then
			act = "Water"
		elseif plot.state == "Growing" then
			act, num = "Wait", math.ceil(plot.readyAt - now)
		elseif plot.state == "Ripe" then
			act, num = "Harvest", C.Garden.Crops[plot.crop].Yield
		end
		plot.part.Color = COLORS[plot.state]
		-- far away the card shows what grows and how long is left; near it the prompt says what to do
		World.setLabel(plot.label, if plot.state == "Growing" then "Wait" else nil, plot.crop, num)
		World.setPrompt(plot.prompt, act, plot.crop, num)
		plot.prompt.Enabled = plot.state ~= "Growing"
	end
end

return GardenService
