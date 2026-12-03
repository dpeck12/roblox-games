# Game quality framework: is this ready to publish, and to promote?

Written for: whoever decides whether a Roblox game build goes live, and whether it deserves promotion. Written 2026-12-03 by adapting the structure of `browser-games/docs/game-quality-framework.md` (hard gates, budgets, a 40-point score, evidence tests, a decision rule). The browser version is built around CrazyGames and Poki, so its portal rules and numbers are **not** copied. Everything here comes from this repo's Roblox docs, and each number says where it came from.

Score each game in its own file, `docs/games/<game>-quality.md`. The first one is [games/topple-crew-quality.md](games/topple-crew-quality.md).

## What is different on Roblox

| Browser portals | Roblox | What it changes |
|---|---|---|
| A rejected submission may be one shot (CrazyGames) | You publish yourself and can update any time | The cost of a weak build is wasted player attention and a bad ranking start, not a rejection. Publishing is also how we get evidence |
| A portal QA team checks the game | Roblox moderation checks the listing, text and content rating; players check everything else | Stage 1 is mostly policy and safety, plus "does it work" |
| Portal metrics decide a launch | **Organic** player behaviour decides ranking: first-play bounce, play-through, day 1, days 2 to 7, days 8 to 28 ([learn/10](learn/10-discovery-and-recommendation.md)) | Stage 3 reads Roblox's own funnel and retention. Ad traffic does not count for ranking |
| Retention baselines come from CrazyGames | Roblox publishes no target numbers; it gives a peer benchmark once a game has 100 DAU ([learn/12](learn/12-analytics-and-experiments.md)) | Thresholds below are our own, marked as such |

So the decision rule is not "may I submit?". It is two questions: **may this build go live** (Stage 1 and 1b), and **is it worth promoting** (Stage 2 and 3).

## How to score

Four stages. Do them in order.

### Stage 1: Hard gates (all must be Yes to publish)

Fail any one and the build does not go live. These are the things that remove a game, harm players or lose their saves.

- [ ] **No script errors or soft-locks in a 10-minute play**, server and client output both read, on the build being published ([testing.md](testing.md))
- [ ] **Content rating questionnaire completed and accurate**, the label written down in the game's quality file, and re-answered if the update changes violence, chat, characters or purchases ([learn/13](learn/13-policy-safety-and-compliance.md))
- [ ] **Any player-typed or stored text other players see is filtered** with `TextService:FilterStringAsync` (or there is none, stated)
- [ ] **Honest metadata**: title, description, icon and thumbnails match the game; no reward bait; a custom icon and thumbnail, not the default ([learn/10](learn/10-discovery-and-recommendation.md))
- [ ] **Original**: not a copy of a named game; the title is not a look-alike of a bigger one
- [ ] **Safe content**: nothing that breaks the Community Standards (no real tragedies, real brands, gore, gambling, paid random items) ([learn/13](learn/13-policy-safety-and-compliance.md))
- [ ] **Every remote is validated and rate-limited on the server**, and the server owns all scoring and physics (exploit safety)
- [ ] **Saves cannot be lost or overwritten**: a failed load kicks rather than starting an empty save; a second server cannot clobber the first; verified against a real DataStore, not only fakes
- [ ] **Devices claimed are devices tested**: the Devices setting matches the controls built; the [device matrix](display-testing.md) has 0 failing checks in both orientations
- [ ] **Unit tests, lint and format pass** (`lune run tools/test`, selene, stylua)
- [ ] **A new player can finish the first round with no help**, shown by a bot or by recorded play, not by assertion
- [ ] **Personal data is only the user ID**, and the data-deletion (right to be forgotten) template covers every key the game saves
- [ ] **Stage 1b budgets are met**, or each miss is written down with a reason

### Stage 1b: Technical budgets

"Enforced by" was checked against this repo on 2026-12-03. **Manual** means a person or a Studio session must run it. **Gap** means nothing measures it yet and it needs a ticket.

| Budget or rule | Line | Source | Enforced by |
|---|---|---|---|
| Moving physics blocks at once | about 300, settling under 50 within about 5 s (10 s cap) | [performance.md](performance.md) | `tools/settle-rig.luau` and the `CollapseTimed` event; **Manual** replay of all sites after any block or physics change |
| Blocks per site | about 300 | performance.md, game design doc | `Site_Test` |
| Scenery parts | at most 1,100 | `ScenePlan.PART_BUDGET` | `ScenePlan_Test`, `Site_Test` |
| Particles | 40 per charge, 120 per blast, 84 landing puffs per round | performance.md | `FxPlan_Test` |
| Server frame time | 60 Hz, no sustained hitches | performance.md | **Manual** (the Method section there). One blast-frame spike of 37 to 52 ms was seen once and did not recur |
| Client rendering | Roblox's rough guide: 800,000 triangles and 600 draw calls for 60 fps on most devices (the repo's source for this is the Roblox scene tool, quoted in performance.md) | performance.md | `SceneAnalysisService`, **Manual**. Last measured 26 Nov 2026 at 9,425 triangles and 9 draw calls, **before** the 2 Dec scenery and textured materials, so it is stale |
| 60 fps on a mid-range phone | 60 fps target; 30 fps floor is our own line | game design doc | **Gap**: needs a real phone (#25). Studio's client runs at about 15 fps here, so it says nothing |
| Smooth server with 8 players | 8 players | game design doc | **Gap**: never measured |
| Every tap answers inside 100 ms, before the server confirms | 100 ms | [feel.md](feel.md) rule 1 | Real clicks under the 3G preset in the network test ([testing.md](testing.md)) |
| Every tuning value is live-changeable and safe | between rounds only | [tuning.md](tuning.md) | `Config_Test`, `Tuning` |
| Layout: nothing off-screen, tap target at least 48 px, text at least 14 px, contrast 4.5 (3.0 at 24 px and up) | Limits | `packages/shared/Limits.luau` | Device matrix, `Theme_Test` |
| Player data: load fails safe, one owner, release on leave | | [learn/04](learn/04-data-saving-and-live-ops.md) | `PlayerData_Test` (fakes). Real DataStore takeover is **Gap** (#31) |
| Client memory, load and join time | | | **Not sourced.** I found no Roblox number in this repo's docs, so no line is set. Add one when it is read from Roblox's performance docs |

### Stage 2: Quality score (0 to 2 per line, max 40)

0 = missing or poor, 1 = acceptable, 2 = clearly good. **Base each score on evidence** (a test result, a measurement, a recording, a number from the dashboard), and write the evidence next to it. If there is no evidence yet, write `?`: an unscored line counts as 0 in the **low** total and as 2 in the **high** total, and both totals are shown.

**A. First minute (Roblox's first-play bounce and play-through signals)**
1. The player understands the goal without reading text
2. The first interaction answers inside 100 ms and the first fun moment comes inside 60 s
3. Controls are obvious and consistent on phone and on computer
4. The first round is winnable and short, and the second feels better than the first

**B. Core loop and retention (days 1, 2 to 7 and 8 to 28)**
5. "One more round" pull: players start the next round without being asked
6. Progress is visible across sessions (unlocks, streak, best, collection)
7. The difficulty has a ramp, not a wall, and a dial to tune it live
8. Enough variety that minute 10 differs from minute 2
9. No idle waiting: a player is never watching someone else for long
10. A twist a player could say in one sentence

**C. Feel and polish**
11. Juice: a picture and a sound on every important event, with a payoff that scales with effort ([feel.md](feel.md))
12. Visual quality: scored on hierarchy, depth, cohesion and polish, 0 to 3 each, pass at 8 of 12 with no 0, **from pictures** ([visual-review.md](visual-review.md))
13. Audio: sound on every event, sensible levels, music, a way to mute
14. Performance holds on a phone and with a full server (Stage 1b)
15. Touch targets, safe areas and the Roblox top bar handled on every device

**D. Differentiation and platform fit**
16. A distinct hook against the top games in its genre (checked against the live list, [learn/20](learn/20-genre-teardown.md))
17. Icon, thumbnails and video that stand out at 150 px, current with the game, several active for personalisation
18. Social: co-play is visible and easy (invite, private servers, the crew can see each other)
19. Monetisation and policy fit: nothing intrusive, nothing pay-to-win, nothing random-paid, and the rating label recorded
20. Live-ops: a way to add content and change values without a rebuild, and a cadence (Roblox suggests small updates every 2 to 4 weeks, bigger ones every 2 to 3 months, [learn/12](learn/12-analytics-and-experiments.md))

### Stage 3: Evidence (cheap tests, mostly without people)

Stage 2 scores are guesses until these are done. Record each result with its date in the game's quality file. Where a person is needed, say so on the board with `needs-human`.

| Test | Pass line | Maps to | Who |
|---|---|---|---|
| Bot run of every site from the first-round guide's plan | At least one star in 70% or more of runs on each site (our line; Topple Crew's measured rate is about 80% overall, from small samples) | Lines 4, 7 | Claude (Studio, [performance.md](performance.md) method) |
| Replay all sites after any physics, block or scenery change | No collapse reaches the 10 s cap; moving blocks under 50 within 5 s in most rounds | Stage 1b | Claude |
| Device matrix, both orientations, 9 devices | 0 failing | Gate, line 15 | Claude |
| Network test, Wi-Fi, 4G, 3G presets | Tap to ghost charge under 100 ms on every preset | Line 2 | Claude |
| Pasted screenshots of plan view, countdown, mid-collapse, results (3 stars and 0 stars), at phone landscape and portrait | Visual review at 8 of 12, no 0 | Line 12 | Dan pastes pictures (the capture tools return a blank 3D view on this machine); Claude scores |
| Published test place: save, leave, rejoin, two servers | Progress restored; second server cannot overwrite the first | Gate (saves) | Dan (needs a published test place, #31) |
| Real phone: thumb comfort, mis-taps, frame rate, heat | Playable, no layout break, steady frames by feel; then measure with the on-device stats | Lines 3, 14 | Dan (#9, #25) |
| Eight players in one server | Server heartbeat stays near 60 Hz through a blast | Line 14 | Dan (needs eight clients) |
| Listen to every sound at phone volume | Nothing painful, nothing missing | Line 13 | Dan (#43) |
| 15-minute soak, server and client memory read at start and end | No growth that keeps climbing | Stage 1b | Claude (Studio) |
| First live week, organic players only | Funnel steps read as counts: where do joiners stop? | Lines 1 to 4 | Claude reads the dashboard when it is connected |
| Day-1 return, once a pooled cohort has about 400 players | Compare with the dashboard benchmark once the game has 100 DAU; before that compare week on week with yourself. Roblox gives no target ([learn/12](learn/12-analytics-and-experiments.md)). The GameAnalytics Roblox medians for orientation: D1 about 6% at a 4 to 6 minute session, about 10% at 13 to 18 minutes ([learn/21](learn/21-game-design-principles-roblox.md), medians across games, not targets) | Lines 5 to 8 | Claude reads the dashboard |
| Thumbnail test: three active thumbnails, wait about 7 days after an update | Compare impressions to qualified plays per thumbnail in the Creator Hub table | Line 17 | Dan turns on personalisation |

Small numbers: a cohort under about 100 players tells you nothing about a rate (a true 10% reads anywhere from 4% to 16%). With a few dozen players you can still read funnel gaps such as "half never planted" ([learn/12](learn/12-analytics-and-experiments.md)).

## Decision

Roblox lets you update at will, so the rule gates **going live** and **spending effort on promotion** separately.

- **Any hard gate fails:** do not publish. Fix, re-check.
- **Gates pass, low total under 24 of 40:** publish only to start collecting organic data. No ad spend, no events, no thumbnail push. Spend the next work on the lowest lines and re-score.
- **Low total 24 to 31:** publish and keep updating. Run the first-week reads. Fix the funnel's biggest drop before anything else.
- **Low total 32 or more and Stage 3 passes:** worth promoting: turn on thumbnail personalisation, plan an event, consider ads (ad traffic does not count for ranking, so ads only after the first minute is fixed, [learn/10](learn/10-discovery-and-recommendation.md)).

The numbers 24 and 32 are the browser-games thresholds carried over unchanged. They are **not calibrated for Roblox**. After the first month of real data, compare the score with day-1 and play-through and move them (step 4 of "How to use this").

### Triage when a check fails

- **Critical** (a hard gate, a crash, a lost save, a missing content label): blocks the release.
- **Major** (a Stage 1b row, a broken control on one device, an audio bug): fix before promoting. A data-gathering publish may go with it written down.
- **Minor** (cosmetic, one device): ship with a note in the quality file; a ticket only if it recurs.

## Release and monitoring

- [ ] **Publish order.** Test place first for anything touching saves ([#31](https://github.com/dpeck12/roblox-games/issues/31)), then the live place, then the config draft ([tuning.md](tuning.md)). Publishing the place does nothing for config keys until the draft is published too.
- [ ] **Rollback.** Write down the previous published version before each publish. Roblox keeps place version history in Creator Hub and Studio; the repo is the other record. Config values roll back by editing the key (live within about a minute, applied between rounds).
- [ ] **Read the Error Report after every publish** (new errors since that version) and the Performance dashboard's crash and out-of-memory charts once there are 100 DAU.
- [ ] **Read the Creator Dashboard banner and the Safety dashboard weekly** for reduced-exposure warnings and abuse reports per 1,000 play hours ([learn/13](learn/13-policy-safety-and-compliance.md)).
- [ ] **Read the funnel and `RoundScored` by site for a week after every update** ([analytics.md](analytics.md)). One change at a time, so the before and after mean something ([NORTH-STAR.md](NORTH-STAR.md) rule 1).
- [x] **Error visibility** (checked 3 Dec 2026, Roblox docs `production/analytics/error-report` and `performance`). Creator Hub, the game, **Monitoring, Error Report** shows live Luau errors and warnings from server and client, with stack traces (script and line), filters by place, platform, OS and "new since version", and 6-hourly limits of 500 unique errors and 500 unique warnings. **Monitoring, Performance** shows client crash rate, frame rate, memory and out-of-memory exits, and server frame rate, CPU and memory; its charts need 100 DAU. So no custom error event is needed. What remains: read the Error Report after every publish (filter "new errors since" the new version), keep messages free of ids so they group, and make sure every swallowed `pcall` warns (done for sound, 3 Dec). The Developer Console (F9 in game) shows the same live.
- [ ] **Re-answer the content questionnaire** whenever an update changes violence, chat, characters or purchases.
- [ ] **Retention against the right baseline.** Roblox peer benchmark once at 100 DAU; before that, only the game against itself. Record actual numbers next to the score so the thresholds can be recalibrated.

## How to use this

1. Copy Stage 2 into `docs/games/<game>-quality.md` and score it with evidence.
2. Run the Stage 3 tests that do not need a person, then list the ones that do on the board as `needs-human`.
3. Apply the decision rule and note the result in ROADMAP.md.
4. After each month of live data, compare the score with day-1 return and play-through, and adjust the lines and thresholds. Over time this becomes our own calibrated Roblox rubric.

## Where the pieces live

| Question | Document |
|---|---|
| Does it look made? | [visual-review.md](visual-review.md), [design-system.md](design-system.md) |
| Does it feel good? | [feel.md](feel.md) |
| Does it fit every screen? | [display-testing.md](display-testing.md) |
| Is it within budget? | [performance.md](performance.md) |
| Do the rules still hold? | [testing.md](testing.md) |
| Will it be found and kept? | [learn/10](learn/10-discovery-and-recommendation.md), [learn/12](learn/12-analytics-and-experiments.md), [learn/21](learn/21-game-design-principles-roblox.md) |
| Will it stay up? | [learn/13](learn/13-policy-safety-and-compliance.md) |
