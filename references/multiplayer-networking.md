# Multiplayer from join to transfer

Model player lifetime, character lifetime and round lifetime separately. A player can respawn
during a round. A round can finish while a player loads. A character can be gone by the time a
yielding operation returns.

## Player management

See [Main](../starters/base/src/server/Main.server.luau) for the starter lifecycle.

1. Connect removal and addition signals, then enumerate existing players. Guard the join path so
   each player gets exactly one session. Attach character handlers and process an existing character.
2. Initialize server state before accepting actions. For asynchronous loads capture a generation
   and verify that the same player and session still exist after yielding.
3. On character spawn wait only for required parts, with a timeout. Re-equip from server state,
   reconnect per-character events, reset inputs, and restore approved checkpoints.
4. On removal, close the character and session scopes. Cancel queued actions and matchmaking,
   release the plot and remove per-player rate budgets. Finish durable writes through the profile owner.

## Replication and lobbies

| Data | Transport | Late join |
| --- | --- | --- |
| Public round, phase and end time | Replicated attributes or a versioned snapshot | Subscribe, then read current values |
| Private inventory or offers | Targeted response with revision | Request an authorized snapshot |
| Input | Intent through RemoteEvent or validated interaction | Reject until ready |
| Disposable visual hints | Local simulation or UnreliableRemoteEvent | Dropped updates must be harmless |

For a lobby, track player IDs, team, readiness and party together. Derive the minimum player
count from eligible connected participants. Recheck eligibility when countdown ends. Assign
the smaller team only if party and role constraints allow. Use Roblox Teams for presentation
and spawns, then enforce damage and team membership on the server.

## Rounds and reconnects

[Closing Orbit](../starters/battle-royale/Game.luau) uses a closed round roster and a separate solo
practice rule. Adapt the following states as your game grows.

| Phase | Transition | Edge case |
| --- | --- | --- |
| Lobby | Enough eligible players → countdown | Someone leaves and the count drops |
| Countdown | Timer reaches zero → lock roster and spawn | Late join waits for next round |
| Active | Terminal condition → resolve once | Simultaneous elimination, reset, disconnect |
| Results | Award by match and user ID → cleanup | Duplicate callback or uncertain save |
| Cleanup | Close round scope → lobby | Old animation, delayed timer or projectile |

For synchronized clocks, replicate an absolute end timestamp in `Workspace:GetServerTimeNow()`
units. Render locally and let the server enforce expiration. For reconnects use a server-owned
match record, a short reservation and a defined grace policy. Decide whether to restore a player,
spectate or queue them again. Never let reconnecting duplicate a reward.

## TeleportService

Use server-side `TeleportAsync`. Validate the destination, group and readiness. Assign a
transfer ID and record the handoff outside the client. Treat teleport data as a hint and
validate a ticket against its expected user, match, destination and expiry on arrival.
Keep reserved access codes and private state on the server.

```luau
-- Server-side dispatch helper. The caller owns retry state and the failure listener.
local TeleportService = game:GetService("TeleportService")

local function sendGroup(placeId: number, roster: {Player}, transferId: string)
    if #roster == 0 then return false, "empty roster" end
    local options = Instance.new("TeleportOptions")
    options.ShouldReserveServer = true
    options:SetTeleportData({transferId = transferId})
    return pcall(function()
        return TeleportService:TeleportAsync(placeId, roster, options)
    end)
end
```

Register `TeleportInitFailed` before dispatch. A protected call covers immediate errors, while
individual players can fail later. Restore UI and eligibility on terminal failure. Bound retries,
preserve group routing on a partial failure and reject callbacks for superseded transfers.
Test same-experience transfers where supported and check reserved-server identity separately.
See [teleport testing and limitations](https://create.roblox.com/docs/projects/teleport).

## Cross-server matchmaking

Use [MemoryStoreService](https://create.roblox.com/docs/cloud-services/memory-stores) for short-lived
tickets and coordination. Include a party ID, version, region preference, rating range and expiry.
Use bounded matchmaking windows and expand them with wait time. Claim each ticket conditionally.
If a worker dies, release or expire its claim and reconcile the party before requeueing.

Use MessagingService for best-effort notifications. Include a message ID and version, deduplicate
on receipt, and fetch the current record to recover missed notifications. Keep durable results in
a datastore. If ranked updates span multiple keys, store a match record first, apply each result
idempotently and reconcile unfinished projections. Test duplicate workers, expired tickets,
disconnected leaders, partial teleports and an out-of-order completion message.
