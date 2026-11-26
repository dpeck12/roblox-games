# Tooling decisions

Written for: whoever adds a library or tool to this repo and wants to know what was considered and why.

Written 26 Nov 2026 from a comparison of this repo with the stack Roblox developers typically use (see [game-types-universe.md](game-types-universe.md) for the market side). Each row maps to a board item.

| Tool | Decision | Board |
|---|---|---|
| Unit tests outside Studio (Lune, Jest-roblox) | **Done with Lune** (`tools/test`, 34 of 43 tests, in CI). Jest-roblox not needed | #15 |
| Wally | **Done.** Manifest in `wally/` (not the root, see below); CI runs `wally install` | #16 |
| ProfileStore | **Done** behind `PlayerData` (same API), with one-time migration of old saves. Checked in Studio with the real module (26 Nov 2026) | #17 |
| luau-lsp analyze in CI | **Done** (`tools/typecheck`, in CI). Complements selene, does not replace it: luau-lsp checks types, selene lints | #18 |
| Lune for repo scripts | Installed and pinned; first script is `tools/test` | #19 |
| Janitor, Promise, Signal | **No for now** (audited 26 Nov 2026, see below); Wally is ready when needed | #20 |
| UI library (Fusion, react-lua) | **No** (see below) | #21 |
| ECS (Matter, Jecs) | **No** (see below) | #22 |
| ConfigService, AnalyticsService, Open Cloud | Analytics done; ConfigService later (see below) | #23 |

## What is in place today

Rojo, Rokit (rojo, selene, stylua pinned), luau-lsp in VS Code, CI that lints, format-checks and builds both places. Tests run inside Studio through the connector ([testing.md](testing.md)). Analytics is in `Analytics.luau` ([analytics.md](analytics.md)).

## Blocked on tool trust

Lune is trusted and pinned. Wally and luau-lsp still need trusting on this machine before #16 and #18 can start:

```
rokit add UpliftGames/wally
rokit add JohnnyMorganz/luau-lsp
```

CI trusts each pinned tool by name in `.github/workflows/ci.yml` before `rokit install` (CI had never passed before this; see commits for #19). When `rokit.toml` gains a tool, add its `owner/name` to that loop or CI fails on trust.

## UI library: no (#21)

Topple Crew's UI is one HUD in `Ui.luau` (345 lines) built from plain Instances, with colours and sizes from `Theme` and a layout audit (`UiAudit`) that already catches overlap, text size, tap size and contrast on 9 simulated devices.

- Fusion and react-lua add a reactive layer that pays off when many screens share changing state (shops, inventories, menus). One HUD does not.
- Both would change how the audit finds elements. The audit reads real Instances, so it would still work, but the cost is new code to learn and maintain for no gain today.
- **Revisit when** a game has three or more screens driven by the same state (shop plus inventory plus settings).

## ECS: no (#22)

An ECS such as Matter or Jecs helps when thousands of entities run the same logic every frame. Topple Crew has one round at a time, a tower of at most 300 blocks (the Site budget) and physics done by the engine. The structure that exists (`Round`, `Site`, `Demolition`, `Analytics` modules with the server deciding) fits a round-based game.

- **Revisit when** a game simulates hundreds of agents (crowds, projectiles, tower defence waves) in its own code rather than with engine physics.

## ConfigService and analytics (#23)

- **AnalyticsService:** done. One funnel (4 steps) and one custom event (`RoundScored`). Not logged: economy events, because the game has no currency yet. When coins or purchases arrive, add resource events (source and sink) in `Analytics.luau`.
- **ConfigService:** not used. The natural first use is the star thresholds and the plan timer in `Config.luau`, so they can be tuned from the `RoundScored` data without a publish. Do this after the first real players give data, and keep the in-code values as the default if the config call fails.
- **Open Cloud:** not needed yet. It becomes useful for developer products and game passes once there is something to sell.

## Wally layout (#16)

- Manifest: `wally/wally.toml`. Add `[dependencies]` (client and server, installed to `wally/Packages`, mapped to `ReplicatedStorage.Packages`) and `[server-dependencies]` (`wally/ServerPackages`, mapped to `ServerStorage.ServerPackages`). Run `wally install` in `wally/`.
- **The manifest must not sit at the repo root.** Wally deletes a `Packages` folder next to the manifest on every install. At the root that is the same folder as our own `packages/` on Windows (names ignore case), and install deleted `packages/server/PlayerData.luau` while this was being set up (restored from git, nothing lost). Do not move it.
- Rojo maps both folders as optional paths, so builds work before anything is installed. Installed packages are git-ignored; `wally/wally.lock` is committed.
- Our own server modules stay in `packages/server` (`ServerStorage.Packages`). Wally packages are a different thing from that.

## ProfileStore (#17)

- `PlayerData` keeps its API (`new`, `get`, `onLoaded`, `start`) and now uses `lm-loleris/profilestore@1.0.3` (Apache-2.0, server realm, `wally/ServerPackages`). ProfileStore does the autosave and the save on shutdown.
- Data lives in a DataStore named `<storeName>_Profiles`, key = UserId. Old saves (`player_<UserId>` in `<storeName>`) are copied in once on first load and never changed or deleted, so rolling back is safe.
- **Behaviour change:** if a player's data cannot be started, or another server takes their session, they are kicked with a message. Before, they played on defaults and nothing saved. Playing on blank data risks overwriting a real save later.
- Covered by `PlayerData_Test` (fakes under Lune and Studio).
- **Checked with the real module in Studio (26 Nov 2026, #29).** The module was fetched from GitHub into a temporary folder and matched the pinned package byte for byte (64,654 bytes). With ProfileStore's in-memory `.Mock` store (no real DataStore touched), 11 of 11 checks passed: an old save of `stage = 5` migrated in; defaults filled in; the old store was read once; changed data (`stage 9, coins 3`) survived release and reload by a fresh `PlayerData`; the old save was not read again (it would have reset `stage` to 1); and a second session for the same key was refused while the first was active. The temporary folder was removed and the place was not saved.
- **Follow-up from a second, independent check the same day** (practice-obby place, `docs/testing.md`): the "refused" duplicate session was refused by an uncaught error, because the real ProfileStore throws instead of returning nil. `PlayerData.load` now catches it and kicks the player like any other failed load (a271a85).
- **Still not checked:** a real DataStore (needs the *Save & load data* MCP scopes and Game Settings, Security, Enable Studio Access to API Services), and a lock between two different servers (the test ran on one server). Do both on a published test server before shipping progression or purchases (#31).

## Janitor, Promise and Signal: not yet (#20)

Audit of every `Connect`, `Once`, `task.delay` and `Destroy` in Topple Crew (client and server, 26 Nov 2026):

- Every long-lived connection (Players, remotes, input, attribute changes) is made once at startup and lives for the whole session. Nothing is connected per round, so nothing accumulates.
- Short-lived things clean themselves up: `Effects.shake` disconnects when it ends, ghost charges use `Once` plus `Debris`, markers and blocks are destroyed by the code that makes them.
- No multi-step async flow exists (no purchases, teleports or HTTP). Remotes plus `task.delay` are enough, so Promise would add a style without removing complexity.
- Modules call each other directly (Round to Analytics), so there is no event publishing that a Signal library would clean up.

Two small things seen, neither worth a library: starting `shake` twice within its 0.3 s resets the camera offset when the first one ends, and a ghost charge whose tap the server rejects leaves a `Once` listener until the next charge count change (it cleans itself then).

**Adopt when:** a game makes objects per round that own several connections (enemies, round-scoped UI) so a cleanup object saves real code (Janitor: `howmanysmall/janitor`); a flow chains several async steps that can fail (Promise: `evaera/promise`); or modules need to publish events to several listeners (Signal: `sleitnick/signal`). Add the name under `[dependencies]` in `wally/wally.toml`, run `wally install` in `wally/`, and add a test that shows the cleanup.
