# Last Signal · co-op horror

Restore the three blue relays, avoid the red warden and return to the green exit behind
the spawn. The team shares a 75-second clock. Each catch costs six seconds and sends the
caught player back to spawn. The warden gains speed with each active relay.

## Playtest

- [ ] Use the exit early. The round continues. Restore a relay twice and check it counts once.
- [ ] Connect a second client mid-round. The relay count and clock agree on both HUDs.
- [ ] Let the warden catch one player. Check that only that player moves back.
- [ ] Escape with all relays, then let a second round time out. Both outcomes reset in five seconds.

## Tune and extend

`Rules.new` sets the clock. `Game.step` chases the closest living character across an open
room. If you add walls, replace direct pursuit with bounded pathfinding and recompute only
when a target changes materially or the path is blocked. Provide non-color cues for relays,
an accessible brightness option and visual alternatives to any sound-based warnings.
Test a player leaving during the countdown and a reset during the results screen.
