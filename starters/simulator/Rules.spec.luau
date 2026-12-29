--!strict
local Rules = require("../src/server/Rules")
local a, b = Rules.new(), Rules.new()
Rules.act(a, "Upgrade")
assert(a.cash == 0 and a.level == 1)
for _ = 1, 14 do
	Rules.act(a, "Mine")
end
assert(a.gems == 12 and b.gems == 0)
Rules.act(a, "Sell")
Rules.act(a, "Sell")
assert(a.cash == 24 and a.gems == 0)
Rules.act(a, "Upgrade")
Rules.act(a, "Mine")
assert(a.level == 2 and a.gems == 2 and a.cash == 12)
a.cash = 1000
for _ = 1, 20 do
	Rules.act(a, "Upgrade")
end
assert(a.level == 6 and a.cash == 832)
print("PASS simulator rules")
