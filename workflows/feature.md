# Extend an existing game

## Trace one player action

Follow input → controller → transport → server handler → state owner → replication → display.
Record instance paths and which file produces each. Look for alternate paths such as NPC grants,
shop buttons and receipt callbacks. Check the current bootstrap order before adding a new module.

## Design the smallest compatible change

- Define a normal case and a failure case with observable outcomes. For example, buying the final
  available seed consumes one payment. A repeated request leaves the wallet unchanged.
- Reuse the current data owner, network conventions, input bindings and cleanup utilities.
  Add an adapter at one boundary when a format changes. Keep the old readers working during rollout.
- For responsive actions, let the client predict animation and reconcile it with the server result.
  Include a revision or correlation ID if responses can arrive out of order.
- Decide what happens if the player resets or disconnects while an operation yields.
  Re-check membership and the operation's generation before committing delayed work.

## Deliver

Add the rule test first, connect the server path, then expose presentation and controls.
Check old and new flows, two users racing, and a resource returning to baseline after cleanup.
Use [testing patterns](../references/testing-patterns.md). Report any data or compatibility
migration separately. Do not install a second bootstrapper or replace the project with a starter.
