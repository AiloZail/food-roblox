-- Sea mood mock for ครัวริมเล (section 3, "ทะเลชิวๆ" options A/B/C). Not game code: runs in the Play CLIENT
-- (client-side Lighting and Terrain water only change that client). Start values from the LihFolk vault
-- (Stylized Lighting Recipes §3.1 bright cartoon, §3.7 underwater, §3.3 golden hour), then tuned by eye.
-- _G.SeaMock(opt, under): opt "A" | "B" | "C"; under = true for the underwater look.
local Lighting = game:GetService("Lighting")
local terrain = workspace.Terrain
local rgb = Color3.fromRGB

local MOODS = {
	A = { -- ลากูนใส: turquoise, clear, bright midday
		far = rgb(45, 145, 170),
		-- first try (40,190,200) / 0.85 / 0.3 read as neon pool cyan on the bright sand: toned down
		water = {
			WaterColor = rgb(25, 135, 155),
			WaterTransparency = 0.7,
			WaterReflectance = 0.6,
			WaterWaveSize = 0.1,
			WaterWaveSpeed = 8,
		},
		above = {
			light = {
				ClockTime = 13,
				Brightness = 3,
				Ambient = rgb(120, 130, 150),
				OutdoorAmbient = rgb(150, 160, 180),
			},
			atmo = {
				Density = 0.25,
				Offset = 0.1,
				Color = rgb(200, 225, 255),
				Decay = rgb(120, 160, 210),
				Glare = 0,
				Haze = 0.5,
			},
			grade = {
				Brightness = 0.02,
				Contrast = 0.08,
				Saturation = 0.15,
				TintColor = rgb(255, 255, 255),
			},
		},
		below = {
			light = {
				Ambient = rgb(70, 140, 150),
				OutdoorAmbient = rgb(110, 190, 195),
				Brightness = 2,
			},
			atmo = {
				Density = 0.45,
				Offset = 0,
				Color = rgb(60, 190, 200),
				Decay = rgb(20, 110, 130),
				Glare = 0,
				Haze = 0,
			},
			grade = {
				Brightness = 0.05,
				Contrast = 0.05,
				Saturation = 0.1,
				TintColor = rgb(210, 250, 250),
			},
		},
	},
	B = { -- แนวปะการังฟ้าเข้ม: deeper teal, the vault's underwater recipe
		far = rgb(32, 110, 150),
		water = {
			WaterColor = rgb(20, 110, 150),
			WaterTransparency = 0.6,
			WaterReflectance = 0.4,
			WaterWaveSize = 0.15,
			WaterWaveSpeed = 10,
		},
		above = {
			light = {
				ClockTime = 14,
				Brightness = 2.6,
				Ambient = rgb(100, 115, 140),
				OutdoorAmbient = rgb(130, 145, 170),
			},
			atmo = {
				Density = 0.3,
				Offset = 0.1,
				Color = rgb(190, 215, 245),
				Decay = rgb(100, 140, 200),
				Glare = 0,
				Haze = 0.8,
			},
			grade = {
				Brightness = 0,
				Contrast = 0.1,
				Saturation = 0.2,
				TintColor = rgb(245, 252, 255),
			},
		},
		below = {
			light = {
				Ambient = rgb(40, 90, 110),
				OutdoorAmbient = rgb(60, 130, 150),
				Brightness = 1.2,
			},
			atmo = {
				Density = 0.6,
				Offset = 0,
				Color = rgb(40, 140, 160),
				Decay = rgb(10, 60, 90),
				Glare = 0,
				Haze = 0,
			},
			grade = {
				Brightness = 0,
				Contrast = 0.05,
				Saturation = -0.1,
				TintColor = rgb(200, 240, 245),
			},
		},
	},
	C = { -- เย็นสีทอง: late-afternoon warm sun, softer blue-green water
		far = rgb(55, 135, 150),
		water = {
			WaterColor = rgb(35, 130, 135),
			WaterTransparency = 0.65,
			WaterReflectance = 0.5,
			WaterWaveSize = 0.12,
			WaterWaveSpeed = 6,
		},
		above = {
			light = {
				ClockTime = 17.6,
				Brightness = 2.4,
				Ambient = rgb(120, 100, 110),
				OutdoorAmbient = rgb(160, 130, 130),
			},
			-- vault golden hour was Density 0.35 / Haze 1.5: read as a pink wall at the horizon here
			atmo = {
				Density = 0.28,
				Offset = 0.2,
				Color = rgb(255, 215, 180),
				Decay = rgb(220, 150, 120),
				Glare = 0.4,
				Haze = 0.8,
			},
			grade = {
				Brightness = 0,
				Contrast = 0.1,
				Saturation = 0.1,
				TintColor = rgb(255, 232, 205),
			},
		},
		below = {
			light = {
				Ambient = rgb(70, 110, 100),
				OutdoorAmbient = rgb(110, 160, 140),
				Brightness = 1.6,
			},
			atmo = {
				Density = 0.5,
				Offset = 0,
				Color = rgb(70, 160, 150),
				Decay = rgb(30, 90, 80),
				Glare = 0,
				Haze = 0,
			},
			grade = {
				Brightness = 0.03,
				Contrast = 0.05,
				Saturation = 0,
				TintColor = rgb(235, 248, 225),
			},
		},
	},
}

local function set(inst: Instance, props: { [string]: any })
	for k, v in props do
		(inst :: any)[k] = v
	end
end

-- the terrain sea is a 240 x 240 box: without a far ocean the horizon shows its edge and the void (vault: frame the
-- map with a flat fake-water surface, terrain water only where players swim)
local function farOcean(color: Color3)
	local f = workspace:FindFirstChild("SeaMockFar")
	if not f then
		f = Instance.new("Folder")
		f.Name = "SeaMockFar"
		for i, s in
			{
				{ Vector3.new(1240, -0.6, 0), Vector3.new(2000, 1, 2240) }, -- beyond the outer edge
				{ Vector3.new(120, -0.6, -1120), Vector3.new(240, 1, 2000) },
				{ Vector3.new(120, -0.6, 1120), Vector3.new(240, 1, 2000) },
			}
		do
			local p = Instance.new("Part")
			p.Name = "Far" .. i
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow =
				true, false, false, false, false
			p.Material = Enum.Material.SmoothPlastic
			p.Position, p.Size = s[1], s[2]
			p.Parent = f
		end
		f.Parent = workspace
	end
	for _, p in f:GetChildren() do
		(p :: Part).Color = color
	end
end

local function apply(opt: string, under: boolean)
	local m = MOODS[opt]
	farOcean(m.far) -- colour picked by eye from the rendered terrain sea (Part colour != water colour on screen)
	local look = if under then m.below else m.above
	set(terrain, m.water)
	set(Lighting, look.light)
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		or Instance.new("Atmosphere", Lighting)
	set(atmo, look.atmo)
	local grade = Lighting:FindFirstChild("SeaMockGrade") or Instance.new("ColorCorrectionEffect")
	grade.Name = "SeaMockGrade"
	set(grade, look.grade)
	grade.Parent = Lighting
	return opt .. (if under then " under" else " above")
end

_G.SeaMock = apply
return true
