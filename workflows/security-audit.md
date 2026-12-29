# Review server authority

Work from owned source or an authorized test copy. Map the input path through every state
change. Include prompt triggers, touch handlers, remotes, tool activation and physics ownership.
See [validation](../references/security-hardening.md) and [items](../references/inventory-systems.md).

| Entry | Trusted fact to establish | Rejection behavior |
| --- | --- | --- |
| Equip or purchase | Server catalog, owner, inventory revision, capacity and funds | Leave balance, items and revision unchanged |
| Action on a part | Current character, live target under the expected map, range, phase, cooldown | No grant or expensive fan-out |
| Hit | Equipped weapon, alive state, server timing and legal targets | No damage or replicated hit effect |
| Data or receipt | Correct user key, schema, writer identity, unique operation | Cancel unsafe write and log a bounded diagnostic |

1. Mark where client input first arrives. Check that cheap shape and rate checks precede fan-out,
   storage and expensive spatial queries. Trace every alternative path to the same mutation.
2. Inspect server-only data placement and outbound payloads. List any private fields in public
   attributes or shared modules. Verify cleanup of per-player rate and request state.
3. Exercise normal and invalid inputs as local unit tests. Include a stale revision, duplicate
   event, disconnected owner, missing data and an out-of-range target on a private test map.
4. For each finding give location, precondition, consequence, fix and the test that proves it.
   State unobserved areas. Avoid automatic punishment from a single anomalous sample.
