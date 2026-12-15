--!strict
-- The storeroom's rules: how much a click takes into the carried basket, and the basket as text for the clients.

export type Load = { [string]: number }

local Store = {}

function Store.total(load: Load): number
	local n = 0
	for _, k in load do
		n += k
	end
	return n
end

--- How many of an item one click takes: at most `per`, what is there, and what still fits a basket of `max`.
function Store.grab(have: number, load: Load, per: number, max: number): number
	return math.max(0, math.min(per, have, max - Store.total(load)))
end

--- "Chili:2,Shrimp:4", by name; nil for an empty basket.
function Store.pack(load: Load): string?
	local out = {}
	for item, n in load do
		if n > 0 then
			table.insert(out, `{item}:{n}`)
		end
	end
	table.sort(out)
	return if #out > 0 then table.concat(out, ",") else nil
end

function Store.unpack(text: string): Load
	local load = {}
	for item, n in string.gmatch(text, "(%a+):(%d+)") do
		load[item] = tonumber(n) :: number
	end
	return load
end

--- The first of `wants` (one of each) that is not in stock.
function Store.lacking(wants: { string }?, stock: Load): string?
	for _, item in wants or {} do
		if (stock[item] or 0) <= 0 then
			return item
		end
	end
	return nil
end

return Store
