--!strict
-- The picture on the shop sign: one byte a pixel, the number of its paint (0 = bare board). Server and clients paint the same
-- strokes into their own copy, so nobody sends pixels while drawing.
-- A stroke travels as a buffer: paint u8, brush u8, then x u16, y u16 for every point.

export type Canvas = { w: number, h: number, px: buffer }
export type Rect = { x0: number, y0: number, x1: number, y1: number } -- whole pixels, both ends in
export type Stroke = { paint: number, brush: number, points: { number } } -- points: x1, y1, x2, y2, ...

local SignCanvas = {}

function SignCanvas.new(w: number, h: number): Canvas
	return { w = w, h = h, px = buffer.create(w * h) }
end

local function disc(c: Canvas, cx: number, cy: number, r: number, paint: number)
	for y = math.max(0, math.ceil(cy - r)), math.min(c.h - 1, math.floor(cy + r)) do
		local half = math.sqrt(r * r - (y - cy) * (y - cy))
		local x0 = math.max(0, math.ceil(cx - half))
		local x1 = math.min(c.w - 1, math.floor(cx + half))
		if x1 >= x0 then
			buffer.fill(c.px, y * c.w + x0, paint, x1 - x0 + 1)
		end
	end
end

--- Paints the stroke with round brush `r` pixels wide to each side; returns what changed (nil: nothing on the board).
function SignCanvas.paint(c: Canvas, s: Stroke, r: number): Rect?
	local p = s.points
	if #p < 2 then
		return nil
	end
	local x0, y0, x1, y1 = p[1], p[2], p[1], p[2]
	disc(c, p[1], p[2], r, s.paint)
	for i = 3, #p - 1, 2 do
		local ax, ay, bx, by = p[i - 2], p[i - 1], p[i], p[i + 1]
		local long = math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
		local n = math.max(1, math.ceil(long / math.max(1, r / 3)))
		for k = 1, n do
			disc(c, ax + (bx - ax) * k / n, ay + (by - ay) * k / n, r, s.paint)
		end
		x0, y0, x1, y1 = math.min(x0, bx), math.min(y0, by), math.max(x1, bx), math.max(y1, by)
	end
	x0, y0 = math.max(0, math.floor(x0 - r)), math.max(0, math.floor(y0 - r))
	x1, y1 = math.min(c.w - 1, math.ceil(x1 + r)), math.min(c.h - 1, math.ceil(y1 + r))
	return if x1 >= x0 and y1 >= y0 then { x0 = x0, y0 = y0, x1 = x1, y1 = y1 } else nil
end

function SignCanvas.pack(s: Stroke): buffer
	local b = buffer.create(2 + #s.points * 2)
	buffer.writeu8(b, 0, s.paint)
	buffer.writeu8(b, 1, s.brush)
	for i, v in s.points do
		buffer.writeu16(b, i * 2, v)
	end
	return b
end

--- What a client sent, or nil when it is not a stroke of at most `most` points on this board.
function SignCanvas.unpack(
	b: unknown,
	c: Canvas,
	paints: number,
	brushes: number,
	most: number
): Stroke?
	if type(b) ~= "buffer" then
		return nil
	end
	local size = buffer.len(b :: buffer)
	if size < 6 or (size - 2) % 4 ~= 0 or (size - 2) / 4 > most then
		return nil
	end
	local paint, brush = buffer.readu8(b :: buffer, 0), buffer.readu8(b :: buffer, 1)
	if paint > paints or brush < 1 or brush > brushes then
		return nil
	end
	local points = {}
	for i = 2, size - 2, 4 do
		local x, y = buffer.readu16(b :: buffer, i), buffer.readu16(b :: buffer, i + 2)
		if x >= c.w or y >= c.h then
			return nil
		end
		table.insert(points, x)
		table.insert(points, y)
	end
	return { paint = paint, brush = brush, points = points }
end

return SignCanvas
