# Topple Crew: quality score

Written for: Dan, and whoever decides what Topple Crew needs next. Scored 2026-12-03 against [../game-quality-framework.md](../game-quality-framework.md) from the repo, its docs and the board. **No player data exists** (the live game is the 26 Nov morning build; everything since is unpublished), so every line is scored on build evidence, not on players. Re-score after the first live week.

## Verdict

**Do not publish yet, because two hard gates are open. Both are quick.** After they pass, publish for data only: the low score is **21 of 40** (high 25), under the 24 line.

- **Low total 21, high total 25** (2 lines unscored). That puts it in "publish to collect data, no promotion".
- **Biggest lever: variety (line 8, scored 0).** Six hollow-square towers, one charge type, one objective: minute 10 looks like minute 2. Options #5, #6, #7 in [learn/22](../learn/22-topple-crew-improvement-options.md).
- **Cheapest wins:** pasted screenshots to score the visuals (line 12), re-measure rendering after the scenery (line 14), a mute toggle and music (line 13).

## Stage 1: Hard gates

| Gate | Status | Evidence |
|---|---|---|
| No errors or soft-locks in a 10-minute play | Pass (bot) | 3 Dec 2026, Studio Play: a bot played 36 rounds in 594 s with the guide plan, across the rotating sites. Zero errors and warnings on the server, zero errors on the client, no stuck phase. 28 rounds scored 2 stars, 8 scored 0. A human 10-minute play on the new HUD is still worth doing |
| Content rating accurate and recorded | Pass (3 Dec 2026) | Read from Creator Hub on 3 Dec 2026 (Publish settings, Content rating): the global rating is the default **"Content May Vary"**, IARC "Not started". The questionnaire was blocked until a genre was set; the genre is now **Simulation, Physics Sim** (set 3 Dec 2026 by Claude at Dan's request; **Roblox allows a genre change only every 3 months**). **Questionnaire submitted 3 Dec 2026** (answers by Claude with Dan's go; violence answered No because the Yes follow-ups name humans, creatures, robots, vehicles, gore and blood, none of which is in the game). Result: Roblox maturity rating **Minimal**; IARC: ESRB Everyone, PEGI 3, USK 0, ACB General (effective 27 Jan 2027) and the rest the lowest grade, interactive element "Users Interact" (Roblox chat). Editable and re-submittable at any time; **re-answer if the game adds violence, characters, purchases or player text** ([learn/13](../learn/13-policy-safety-and-compliance.md)). The audience setting stays 16+ (#8) |
| Player text filtered | **N/A** | No `TextBox`, name display or stored player text found in `games/topple-crew/src` (grep 3 Dec). Re-check before any crew names |
| Honest metadata, custom icon and thumbnail | Pass | Description checked against the game; icon and one thumbnail live since 26 Nov ([../store-listing.md](../store-listing.md)). They are now stale against the new look |
| Original, title not a look-alike | Pass | Title search 26 Nov: only one exact match, avoid the "Topple Crew: ..." form |
| Safe content | Pass | Soft pastel blocks, no people in buildings ([learn/13](../learn/13-policy-safety-and-compliance.md)) |
| Remotes validated and rate-limited, server owns physics | Pass | `Plant_Test` (bad positions rejected), `RateLimit`, server `Demolition` |
| Saves cannot be lost or overwritten | Partly (3 Dec 2026; rejoin read-back evidence added) | Real DataStore write **verified** on the test place: after one play session the store `ToppleCrew_v1_Profiles` held one profile, scope `global`, key = the player's user ID, 306 B. **Rejoin read-back (evidence, not a direct read):** a later join, after the first session had ended, loaded into the normal flow with no first-round guide, which the game shows only when the saved round count is 0, so the saved count came back. An earlier join stalled on "Loading experience…" for 5 minutes (browser client, or a session-lock wait; not resolved). **Not yet verified:** cross-server takeover and old-save migration. Also found: ProfileStore's store is named `ToppleCrew_v1_Profiles`, so the RTBF template was corrected to match (see below) |
| Devices claimed are devices tested | Pass | Matrix 162 checks, 0 failing, both orientations (2 Dec). Console off and unbuilt |
| Tests, lint, format | Pass | 222 tests passing (2 Dec), selene and stylua clean |
| New player can finish round one unaided | Partly | Guide plan beat three others and gives at least one star about 80% of the time (bot rounds, small samples). No recorded new human |
| Personal data only the user ID, deletion covers it | Pass (3 Dec 2026) | ProfileStore keys by UserId. Two RTBF deletion templates in Creator Hub (Data Stores Manager, RTBF Deletion): `ToppleCrew_v1_Profiles / global / {UserId}` (the real ProfileStore store, **corrected 3 Dec 2026 after the first version named `ToppleCrew_v1` by mistake**) and `ToppleCrew_v1 / global / player_{UserId}` (the pre-ProfileStore key). Not tested end to end: Roblox suggests a dummy account and an RTBF request on a test game ([learn/13](../learn/13-policy-safety-and-compliance.md)) |
| Stage 1b budgets met or written down | Partly | See below. Error visibility is covered by Creator Hub's Error Report (#49) |

Gate result: **1 partly open (saves: write, rejoin and old-save migration verified on a real server on 4 Dec 2026; cross-server takeover still not, #31).** The content rating and data-deletion gates passed on 3 Dec 2026. Publishing needs those closed or written down by Dan with a reason.

## Stage 1b: Budgets

| Budget | Result |
|---|---|
| Blocks per site, moving blocks, settle time, particles | Within (26 Nov, 1 Dec; `Site_Test`, `FxPlan_Test`) |
| Scenery parts | About 945 of 1,100 (`ScenePlan_Test`) |
| Client rendering | Within. Re-measured 3 Dec 2026 with the new world (945 scenery parts): **107,261 triangles and 20 draw calls** (was 9,425 and 9 on 26 Nov). About 13% of Roblox's rough 800,000-triangle guide and 3% of 600 draw calls. Studio on this PC, so it says nothing about a phone |
| 60 fps on a phone | **Gap**, #25 |
| Eight players | **Gap**, #25 |
| Tap answer under 100 ms | Within on the 3G preset (#13, #40) |

## Stage 2: Score

| # | Line | Score | Evidence |
|---|---|---|---|
| 1 | Goal without reading text | 1 | Target ring, outlined blocks, pulsing DETONATE ([feel.md](../feel.md) rule 8). No new-player recording |
| 2 | 100 ms answer, fun inside 60 s | 2 | Ghost charge and click under the 3G preset; the first plant and detonate land inside a round of 40 to 60 s |
| 3 | Controls obvious on phone and computer | 1 | Tap or click to plant, drag to orbit. Orbit is not taught. No real-phone check (#9) |
| 4 | First round winnable, second better | 2 | Guide plan measured against three others on six sites (about 80% get a star); the result says why and names the next star ([performance.md](../performance.md), #44). Small samples |
| 5 | One-more-round pull | 1 | Next site starts automatically. No data on restarts |
| 6 | Visible progress across sessions | 1 | Streak and best stars only. No levels, unlocks or collection |
| 7 | Difficulty ramp and a dial | 1 | Six ordered sites and seven live tuning keys (unpublished). Skyline is still noisy (about 30% share) |
| 8 | Variety: minute 10 differs from minute 2 | **1** (was 0) | 3 Dec: ten sites with four different silhouettes (chimney, water tower, twin spires, L corner), and a daily modifier on today's site (Light Touch, Tight Zone). Still one charge type and one star rule. Not 2 until players show minute 10 feels different |
| 9 | No idle waiting | 1 | Non-planters watch the plan phase; the `Watched` share is tracked but unread |
| 10 | One-sentence twist | 2 | "Plant charges with your crew and drop the tower on the target without flattening the café" ([../games/topple-crew.md](topple-crew.md)) |
| 11 | Juice | 1 | Pictures and sounds on every event, payoff scales with charges ([feel.md](../feel.md) rules 1 to 4). No anticipation, no 3-star moment, no haptics |
| 12 | Visual quality | **2** (provisional) | Scored from real screenshots 3 Dec 2026: 6 of 12 before the #51 fixes, **8 of 12 after** (hierarchy 2, depth 2, cohesion 2, polish 2; pass is 8 with no 0) ([visual-review.md](../visual-review.md)). Collapse, a 3-star result, phone portrait and the guide arrows still to capture |
| 13 | Audio | 1 | Every event has a sound and the ids and levels are unit-tested (`SfxPlan_Test`). A music bed with ducking and a saved mute toggle (3 Dec, #50, Play-checked). Never listened to; Dan accepted that on 3 Dec 2026 (#43 closed), so it stays 1 until players say otherwise. The music's licence for a published game is unverified (docs/sound.md) |
| 14 | Performance on phone and full server | **?** | Server clean over a 10-minute bot soak; rendering re-measured 3 Dec at 107k triangles and 20 draw calls (inside the guide). Phone and eight players still unmeasured (#25) |
| 15 | Touch targets, safe areas | 2 | Matrix 162/0, CoreUI safe insets, 48 px taps, text at least 14 px |
| 16 | Distinct hook versus the genre's top games | 1 | Original per the title and genre check; the genre teardown ([learn/20](../learn/20-genre-teardown.md)) is from 1 Dec and was not checked against the live list since |
| 17 | Icon, thumbnails, video | 1 | One thumbnail and the icon, live; thumbnails 2 and 3 open (#7); personalisation off; art predates the new look |
| 18 | Co-play visible and easy | 1 | Invite button after results, private servers free. No crew colours, names or pings |
| 19 | Monetisation and policy fit | 1 | None, which is safe. Rating label unrecorded |
| 20 | Live-ops | 1 | Daily contract and seven tuning keys exist; keys are not published; no events, no update cadence, and the live build is a week behind |

| | Total |
|---|---|
| Low (unscored = 0) | **24** (line 12 now 2) |
| High (unscored = 2) | **26** |

By group (low): First minute 6 of 8, Core loop 7 of 12, Feel and polish 4 of 10 (12 and 14 unscored), Differentiation 5 of 10.

## Stage 3: What has been done, and what is left

| Test | State |
|---|---|
| Bot run of every site from the guide plan | Done 1 Dec: about 80% at least one star |
| Replay after physics, block or scenery change | Scenery change is not a physics change; the 1 Dec replay stands. Re-run if blocks change |
| Device matrix | Done 2 Dec: 162/0 |
| Network test | Done 26 Nov |
| Pasted screenshots for the visual review | **Waiting on Dan**: latest build's plan view, countdown, mid-collapse, 3-star and 0-star results, at phone landscape and portrait (#45) |
| Published test place, save round trip | **Waiting on Dan** (#31) |
| Real phone | **Waiting on Dan** (#9, #25) |
| Eight players | **Waiting on Dan** (#25) |
| Listen to the sounds | **Waiting on Dan** (#43) |
| First live week | Not started: the build has not been published (#35) |

## Order of work this suggests

1. **Close the gates** (about 30 minutes of Dan's time, #47): write down the content label, confirm the data-deletion template covers the saves, publish a test place for #31.
2. **Publish the current build** (#35). It is the evidence source for everything else (north-star goal R1).
3. **Score the visuals** from pasted screenshots (line 12, #45). Rendering was re-measured on 3 Dec.
4. **Lift variety** (line 8, the only 0, #48): new sites and a second objective or charge type. Also #49 (error visibility) and #50 (music and mute).
5. **Re-score after a live week** and compare with the funnel.
