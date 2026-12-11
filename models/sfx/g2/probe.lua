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
	{ role = "wok_toss", ids = { 135070355372217, 137241782489373, 107189092311957, 114454208754154, 119163612048109, 109035610874964, 119359598012858, 107818378588338 } },
	{ role = "conveyor_hum", ids = { 3389720081, 82061425977808, 17682533138, 96379559512104, 107135286210798, 131702022036414, 118164554724796, 117615044399251 } },
	{ role = "shine", ids = { 137008431952587, 1844240949, 104152536365843, 88251973406576, 1844289258, 83077660358377, 1844240948, 102406052209928 } },
	{ role = "tray_clink", ids = { 9116737135, 9116630454, 9116736647, 9116630729, 9116737133, 9116537007, 9116736884, 9116536883 } },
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
