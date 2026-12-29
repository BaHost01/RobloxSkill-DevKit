--!strict
-- In-session purchase, with one revision for all writes to this bag.
export type Bag = { revision: number, coins: number, items: { [string]: number } }
export type Catalog = { [string]: { price: number, limit: number } }
local Shop = {}

function Shop.buy(
	bag: Bag,
	catalog: Catalog,
	item: unknown,
	quantity: unknown,
	revision: unknown
): (boolean, string)
	if type(item) ~= "string" or #item > 48 then
		return false, "item"
	end
	if type(quantity) ~= "number" or not (quantity >= 1 and quantity <= 50 and quantity % 1 == 0) then
		return false, "quantity"
	end
	if revision ~= bag.revision then
		return false, "stale"
	end
	local product = catalog[item]
	if not product then
		return false, "unknown"
	end
	local owned = bag.items[item] or 0
	if owned + quantity > product.limit then
		return false, "full"
	end
	local cost = quantity * product.price
	if not (cost >= 0 and cost <= bag.coins and cost % 1 == 0) then
		return false, "funds"
	end
	bag.coins -= cost
	bag.items[item] = owned + quantity
	bag.revision += 1
	return true, "bought"
end
return Shop
