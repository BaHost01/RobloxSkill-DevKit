--!strict
-- Dedicated per-user wallet, one key. The only writer is an UpdateAsync transform.
-- No yielding, analytics or mutable effects in these transforms.
export type Wallet = { version: number, credits: number, receipts: { [string]: number } }
export type Change = (Wallet?) -> Wallet?
export type Update = (string, Change) -> Wallet?
local Ledger = { maxReceipts = 10000, maxCredits = 1000000000 }

local function integer(n: number, max: number): boolean
	return type(n) == "number" and n >= 0 and n <= max and n % 1 == 0
end

function Ledger.grant(old: Wallet?, purchaseId: string, productId: number, amount: number): Wallet?
	local current: Wallet = if old == nil then { version = 1, credits = 0, receipts = {} } else old
	if
		type(current) ~= "table"
		or current.version ~= 1
		or type(current.receipts) ~= "table"
		or not integer(current.credits, Ledger.maxCredits)
	then
		return nil
	end
	if
		type(purchaseId) ~= "string"
		or #purchaseId < 1
		or #purchaseId > 128
		or not integer(productId, 2 ^ 53 - 1)
		or productId == 0
	then
		return nil
	end

	local recorded = current.receipts[purchaseId]
	if recorded ~= nil then
		return if recorded == productId then current else nil
	end
	if not integer(amount, Ledger.maxCredits - current.credits) or amount == 0 then
		return nil
	end
	local size = 0
	for _ in current.receipts do
		size += 1
		if size >= Ledger.maxReceipts then
			return nil
		end
	end
	local nextWallet = table.clone(current)
	nextWallet.receipts = table.clone(current.receipts)
	nextWallet.receipts[purchaseId] = productId
	nextWallet.credits += amount
	return nextWallet
end

function Ledger.process(
	update: Update,
	catalog: { [number]: number },
	userId: number,
	purchaseId: string,
	productId: number
): boolean
	local amount = catalog[productId]
	if not amount or not integer(userId, 2 ^ 53 - 1) or userId == 0 then
		return false
	end
	local ok, stored = pcall(update, "wallet_" .. tostring(userId), function(old: Wallet?)
		return Ledger.grant(old, purchaseId, productId, amount)
	end)
	return ok
		and type(stored) == "table"
		and type(stored.receipts) == "table"
		and stored.receipts[purchaseId] == productId
end

return table.freeze(Ledger)
