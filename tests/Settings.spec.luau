--!strict
-- Player settings coming from the DataStore or a client are cleaned against Config/Settings.
local Cfg = require("../src/shared/Config/Settings")
local Settings = require("../src/shared/Core/Settings")

return {
	["nothing or junk gives the defaults"] = function()
		for _, raw in { true, 5, "x", {} } :: { any } do
			local s = Settings.sanitize(raw, Cfg)
			for k, v in Cfg.Defaults do
				assert(s[k] == v, k)
			end
		end
	end,
	["unknown keys are dropped, good values kept"] = function()
		local s = Settings.sanitize({ Music = 0.25, Graphics = "Low", Hack = 999 }, Cfg)
		assert(s.Hack == nil)
		assert(s.Music == 0.25 and s.Graphics == "Low")
	end,
	["numbers are clamped and NaN is the default"] = function()
		local s = Settings.sanitize({ Sensitivity = 100, Sfx = -1, Music = 0 / 0 }, Cfg)
		assert(s.Sensitivity == Cfg.Ranges.Sensitivity[2])
		assert(s.Sfx == 0)
		assert(s.Music == Cfg.Defaults.Music)
	end,
	["wrong types and unknown choices fall back"] = function()
		local s = Settings.sanitize({ CameraBob = "no", Graphics = "Ultra", Music = "1" }, Cfg)
		assert(s.CameraBob == Cfg.Defaults.CameraBob)
		assert(s.Graphics == Cfg.Defaults.Graphics)
		assert(s.Music == Cfg.Defaults.Music)
	end,
	["every graphics choice has a level"] = function()
		for _, name in Cfg.Choices.Graphics do
			assert(Cfg.Graphics[name], name)
		end
	end,
}
