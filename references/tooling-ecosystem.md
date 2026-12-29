# Toolchain and project layout

Use the project's installed tools and pinned versions first. The starter generator requires only
Python 3.10 or later. Editing a Studio copy requires no CLI. Check the current
[Rojo project format](https://rojo.space/docs/v7/project-format/) when an unfamiliar mount appears.

## Find the owner

- **Studio**. Save a versioned copy. Inspect the actual instance class and parent. Choose one owner
  for each subtree before syncing. Avoid overwriting a teammate's live edits.
- **Rojo**. Identify the correct `*.project.json`. Follow `tree`, `$path`, `$className`, metadata
  and `emitLegacyScripts`. Paths are relative to the project file. Inspect `init` files before
  inferring that a directory corresponds to a Folder.
- **Other sync tools**. Respect the existing manifest and build command. Do not silently introduce
  a second source of authority.

## Generated project

| Source | Rojo default class | Studio location |
| --- | --- | --- |
| `src/server/Main.server.luau` | Script | ServerScriptService.DevKit.Main |
| `src/server/Game.luau` | ModuleScript | ServerScriptService.DevKit.Game |
| `src/shared/Theme.luau` | ModuleScript | ReplicatedStorage.DevKit.Theme |
| `src/client/Hud.client.luau` | LocalScript | StarterPlayer.StarterPlayerScripts.DevKit.Hud |
| `tests/` | Outside all mounts | Runs in standalone Luau only |

From the generated directory, use `rojo build -o Edited.rbxlx` to create a fresh place.
For live iteration run `rojo serve` and connect the matching plugin in a test copy. Review the
proposed changes before syncing. For multiple places consider restricting `servePlaceIds`.
Generate `rojo sourcemap default.project.json -o sourcemap.json` for compatible editors.
A successful build verifies packaging. Behavior needs a playtest.

## CLI diagnostics

From the kit folder run `python3 devkit.py doctor ../YourGame --json`.
The command reads top-level Rojo projects, reports service mounts, counts sources by filename
and looks for common review hints. It does not execute game code. Inspect warnings in their real
context. For example, two receipt handlers in independent places may be correct. Filename
classification misses custom RunContext and metadata overrides. Cross-check with the built tree.

## Packages, formatting and tests

1. Check the repository's tool manager and lockfiles. Pin dependencies, review their source and
   keep server-only packages separate from publicly replicated modules.
2. For Wally projects, read `wally.toml` and `wally.lock` before using `wally install`.
   Confirm the generated package folders match Rojo mounts. Never edit generated package code.
3. Respect the local StyLua and Selene configurations. Use `stylua --check src` and `selene src`
   where configured. Review failures before changing existing conventions.
4. Use `luau-compile --null` for syntax. Use `luau-analyze` on independent modules and a
   Roblox-aware analyzer with the project sourcemap and API definitions for engine code.
   Run the existing TestEZ, Lune or standalone runner. Keep tests out of live mounts.
5. Run [behavioral checks](testing-patterns.md) for the changed system. Keep generated places
   and local tooling output separate from hand-edited sources.

When a tool is absent, report the missing check. Avoid downloading arbitrary scripts or
executing a dependency installer to answer a question about existing source.
