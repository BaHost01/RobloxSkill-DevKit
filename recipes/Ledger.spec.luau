--!strict
local Ledger = require("./Ledger")
local catalog = { [10] = 15, [11] = 3 }
local saved: Ledger.Wallet? = nil
local calls = 0
local function update(key: string, transform: Ledger.Change): Ledger.Wallet?
	calls += 1
	assert(key == "wallet_42")
	transform(saved) -- a speculative call abandoned by the backend
	local nextValue = transform(saved)
	if nextValue then
		saved = nextValue
	end
	if calls == 1 then
		error("timeout after commit")
	end
	return nextValue
end
assert(not Ledger.process(update, catalog, 42, "a", 99) and calls == 0)
assert(not Ledger.process(update, catalog, 42, "a", 10))
assert(Ledger.process(update, catalog, 42, "a", 10))
local previous = assert(saved)
assert(previous.credits == 15)
assert(not Ledger.process(update, catalog, 42, "a", 11))
assert(Ledger.process(update, catalog, 42, "b", 11))
assert(assert(saved).credits == 18 and previous.receipts["b"] == nil)
assert(not Ledger.grant({ version = 2, credits = 6, receipts = {} }, "a", 10, 15))
assert(not Ledger.grant(nil, "a", 10, 0 / 0))
assert(not Ledger.grant(nil, "a", 10, -1))
assert(not Ledger.grant(nil, "a", 10, math.huge))
assert(not Ledger.grant(nil, "a", 10, 1.5))
assert(not Ledger.grant(nil, "", 10, 1))
local full = { version = 1, credits = 0, receipts = {} :: { [string]: number } }
for i = 1, Ledger.maxReceipts do
	full.receipts[tostring(i)] = 10
end
assert(not Ledger.grant(full, "new", 10, 1))
assert(Ledger.grant(full, "1", 10, 1) == full)
print("PASS wallet retries and bounds")
