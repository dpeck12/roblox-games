# Performance

Written for: whoever changes sites, blocks or effects in Topple Crew and needs to know if it is still within budget.

Budgets come from [games/topple-crew.md](games/topple-crew.md). Measured 26 Nov 2026 in Studio, one player, all six sites played for real with the heaviest plan (3 charges spread along the target-side base, then DETONATE). Raw numbers below; the method is at the end so it can be repeated.

## Budgets against results

| Budget | Limit | Result | Status |
|---|---|---|---|
| Blocks per site | about 300 | 181 to 262 blocks at the blast (277 parts at most, with café and target) | Within |
| Moving blocks at once | about 300 | Peak 145 to 246 | Within |
| Settle to under 50 moving within about 5 s | 5 s | 1.7 s Classic, 0.3 s Wide, 1.7 s Far, 2.3 s Protected, 1.7 s Skyline. Tall was 8.5 s, fixed (see below) | Within |
| Particles per explosion | 40 | 40 per charge, so up to 120 for a 3-charge detonation, each living 0.4 to 0.8 s | Unclear, see below |
| Server smoothness | no hitches | Heartbeat 60 Hz in every collapse (average 16.6 to 16.9 ms, 95th percentile 18.3 to 19.2 ms) | Within |
| 60 fps on a mid-range phone | 60 fps | **Not measured** (needs a real phone) | Open |
| Smooth server with 8 players | 8 players | **Not measured** (one player here) | Open |

### Per site

| # | Site | Blocks at blast | Peak moving | Under 50 moving after | Collapse length | Server heartbeat max |
|---|---|---|---|---|---|---|
| 1 | Classic | 214 | 178 | 1.7 s | 3.3 s | 48.8 ms |
| 2 | Tall | 197 | 161 | 8.5 s | 10.0 s (the cap) | 37.1 ms |
| 3 | Wide | 181 (now 296, see #44 below) | 145 | 0.3 s | 2.0 s | 19.7 ms |
| 4 | Far | 190 | 153 | 1.7 s | 3.8 s | 23.0 ms |
| 5 | Protected | 246 | 246 | 2.3 s | 4.0 s | 43.1 ms |
| 6 | Skyline | 262 | 225 | 1.7 s | 4.0 s | 51.7 ms |

"Moving" is a loose block faster than 1 stud/s. In Protected every block moved at some point because a big welded chunk slid as one body; one chunk moving is cheap, so this is not a load problem.

## Rendering

From `SceneAnalysisService` on the client at the start of a round: **9,425 triangles and 9 draw calls** (opaque 9,388 and 5, sky 37 and 4). Roblox's rough guide for 60 fps on most devices is 800,000 triangles and 600 draw calls, so the scene uses about 1% of the triangles and 1.5% of the draw calls. This is one camera view of a flat-colour scene with no textures or meshes; it will not become the bottleneck. About 1,280 instances on the client (252 3D objects, 550 physics welds and constraints, 146 scripts, 121 UI); script memory 1.9 MB.

## Findings

1. **The Tall site's collapse ran to the 10 s cap (fixed, #24).** The tower was down and still by 3 s, then one 86-block welded chunk kept rocking in and out of "still" (moving 86 blocks at 3.8, 4.6, 5.1 to 5.4, 5.7 to 6.0, 6.4 and 8.5 s), so the settle rule (1.5 s below 1 stud/s) never held. Fix: a chunk now counts as at rest once it has stayed within 0.75 studs of where it was for 1.5 s, whatever its speed (`Demolition.newRestTracker`, 8 unit tests). The rocking is intermittent and did not recur in two later Tall runs, so a repro rig was built (`tools/settle-rig.luau`: a welded slab nudged every 0.7 s): **10.0 s before, 2.2 s after**, with the quiet control unchanged at 1.5 s. Replaying all six sites afterwards: collapse 3.1, 4.2, 2.1, 3.6, 4.0 and 3.9 s (no site slower than the audit), scores in the usual range.
2. **The blast frame is the heaviest moment.** Server heartbeat spikes to 37 to 52 ms once, on the frame that destroys the blocks next to each charge, cuts welds and applies impulses (Classic, Tall, Protected, Skyline); Wide and Far stay under 25 ms. It is a single frame and the physics recovers straight away. Worth re-checking with 8 players, where one 50 ms server frame lands on everyone.

   **Re-measured 1 Dec 2026 (#41), six rounds, 3 base charges, one player:** the scripted blast is small. `Demolition.detonate` now records its own cost in attributes on the Demolition script (`BlastDestroyAndCutMs`, `BlastImpulsesMs`): 1.7 to 2.4 ms to destroy blocks and cut welds, and 0.4 to 2.2 ms for the throw and tip. The first four server frames after the blast were 14 to 20 ms (normal 60 Hz), and the largest frame of each collapse was 19 to 34 ms, later, during the physics of the debris. The 37 to 52 ms spike above did not recur, so the blast was **not** spread over several frames: it would save about 2 ms and put the tuned physics at risk. Still not measured: eight players.
3. **The particle budget needs a decision.** The doc says 40 particles per explosion. The code emits 40 per charge (`SPARKS = 40` in `Effects.luau`) and up to three charges blast together, so 120 in one burst. At 0.4 to 0.8 s each and a few hundred particles being trivial for phones either way, the practical answer is that this is fine; the doc should say "40 per charge".

   **Since #41:** the 40 per charge are split into 24 sparks and 16 dust (`FxPlan`), and more than three charges share 120 between them, so a blast is bigger to look at but costs the same. Landing puffs add at most 6 x 14 = 84 particles per round, spaced 0.3 s apart. A unit test (`FxPlan_Test`) fails if any of that goes over 40 per charge or 120 per blast.
4. **Client frame time cannot be measured in Studio here.** The Studio client renders at about 15 fps even when idle (66.7 ms per frame idle, 67.3 ms during a collapse), so there is no signal about phones. Client memory in Studio (3.3 GB) is likewise Studio's, not the game's.

## Collapse length under real plans (#36, 26 Nov 2026)

The 3-base-charge plan used in the audit is tidy. Real players plant anywhere, so the collapse was re-measured with a recorder that mirrors the settle logic frame by frame (scratch scripts in a throwaway Studio window, not in the repo), forcing every round to Skyline.

| Plan | Samples | Collapse |
|---|---|---|
| 3 charges at the base nearest the target (the audit plan) | 12 | 3.7 to 5.2 s |
| 3 charges on random blocks anywhere on the tower | 10 | 4.9 to 8.2 s (typically 7 to 8 when charges are high up) |

None of the 22 reached the 10 s cap; the one 11.1 s Skyline round seen earlier has not recurred. What the timelines show: nothing is stuck or rocking. With high charges the big chunks settle almost at once, and single blocks flung at up to 108 studs/s keep sliding and bouncing for 5 to 6.5 s; when the big chunk lands it can crumble and launch more (one block left at 86 studs/s at the 5 s mark). The 1.5 s stillness requirement then adds on. That tail is real physics, and a heavier late crumble is a plausible route to the cap, so the 11.1 s round is most likely the upper tail of this distribution, but that is not proven.

**What changed:** nothing in the settle rule. Shortening it would mean freezing blocks that are still flying (floating blocks) or removing them (changing scores). Instead, collapse length is now measured in production: `Demolition.watchCollapse` returns the seconds and whether it hit the cap, and Round logs a `CollapseTimed` event per round ([analytics.md](analytics.md)). If real play shows capped rounds are more than a rare event, the options are a debris grace period (end once the big chunks rest and only single blocks remain, then freeze those that are low and slow) or per-chunk settling, each with a test and a replay of all six sites.

## First-round guide plan and two site fixes (#44, 1 Dec 2026)

The first-round guide had been outlining the three base blocks nearest the target. Played 12 times (twice per site, one player, Studio, fast rounds via ConfigService test values `countdownSeconds` 1 and `resultSeconds` 3), it reached the 40% star share only 3 times. Four plans were then compared, 2 runs per site each, measuring the share of the tower on target:

| Plan | Classic | Tall | Wide (8 layers) | Far | Protected | Skyline |
|---|---|---|---|---|---|---|
| P0 three base blocks nearest the target | 40 | 43 | 0 | 17 | 49 | 12 |
| **P1 three charges spread across the base face that points at the target** | **65** | **42** | **0** | **46** | **51** | **39** |
| P2 two charges on that face | 63 | 27 | 0 | 32 | 49 | 29 |
| P3 three charges one layer up that face | 66 | 27 | 0 | 41 | 51 | 21 |

P1 is now the guide's rule (`Guide.pickBases`). It is also a good plan for any player: cut the whole face you want the tower to fall towards.

**Wide could not be won by any plan.** It scored 0 to 1% under eight plans and heights (charges at the top, middle and base, and a target moved 8 studs nearer). Cause: the tower was 18 studs wide and only 24 tall, so it collapsed in place; its other three walls kept it standing, and nothing reached the target. Moving the target did not help. Making it taller did: **13 layers (260 tower blocks, 296 with the café, inside the 300 budget) gave 61 to 67% in five of six runs, and one 0%** that was not explained. With 12 layers it was 65% once and 0% four times, so 13 is about the least that works.

**Skyline** averaged about 30% under P1 (21, 40, 30, 6, 38, 40; the 60-stud tower overshoots a zone that starts 25 studs out). Its target radius went from 13 to 16 (the farthest edge is 54 studs, inside `SITE_SPAN`): **56, 33, 20, 50, 52 and 42%**, stars in 4 of 6 runs. It is still the noisiest site.

With P1 on the final layouts the guide gives at least one star about 80% of the time overall, from small samples: Classic 57 to 71, Protected 50 to 53, Far 41 to 54, Tall 42, Wide 61 to 67 (one 0), Skyline 4 of 6. Physics varies from run to run (the same plan on the same site ranged 0 to 65% for Wide), so read these as rates, not guarantees. A star needs 40%, and the guide uses all three charges, so a first round tops out at 2 stars.

**Re-run:** the harness was a client script that, per round, picks blocks as `Guide.pickBases` does, plants, detonates and reads `ResultOnTarget`. It needs `chargesPerSite` left at 3.

## Ten sites (#48, 3 Dec 2026)

Four new silhouettes joined the six: **Chimney** (2 x 2 column, 22 layers, 88 blocks), **Water Tower** (column plus tank, 104), **Twin Spires** (two spires joined by a deck, 188) and **Corner** (L-shaped footprint, 16 layers, 240). Replayed in Studio Play with the guide plan (`Guide.pickBases`, 3 charges), one player, 3 rounds per site; 0 script errors. Share on target, stars, collapse length (the Collapse phase as the client sees it):

| Site | Share on target (%) | Stars | Cafe | Longest collapse |
|---|---|---|---|---|
| Chimney | 45, 45, 45 | 3, 3, 3 | safe | 4.0 s |
| Water Tower | 41, 64, 50 | 3, 3, 3 | safe | 5.1 s |
| Twin Spires | 44, 20, 40 | 3, 0, 3 | safe | **10.5 s (the cap, once)** |
| Corner | 45, 41, 46 | 3, 3, 3 | safe | 6.1 s |
| Far | 38, 41, 35 | 0, 2, 0 | safe | 4.9 s |
| Classic, Tall, Wide, Protected, Skyline | 40 to 71 | 2 each | safe | 4.5 to 5.6 s |

- **Why the 3 stars:** a slim column has only two or four blocks on its target-facing base, so the guide plants fewer than three charges and the spare-charge star applies. Chimney and Water Tower are the easy openers.
- **Twin Spires first failed twice.** With the long axis along x it swung sideways (mean landing x of -23, towards the cafe) and reached 9 to 26% in six rounds, hitting the cafe 3 times. With the long axis along z (towards the target) and 22 layers it reaches 20 to 44%. Corner at 14 layers and a 14 radius gave 28, 38 and 51%; 16 layers and radius 16 gave 41 to 46%.
- **One 10.5 s collapse on Twin Spires** is the known tail (rocking big chunk, #24, #36), and Skyline hit 10.5 s once in an earlier cycle. Not new, but Twin Spires is the likeliest to repeat it. `CollapseTimed` will say.
- **Far is the weakest** (0 stars in 2 of 3), as before; 3 rounds is a small sample.

## Daily modifiers (#48, 3 Dec 2026)

Each modifier was forced onto every site (`ForceModifier`) and replayed with the guide plan using **every** charge (so no spare star; worst case for the contract), 2 to 3 rounds per site, 0 errors. Share on target in %, then stars:

| Site | Light Touch (2 charges, zone x 1.3) | Tight Zone (4 charges, zone x 0.8) |
|---|---|---|
| Classic | 86, 88, 78 (2, 2, 2) | 53, 53, 53 (2, 2, 2) |
| Chimney | 60, 60, 58 (2, 2, 2) | 40, 35, 36 (3, 0, 0) |
| Tall | 21, 57, 59 (0, 2, 2) | 34, 25, 32 (0, 0, 0) |
| Water Tower | 87, 75, 75 (2, 2, 2) | 40, 50, 40 (3, 3, 3) |
| Wide | 0, 0, 0 (0, 0, 0) | 40, 50, 48 (2, 2, 2) |
| Twin Spires | 42, 48, 47 (2, 2, 2) | 23, 36, 38 (0, 0, 0) |
| Far | 19, 30, 23 (0, 0, 0) | 45, 35, 32 (2, 0, 0) |
| Corner | 69, 74, 78 (2, 2, 2) | 40, 35 (3, 0) |
| Protected | 0, 0 (0, 0) | 41, 38 (2, 0) |
| Skyline | 66, 72 (2, 2) | 40, 41 (2, 2) |

Allowed (every sampled round reached 2 stars): Light Touch on Classic, Chimney, Water Tower, Twin Spires, Corner and Skyline; Tight Zone on Classic, Wide, Skyline and Water Tower. Wide and Protected cannot be toppled with two charges by this plan (0%); Far, Tall and Protected are marginal. A smarter human plan may do better, but a daily that might be impossible is worse than a plain one. Longest collapse 7.8 s (Twin Spires, Light Touch); none at the cap.

## Not measured

- Frame rate and memory on a real low-end phone (Roblox's built-in MicroProfiler and the performance stats on a device). `needs-human`, tracked as an issue.
- Eight players: server heartbeat with eight sets of network ownership, and eight sets of blast effects.
- Other camera angles for triangles (the Roblox tool sweeps a hotspot grid; this is the default view only).

## Method (to repeat)

1. Start Play. In the **Server** datamodel run a sampler that, once per 0.1 s during Collapse, counts blocks in `workspace.Site` that are unanchored with `AssemblyLinearVelocity.Magnitude > 1`, and records `Heartbeat` delta times per phase.
2. In the **Client** datamodel, per round: wait for a clean Plan phase, pick the three base blocks of `Site.Tower` nearest `TargetZone` (at least 4 studs apart), fire `PlantCharge` for each, fire `Detonate`, wait for `Phase = Score`.
3. Read the sampler's per-round record from the Server datamodel. Settle time is the last sample with 50 or more moving blocks.
4. Scene numbers: `SceneAnalysisService:GetTriangleCompositionAsync()` and `GetInstanceCompositionAsync()` in the Client datamodel, in a Plan phase. The `.Sizes` table holds `Triangles` and `Drawcalls`.
