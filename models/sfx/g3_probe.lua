local f = Instance.new("Folder"); f.Name = "G3Probe"; f.Parent = game:GetService("SoundService")
for _, id in { 9117450752, 9117449995, 118045282328349, 9120839010, 9113819190 } do
	local s = Instance.new("Sound"); s.Name = tostring(id); s.SoundId = "rbxassetid://" .. id; s.Volume = 0; s.Parent = f
end
return "created"
