--!strict
-- One cleanup stack per player, character, screen or round.
local function new()
	local stack: { () -> () } = {}
	local closed = false
	local function add(clean: () -> ())
		if closed then
			clean()
		else
			table.insert(stack, clean)
		end
	end
	local function close(): { string }
		local errors = {}
		if not closed then
			closed = true
			for i = #stack, 1, -1 do
				local ok, reason = pcall(stack[i])
				if not ok then
					table.insert(errors, tostring(reason))
				end
			end
			table.clear(stack)
		end
		return errors
	end
	return { add = add, close = close }
end
return { new = new }
