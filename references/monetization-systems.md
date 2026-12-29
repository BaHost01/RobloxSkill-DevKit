# Entitlements and repeatable purchases

Identify the product first. Passes represent ownership. Developer products can be bought
repeatedly. Subscriptions have a separate lifecycle. A client can open a purchase prompt.
Only the server establishes the benefit. Keep the starters free of automatic purchasing.

## Passes

Use server-side `UserOwnsGamePassAsync` in a protected call. Distinguish unavailable from
unowned. Refresh after a completed prompt and on a new session. Reapply a character benefit
on respawn without stacking it. Show price information from current product metadata
for the viewing user. Avoid hardcoded price or earnings assumptions.

## Developer products and ProcessReceipt

Map each product ID to one server-side grant rule. Keep retired IDs recoverable.
Check whether the experience uses `ProcessReceipt` or `BindReceiptHandler` for developer products.
Follow one documented routing scheme. Do not register competing handlers for the same product
or mix their decision enums. A prompt completion event is never proof of a grant.

The [Ledger module](../recipes/Ledger.luau) is a small, **dedicated wallet** example.
A purchase ID and its credits enter the same durable record. The pure transform can run
again against a different current value. An uncertain write remains unresolved. A retry
recognizes an existing matching purchase. Verify the timeout-after-commit case with
[Ledger.spec.luau](../recipes/Ledger.spec.luau).

### Server adapter for an isolated test experience

Place the module as `ServerScriptService/Ledger`, alongside one Script that owns
`ProcessReceipt`. Supply your test product mapping. The empty catalog below grants nothing.
Use a new wallet store with no other writers. This sample handles durable credits only.

```luau
local Marketplace = game:GetService("MarketplaceService")
local store = game:GetService("DataStoreService"):GetDataStore("TestWallet_v1")
local Ledger = require(script.Parent.Ledger)
local catalog: {[number]: number} = {} -- test product ID mapped to positive credits

local function update(key, transform)
    return store:UpdateAsync(key, transform)
end

Marketplace.ProcessReceipt = function(receipt)
    local confirmed = Ledger.process(update, catalog, receipt.PlayerId, receipt.PurchaseId, receipt.ProductId)
    if confirmed then
        return Enum.ProductPurchaseDecision.PurchaseGranted
    end
    return Enum.ProductPurchaseDecision.NotProcessedYet
end
```

### Boundaries and reconciliation

- The committed wallet is the benefit. Refresh displays from committed state after success.
  Never add the amount again to an unsynchronized profile or save an old balance over the wallet.
- The demonstration stops new grants at its configured receipt or credit cap. Monitor size
  well before that point. Disable new offers and reconcile unresolved purchases. Design a
  durable growth strategy before real sales. Deleting receipts by age alone can reopen a duplicate.
- A catalog miss, schema conflict, backend failure or unverified result must raise an operational
  signal in the host application. Record a privacy-safe correlation ID, reason and resolution owner.
  Keep receipt data out of client-visible attributes and public logs.
- Replay the same purchase, two distinct purchases, a conflict and a failed write in isolation.
  Verify the final balance after rejoin. Use separate workflows for fulfillment that spans keys
  or external systems. A single datastore update cannot make those side effects atomic.

## Offer design

Explain benefit, duration, terms and cancellation before the prompt. Keep the game understandable
without purchases. Check current eligibility and policy for ads, paid random items, subscriptions
and audience restrictions for the target experience. Show an unavailable state when needed.
For earnings analysis use the creator's actual reporting period, eligible revenue and official rates.

Sources include [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService),
[developer products](https://create.roblox.com/docs/production/monetization/developer-products)
and [passes](https://create.roblox.com/docs/production/monetization/passes).
