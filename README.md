# RobloxSkill DevKit

Build a Roblox prototype from a terminal, open it in Studio, and change the rules in Luau.
The same kit installs as **roblox-game** for Claude Code, Codex, Gemini CLI and Antigravity.

[Start a game](#start-a-game) · [Install the skill](#install-the-skill) · [Inspect a project](#inspect-a-project) · [Run tests](#run-tests)

## Start a game

From this repository's root, with Python 3.10 or newer, run the following in PowerShell.
On macOS or Linux replace `py -3` with `python3`. No pip install or Roblox credentials are needed.

```powershell
py -3 devkit.py new obby ../Skyline
```

Open **Skyline/Play.rbxlx** in Roblox Studio and press **Play**. The server builds the world
at runtime. Jump to gate 1, miss a platform to test respawn, then finish and try to beat your time.
All starter progress is session-only. There are no live purchases or data store writes.

Prefer to skip Python? Download the **RobloxSkill-DevKit** artifact from a successful
[DevKit run](https://github.com/BaHost01/RobloxSkill-DevKit/actions/workflows/devkit.yml)
and open a starter's `Play.rbxlx`. You can also [place the files manually](templates/game-scaffold.md).

| Pass to `new` | Game | First thing to try |
| --- | --- | --- |
| `sandbox` | [First Light](templates/game-scaffold.md) | Charge a beacon three times |
| `obby` | [Skyline Relay](templates/genre-obby.md) | Race eight checkpoints |
| `simulator` | [Prism Quarry](templates/genre-simulator.md) | Mine, sell and upgrade a drill |
| `tycoon` | [Solar Works](templates/genre-tycoon.md) | Build a private solar array |
| `rpg` | [Ember Trail](templates/genre-rpg.md) | Take a bounty and duel a guardian |
| `horror` | [Last Signal](templates/genre-horror.md) | Repair relays together before a blackout |
| `battle-royale` | [Closing Orbit](templates/genre-battle-royale.md) | Dodge a shrinking zone solo or push rivals out |

### Edit and rebuild

Change `src/server/Rules.luau` for game logic, `src/server/Game.luau` for the map,
`src/shared/Theme.luau` for colors or `src/client/Hud.client.luau` for presentation.
From the kit folder, rebuild to a fresh file.

```powershell
py -3 devkit.py build ../Skyline -o ../Skyline/Edited.rbxlx
```

The built-in packer handles the original three flat source folders. Use
`rojo build -o Edited.rbxlx` inside the generated project for custom mounts, metadata,
nested folders or models. The snapshot and source tree do not sync automatically.
Save Studio edits under a separate name. Each project includes a playtest guide and Luau tests.

## Install the skill

Choose **one** client and scope. For the current user, run the matching command.

| Client | Command | User directory |
| --- | --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills) | `py -3 devkit.py install claude --user` | `~/.claude/skills/roblox-game` |
| [Codex](https://developers.openai.com/codex/skills/) | `py -3 devkit.py install codex --user` | `~/.agents/skills/roblox-game` |
| [Gemini CLI](https://geminicli.com/docs/cli/skills/) | `py -3 devkit.py install gemini --user` | `~/.gemini/skills/roblox-game` |
| [Antigravity](https://antigravity.google/docs/skills/) | `py -3 devkit.py install antigravity --user` | `~/.gemini/config/skills/roblox-game` |

For one game, replace `--user` with `--project ../Skyline`. Codex and Antigravity share
the project path `.agents/skills/roblox-game`. Reload the client and select `roblox-game`.
Try “Add a personal best timer to this obby and test two players finishing independently.”

The installer copies the [skill](SKILL.md), CLI, references, workflows, templates, starters and recipes.
It leaves existing directories untouched. To update, move the previous installation outside
the skills directory, install again and compare local edits. To uninstall, remove that installed copy.
[Studio MCP](references/mcp-orchestration.md) is optional and configured separately.

## Inspect a project

```powershell
py -3 devkit.py list
py -3 devkit.py search "session locking" --limit 3
py -3 devkit.py doctor ../Skyline --json
```

`doctor` reads top-level Rojo mounts, counts source files and flags review candidates like
client data store calls and multiple receipt owners. It skips common dependency folders.
These are filename and text checks, not full Luau analysis. Review findings in context.
All commands support `--json`. Preview writes with `--dry-run`. A failed diagnostic returns 1,
warnings return 1 with `--strict`, and invalid usage or a conflicting output returns 2.

## Extend the kit

- [Integrate a feature](workflows/feature.md), [debug](workflows/debug-loop.md), [profile](workflows/performance-audit.md) or [prepare a release](workflows/publish-checklist.md).
- Use [Shop](recipes/Shop.luau) for revision-checked purchases, [Scope](recipes/Scope.luau) for cleanup and [Ledger](recipes/Ledger.luau) to study idempotent wallet updates. Read the [limits](references/monetization-systems.md) before adapting the wallet.
- [SKILL.md](SKILL.md) indexes all 16 reference topics and eight workflows. The [original plans](docs/plans/) document the previous version. [Earlier long-form examples](https://github.com/BaHost01/RobloxSkill-DevKit/tree/3f38c3f6cce34d325b7e504bb7f39f41051d4c47) remain available for migration.

## Run tests

```powershell
py -3 -m unittest discover -s tests -v
```

Python tests run without third-party packages. With Luau, Rojo and StyLua on PATH, the suite
also checks formatting, compiles marked Luau examples, runs the rule and recipe specs and
compares each generated place with a Rojo build. Set `DEVKIT_REQUIRE_TOOLS=1` to fail on missing
tools. Set `DEVKIT_ROBLOX_DEFS` to a Roblox definitions file and install `luau-lsp` to type-check
each generated project. See the [CI tool versions](.github/workflows/devkit.yml).

Studio playtests are separate. Use the generated `PLAYTEST.md` for input, respawn, device and
multiplayer checks.
