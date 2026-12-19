--!strict
-- Settings - clean a settings table from anywhere (DataStore, a client remote) against Config/Settings.
-- Every key in Defaults comes out; unknown keys are dropped; a wrong type, NaN or a choice not on the list
-- becomes the default; numbers are clamped into their range. Pure: the spec is passed in.

local Settings = {}

export type Spec = {
	Defaults: { [string]: any },
	Ranges: { [string]: { number } },
	Choices: { [string]: { string } },
}

function Settings.sanitize(raw: unknown, spec: Spec): { [string]: any }
	local src: { [any]: any } = if type(raw) == "table" then raw :: any else {}
	local out = {}
	for key, default in spec.Defaults do
		local v = src[key]
		if type(v) ~= type(default) or v ~= v then -- v ~= v: NaN
			v = default
		elseif type(v) == "number" then
			local r = spec.Ranges[key]
			if r then
				v = math.clamp(v, r[1], r[2])
			end
		elseif type(v) == "string" then
			local list = spec.Choices[key]
			if list and not table.find(list, v) then
				v = default
			end
		end
		out[key] = v
	end
	return out
end

return Settings
