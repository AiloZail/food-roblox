--!strict
-- First-person headcam (user 2026-12-11 picked option B "กล้องติดหัว" out of A/B/C, GDD ✅).
-- 2026-12-11 after playing: "มันสั่นไปอะ ... ดูยาก" -> calmer A/B/C; user picked B "โยกเบา" (GDD ✅).
-- Visible hands were tried and shelved ("เรื่องมือไว้ก่อน ... มือมันเต็มจอไป").
-- Distances in studs, angles in degrees.

local Camera = {
	Fov = 85,
	HeadSmooth = 5, -- how fast the eye follows the animated head (per second); low = steady, ignores walk-anim bob
	BobAmp = 0.08, -- extra walk bob height at full walk speed
	BreathAmp = 0.03, -- idle up-down while standing still
	StrafeRoll = 1.5, -- tilt when walking sideways
	LandDip = 0.5, -- drop on landing from a jump
	Vignette = 0.5, -- 0 none .. 1 dark screen edges
	Forward = 0.7, -- eye pushed ahead of the head when looking down, so you see your body, not its inside
	BobFreq = 0.2, -- bob cycles per stud walked
	Smooth = 10, -- how fast the tilt settles (per second)
	DotSize = 3, -- centre aim dot in pixels (user: "ทำให้เล็กอีก" from 6); the mouse arrow is hidden
}

return Camera
