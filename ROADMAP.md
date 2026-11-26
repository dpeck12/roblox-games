# Roblox games roadmap

Living handoff doc. Update it at the end of every session so work can resume after a crash.

**Last updated:** 2026-11-26

## Where things stand

- **Repo:** `c:\Users\DanPeck\roblox-games`, default branch `main`.
- **Active branch:** `topple-crew-week2-countdown` (local, not pushed).
  - Latest commit `4d0a671` — "Topple Crew: 30s plan timer, 3-2-1 countdown and two sites".
- **Tooling:** selene, stylua and rojo live in `C:\Users\DanPeck\.rokit\bin` (not on PATH in bash). Use full paths.
- **Checks that pass:** selene (0 errors), stylua `--check`, `rojo build` for `topple-crew` and `practice-obby`.

## Board

Tasks live on the GitHub Project board: https://github.com/users/dpeck12/projects/2 (see `CLAUDE.md`). The board is the source of truth for what is next; this file is the narrative.

## Games

| Game | Status | Docs |
|---|---|---|
| practice-obby | Practice project, done | — |
| topple-crew | Published 2026-11-26, available to players 16+ | [docs/games/topple-crew.md](docs/games/topple-crew.md), [games/topple-crew/README.md](games/topple-crew/README.md) |

## Topple Crew: next steps

1. ~~Play-test the Tall site~~ **Partly done (2026-11-24, Studio MCP):** the round switches to the Tall site on round 2 (target at z=36). Still to check by eye: that the target zone sits on the ground.
2. ~~Test the 30s plan timer and 3-2-1 countdown~~ **Done:** with nothing planted, the plan stayed open past 30s with no countdown. With one charge planted, the countdown ran 3-2-1, then collapse and score. Stars came out 0 from a single charge, which is expected.
   - Studio note: Rojo must connect to **34873** (34872 serves practice-obby).
3. **Push the branch and open a PR** to `main` once 1–2 pass. Use the PR template in the repo if there is one.
4. **Still to build (from the design doc):**
   - ~~Detonate early when everyone has planted~~ **Built (2026-11-24, not yet play-tested):** `Round.luau` tracks who added a charge; once every player has planted, the blast starts after `Config.ALL_PLANTED_GRACE_SECONDS` (5s). Solo play means the first charge starts that 5s timer.
   - ~~Site rotation to 6 sites for week 3~~ **Built (2026-11-24, not yet play-tested):** `Site.luau` now has Classic, Tall, Wide, Far, Protected and Skyline. Estimated blocks per site: 196–276, under the 300 budget. Still to check in Studio: each target zone sits on the ground, and the Protected café holds up at its closer spot.
   - Results card: confirm both clients show it at the same time in a 2-player test.
   - Real-finger tap test on a phone.

## Session log

- **2026-11-26 (#32 shared kit):** Moved the game-neutral parts of Topple Crew into `packages/`: `Contrast`, `Limits`, `UiAudit`, `Framing` (ReplicatedStorage.Kit), `RestTracker`, `AnalyticsKit` (ServerStorage.Packages) and the test harness plus 33 kit tests; Theme, Config, the analytics event list, Progress and Contract stay in the game as patterns. practice-obby maps the kit, so CI runs the kit tests against a second game; `tools/test` takes `GAME=<name>`. 128 Topple Crew tests and 33 kit tests pass; typecheck clean. A Studio runtime check of a built copy passed the matrix 60/60 and a portrait Play, and found a real bug: a build without ProfileStore killed the whole round loop (fixed, tested). One Skyline collapse took 11.1 s once (observation). The published place still holds old pasted copies of UiAudit and Framing: delete `Shared.UiAudit` and `Shared.Framing` after the next Rojo sync. See `docs/kit.md`.

- **2026-11-26 (Dan's input on #28, #7, #8, #30, #12):** Read the live experience through Open Cloud: description empty, VR enabled, private servers unset. With Dan's yes: VR turned off and private servers set free (both confirmed by reading back). Description drafted and approved as written: Dan pastes it (`docs/store-listing.md`). Thumbnail brief written (#7). Under-16 deferred until retention data (#8). Dan leans extend-Topple-Crew-first for #12, recorded in the decision plan. Still waiting on Dan: paste the description and check the title (#28), thumbnails and icon (#7).

- **2026-11-26 (#12 next game):** Not decided, deliberately: #12 and the universe doc both say to wait for a few weeks of Topple Crew data, and the game is hours old. Wrote `docs/next-game-decision.md`: what changed since the shortlist (Roblox ranks co-play and returning players; the empty-server risk for games needing 4+ players; a game kit now exists but is stuck inside Topple Crew), what to read from the dashboards and when (14 days and 7 days of 100+ daily players), decision rules fixed in advance, and a provisional lean (extend Topple Crew first, party game second if players come with friends; low confidence). Not done: playing top games (needs a person), the "Topple Crew numbers" section, a per-game doc. Revisit 10 Dec 2026 or when the data condition is met.

- **2026-11-26 (#29 ProfileStore for real):** Built practice-obby with Rojo (it contains the real pinned ProfileStore) and ran it in a second Studio window. Join, checkpoints, save/reload, default reconcile and rejoin all work against the real module (Studio mock backend). Found and fixed one bug: the real ProfileStore throws when a session for the key is already active on the same server, and `PlayerData.load` did not catch it. Test first, 100 tests. Not checkable in Studio: old-save migration from a real DataStore and cross-server takeover (new issue). The second Studio window (`practice-obby.rbxl`) is unsaved and can be closed. See `docs/testing.md`.

- **2026-11-26 (#10 portrait):** Decided to support both orientations (`Sensor`). No published data on the orientation split exists (the issue's premise was unverified), so the decision rests on cost and fit. Portrait cut the target zone off (32 of 277 parts off screen) because the camera's field of view is vertical; `Framing.startZoom` now picks the start distance from the aspect ratio (landscape unchanged at 60, portrait about 97 to 108). Re-measured: 0 of 277 off screen; matrix 70/70 in both orientations. The contract line now fits upright. 9 new tests (99). Not seen: a real phone upright, rotating mid-round. See `docs/portrait.md`. Studio place has `ScreenOrientation = Sensor`, unsaved and unpublished.

- **2026-11-26 (#26 co-play, #27 return hook):** Built in a separate git worktree because another session had the shared tree mid-change (Wally; `packages/server` removed there). Daily contract: one site per UTC day, first round of every server is that site, 2+ stars as a planter extends a saved streak (`Progress`, `Contract`, HUD line and results footer). Co-play: an "Invite friends" button on the results card (Roblox's invite prompt) plus an `InviteTapped` event. 27 new tests (78 total, Lune), device matrix 63/63 with two new states, Play test in Studio. A late-found bug (remote key vs name) now has a test. Needs Dan: enable private servers in Creator Hub (rest of #26). Not verified: saving across sessions (no DataStore access in Studio), the invite prompt on a real device. Details in `docs/daily-contract.md`. Studio place unsaved/unpublished.

- **2026-11-26 (#6 growth research):** `docs/growth-research.md`, from Roblox's own Creator Hub pages (read in full) plus searches. Key findings: Recommended for You ranks play-through rate, first-play bounce, play days across D1/D2-7/D8-28 and playtime (capped 60 min/day) highest, then intentional co-play, qualified sessions and spend; ad-acquired players do not count for ranking; **a custom thumbnail is required for homepage recommendations**. Raised #7 (thumbnail, check first), and new issues #26 (co-play invites and private servers), #27 (return hooks) and #28 (title and description, needs-human). No published "good retention" number or thumbnail click-through benchmark was found.

- **2026-11-26 (#15 tests outside Studio):** Another session had already added a Lune runner (`tools/test.luau`, run in CI) that skipped `Site_Test` (34 of 43 at the time). This session had built a second runner in parallel and overwrote the working-tree copy before noticing; it was restored from git and replaced by one change: `Site.luau` and `Demolition.luau` now call `SetNetworkOwner` inside a function in the `pcall` (Lune lacks the method), so `Site_Test` runs and all 51 tests pass under Lune in 0.3 s. A deliberate break of the star threshold made the Lune run exit 1. Lesson: check `git log` and the issue list for concurrent work before starting.

- **2026-11-26 (#24 Tall settle):** Cause: the collapse ended only when every chunk's speed stayed under 1 stud/s for 1.5 s, and a big welded chunk can rock in place with bursts of speed, so it ran to the 10 s cap. Now a chunk is at rest once it stays within 0.75 studs for 1.5 s (`Demolition.newRestTracker`, tests written first and seen failing). The rocking is intermittent, so `tools/settle-rig.luau` reproduces it: 10.0 s before, 2.2 s after. All six sites replayed with no slower collapse. 51 unit tests pass. Studio place still unsaved and unpublished.

- **2026-11-26 (#3 performance audit):** Played all six sites with 3 charges each. All within the block (181-262) and moving-block (peak 145-246) budgets; server heartbeat held 60 Hz in every collapse; scene is 9,425 triangles and 9 draw calls. Misses: the Tall site takes 8.5 s to settle (an 86-block chunk rocks until the 10 s cap; new bug issue), and the blast frame spikes the server to 37-52 ms once. Particle budget clarified to 40 per charge. Phone frame rate and 8-player load are not measurable here (Studio client renders at 15 fps idle; new `needs-human` issue). See `docs/performance.md`.

- **2026-11-26 (#13 tap feedback):** Tapping now shows a ghost charge at once (replaced by the server's marker, 486 ms later on 3G), dims a charge being removed, says "All charges used" when full, and DETONATE responds at the press. Checked with real mouse clicks under the 3G preset; network knobs reset to 0 afterwards. Code is in the open Studio session only (not saved or published).

- **2026-11-26 (#5 unit tests, #4 network test):** 43 unit tests (Theme, Config, Demolition scoring, Site, Analytics funnel) run from `ServerStorage.UnitTest` in Play; all pass, and breaking two scoring boundaries on purpose made exactly the two matching tests fail (code restored). `Analytics.luau` got two test seams (`service`, `players`). Network test, one player: tap to charge shown 51 ms off, 118 Wi-Fi, 152 4G, 452 ms 3G; a full round under 3G kept the countdown 3-2-1 and delivered results consistently. Finding: no client-side feedback on tap, so 3G feels dead for about half a second (new issue). Two-player simultaneity not tested (needs two clients; new `needs-human` issue). See `docs/testing.md`. The Studio place still has to be saved and published.

- **2026-11-26 (#11 and #2):** Removed the stray practice-obby `StageToast` folder from the Topple Crew place (the `leaderstats` infinite-yield warning is gone). The `rbxassetid://203785492` "Asset type does not match" messages remain: no script or instance in the place references that id, so they come from Studio or a Roblox default, not the game. Added `Analytics.luau` (4-step onboarding funnel plus a `RoundScored` custom event) hooked into `Round.luau`; schema and what to watch are in `docs/analytics.md`. Play test: events fired, no warnings, round scored. **The Studio place still needs Save and Publish** (the stray script removal, Theme/UiAudit, Analytics are in the open Studio session; the live game has none of them), and events only reach the dashboards from a published session.

- **2026-11-26 (published; display testing and design system):** Creator Hub shows Topple Crew available to players 16+. Added the framework adopted from browser-games: `tools/device-matrix.luau` (9 simulated devices x 5 HUD states, run in Studio Edit mode through the connector), `UiAudit` (off-screen, edge, text size, text fit, tap size, overlap, contrast), `Theme.luau` design tokens and `docs/display-testing.md`, `docs/design-system.md`. First run: 45 checks. The only failures were a false positive (star labels still scaling in; fixed with a per-state settle time). The audit was then tested by breaking the HUD on purpose and caught all four injected bugs. The checks found two real contrast failures that looked fine by eye: white on the orange DETONATE button (2.85:1, label now dark) and muted grey text (3.3:1, now `#6B7280`). HUD now uses `ScreenInsets = DeviceSafeInsets`. CI also lints and formats `tools/`. Studio blocks localhost HTTP, so new code goes in through the connector, not a local server. Board created with 10 issues (#1 done). Not tested here: the real game in Play mode after the colour change (only the HUD in Edit mode), portrait (game is landscape only), real phone.

- **2026-11-24:** Fixed a crash in `Round.luau` (missing site index) and stale constants in `Site.luau`. Committed to `topple-crew-week2-countdown`. Created this roadmap.
- **2026-11-24 (Studio play-test):** One-player run in Studio (Rojo already on 34873, code matched). Early detonate: 5s grace after the first charge, then 3-2-1, then collapse. Classic target is on the ground (y=0.05 over ground top y=0). Round 2 switches to Tall (target z=36, radius 14). Not yet checked: two-player early detonate, Wide/Far/Protected/Skyline targets, and the Protected café at its closer spot.
- **2026-11-24 (all six sites, one player):** Played all six rounds with one charge each. Targets match the config for every site: Classic z=32 r=16, Tall z=36 r=14, Wide z=34 r=14, Far z=44 r=12, Protected z=30 r=12 (café at x=-17 in the code, not yet checked by eye), Skyline z=38 r=13. Every target has y=0.05 over ground top y=0. Each round ended in Score; 0 stars is expected with one charge. Tower counts read at the start of each round were exactly 9 below what the code builds for each site (183, 167, 151, 159, 215, 231 against 192, 176, 160, 168, 224, 240). Cause found: the count ran after the blast, not before it. `Demolition.detonate` destroys the blocks next to each charge (`PULVERISE_RADIUS`). Tower was 192 before the plant, 182 at Collapse, 182 at Score on Classic. The 9 gap is pulverised blocks, not a bug. The café held 36 blocks throughout. Still not checked: two-player results card, real-phone tap test.
- **2026-11-24 (Protected café check):** Round 5 (Protected) café spans x −20.7 to −13.2 (36 blocks), the tower edge is about x −7.5, so there is a gap of about 5 studs. Two screenshots only clearly showed one yellow café block, so the visual check is inconclusive. Needs a closer look by eye in Studio.
- **2026-11-24 (simulated phone test):** iPhone 17 Pro simulator (750×381), Studio mouse input. Layout: DETONATE and joystick are reachable, the banner covers the top of the tower. Taps: the first attempts missed because simulator coordinates are scaled from the screenshot, so tap positions need checking against the viewport. A tap on a tower block planted a charge, and early detonate fired after 5s. The results card showed on screen and fit. Not a real finger test, and still not checked: two-player results card, real phone.
- **2026-11-24 (later):** Merged `topple-crew-week2-countdown` into `main` (`b3a3374`, pushed). Built early detonate when everyone has planted. Stylua and rojo build pass. Built the 6-site rotation (Wide, Far, Protected and Skyline added). Selene reports 42 errors and 52 parse errors on both the baseline and the change, so it isn't a new regression; it fails on `+=`, which needs a Luau-aware selene setup.

## How to resume

1. `git status` and `git log --oneline -5` in `roblox-games`.
2. Read this file's "Next steps".
3. Build with the commands in `games/topple-crew/README.md`, then play-test.
