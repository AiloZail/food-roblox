--!strict
-- Kitchen order tickets (prompt 33): what each dish picture on a table's ticket shows.
-- "0" still to cook, "1" cooked and waiting to be served (green ring), "2" served (faded).

local Tickets = {}

--- `dishes` is everything the table ordered, `left` what it still waits for, `ready` the cooked plates nobody has
--- served yet (on the hatch, in hands, finished on a station). Call oldest ticket first: a ready plate counts for
--- the first ticket that needs it, and is taken out of `ready`.
function Tickets.state(dishes: { string }, left: { string }, ready: { string }): string
	local waiting = table.clone(left)
	local out = {}
	for _, d in dishes do
		local i = table.find(waiting, d)
		if not i then
			table.insert(out, "2")
			continue
		end
		table.remove(waiting, i)
		local r = table.find(ready, d)
		if r then
			table.remove(ready, r)
			table.insert(out, "1")
		else
			table.insert(out, "0")
		end
	end
	return table.concat(out)
end

return Tickets
