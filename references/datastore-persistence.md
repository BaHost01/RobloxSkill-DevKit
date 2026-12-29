# Persistence, ownership and recovery

Start here for lost saves, overlapping servers, schema changes or durable rewards.
Generated games are session-only. Keep real API access disabled in a production experience
during Studio tests. Use mocks and a separate published test experience with isolated keys.
See [data stores](https://create.roblox.com/docs/cloud-services/data-stores) and
[GlobalDataStore](https://create.roblox.com/docs/reference/engine/classes/GlobalDataStore).

## Select the write model

| State | Suitable owner | Invariant |
| --- | --- | --- |
| Current round or UI selection | In-memory server or client owner | Discard on exit |
| Personal record | Dedicated key, compare inside `UpdateAsync` | The best time never increases |
| Whole inventory or profile | One session owner with a lease and revision | A stale writer cannot overwrite a later session |
| Paid currency | Durable per-user ledger in the same transaction as its purchase ID | Redelivery never credits twice |
| Global rank | Derived ordered projection | Losing a projection does not lose inventory |

## Load and session locking

Distinguish **successful empty read**, **existing value**, **invalid value** and **failed read**.
Only the first can create defaults. Never publish a writable empty profile after a failed read.
Expose loading and unavailable states to the player. Disable trades, purchases and grants until ready.

For complex profiles use the project's maintained session library and its actual installed API.
Do not mix direct writes with that library's keys. A custom protocol needs all of these properties.

1. Claim the record inside an atomic update. Use a unique per-session ownership token, expiration
   and monotonic revision. A server ID alone cannot distinguish two joins on the same server.
2. Decline an active foreign lease. Renew with a safety margin. Stop accepting writes before
   expiry if renewal cannot be confirmed. Handle lost ownership by freezing the session.
3. Serialize saves per key. Capture a validated snapshot and the revision it represents.
   Check ownership and the stored revision **inside every transform**, including final release.
   A stale callback returns nil. No yielding, UI updates or network calls inside the transform.
4. Acknowledging revision N must leave changes after N dirty. On an uncertain timeout read back
   the operation identity or retry an idempotent transform. Retrying an increment can double it.
5. Release on leave and during shutdown through the same idempotent path. If a load finishes
   after departure, release its lease without publishing it. Bound parallel flushes and use
   periodic staggered saves so shutdown is never the only checkpoint.

## Example · a monotonic record

A server script can store integer milliseconds in a dedicated store. This isolated value has no
other writer or metadata. Supply only a server-measured result after validating the course.

```luau
local store = game:GetService("DataStoreService"):GetDataStore("TrialTimes_v1")

local function record(userId: number, ms: number): number?
    if not (ms >= 1 and ms <= 86400000 and ms % 1 == 0) then
        return nil
    end
    local ok, best = pcall(function()
        return store:UpdateAsync("runner_" .. userId, function(old)
            if old == nil then return ms end
            if type(old) ~= "number" or not (old >= 1 and old <= 86400000 and old % 1 == 0) then
                return nil
            end
            return math.min(old, ms)
        end)
    end)
    if ok and type(best) == "number" then return best end
    return nil
end
```

A nil result means the record was not confirmed. Keep the session result separate and surface a
bounded retry. When an application uses associated user IDs or metadata, preserve those fields
explicitly in its transforms.

## Schema migrations and incident tests

Use a versioned record and deterministic migrations from each known historical version. Reject
future schemas. Deep-copy nested defaults. Preserve unknown fields needed by rolling deployments.
Validate numeric bounds, UTF-8, key shape and serialized size before committing. Keep IDs stable
when changing display names. For large inventories, prove consistency before splitting keys.

Test empty and malformed records, two simultaneous joins, delayed writes after lease loss,
a transform reevaluated with a newer value, a timeout after success, disconnect while loading
and close while a save is in flight. Verify results by reopening an isolated record.
Before rollout record backups and a restore rehearsal. Never restore older code that writes
an incompatible schema. See [purchase retries](monetization-systems.md) for a runnable transform.
