--!strict
-- The raw ingredients in a player's hands, in a row at the bottom right of the view, so what was taken from the
-- fridge can be seen (user 2026-12-15 "ไม่เห็นอะ"). Player attribute Hand = the items, in picking order. Ui/HeldView.

local FridgeShelves = require(script.Parent.FridgeShelves)
local Look = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook).HandItems

local ItemModel = require(game:GetService("ReplicatedStorage").Shared.Config.Icons).ItemModel
local WALK_FOV = require(game:GetService("ReplicatedStorage").Shared.Config.Camera).Fov

local HandItems = {}

export type Row = { models: { Model }, list: string }

local templates: { [string]: Model } = {}

--- Build every ingredient once (slow, and it may yield, which RenderStepped must not); after that only clones.
function HandItems.load()
	for item in ItemModel do
		templates[item] = FridgeShelves.put(item, CFrame.identity, Look.Room) :: Model
	end
end

--- A fresh copy of one ingredient, at hand size; its pivot stands as `stand`.
function HandItems.copy(item: string): (Model?, CFrame)
	local t = templates[item]
	if not t then
		return nil, CFrame.identity
	end
	return t:Clone(), t:GetPivot()
end

function HandItems.row(): Row
	return { models = {}, list = "" }
end

function HandItems.clear(row: Row)
	for _, m in row.models do
		m:Destroy()
	end
	table.clear(row.models)
end

local function show(row: Row, list: string)
	HandItems.clear(row)
	for _, item in string.split(list, ",") do
		local t = templates[item]
		if t then
			local m = t:Clone()
			m.Parent = workspace.CurrentCamera
			table.insert(row.models, m)
		end
	end
end

--- Where the row starts in the player's own view.
function HandItems.own(): CFrame
	-- a close-up sees a narrower angle: push the row away so it stays in the same place on the screen
	local cam = workspace.CurrentCamera
	local out = math.tan(math.rad(WALK_FOV / 2)) / math.tan(math.rad(cam.FieldOfView / 2))
	return cam.CFrame * CFrame.new(0, 0, Look.At.Z * (out - 1)) * Look.At
end

--- Every frame. `list`: the attribute, nil with empty hands. `at`: the first one's place.
function HandItems.step(row: Row, list: string?, at: CFrame)
	if (list or "") ~= row.list then
		row.list = list or ""
		show(row, row.list)
	end
	for i, m in row.models do
		local t = templates[m.Name]
		m:PivotTo(at * CFrame.new((i - 1) * Look.Step, 0, 0) * t:GetPivot())
	end
end

return HandItems
