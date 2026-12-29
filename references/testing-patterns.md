# Test gameplay in layers

| Layer | Example | What it proves |
| --- | --- | --- |
| Pure Luau | A stale inventory revision cannot buy twice | Rule transition for given inputs |
| Adapter with a fake | A timeout after commit is redelivered | Idempotence under a modeled failure |
| Build | Rojo output compared with the starter place | Source, class and parent match |
| Studio | Two players use the same plot | Replication, permissions and player feedback |
| Private test experience | Leave during a datastore write, then rejoin | Behavior of the integrated service path |

## Pure rule tests

Keep a module free of engine globals. Inject time, random choices and storage as arguments.
Assert rejected operations leave every affected field unchanged. Use fresh state for each case.
A generated project includes `tests/Rules.spec.luau` and `tests/Guard.spec.luau`. Run them
from the generated folder with `luau tests/Rules.spec.luau` and `luau tests/Guard.spec.luau`.

```luau
-- In tests/Example.spec.luau in a generated simulator
local Rules = require("../src/server/Rules")
local miner = Rules.new()
Rules.act(miner, "Mine")
Rules.act(miner, "Sell")
local balance = miner.cash
Rules.act(miner, "Sell")
assert(balance == 2 and miner.cash == balance and miner.gems == 0)
```

In an existing TestEZ project, put the same arrangement and assertions into its
`describe` and `it` blocks. Require the mapped ModuleScript in Roblox and use the
repository's runner and test-only mount. Do not expose test controls in a shipped place.

## Controlled failures

- Model a backend that calls an update transform twice and discards the first result.
  Then simulate a lost response after commit. See [Ledger.spec.luau](../recipes/Ledger.spec.luau).
- Vary the clock around an exact boundary. Use a fresh user ID alongside a throttled one.
- Test duplicate cleanup and a release function that throws. See [Scope.spec.luau](../recipes/Scope.spec.luau).
- Reorder snapshot and update delivery. An older revision must never replace a newer one.
- For random selection inject a seed or deterministic roll. Exercise both ends of every bucket.
  A statistical smoke test alone cannot detect all boundary errors.

## Studio checks

Start in a disposable copy. Exercise a normal action, an invalid action, a respawn and
a disconnect. In a server plus two clients observe the following sequence.

1. A joins and performs one action. Verify server state, A's HUD and the intended public effect.
2. B joins late. Check the initial snapshot, then have A and B act on the same object.
3. Reset A. Confirm exactly one HUD, one input binding and correct re-entry into the round.
4. Disconnect B during a transition. Verify cleanup, stable player counts and no stale writes.
5. Repeat under latency. Check client and server output separately and test a narrow screen.

Use [Studio operations](mcp-orchestration.md) for connected tests. Record version,
environment, steps, expected result, observed result and remaining gaps. A passing rule suite
cannot validate physical movement, device controls, asset permissions or live service access.
