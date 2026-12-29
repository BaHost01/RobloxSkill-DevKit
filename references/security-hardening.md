# Validate gameplay on the server

Trace an action from input to a state mutation. Treat client payloads, character position,
prompts and replicated physics as claims to check. See Roblox's
[client-server boundary guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary).

## RemoteEvent and RemoteFunction contracts

| Check in order | Example for a shop |
| --- | --- |
| Authenticated actor | Use the player supplied by the server event |
| Work budget | Limit per player and action before expensive reads or broadcasts |
| Shape | Exact argument count, bounded item string, finite positive integer quantity |
| State | Active character, loaded bag, current revision, shop open |
| Permission | Server-owned catalog, unlock, proximity and stock |
| Commit | Recheck after any yield, then debit and insert together without yielding |
| Feedback | Return a public result and current revision to the initiating player only |

Never accept a client price, refund amount, hit result, owner or datastore key. Cap nested
collections and text bytes before traversal. Verify table keys and instance ancestry.
Reject non-finite numbers using positive bounds. The comparison `value > limit` alone
does not reject NaN. Check each vector component before computing a direction.
Use a dedicated request ID and a bounded result history for retried operations.

## ProximityPrompt and physical triggers

Use `Triggered` on an anchored target. Check enabled state, current map membership,
living character, server-observed distance, any required line of sight, ownership,
cooldown and game phase. A hold duration on the UI is presentation. For timed tasks,
record a server start time and cancel if conditions change. A touch may fire from
multiple limbs, so deduplicate by actor and interaction. Recheck movement plausibility
for competitive rewards. A single anomalous observation can come from latency or respawn.

See [World.prompt](../starters/base/src/server/World.luau) for shared checks.
[The tycoon](../starters/tycoon/Game.luau) adds plot ownership. [The arena](../starters/battle-royale/Game.luau)
derives other players from the active roster. These are prototype mechanics. Higher stakes
need movement history, context-specific tolerances and review of network ownership.

## Rate limits and state lifetime

[Guard.gate](../starters/base/src/server/Guard.luau) returns `take(userId, now)` and
`forget(userId)`. Give each independently limited action a separate gate. Share one across
alternate routes to a single action. Call `forget` on removal. Use server time only.
A small token bucket can allow normal bursts. Also limit total server work and avoid
unbounded queues. Track aggregate rejections instead of logging every input.

## Review an implementation

1. Find alternate entry points and every yield between validation and mutation.
2. Test a valid request, invalid shape, stale state, repeated request, invalid target and disconnect.
   Compare pre- and post-action balances, inventory and effects.
3. Check that only intentional fields are sent to each audience. ServerStorage and
   ServerScriptService hold private game logic. ReplicatedStorage and Player attributes
   are public. Keep external credentials in a managed secret facility.
4. Inspect packages and asset scripts before including them. Do not depend on obfuscated
   names, client-only cooldowns or signed-looking values the client can invent.
5. Use [transaction tests](../recipes/Shop.spec.luau) and the [security audit](../workflows/security-audit.md).
   Document gaps separately from measured behavior.
