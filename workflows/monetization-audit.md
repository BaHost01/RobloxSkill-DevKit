# Purchase and entitlement audit

Inventory each offer's product type, server identifier, presentation, eligibility check,
price source, callback owner, state mutation and recovery procedure. Compare with the actual
experience configuration where available. Use [receipt handling](../references/monetization-systems.md).

1. Check that the player can understand the benefit, price, duration and cancellation path
   on touch, keyboard and gamepad. Avoid misleading timers, repeated prompts and fictitious discounts.
2. Verify that the client requests a prompt only. Check pass ownership on the server.
   For a product, trace the purchase ID into the same durable update as the benefit.
3. Simulate an unknown ID, duplicate delivery, concurrent delivery, a timeout after commit,
   insufficient capacity, a missing profile and a server restart. Assert grant count and decision.
4. Verify that a late profile save cannot erase the grant. Confirm reconciliation and support
   steps for unresolved transactions. Use synthetic IDs and a private test environment.
5. Report release blockers first, then UX improvements. Provide measured funnel observations
   only if the user supplied data. Keep any pricing, legal and platform eligibility checks
   tied to current official guidance.
