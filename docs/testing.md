# Testing

Written for: whoever changes Topple Crew's code and wants to know it still works, and how it holds up on a slow connection.

Three kinds of check, all driven from Studio through the connector:

| Check | What it covers | Where |
|---|---|---|
| Unit tests | Scoring rules, sites, config, theme, analytics funnel | `games/topple-crew/src/tests/` |
| [Device matrix](display-testing.md) | HUD layout on 9 devices | `tools/device-matrix.luau` |
| Network test (this page) | How the game feels under Wi-Fi, 4G and 3G | below |

## Unit tests

**Run without Studio (also what CI runs):** `lune run tools/test` from the repo root (`GAME=practice-obby lune run tools/test` for another game), with rojo and lune on PATH (`rokit install`). It builds the place, reads it with Lune and runs the same `RunUnitTest` and cases as Studio, then exits 1 on any failure. Pass a name to run one file (`lune run tools/test Demolition`). Services Lune lacks are stubs (`Players` is a fake with no-op events), so use the test seams below for anything else.

**Studio only:** nothing right now: all 51 tests run under Lune (about 0.3 s), `Site_Test` included since `Site` and `Demolition` call `SetNetworkOwner` inside a function in a `pcall` (reading `part.SetNetworkOwner` outside a pcall fails under Lune, which lacks the method). What Lune cannot check is anything needing the engine: physics (`Demolition.watchCollapse`, covered by `tools/settle-rig.luau` in Studio), rendering and remotes. If a future case needs the engine, add it to `STUDIO_ONLY` in `tools/test.luau` with the reason (the runner prints it).

**Run in Studio:** start Play, then in the **Server** datamodel run
`require(game.ServerStorage.UnitTest.RunUnitTest)()`. Pass a name to run one file, for example `("Demolition")`. Results print as `[PASS]` / `[FAIL]` lines and a `[SUMMARY]` line; zero `[FAIL]` and `[TIMEOUT]` is a pass. Rojo puts the harness in `ServerStorage.UnitTest` (server only, never sent to players).

| File | Tests | Covers |
|---|---|---|
| `Theme_Test` | 9 | Contrast maths, the shipped colour pairs, type floor, tokens frozen |
| `Config_Test` | 5 | Unique remote and attribute names, legacy colours match Theme, tuning sane |
| `Demolition_Test` | 11 | Star rules: target share, café damage, spare charge, boundaries, empty tower, height ignored |
| `Progress_Test` | 13 | Daily contract rules: UTC day number, featured site cycle, streak start, extend, restart after a missed day, best stars |
| `Contract_Test` | 10 | Who gets credit (planters only, today's site, enough stars, once a day), HUD attributes, late-loading data |
| `Cases/Kit/*` | 33 | The shared kit ([kit.md](kit.md)): `Contrast` 9, `Framing` 9, `Rest` 8 (the rest tracker that ends a collapse by drift, not speed), `AnalyticsKit` 7. Runs in every game that maps the kit; CI also runs it against practice-obby (`GAME=practice-obby lune run tools/test`) |
| `Modifier_Test` | 7 | Daily modifiers: deterministic by day, cycles including a plain day, every site meets every modifier in 30 days, each is a trade, charges clamped, names fit the HUD |
| `Site_Test` | 9 | Ten sites with distinct silhouettes, rotation wraps, unique names, each within the 300 block budget with roles and a ground-level target |
| `Analytics_Test` | 22 | Funnel steps fire once and in order, `RoundScored` fields, a failing service never throws, `RoundShape`, `FirstPlant` and the round bucket (#38) |
| `Plant_Test` | 8 | The PlantCharge path (#37): positions that are NaN, infinite, far away or not a vector are rejected; the per-player rate limit |
| `ResultText_Test` | 7 | The results card words: title, detail, and the one tip that names the next star (#39) |
| `Guide_Test` | 13 | The first-round guide: which step, when it stops, which base blocks to outline (#39) |
| `SfxPlan_Test` | 8 | Every game event has a sound, ids and volumes valid, every id has a source, pitch rises per tick and per star, blast volume rules (#40) |
| `FxPlan_Test` | 8 | Blast effect sizes: at most 40 particles per charge and 120 per blast, shake and camera punch grow with charges and stay small, landing puffs are capped and spaced (#41) |
| `Theme_Test` additions (#design) | +3 | Motion and elevation tokens in range, disabled colour is not a faded primary, world contrast pairs |
| `PlayerData_Test` | 13 | ProfileStore-backed saving with fakes: load, key by UserId, one-time migration of old saves, kick on failure or takeover, release on leave |
| `Accessibility_Test` | 11 | Quality line 23: every signal colour pair holds 3.0:1 under protanopia, deuteranopia and tritanopia (or names its non-colour cue), reduced motion turns off shake, punch, rumble and confetti, no repeat fast enough to flash (6 Dec) |

Total 202 for Topple Crew (169 of its own plus the 33 kit tests), all passing under Lune and in a Studio Play session (1 Dec 2026). `tools/settle-rig.luau` is the matching in-game check for the collapse settle rule.

**Tests check the contract, not the code.** Expected values come from the design doc and comments (for example "more than 1 stud counts as damage, exactly 1 does not"). To prove they can fail, two scoring boundaries were broken on purpose (`>=` to `>` on the star share, `>` to `>=` on café movement); exactly the two boundary tests went red, then the code was restored. Do this again after adding tests for a new rule.

**Test seams.** `Analytics.service` and `Analytics.players` are nil in the game; tests replace them with fakes. Add the same kind of seam rather than reaching into a module.

**Not unit tested** (LocalScripts and the round loop cannot be called in isolation): `Round.luau`'s phase timing, `Ui.luau` (covered by the device matrix), `Effects`, `init.client`. If logic grows in `Round.luau`, move it into a module and test it.

**Adding a test:** one file per module in `src/tests/Cases/`, named `<Module>_Test.luau`, returning `function(t)`. Use `t.test(name, fn)` and `t.expect`. Build fresh inputs in each case. Then push it into Studio (Rojo, or `multi_edit` on `game.ServerStorage.UnitTest.Cases.<Name>`).

## Network test

Studio can add delay, jitter and packet loss to a Play session (`settings().Network`). The simulator caps loss at 0.5% and delay at 500 ms here, and cannot limit bandwidth. One local player, so the client and server are the two ends being shaped.

**Method:** record the starting values, apply a preset, play, read results from the Client datamodel, restore. All presets are the built-in ones from Studio's Device Simulator.

### Results (26 Nov 2026, one player, starting values all 0)

Time from tapping a block to the charge showing on the client (median of 6, ms). "Ping" is `Stats.PerformanceStats.Ping`.

| Preset | In / out delay | Loss in / out | Ping | Tap to charge shown |
|---|---|---|---|---|
| Off | 0 / 0 | 0 / 0 | 8 ms | 51 ms |
| Home Wi-Fi | 30 / 30 ms | 0.2 / 0.3 % | 78 ms | 118 ms |
| 4G / LTE | 45 / 55 ms | 0.4 / 0.5 % | 128 ms | 152 ms (one at 334) |
| 3G | 150 / 180 ms | 0.5 / 0.5 % | 400 ms | 452 ms |

No planted-charge request was lost in 24 attempts.

**Full round under 3G** (plant, DETONATE pressed right after):

| Time after pressing | Event |
|---|---|
| 449 ms | Charge confirmed |
| 982, 1999, 3024, 4033 ms | Countdown 3, 2, 1, 0 all arrived, one second apart |
| 4034 ms | Collapse |
| 9306 ms | Result values and `Phase = Score` arrive in the same instant |

A second 3G round with a different outcome (on target 0.275, previous round 0) showed the right values at the moment the phase changed, so the results card never shows the last round's numbers. The client only reads the result values when `Phase` flips, so this ordering matters; it held. No warnings in the console (no infinite yields on the remotes).

### Findings

1. **No immediate feedback on a tap (fixed, #13).** The charge marker is made by the server, so on 3G there were about 450 ms between a tap and anything on screen. Now a tap shows a ghost charge at once, a tap on an existing charge dims it at once, a tap with no charges left says "All charges used", and DETONATE changes the status to "Here we go…" and dims the button at once. Re-measured on 3G with real mouse clicks: ghost at the tap, real marker 486 ms later (the ghost is removed in the same instant); a remove-tap dims the marker immediately and the server removes it 466 ms later; DETONATE feedback at the press, countdown "Blast in 3…" 468 ms later. If the server disagrees, the ghost or dimmed marker times out after 1.2 s.
2. **The countdown and results are safe under bad conditions.** Nothing to change.
3. **A single 4G sample took 334 ms** against a 152 ms median: jitter, not loss. Expected at 4G jitter of 20 to 30 ms.

### Driving the game with the mouse tool

`user_mouse_input` coordinates are screen positions, which sit about 50 px above where `WorldToViewportPoint` puts a block (the Roblox top-bar inset). Do not compute the click from a block's viewport position: scan `camera:ScreenPointToRay` over a grid for a hit on a block with the `Role` attribute, and click that point. In a solo session the round detonates 5 s after the first plant, so plant-then-remove tests must finish inside that.

### Not tested

- **Two players.** Whether both clients see the results card at the same moment needs a Studio session with two clients (Test tab, Clients and Servers). One client cannot show a difference between two. Tracked as a `needs-human` issue.
- Loss above 0.5%, and bandwidth limits: the simulator cannot do either.
- Real mobile networks and real phones.

## ProfileStore, checked for real in Studio (#29, 26 Nov 2026)

`PlayerData` is tested with fakes under Lune; this is the check with the real module. Method: `rojo build games/practice-obby -o build/practice-obby.rbxl` (it contains the pinned ProfileStore 1.0.3 from `wally/ServerPackages` and the real `PlayerData`), open that file in a second Studio window (it is a build artifact, not the published place, so it is safe to edit), Play, drive it from the Server datamodel. Studio has no API access, so ProfileStore ran its in-memory mock ("Roblox API services unavailable - data will not be saved").

| Check | Result |
|---|---|
| The game's own load at join | Real module loaded; player joined with stage 0; no errors |
| Walking onto checkpoints 2 then 5 in the obby | Stage 2, then 5 |
| Load defaults, change data, end the session (what leaving does), start a new session | Saved values came back (`stage = 7`, an extra key kept); releasing did not kick the player |
| A key added to the defaults later | Filled in; the saved value was not overwritten |
| Leave and rejoin straight away (new Player object, same user) | Loads at once with the saved value, no kick |
| Second session for the same key on the same server | **Found a bug:** the real ProfileStore *throws* here, and `PlayerData.load` did not catch it, so the player was neither kicked nor given a session. Fixed (the error is caught, a warning is logged, the player is kicked like any other failed load) with a test written first. Re-checked with the real module: the duplicate is kicked, the first holder is untouched |

**Old-save migration: checked on a real server, 4 Dec 2026** (test place; see live-publish-checklist.md). **Not checkable here** (needs a published server, tracked as an issue): a real session takeover between two servers (it depends on MessagingService and the DataStore). The Lune tests cover the logic of both with fakes.

