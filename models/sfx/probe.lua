-- roblox-sfx: create every candidate Sound. Generated, do not hand-edit.
local SoundService = game:GetService("SoundService")

local root = SoundService:FindFirstChild("SFXProbe")
if not root then
	root = Instance.new("Folder")
	root.Name = "SFXProbe"
	root.Parent = SoundService
end
root:ClearAllChildren()

local SPEC = {
	{ role = "grill_crackle", ids = { 70506095224922, 108689534998891, 122100139000742, 131047015635480, 136742374204991 } },
	{ role = "grill_sizzle", ids = { 6383289691, 123998835568020, 130351888663580, 141649183, 107189092311957 } },
	{ role = "door_metal", ids = { 107142674241891, 9116744819, 6049670667, 9116744611, 9116744829 } },
	{ role = "chop", ids = { 9120946512, 9120950231, 9120952047, 9120951616, 9120892235 } },
	{ role = "lid_pop", ids = { 117079418654679, 103414443491371, 132379424877380, 120437987271095, 9119669225 } },
	{ role = "steam", ids = { 4772620521, 8585781328, 130730262452898, 6695868929, 137996096783884 } },
	{ role = "ding", ids = { 9126073001, 9126073318, 18103166788, 7149373060, 106268193751411 } },
	{ role = "fridge_open", ids = { 73830484780236, 112555490677351, 9120372390, 98899638407022, 118115439137574 } },
	{ role = "fridge_close", ids = { 94061142342306, 95917897990714, 9114135971, 9119202391, 9114602338 } },
	{ role = "place_thud", ids = { 9126267420, 9120885468, 9126267607, 9126267639, 9120885223 } },
	{ role = "splash", ids = { 9119293555, 9119293813, 9119293570, 9117948597, 9117947974 } },
	{ role = "bubbles", ids = { 9125409840, 83938810594130, 9125409816, 9120310416, 9120310477 } },
	{ role = "flick", ids = { 84444492351233, 112357220794376, 79351510650557, 96892797492981, 107778830583145 } },
	{ role = "jet", ids = { 9113604980, 9113605885, 1841354529, 9113605402, 9113200364 } },
}

local made = 0
for _, role in ipairs(SPEC) do
	local folder = Instance.new("Folder")
	folder.Name = role.role
	folder.Parent = root
	for _, id in ipairs(role.ids) do
		local s = Instance.new("Sound")
		s.Name = tostring(id)
		s.SoundId = "rbxassetid://" .. tostring(id)
		s.Volume = 0
		s.Parent = folder
		made += 1
	end
end

return string.format("created %d sounds across %d roles", made, #SPEC)
