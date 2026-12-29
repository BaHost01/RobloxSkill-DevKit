--!strict
-- Pure checks. Time and distance come from the server.
local Guard = {}

function Guard.inRange(distance: number, limit: number): boolean
	return distance >= 0 and distance <= limit
end

function Guard.gate(interval: number)
	assert(interval > 0)
	local ready: { [number]: number } = {}
	local function take(id: number, now: number): boolean
		if not (now >= (ready[id] or 0) and now < math.huge) then
			return false
		end
		ready[id] = now + interval
		return true
	end
	local function forget(id: number)
		ready[id] = nil
	end
	return take, forget
end

return Guard
