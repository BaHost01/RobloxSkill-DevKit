# Failure patterns by symptom

Start with the earliest divergence between the expected and observed state. Verify a hypothesis
with one targeted check, then keep the smallest regression test that reproduces it.

## Lost state or duplicate grants

| Symptom | Inspect | Repair and prove |
| --- | --- | --- |
| New empty profile after a backend error | Does the load conflate error with missing data? | Freeze writes. Simulate a failed read and verify zero writes. |
| Progress rolls back after a fast rejoin | Old server's final save and current owner token | Reject an outdated owner inside the transform. Race two sessions. |
| A purchase sometimes grants twice | Gap between a benefit and receipt record | Commit both together. Replay after a simulated lost response. |
| A player claims another plot | Callback captures an old owner or free slot index | Check active player and current plot identity. Test slot reuse. |
| A currency balance becomes invalid | Checks written only as upper or lower rejections | Require finite bounded integers. Test negative, fractional, NaN and infinite values. |

See [persistence](datastore-persistence.md), [receipts](monetization-systems.md) and
[the shop transaction](../recipes/Shop.luau).

## Nothing happens in Play

- **No map in Edit**. The bundled maps are built in `Game.start` on the server. Press Play.
  Check the first server error, `Main` script class and folder names before editing the map.
- **Edits do not appear**. Confirm which file you opened. `Play.rbxlx` is the initial snapshot.
  Rebuild the edited source or verify a live sync to the right place.
- **Infinite yield**. Inspect case, parent, class and ownership on the affected side. Check
  streaming boundaries. A timeout needs a recovery branch. Avoid hiding a wrong path with longer waits.
- **require never returns**. Trace dependencies. Remove cycles and unbounded waits from module
  initialization. Inject collaborators during bootstrap after requiring them.
- **HUD misses the first change**. Connect to changes before reading the current snapshot.
  An event alone cannot bring late joiners up to date.
- **Device controls conflict**. Check focused input, consumed actions, overlapping touch targets
  and whether a stale ContextActionService binding still owns the key.

## Reliability degrades over time

- **Twice as many effects after respawn**. Count connections to long-lived services per character.
  Release the previous scope before subscribing again. Use [Scope](../recipes/Scope.luau).
- **Callbacks affect the wrong round**. Capture a round generation, then check it after every yield.
- **Items disappear from a list**. The length operator is unsuitable for sparse slot counts.
  Use explicit capacity and iterate occupied keys. Clone nested defaults before mutating them.
- **Shutdown hangs**. Stagger saves during play. Deduplicate concurrent leave and close requests.
  Bound retries, log unfinished keys privately and recover through the same ownership protocol.
- **Remote traffic grows quadratically**. Count recipients per action, aggregate deltas and send
  only to relevant observers. Keep cosmetic prediction local. See [profiling](performance-optimization.md).
