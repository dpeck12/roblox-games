# Tooling decisions

Written for: whoever adds a library or tool to this repo and wants to know what was considered and why.

Written 26 Nov 2026 from a comparison of this repo with the stack Roblox developers typically use (see [game-types-universe.md](game-types-universe.md) for the market side). Each row maps to a board item.

| Tool | Decision | Board |
|---|---|---|
| Unit tests outside Studio (Lune, Jest-roblox) | Wanted. Studio tests exist (43); CI cannot run them yet | #15 |
| Wally | Wanted, but only once a library needs it | #16 |
| ProfileStore | Wanted before progression or purchases | #17 |
| luau-lsp analyze in CI | Wanted | #18 |
| Lune for repo scripts | Wanted; also unlocks #15 | #19 |
| Janitor, Promise, Signal | Not yet; adopt where code leaks or async hurts | #20 |
| UI library (Fusion, react-lua) | **No** (see below) | #21 |
| ECS (Matter, Jecs) | **No** (see below) | #22 |
| ConfigService, AnalyticsService, Open Cloud | Analytics done; ConfigService later (see below) | #23 |

## What is in place today

Rojo, Rokit (rojo, selene, stylua pinned), luau-lsp in VS Code, CI that lints, format-checks and builds both places. Tests run inside Studio through the connector ([testing.md](testing.md)). Analytics is in `Analytics.luau` ([analytics.md](analytics.md)).

## Blocked on tool trust

Rokit asks you to trust each new tool before it installs. The items that need new tools (#15, #16, #18, #19) cannot start until these are trusted on this machine:

```
rokit add lune-org/lune
rokit add UpliftGames/wally
rokit add JohnnyMorganz/luau-lsp
```

CI runs `rokit install`, so check that it also trusts them there before pushing a changed `rokit.toml`.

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
