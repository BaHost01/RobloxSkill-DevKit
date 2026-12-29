# Release readiness

Record the target experience, place IDs, source revision, build artifact, tester and rollback owner.
Mark each gate **passed**, **failed**, **untested** or **not applicable** with evidence.
Preparing the release does not publish it.

## Build and recovery

- [ ] Build from a clean checkout or save a versioned Studio copy. Verify the target and dependencies.
- [ ] Open the exact candidate. Verify asset permissions, collision groups, streaming and spawn locations.
- [ ] Record the last working build, rollback steps and whether old readers can consume new saves.
- [ ] Test migrations, interruption, overlapping servers and recovery in a separate test experience.

## Player journey

- [ ] Join as a new and returning user. Find the objective, complete it, fail and retry.
- [ ] Check touch, controller and keyboard. Inspect safe areas, focus order, readable labels and translated strings.
- [ ] Run two clients, a mid-round join, character reset, disconnect, reconnect and round restart.
- [ ] Exercise the main interaction with latency. Confirm rejected actions never change another player's state.
- [ ] Compare slow frames, memory after repeated rounds, join time and server load against agreed targets.

## Trust, purchases and publication

- [ ] Review remote validation, private data, player-generated text filtering and asset provenance.
- [ ] Test receipt retries and pass ownership if applicable. Reconcile failed data loads and duplicate grants.
- [ ] Verify name, description, thumbnails, content disclosures, privacy, audience and permissions in current Studio or Creator Hub.
- [ ] Check error monitoring and support ownership. Remove debug commands, temporary flags and test IDs.
- [ ] Record launch checks and rollback triggers, including data-loss reports or a spike in failed grants.

List blockers and remaining untested gates. After an explicitly authorized release, verify a fresh join
on the intended version and monitor errors. Restoring code alone may not reverse a schema migration.
