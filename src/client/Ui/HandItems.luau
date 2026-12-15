--!strict
-- The raw ingredients in the player's hands, in a row at the bottom right of the view, so what was taken from the
-- fridge can be seen (user 2026-12-15 "ไม่เห็นอะ"). Player attribute Hand = the items, in picking order.

local FridgeShelves = require(script.Parent.FridgeShelves)
local Look = require(game:GetService("ReplicatedStorage").Shared.Config.KitchenLook).HandItems

local ItemModel = require(game:GetService("ReplicatedStorage").Shared.Config.Icons).ItemModel
local WALK_FOV = require(game:GetService("ReplicatedStorage").Shared.Config.Camera).Fov

local HandItems = {}

local templates: { [string]: Model } = {}
local shown: { Model } = {}
local now = ""

--- Build every ingredient once (slow, and it may yield, which RenderStepped must not); after that only clones.
function HandItems.load()
	for item in ItemModel do
		templates[item] = FridgeShelves.put(item, CFrame.identity, Look.Room) :: Model
	end
end

local function show(list: string)
	for _, m in shown do
		m:Destroy()
	end
	table.clear(shown)
	for _, item in string.split(list, ",") do
		local t = templates[item]
		if t then
			local m = t:Clone()
			m.Parent = workspace.CurrentCamera
			table.insert(shown, m)
		end
	end
end

--- Every frame. `list`: the attribute, nil with empty hands.
function HandItems.step(list: string?)
	if (list or "") ~= now then
		now = list or ""
		show(now)
	end
	-- a close-up sees a narrower angle: push the row away so it stays in the same place on the screen
	local cam = workspace.CurrentCamera
	local out = math.tan(math.rad(WALK_FOV / 2)) / math.tan(math.rad(cam.FieldOfView / 2))
	local at = cam.CFrame * CFrame.new(0, 0, Look.At.Z * (out - 1)) * Look.At
	for i, m in shown do
		local t = templates[m.Name]
		m:PivotTo(at * CFrame.new((i - 1) * Look.Step, 0, 0) * t:GetPivot())
	end
end

return HandItems
