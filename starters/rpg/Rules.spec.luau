--!strict
local Rules = require("../src/server/Rules")
local h = Rules.new()
Rules.act(h, "Strike")
assert(h.hp == 12 and h.wins == 0)
Rules.act(h, "Bounty")
for _ = 1, 3 do
	Rules.act(h, "Strike")
end
assert(h.phase == "reward" and h.wins == 0 and h.hp == 4)
Rules.act(h, "Bounty")
Rules.act(h, "Bounty")
assert(h.level == 2 and h.wins == 1)
Rules.act(h, "Strike")
local hp = h.enemy
Rules.act(h, "Strike")
assert(h.hp == 0 and h.enemy == hp)
Rules.act(h, "Heal")
assert(h.hp == Rules.maxHp)
print("PASS rpg rules")
