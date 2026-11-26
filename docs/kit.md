# The shared kit

Written for: whoever starts the next game here, or changes something every game depends on. Built for issue #32, 26 Nov 2026, after Topple Crew's tooling proved itself (see [next-game-decision.md](next-game-decision.md)).

The kit is the game-neutral part of what Topple Crew built: the design system's floor, the UI audit, camera framing, the test harness, and the analytics and physics plumbing. It lives in `packages/` and each game maps it into its place. It is deliberately small: only things that have no idea which game they are in.

## What is in it

| Piece | Where in the repo | Where in the place | What it does | Tests |
|---|---|---|---|---|
| `Contrast` | `packages/shared/Contrast.luau` | `ReplicatedStorage.Kit` | WCAG contrast ratio, luminance, and `checkPairs` for a game's colour pairs | `Contrast_Test` |
| `Limits` | `packages/shared/Limits.luau` | `ReplicatedStorage.Kit` | The design system's floor: text 14 px, tap 48 px, contrast 4.5:1 (3:1 large), 8 px from the edge. Frozen; change it for all games or not at all | `Contrast_Test` |
| `UiAudit` | `packages/shared/UiAudit.luau` | `ReplicatedStorage.Kit` | Checks any ScreenGui for off-screen, edge, text size and fit, tap size, overlap and contrast at the current viewport. Takes optional limits | Device matrix (it needs real GUI sizes, which Lune cannot give) |
| `Framing` | `packages/shared/Framing.luau` | `ReplicatedStorage.Kit` | `startZoom(aspect, fov, min, max, span)`: how far back the camera starts so `span` studs fit across the screen in portrait and landscape | `Framing_Test` |
| `RestTracker` | `packages/server/RestTracker.luau` | `ServerStorage.Packages` | Decides when physics things have come to rest by drift, not speed (issue #24) | `Rest_Test` |
| `AnalyticsKit` | `packages/server/AnalyticsKit.luau` | `ServerStorage.Packages` | The plumbing under a game's own Analytics module: pcall-wrapped calls, test seams, once-per-player funnel steps, per-player cooldowns | `AnalyticsKit_Test` |
| `PlayerData` | `packages/server/PlayerData.luau` | `ServerStorage.Packages` | Saved player data over ProfileStore (already shared before the kit) | `PlayerData_Test` |
| `RunUnitTest` | `packages/test/RunUnitTest.luau` | `ServerStorage.UnitTest` | The test harness that runs in Studio and, through `tools/test`, under Lune | Runs everything |

The kit's own tests are in `packages/test/Cases` and land in `ServerStorage.UnitTest.Cases.Kit`, so every game that maps the kit runs them. CI runs them against two games (Topple Crew, 125 tests; practice-obby, the 33 kit tests).

## What stays in each game, and why

Moving these would have meant guessing at a second game's needs, so they stay as patterns to copy.

| Stays in the game | Why | Pattern to copy |
|---|---|---|
| `Theme` (palette, type scale, spacing, radius) | A look is per game. It takes `Limits` and the maths from the kit | `games/topple-crew/src/shared/Theme.luau`, [design-system.md](design-system.md) |
| `Config` (names, tuning, `SITE_SPAN`) | All game rules | `Config.luau`; keep every remote's key equal to its name (a test checks it) |
| The Analytics event list | Events are the game's questions | `Analytics.luau`: seams on the module, `AnalyticsKit.new(Analytics, STEPS)`, one function per event |
| Progress and the daily contract | One game's retention idea; a second game may want a different one | `Progress.luau` (pure rules) and `Contract.luau` (applies them, injected dependencies), [daily-contract.md](daily-contract.md) |
| The round loop, sites, demolition, HUD | The game itself | |
| Device matrix HUD states | They drive one HUD's API | `tools/device-matrix.luau`: copy it, change `DEVICES` if needed, the `Ui` require and `STATES`; it already uses `Kit.UiAudit` |

## Starting a new game

1. `games/<name>/default.project.json`: copy a game's project file and keep these mappings (paths are from the game's folder):
   - `ReplicatedStorage.Kit` to `../../packages/shared`
   - `ServerStorage.Packages` to `../../packages/server`
   - `ServerStorage.UnitTest.RunUnitTest` to `../../packages/test/RunUnitTest.luau`, and `ServerStorage.UnitTest.Cases` as a Folder with `Kit` mapped to `../../packages/test/Cases`; add `"$path": "src/tests/Cases"` on `Cases` for the game's own tests (the UnitTest node needs `"$className": "Folder"`)
   - optional: `ReplicatedStorage.Packages` and `ServerStorage.ServerPackages` to `wally/` (ProfileStore needs it)
2. `rokit install`, then `GAME=<name> lune run tools/test` builds that game and runs the kit tests (and the game's).
3. Write the game's `Theme` using `Kit.Limits` and `Kit.Contrast`; add a `Theme_Test` that runs `checkTheme`.
4. Write `Analytics.luau` on `AnalyticsKit`; log on success, not intent; no joins or session length.
5. Run the game's HUD through `UiAudit` with the device matrix before it ships; portrait needs `StarterGui.ScreenOrientation = Sensor` and a `Framing.startZoom` call with the scene's span (see [portrait.md](portrait.md)).
6. Add the game to the `GAMES` list in `tools/typecheck.luau` and to the CI steps.

## Rules for changing the kit

- It must never require a game's code. A game may require the kit, not the other way round.
- A change needs a test that was seen to fail first, and the run must stay green for every game that maps the kit (`lune run tools/test` and `GAME=practice-obby lune run tools/test`).
- `Limits` are the floor for all games. Loosen one only with a written reason in the commit.
- Do not move something in on speculation. Wait until a second game actually needs it; this extraction moved only what Topple Crew already proved and nothing else.

## Checked in Studio (a build of this branch opened in a second window, not the published place)

- The place has `ReplicatedStorage.Kit` (Contrast, Framing, Limits, UiAudit), `ScreenOrientation = Sensor` from the project file, and none of the old `Shared.UiAudit` or `Shared.Framing`; `Theme.min` is the kit's `Limits`.
- Device matrix on the kit's `UiAudit`: 60 checks (5 devices, both orientations, 6 states), 0 failing; a deliberately broken HUD (30 px button, 10 px text) still caught `tap-size`, `text-size` and `text-fit`.
- Play in portrait: the kit's `Framing` put the camera 97 studs back and 0 of 277 site parts were off screen. A full round ran: the kit's `AnalyticsKit` logged the 3 funnel steps and the `RoundScored` event, and the collapse used `RestTracker`. The settle rig gave 2.9 s for the rocking slab and 1.5 s for the control.
- **Found and fixed by this check:** with ProfileStore missing (this build had no Wally install), `PlayerData.new` asserted and, because `Contract.openStore` only guarded the `require`, the whole round loop died. Start-up of saving is now one pcall with an in-memory fallback and a warning, with three tests written first. Not caused by the kit, but only a runtime check found it.
- One Skyline collapse in that session took 11.1 s (the cap is 10 s); the next three rounds took 5.5, 4.0 and 2.3 s. The moved code is identical and the rig is healthy, so it looks like the intermittent rocking of #24 on another site, but that is a guess. Tracked as an issue.

## Checked

- All 125 tests pass under Lune for Topple Crew, and the 33 kit tests pass against practice-obby. The 12 existing Analytics tests passed unchanged after the refactor, which is the evidence `AnalyticsKit` behaves as the old module did.
- Four deliberate breaks (cooldown removed, funnel steps logged every time, the rest tracker never resting, the wrong contrast formula) each failed both a kit test and a game test, then were restored.
- Type-check (`lune run tools/typecheck`) clean for both games.

## Not checked, or known gaps

- `UiAudit` has no unit test of its own: it needs real GUI sizes. It is covered by the device matrix and by the deliberate-breakage check made when it was written.
- Only the paths a Studio run exercised are runtime-checked (below). Not seen: a real phone, and the kit in a published place.
- **The published place still holds the old pasted copies** (`ReplicatedStorage.Shared.UiAudit`, `Shared.Framing`, and the earlier Studio-only edits). Rojo adds the new `Kit` folder but does not remove scripts it does not know about; after the next sync, delete those two leftovers in Studio so nothing requires a stale copy.
