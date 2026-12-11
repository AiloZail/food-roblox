-- roblox-sfx: play the whole bank out loud, spaced by each sound's real length.
-- Generated. Studio plays Sounds in edit mode, so this needs no playtest.
-- Returns immediately and schedules the rest with task.delay, because
-- execute_luau drops its output if the script yields.
local SoundService = game:GetService("SoundService")

local root = SoundService:FindFirstChild("SFX")
if not root then
	return "run install.lua first"
end

local TOUR = {
	{ role = "air_hiss", length = 4.875 },
	{ role = "boat_engine", length = 36.01 },
	{ role = "bubbles", length = 1.454 },
	{ role = "chop", length = 0.631 },
	{ role = "cloth_flap", length = 0.63 },
	{ role = "conveyor_hum", length = 58.15 },
	{ role = "ding", length = 1.32 },
	{ role = "door_metal", length = 1.045 },
	{ role = "flick", length = 0.361 },
	{ role = "fridge_close", length = 0.977 },
	{ role = "fridge_open", length = 1.228 },
	{ role = "grill_crackle", length = 140.1 },
	{ role = "grill_sizzle", length = 7.706 },
	{ role = "jet", length = 4.17 },
	{ role = "lid_close", length = 0.795 },
	{ role = "lid_pop", length = 0.497 },
	{ role = "place_thud", length = 0.795 },
	{ role = "shine", length = 1.43 },
	{ role = "splash", length = 2.795 },
	{ role = "steam", length = 1.72 },
	{ role = "stool_clack", length = 0.88 },
	{ role = "tray_clink", length = 1.78 },
	{ role = "wok_clank", length = 1.68 },
	{ role = "wok_sizzle", length = 1.63 },
	{ role = "wood_creak", length = 1.25 },
}

local GAP = 0.4
local at = 0
for _, e in ipairs(TOUR) do
	local offset = at
	task.delay(offset, function()
		local s = root:FindFirstChild(e.role)
		if s and s:IsA("Sound") then
			s.TimePosition = 0
			s:Play()
			print(string.format("%5.1fs  %s", offset, e.role))
		end
	end)
	at += e.length + GAP
end

return string.format("touring %d sounds over %.1f seconds - listen", #TOUR, at)
