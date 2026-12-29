--!strict
local Shop = require("./Shop")
local bag: Shop.Bag = { revision = 0, coins = 50, items = {} }
local catalog = { Seed = { price = 10, limit = 4 }, Hat = { price = 100, limit = 1 } }
for _, n in { 0, -1, 51, math.huge, 0 / 0, 1.5, "1", {} } do
	assert(not Shop.buy(bag, catalog, "Seed", n, 0))
end
assert(not Shop.buy(bag, catalog, "Hat", 1, 0))
assert(not Shop.buy(bag, catalog, "Unknown", 1, 0))
assert(bag.coins == 50 and bag.revision == 0)
assert(Shop.buy(bag, catalog, "Seed", 3, 0))
assert(not Shop.buy(bag, catalog, "Seed", 1, 0))
assert(not Shop.buy(bag, catalog, "Seed", 2, 1))
assert(bag.coins == 20 and bag.items.Seed == 3)
print("PASS shop validation and stale requests")
