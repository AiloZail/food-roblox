--!strict
-- Specs for the drawn shop sign: what a brush covers, and what the server refuses from a client.
local Sign = require("../src/shared/Core/SignCanvas")

local function at(c: Sign.Canvas, x: number, y: number): number
	return buffer.readu8(c.px, y * c.w + x)
end

return {
	["a stroke covers the line between its points and nothing far from it"] = function()
		local c = Sign.new(100, 40)
		local r = Sign.paint(c, { paint = 3, brush = 1, points = { 10, 20, 90, 20 } }, 4)
		assert(at(c, 10, 20) == 3 and at(c, 50, 22) == 3 and at(c, 90, 20) == 3)
		assert(at(c, 50, 30) == 0 and at(c, 50, 10) == 0)
		assert(r and r.x0 == 6 and r.x1 == 94 and r.y0 == 16 and r.y1 == 24)
	end,

	["painting over an edge stays on the board"] = function()
		local c = Sign.new(20, 10)
		local r = Sign.paint(c, { paint = 1, brush = 1, points = { 0, 0, 19, 9 } }, 6)
		assert(r and r.x0 == 0 and r.y0 == 0 and r.x1 == 19 and r.y1 == 9)
	end,

	["a stroke comes out of its buffer as it went in"] = function()
		local c = Sign.new(768, 288)
		local s = Sign.unpack(
			Sign.pack({ paint = 12, brush = 4, points = { 1, 2, 767, 287 } }),
			c,
			12,
			4,
			64
		)
		assert(s and s.paint == 12 and s.brush == 4 and #s.points == 4)
		assert((s :: any).points[3] == 767 and (s :: any).points[4] == 287)
	end,

	["nonsense from a client is refused"] = function()
		local c = Sign.new(768, 288)
		local function no(b: unknown)
			assert(Sign.unpack(b, c, 12, 4, 2) == nil)
		end
		no("text")
		no(buffer.create(0))
		no(buffer.create(5))
		no(Sign.pack({ paint = 13, brush = 1, points = { 1, 1 } }))
		no(Sign.pack({ paint = 1, brush = 0, points = { 1, 1 } }))
		no(Sign.pack({ paint = 1, brush = 1, points = { 768, 1 } }))
		no(Sign.pack({ paint = 1, brush = 1, points = { 1, 1, 2, 2, 3, 3 } }))
	end,
}
