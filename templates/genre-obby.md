# Skyline Relay · obby

Follow the numbered platforms to the gold finish. The clock begins at gate 1. Falling
below the course returns you to the last checkpoint. Use the finish prompt to race again.

## Playtest

- [ ] Jump to the first platform. Check that the counter advances once, even while standing still.
- [ ] Miss a jump or reset after gate 3. Recover at gate 3 with the same timer.
- [ ] Finish all eight gates. Replay more slowly. The lower personal time should remain.
- [ ] With two clients, advance one player only. The other starts at gate 0.

## Tune and extend

In `src/server/Game.luau` change the lateral offsets, spacing or elevation and retest
each jump with a default character. `Rules.cross` checks only the next volume. Its timing
uses server seconds. Session records are for practice. Before publishing a competitive board,
add movement plausibility checks and use a reviewed, monotonic best-time update.
For moving platforms, evaluate the root in the platform's object space and clean up motion
when the course unloads. Keep test cases for skipped gates, respawn and a slower replay.
