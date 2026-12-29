# First Light · starter contract

Open `Play.rbxlx` in Studio and press **Play**. Approach the blue beacon, use its prompt
three times, then activate it once more. The charge goes 1 → 2 → 3 → 1 on your HUD.
Another player's charge stays independent. Reset your character and repeat. Leaving clears your progress.

## Build from source

In the kit, `python3 devkit.py new sandbox ../FirstLight` assembles `starters/base` with
`starters/sandbox`. All modes share the contract below. The generated `src` tree is the
editable source. The initial place is a separate snapshot. From the kit run `python3 devkit.py build ../FirstLight -o Test.rbxlx` for the flat layout, or use `rojo build -o Edited.rbxlx`
from your new folder after changing files.

## Manual Studio placement

Create a Folder named `DevKit` under **each** parent below in a fresh, empty place.
For manual placement strip the file extensions and the `.server` or `.client` suffix.
Use the selected mode's Game and Rules together. Avoid a second baseplate under a floating course.

| Parent of DevKit | Class and name | Source in the kit |
| --- | --- | --- |
| ReplicatedStorage | ModuleScript Theme | `starters/base/src/shared/Theme.luau` |
| ServerScriptService | ModuleScripts World and Guard | `starters/base/src/server/` |
| ServerScriptService | ModuleScripts Game and Rules | Selected folder under `starters/` |
| ServerScriptService | Script Main | `starters/base/src/server/Main.server.luau` |
| StarterPlayer → StarterPlayerScripts | LocalScript Hud | `starters/base/src/client/Hud.client.luau` |

## Add a mode

Keep logic in `Rules` independent of Roblox globals. Provide a `title` string and synchronous
`start()`, `join(player)` and `leave(player)` functions in `Game`. Optional `spawn(player)`
runs after the character root appears. Optional `step(dt)` receives elapsed seconds capped at 0.5.
Optional `pulse(player)` enables the no-argument input remote and mobile action button.

`World.prompt` checks a live player, anchored map target, range and shared per-player cooldown.
The mode checks ownership, phase and affordability. `World.show` writes public HUD attributes.
Never put secrets or private data there. Release player records and per-player instances in `leave`.

## Verify

- [ ] The HUD appears once after reset. Each player sees their own objective.
- [ ] Holding or repeating the prompt cannot skip the intended progression.
- [ ] A late join starts cleanly. Leaving releases per-player state.
- [ ] Test keyboard, controller and a narrow touch screen. Check server and client Output separately.
- [ ] Run `luau tests/Rules.spec.luau` and `luau tests/Guard.spec.luau` in the generated folder.
