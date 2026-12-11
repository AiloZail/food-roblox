--!strict
-- A toast is a picture card, not words (GDD 4). The server sends "Act:Item:Num" in the Toast attribute;
-- any part may be missing. Act is an act_ icon key (make_icons.py ACTIONS), Item an icon key, Num digits.

local Toast = {}

function Toast.format(act: string?, item: string?, num: number?): string
	return `{act or ""}:{item or ""}:{if num then tostring(num) else ""}`
end

function Toast.parse(text: string): (string?, string?, number?)
	local a, i, n = string.match(text, "^([^:]*):?([^:]*):?([^:]*)$")
	return if a and a ~= "" then a else nil, if i and i ~= "" then i else nil, tonumber(n or "")
end

return Toast
