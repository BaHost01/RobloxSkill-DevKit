--!strict
local Rules = require("../src/server/Rules")
assert(Rules.charge(0) == 1 and Rules.charge(2) == 3 and Rules.charge(3) == 1)
print("PASS sandbox rules")
