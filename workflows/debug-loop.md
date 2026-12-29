# Debug from an observable failure

1. Capture the exact first failing message, stack, client or server, place, reproduction steps,
   expected state and actual state. Omit secrets, player identifiers and unrelated logs.
2. Reproduce on the smallest safe copy. Establish a passing control. Compare the live instance
   class and hierarchy with the Rojo mount or Studio path. Check [known failures](../references/sharp-edges.md).
3. Follow one failing value from producer to consumer. For replication faults log a request ID,
   revision and phase on each side. A missing result is different from a rejected request.
4. State a falsifiable hypothesis. Add one probe or a failing rule test. Change the narrowest owner
   of the fault. Avoid arbitrary delays and catch-all exception handlers that hide the symptom.
5. Repeat the same action and the passing control. For intermittent faults repeat under simulated
   latency, respawn and join-in-progress. If evidence disagrees, remove the probe and reconsider
   the hypothesis before patching again.
6. Stop a play session you started, remove temporary probes, and keep the regression test.
   Report reproduction, cause, fix, evidence and any remaining uncertainty.

Use [Studio operations](../references/mcp-orchestration.md) when connected. With files alone,
run available checks and supply exact Studio observations still needed. Silence in Output cannot
establish that a button worked or a save actually persisted.
