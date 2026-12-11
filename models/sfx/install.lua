-- roblox-sfx: build the verified sounds straight into this place.
-- Generated. Creates SoundService/SFX/<role>, ready to hear immediately.
local SoundService = game:GetService("SoundService")

local root = SoundService:FindFirstChild("SFX")
if not root then
	root = Instance.new("Folder")
	root.Name = "SFX"
	root.Parent = SoundService
end
root:ClearAllChildren()

local BANK = {
	{ role = "air_hiss", id = 9116495722, volume = 0.1, looped = false },
	{ role = "boat_engine", id = 9112780932, volume = 0.05, looped = true },
	{ role = "bubbles", id = 9125409840, volume = 0.4, looped = false },
	{ role = "chop", id = 9120946512, volume = 0.6, looped = false },
	{ role = "cloth_flap", id = 9113819190, volume = 0.08, looped = false },
	{ role = "conveyor_hum", id = 171186876, volume = 0.06, looped = true },
	{ role = "ding", id = 18103166788, volume = 0.08, looped = false },
	{ role = "door_metal", id = 107142674241891, volume = 0.5, looped = false },
	{ role = "flick", id = 9117947974, volume = 0.5, looped = false },
	{ role = "fridge_close", id = 94061142342306, volume = 0.5, looped = false },
	{ role = "fridge_open", id = 73830484780236, volume = 0.5, looped = false },
	{ role = "grill_crackle", id = 70454860851882, volume = 0.35, looped = true },
	{ role = "grill_sizzle", id = 6383289691, volume = 0.5, looped = false },
	{ role = "jet", id = 9113604980, volume = 0.1, looped = false },
	{ role = "lid_close", id = 9126267420, volume = 0.08, looped = false },
	{ role = "lid_pop", id = 9119669225, volume = 0.08, looped = false },
	{ role = "place_thud", id = 9126267420, volume = 0.5, looped = false },
	{ role = "shine", id = 9116394545, volume = 0.12, looped = false },
	{ role = "splash", id = 9119293555, volume = 0.5, looped = false },
	{ role = "steam", id = 130730262452898, volume = 0.07, looped = false },
	{ role = "stool_clack", id = 9117450752, volume = 0.1, looped = false },
	{ role = "tray_clink", id = 9116902317, volume = 0.12, looped = false },
	{ role = "wok_clank", id = 9125781216, volume = 0.12, looped = false },
	{ role = "wok_sizzle", id = 116385812959086, volume = 0.1, looped = false },
	{ role = "wood_creak", id = 118045282328349, volume = 0.08, looped = false },
}

for _, e in ipairs(BANK) do
	local s = Instance.new("Sound")
	s.Name = e.role
	s.SoundId = "rbxassetid://" .. tostring(e.id)
	s.Volume = e.volume
	s.Looped = e.looped
	s.Parent = root
end

return string.format("installed %d sounds under SoundService.SFX", #BANK)
