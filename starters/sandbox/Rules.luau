--!strict
local function charge(count: number): number
	return (count % 3) + 1
end
return { charge = charge }
