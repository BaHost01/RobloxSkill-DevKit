--!strict
local Rules = require("../src/server/Rules")
local a, b = Rules.new(), Rules.new()
assert(not Rules.buy(a))
for _ = 1, 6 do
	Rules.tick(a)
end
assert(a.bank == 6 and b.bank == 0)
Rules.collect(a)
Rules.collect(a)
assert(a.cash == 6 and Rules.buy(a) and a.cash == 0)
for _ = 1, 120 do
	Rules.tick(a)
end
assert(a.bank == 100)
Rules.collect(a)
while Rules.buy(a) do
end
assert(a.cash == 46 and a.level == 5 and not Rules.price(a))
print("PASS tycoon rules")
