# What Claude can test, and what needs a person

Written 2026-12-01 from what was actually done in this repo (see ROADMAP.md session log), not from theory.

## Short answer

Most of the phone test (#9) can be done by Claude in a simulator. What cannot is the feel of a real thumb on a real phone, and real-device speed. Those two are small risks once the simulated pass is clean, and they are better checked after publishing than before.

## What Claude can verify

| Check | How | Evidence in this repo |
|---|---|---|
| Layout on phones, upright and sideways | Studio device emulator plus `tools/device-matrix.luau` (9 devices x HUD states, UiAudit checks for off-screen, tap size, overlap, contrast) | Matrix 60 to 63 checks, 0 failing; found two real contrast bugs |
| Tap to plant, DETONATE reach | Studio mouse input at phone resolution, with taps placed from the emulator viewport | 24 Nov simulated iPhone test; 26 Nov tap feedback under the 3G preset |
| Thumb reach as geometry | Measure button positions against the bottom-right thumb zone for each device size | Part of the matrix (tap size and edge checks) |
| Slow networks | Studio network simulator (latency, loss, 3G and 4G) | #4: tap-to-charge 51 ms to 452 ms |
| Game logic and scoring | Lune unit tests (`lune run tools/test`) | 132 passing |
| Server frame time and part counts | Play test plus MicroProfiler and Stats readouts | docs/performance.md |
| Save logic | Real ProfileStore against Studio's mock backend | #29 |
| Analytics events fire | Play test, read the console | #2 |

## What needs a person or real hardware

| Check | Why Claude cannot |
|---|---|
| Real thumb comfort, mis-taps, palm rejection | A simulator sends perfect clicks, not fingers |
| Frame rate on a low-end phone, heat, battery | Studio runs on this PC's hardware |
| 8 real players in one server | Needs 8 clients; Studio can start a few local clients but not real network conditions |
| Old-save migration and cross-server takeover | Needs a published place and real DataStores (#31) |
| Whether it is fun, readable and satisfying | Needs players; analytics after publishing is the nearest substitute |
| Creator Hub logins, agreements, payments | Account actions stay with Dan |

## How to use this

1. Claude runs the full simulated pass (matrix, tap script, network preset, tests) and records results in this repo.
2. If it is clean, publishing is low risk. Treat #9 as a post-publish check on any phone Dan has, 10 minutes, with a short list.
3. After publishing, read analytics (docs/analytics.md) in place of asking people to playtest.

## Sources

Repo evidence only: ROADMAP.md session log, docs/testing.md, docs/display-testing.md, docs/performance.md.
