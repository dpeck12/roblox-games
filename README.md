# roblox-games

Roblox games, written in Luau in VS Code and synced into Roblox Studio with Rojo.

| # | Game | Folder | Purpose | Status |
|---|---|---|---|---|
| 0 | Practice Obby | [games/practice-obby](games/practice-obby) | Learn the full pipeline: code, Studio, saving, publishing | Playable |
| 1 | Topple Crew (working title) | [games/topple-crew](games/topple-crew) | Co-op physics demolition, see [design](docs/games/topple-crew.md). Chosen from [usage data](docs/choosing-a-game.md) | Week 1: one site playable |

New here? Start with [docs/getting-started.md](docs/getting-started.md). Testing UI on every screen size: [docs/display-testing.md](docs/display-testing.md). Look and tokens: [docs/design-system.md](docs/design-system.md).

## Layout

```
games/<name>/
  default.project.json   Rojo project: maps src/ folders into the Roblox game tree
  src/server/            Server scripts (ServerScriptService). The server owns game state.
  src/client/            Client scripts (StarterPlayerScripts). Run on each player's device.
  src/shared/            Modules both sides use (ReplicatedStorage)
packages/
  server/                Server modules shared by every game (ServerStorage.Packages)
packages/shared            Shared kit, client side: contrast, limits, UiAudit, framing (ReplicatedStorage.Kit; see docs/kit.md)
packages/test              Shared test harness and the kit tests
tools/                   Studio test runners (device matrix)
docs/                    Setup, workflow, design system, display testing
```

Rojo file names decide what each file becomes in Roblox:

| File | Becomes |
|---|---|
| `Name.server.luau` | Script (runs on the server) |
| `Name.client.luau` | LocalScript (runs on the player's device) |
| `Name.luau` | ModuleScript (runs when something calls `require` on it) |
| `init.server.luau` in a folder | That folder becomes a Script, and the other files in it become its children |

## Commands

Requires [Rokit](https://github.com/rojo-rbx/rokit) and Roblox Studio (see getting started).

```sh
rokit install                                         # install pinned rojo, selene, stylua
mkdir build                                           # first time only
rojo build games/practice-obby -o build/practice-obby.rbxl   # build a place file to open in Studio
rojo serve games/practice-obby                        # live-sync code into Studio
selene games packages tools                          # lint
stylua games packages tools                          # format
```

## Ground rules

- **Server decides.** Anything that matters (progress, currency, scores) is changed on the server. Clients only ask, and the server checks.
- **Never lose progress.** Save data through `packages/server/PlayerData` (ProfileStore underneath: one server holds a player's data at a time). If a player's data can't be loaded they are kicked, never let to play on blank data that could overwrite their save later.
- **Phone first.** Most Roblox players are on phones. Test on a real phone and in Studio's device emulator before every publish.
- **Code in git, maps on Roblox.** Scripts live here. Anything built by hand in Studio is saved with the place on Roblox, not in git.
- **Original work.** No copies of existing games, their names, characters or art.

## Licence

MIT, see [LICENSE](LICENSE).
