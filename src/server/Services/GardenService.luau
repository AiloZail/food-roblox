--!strict
-- GardenService - plots behind the shop: plant -> water -> grow -> harvest to the fridge.
-- Each plot grows one fixed crop (its sign says which), so no picker UI is needed.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local C = require(ReplicatedStorage.Shared.Config.GameConfig)
local L = require(ReplicatedStorage.Shared.Config.Layout)
local Names = require(ReplicatedStorage.Shared.Config.Names)
local World = require(script.Parent.Parent.Lib.World)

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
	label: TextLabel,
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
			label = World.label(part, "", 3),
		} :: any
		plot.prompt = World.prompt(part, "ปลูก", Names[plot.crop], function(p)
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
		local name = Names[plot.crop]
		local text, action = name, "ปลูก"
		if plot.state == "Dry" then
			text, action = `{name}: ต้องรดน้ำ`, "รดน้ำ"
		elseif plot.state == "Growing" then
			text, action =
				`{name}: โตอีก {math.ceil(plot.readyAt - now)} วิ`,
				"กำลังโต..."
		elseif plot.state == "Ripe" then
			text, action =
				`{name}: เก็บได้ x{C.Garden.Crops[plot.crop].Yield}`, "เก็บ"
		end
		plot.part.Color = COLORS[plot.state]
		plot.label.Text = text
		plot.prompt.ActionText = action
		plot.prompt.Enabled = plot.state ~= "Growing"
	end
end

return GardenService
