--!strict
-- Kitchen order tickets: per-dish state (0 to cook, 1 cooked, 2 served), ready plates go to the oldest ticket.
local Tickets = require("../src/shared/Core/Tickets")

return {
	["nothing cooked, nothing served"] = function()
		assert(Tickets.state({ "A", "B" }, { "A", "B" }, {}) == "00")
	end,
	["served dishes are the ones no longer waited for, duplicates counted"] = function()
		assert(Tickets.state({ "A", "A", "B" }, { "A" }, {}) == "022")
	end,
	["a cooked plate marks one waiting dish and is used up"] = function()
		local ready = { "A" }
		assert(Tickets.state({ "A", "A" }, { "A", "A" }, ready) == "10")
		assert(#ready == 0)
	end,
	["the oldest ticket takes the ready plate first"] = function()
		local ready = { "B" }
		local old = Tickets.state({ "B" }, { "B" }, ready)
		local new = Tickets.state({ "B" }, { "B" }, ready)
		assert(old == "1" and new == "0")
	end,
	["a served dish does not use a ready plate"] = function()
		local ready = { "A" }
		assert(Tickets.state({ "A" }, {}, ready) == "2" and #ready == 1)
	end,
}
