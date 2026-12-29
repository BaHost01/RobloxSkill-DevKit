# Closing Orbit · survival arena

After a six-second lobby, follow the moving blue circle for up to 45 seconds. Outside the
circle you lose shield. In multiplayer, use **F**, **gamepad X** or the touch **Pulse** button
to displace nearby rivals. With one player, the objective is to last until time expires.

## Playtest

- [ ] Practice alone. Leave the circle, return and check that shield loss stops.
- [ ] Start a two-player round. Pulse a rival within 14 studs. A second immediate pulse has no effect.
- [ ] Try pulsing from the lobby and from beyond the range limit. Neither should displace anyone.
- [ ] Join late or get eliminated. Wait in the lobby until the following round.
- [ ] Disconnect a finalist and check the survivor wins. Multiple survivors at timeout draw.

## Tune and extend

`Rules.circle` returns radius and X/Z offset. Keep the circle inside the deck and verify
that its movement remains reachable. `Main` rate-limits a no-argument intent. `Game.pulse`
checks round membership and computes the targets on the server. It uses direct displacement
in an open arena. Add obstruction and landing checks before introducing walls.
For teams, track the number of surviving teams and reject friendly pushes. For ranked play,
add movement validation, reconnect policy and durable match result IDs.
