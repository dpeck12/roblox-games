# Testing

Written for: whoever changes Topple Crew's code and wants to know it still works, and how it holds up on a slow connection.

Three kinds of check, all driven from Studio through the connector:

| Check | What it covers | Where |
|---|---|---|
| Unit tests | Scoring rules, sites, config, theme, analytics funnel | `games/topple-crew/src/tests/` |
| [Device matrix](display-testing.md) | HUD layout on 9 devices | `tools/device-matrix.luau` |
| Network test (this page) | How the game feels under Wi-Fi, 4G and 3G | below |

## Unit tests

**Run:** start Play, then in the **Server** datamodel run
`require(game.ServerStorage.UnitTest.RunUnitTest)()`. Pass a name to run one file, for example `("Demolition")`. Results print as `[PASS]` / `[FAIL]` lines and a `[SUMMARY]` line; zero `[FAIL]` and `[TIMEOUT]` is a pass. Rojo puts the harness in `ServerStorage.UnitTest` (server only, never sent to players).

| File | Tests | Covers |
|---|---|---|
| `Theme_Test` | 9 | Contrast maths, the shipped colour pairs, type floor, tokens frozen |
| `Config_Test` | 5 | Unique remote and attribute names, legacy colours match Theme, tuning sane |
| `Demolition_Test` | 11 | Star rules: target share, café damage, spare charge, boundaries, empty tower, height ignored |
| `Site_Test` | 9 | Six sites, rotation wraps, unique names, each within the 300 block budget with roles and a ground-level target |
| `Analytics_Test` | 9 | Funnel steps fire once and in order, `RoundScored` fields, a failing service never throws |

Total 43, all passing (26 Nov 2026).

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

1. **No immediate feedback on a tap.** The charge marker is made by the server, so on 3G there are about 0.45 s between a tap and anything happening on screen, and the same again for DETONATE. It works, but feels dead on a slow phone. Fix: show a local pulse or ghost marker on tap, replaced by the real one when confirmed. Tracked as an issue.
2. **The countdown and results are safe under bad conditions.** Nothing to change.
3. **A single 4G sample took 334 ms** against a 152 ms median: jitter, not loss. Expected at 4G jitter of 20 to 30 ms.

### Not tested

- **Two players.** Whether both clients see the results card at the same moment needs a Studio session with two clients (Test tab, Clients and Servers). One client cannot show a difference between two. Tracked as a `needs-human` issue.
- Loss above 0.5%, and bandwidth limits: the simulator cannot do either.
- Real mobile networks and real phones.
