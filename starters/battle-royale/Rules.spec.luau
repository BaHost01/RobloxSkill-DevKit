--!strict
local Rules = require("../src/server/Rules")
assert(Rules.circle(45) == 44 and Rules.circle(0) == 4)
assert(Rules.damage(100, 8, 8, 1) == 100 and Rules.damage(100, 9, 8, 1) == 70)
assert(not Rules.canPush(0) and not Rules.canPush(15) and Rules.canPush(14))
assert(Rules.finished(1, false, 30) and not Rules.finished(1, true, 30))
assert(Rules.finished(0, true, 30) and Rules.finished(3, false, 0))
for t = 0, Rules.duration do
	local r, x, z = Rules.circle(t)
	assert(math.abs(x) + r < 58 and math.abs(z) + r < 58)
end
print("PASS battle-royale rules")
