# Start a Roblox experience

Turn the request into one observable loop. For example, a player mines a prism, sees the bag
fill, sells once, buys a drill and earns more on the next interaction. Name the server state,
the interaction, the feedback and the reset condition. Decide which other players see each change.

## Choose a base

Pick by the loop, not by the first matching keyword. A parkour game with a shop starts
with checkpoints. An existing project follows [feature integration](feature.md).

| Starter | First behavior | Guide |
| --- | --- | --- |
| `sandbox` | Charge a beacon with a prompt | [First Light](../templates/game-scaffold.md) |
| `obby` | Ordered gates, recovery and personal times | [Skyline Relay](../templates/genre-obby.md) |
| `simulator` | Resource capacity, sell and upgrade | [Prism Quarry](../templates/genre-simulator.md) |
| `tycoon` | Private plot, timed income, construction | [Solar Works](../templates/genre-tycoon.md) |
| `rpg` | Bounty, encounter, reward, recovery | [Ember Trail](../templates/genre-rpg.md) |
| `horror` | Shared objectives, pursuit and a deadline | [Last Signal](../templates/genre-horror.md) |
| `battle-royale` | Shrinking zone, elimination and reset | [Closing Orbit](../templates/genre-battle-royale.md) |

## Build and adapt

1. Pick a new directory. From the kit run `python3 devkit.py new simulator ../Quarry`.
   Add `--dry-run` to preview. If the destination exists, inspect it first. Never replace another game.
2. Run the generated tests from the new directory. Read its `PLAYTEST.md` and establish baseline behavior.
   For manual Studio placement follow [the contract](../templates/game-scaffold.md).
3. Change `Rules` and its tests together. Implement world actions in `Game` and check the public HUD.
   Build the requested features in playable increments. Reuse the game's existing frameworks when integrating.
4. If adding persistence, design the schema and failed-load behavior first. Use a separate test experience.
   Keep paid entitlements out of prototypes unless requested. Include original assets or approved project assets.
5. For the original layout run `python3 devkit.py build ../Quarry -o Test.rbxlx` from the kit. For custom projects use `rojo build -o Edited.rbxlx` or sync a copy. Opening `Play.rbxlx`
   again runs the initial snapshot. Inspect output for server and client separately.
6. Test with a second player, a late join and a reset. Report the actual entry point, controls,
   what is temporary, what was verified, and one concrete way to tune the result.
