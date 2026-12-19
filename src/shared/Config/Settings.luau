--!strict
-- Player settings (user 2026-12-18, design/lobby-balance.md): saved per player in ProgressService, applied on the
-- client by SettingsController. Core/Settings cleans anything that comes in against this table.
-- Graphics: Roblox does not let scripts set the player's GraphicsQualityLevel, so these are our own three steps,
-- on top of whatever level the player picked in the Roblox menu.

return {
	Defaults = {
		Sensitivity = 1, -- mouse look multiplier (UserInputService.MouseDeltaSensitivity)
		CameraBob = true, -- head bob, strafe tilt, landing dip, breathing and the dark screen edges
		Music = 0.7, -- SoundService.Music volume
		Sfx = 0.8, -- SoundService.Sfx volume
		Graphics = "High",
	},
	Ranges = { -- {min, max} for every number setting
		Sensitivity = { 0.2, 3 },
		Music = { 0, 1 },
		Sfx = { 0, 1 },
	},
	Choices = { -- allowed values for every text setting
		Graphics = { "Low", "Mid", "High" },
	},
	-- what each graphics step keeps on; Particles multiplies every ParticleEmitter Rate in the world
	Graphics = {
		Low = {
			Shadows = false,
			Bloom = false,
			SunRays = false,
			DepthOfField = false,
			Particles = 0.3,
		},
		Mid = {
			Shadows = true,
			Bloom = true,
			SunRays = false,
			DepthOfField = false,
			Particles = 0.6,
		},
		High = { Shadows = true, Bloom = true, SunRays = true, DepthOfField = true, Particles = 1 },
	},
	SaveDelay = 2, -- client: seconds after the last change before it is sent to the server
}
