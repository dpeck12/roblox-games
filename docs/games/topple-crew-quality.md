# Topple Crew: quality score

Written for: Dan, and whoever decides what Topple Crew needs next. Scored 2026-12-03 against [../game-quality-framework.md](../game-quality-framework.md) from the repo, its docs and the board. **No player data exists** (the live game is the 26 Nov morning build; everything since is unpublished), so every line is scored on build evidence, not on players. Re-score after the first live week.

## Verdict

**Publish and keep updating; do not promote.** The build has been live since 3 Dec (version 66). Re-scored 6 Dec 2026 under **framework v2** (stricter anchors, evidence levels, four new lines): **low 23 of 48, high 26** (v1-comparable lines 1 to 20: **20 of 40**). The decision bands are now 29 and 38 of 48, so this is in "publish only to collect data, no promotion".

- **The drop from 24 to 20 on lines 1 to 20 is the anchors, not the game.** Four lines (4, 10, 12 and 15) lost a point each because v2 asks for evidence v1 did not. Nothing in the build got worse. See the ledger.
- **Biggest finding: decision depth (line 21, scored 0).** The plan-spread test (6 Dec, 50 bot rounds, below) shows the plan phase has one right answer: cut the base face that points at the target. It earned a star on 9 of 10 sites; cutting the middle, the top, the far side or random blocks earned a star on 3, 3, 0 and 0. So plans matter, but there is nothing to choose between, and ten sites only repeat the same decision. This is why variety (line 8) stays at 1. A second finding follows from it: after the first round the guide is gone, and a player who does anything but the face plan scores zero stars.
- **Second: nothing to want across sessions (lines 5, 6, 22).** Progress is a streak and best stars. No reward arrives in the first three rounds, so the pacing test fails by inspection.
- **Accessibility (line 23) is better than expected:** every signal pair passes a colour-blind simulation and nothing flashes (E2, `Accessibility_Test`). The one real gap, shake with no way to reduce it, is fixed this session.
- **Not scored from data:** no player has been measured. Every † line is capped at 1.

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

## Stage 2: Score (framework v2, 6 Dec 2026)

Evidence level in brackets (E1 built, E2 tested, E3 recorded by a person, E4 players). † lines are capped at 1 without E3 or E4.

| # | Line | Score | Evidence |
|---|---|---|---|
| 1 † | Goal without reading text | 1 | [E1] Target ring, outlined blocks, pulsing DETONATE, first-round guide arrows seen live 3 Dec. No new-player recording |
| 2 | 100 ms answer, fun inside 60 s | 2 | [E2] Ghost charge and click under the 3G preset; first plant and detonate inside a round of 40 to 60 s |
| 3 † | Controls obvious on phone and computer | 1 | [E1] Tap or click to plant, drag to orbit; orbit is not taught. No real phone (#9) |
| 4 | First round winnable, second better | 1 | [E2] About 80% of guide-plan rounds earn a star overall, but per site Tall 42%, Far 41 to 54%, Skyline about 30% share: under the 70% per-site line. Round 2 against round 1 unmeasured. (Was 2 under v1 wording) |
| 5 † | One-more-round pull | 1 | [E1] Next site starts by itself. No restart data |
| 6 † | Visible progress across sessions | 1 | [E1] Streak and best stars. No ladder, no reward in the first three rounds |
| 7 | Difficulty ramp and a dial | 1 | [E2] Ten ordered sites, seven live tuning keys (published 3 Dec). Per-site star rates are from small samples |
| 8 † | Variety: minute 10 differs from minute 2 | 1 | [E1] By inspection of the tables: ten silhouettes, three modifiers (only on today's site), one tool, one star rule. Consecutive rounds differ in 1 of the 5 ways (site), 2 on the daily site. Under the Stage 3b line of 3 of 5 |
| 9 † | No idle waiting | 1 | [E1] Non-planters watch the plan phase; `Watched` share tracked, unread |
| 10 | One-sentence twist | 1 | [E1] The sentence exists ("plant charges with your crew and drop the tower on the target without flattening the café"). No stranger has repeated it back. (Was 2) |
| 11 | Juice | 1 | [E2] Picture and sound on every event, anticipation, 3-star confetti, haptics, payoff scales with charges (`FxPlan_Test`, `SfxPlan_Test`). No recording at phone size, so not 2 |
| 12 | Visual quality | 1 | [E3] 8 of 12 from real screenshots on 3 Dec, no 0; 10 needed for a 2. Phone portrait and a 3-star result not captured. (Was 2 provisional) |
| 13 | Audio | 1 | [E2] Every event has a sound, ids and levels unit-tested, music with a mute. Never listened to; licence unverified |
| 14 | Performance on phone and full server | ? | [E2 partial] Server clean over a 10-minute bot soak; 107k triangles, 20 draw calls in Studio. Phone and 8 players unmeasured (#25) |
| 15 | Touch targets, safe areas | 1 | [E2] Matrix 162/0, 48 px taps, text at least 14 px. No real phone to confirm. (Was 2) |
| 16 | Distinct hook versus the genre | 1 | [E1] Original per the 26 Nov title search; teardown dated 1 Dec |
| 17 | Icon, thumbnails, video | 1 | [E1] New-look icon and three Home Page thumbnails active since 4 Dec; personalisation test not yet readable (7 days). (Was 1) |
| 18 | Co-play visible and easy | 1 | [E1] Invite button after results, free private servers. No crew colours, names or pings |
| 19 | Monetisation and policy fit | 1 | [E1] None, which is safe; label recorded (Minimal) |
| 20 | Live-ops | 1 | [E1] Daily contract, seven keys live, daily modifier. No dated cadence yet |
| 21 † | Decision depth | 0 | [E2] Plan-spread test run 6 Dec on all ten sites (see below): plans matter a great deal, but the guide plan is best or tied-best on 9 of 10 sites, and the other four plans earn stars on only 3 of 10 sites each or fewer. A solved puzzle |
| 22 † | Session shape | 1 | [E1] A round has an arc; the result names the next star. Rounds per session unread |
| 23 | Accessibility and comfort | 1 | [E2] `Accessibility_Test`: every signal pair holds at 3.0:1 or has a shape cue under protanopia, deuteranopia and tritanopia; no flash found (grep of client code, 6 Dec); reduced motion added 6 Dec (see ledger) but its engine property is unverified in Studio. A 2 needs that check and a muted play |
| 24 † | Failure that teaches | 1 | [E2] `ResultText_Test`: the card says why and the next star. No recorded player acting on it |

| | Total |
|---|---|
| Lines 1 to 20 (v1 comparable), low | **20 of 40** (line 14 unscored counts 0) |
| Lines 1 to 24, low | **23 of 48** |
| Lines 1 to 24, high (14 and 23 at 2; † lines stay at their cap) | **26 of 48** |

By group (low): A first minute 5 of 8, B core loop 6 of 12, C feel and polish 4 of 10, D differentiation 5 of 10, E depth and care 2 of 8.

### Stage 3b results: plan-spread test (6 Dec 2026, Studio, test place, one player, no modifier)

Harness: [tools/plan-spread-rig.luau](../../tools/plan-spread-rig.luau). 5 plans on each of 10 sites, one run per cell, so 50 rounds. **Small samples: one run per cell, and physics varies run to run** (the #44 study saw the same plan score 21 to 40% on one site). Stars, with share on target in brackets for the guide plan.

| Site | guide (base face towards target) | mid face | top face | far side | random |
|---|---|---|---|---|---|
| Classic | 2 | 0 | 0 | 0 | 0 |
| Chimney | 3 | 0 | 3 | 0 | 0 |
| Tall | 2 | 0 | 2 | 0 | 0 |
| Water Tower | 3 | 3 | 2 | 0 | 0 |
| Wide | 2 | 0 | 0 | 0 | 0 |
| Twin Spires | **0** (33%) | 3 | 0 | 0 | 0 |
| Far | 2 | 0 | 0 | 0 | 0 |
| Corner | 3 | 0 | 0 | 0 | 0 |
| Protected | 2 | 0 | 0 | 0 | 0 |
| Skyline | 2 | 2 | 0 | 0 | 0 |
| **Sites with 1+ star** | **9 of 10** | 3 | 3 | 0 | 0 |
| Mean stars | 2.1 | 0.8 | 0.7 | 0 | 0 |

**Against the pass line:** clause 1 (best plan beats the median plan by 0.5 stars on at least 7 sites) **passes on 9 of 10**. Clause 2 (no plan is best everywhere) **fails**: the guide plan is best or tied-best on 9 of 10 sites, beaten only on Twin Spires (one run, so possibly luck). Line 21 stays 0. A 3-star round here means 40% on target, café safe and a spare charge; it happens when a site's base face has only two blocks (Chimney, Water Tower and Corner gave the guide's three 3-star rounds).

**What it says:**
1. **The plan phase matters** (it is not theatre): the same site gives 0 to 3 stars depending on the plan.
2. **It is solved.** One rule wins nearly everywhere and a player can learn it in one round. After that the ten sites are the same decision.
3. **It is unforgiving.** Random charges earned 0 stars in 10 of 10 rounds and the far side 0 of 10. The first-round guide hides this; round 2 has no guide.
4. **Caveats:** one run per cell; one player; the "mid" and "top" plans pick the face on that layer with the same rule (a human might choose better); the bot never uses the 30 s plan window, replant, or the removal tap.

### Ledger

| Date | Build | Change | Line | Before | After | Level | Check |
|---|---|---|---|---|---|---|---|
| 3 Dec | v66 | Scored under framework v1 | all | | 24 low, 26 high of 40 | E1 to E3 | |
| 6 Dec | v66 | Re-scored under v2 anchors, no game change | 4, 10, 12, 15 | 2, 2, 2, 2 | 1, 1, 1, 1 | | Anchor wording |
| 6 Dec | v66 | Lines 21 to 24 scored for the first time | 21, 22, 23, 24 | none | 0, 1, 1, 1 | E2 | `Accessibility_Test` 11 cases (seen failing under two mutations), #44 data |
| 6 Dec | v66 | Plan-spread test run on all ten sites; line 21 anchor tightened to match the Stage 3b pass line (written before the run) | 21 | 0 | 0 | E2 | 50 rounds, below. Anchor wording changed after the run: the 0 now includes "one plan best on nearly every site", which is what the pass line already said |
| 6 Dec | repo, not published | Reduced motion: shake, field-of-view punch, rumble and confetti off when `GuiService.ReducedMotionEnabled` is true | 23 | 1 | 1 (2 once checked in Studio) | E2 | `FxPlan` functions take `reduced`; tested in `Accessibility_Test`. Property read in a `pcall`, so an unreadable property leaves motion on |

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

## Order of work this suggests (Stage 5, 6 Dec 2026)

Ranked by the loop's order: gates, then build gaps Claude can verify alone, then evidence Claude can gather alone, then what needs a person.

| Tier | Lever | Line | Why here | Check that decides it | Needs |
|---|---|---|---|---|---|
| (b) | **Give the plan phase a second decision**, so the face plan is not the only answer | 21, 8 | Direct fix for the 0, and for a new player who scores zero the moment the guide is gone. Highest balance risk of anything here | Plan-spread test (`tools/plan-spread-rig.luau`) passes: at least two different plans are best on several sites; the guide plan still earns a star on at least 70% of rounds on every site | Studio; a design choice by Dan on which tool (below) |
| (b) | **Keep the guide until a player has earned a star, not just played a round** | 4, 24 | Cheap. The bot's random plan earned 0 stars in 10 rounds, so a player who ignores the guide's hint on round 2 fails again | Guide_Test: guide shows while no star is saved; funnel and `RoundScored` by round index after publishing | Lune and the device matrix |
| (b) | **A reward inside three rounds and a visible next goal** (crew level or collection) | 6, 5, 22 | Today a first session ends with nothing kept except a streak. Raises the pull to a second session | Progression pacing simulation: first reward within 3 rounds, next within 8, no gap over 15; old saves still load (`PlayerData_Test`) | Lune for the logic; the device matrix in Studio for the UI |
| (c) | **Variety audit as a test** (consecutive rounds differ in 3 of 5 ways) | 8 | Turns line 8 from inspection into E2 and fails today, which is the point | See Stage 3b | Lune |
| (b) | **Check reduced motion in Studio** (the property's behaviour is unverified) and play once muted | 23 | Would lift line 23 to 2 | `GuiService.ReducedMotionEnabled` reads false by default and the blast plays with shake when it is, true turns it off; round played muted | Studio |
| (d) | Phone test (thumb reach, frame rate, heat) | 3, 14, 15 | Needs hardware | #9, #25 | Dan |
| (d) | Listen to the sounds and music, verify the track's licence | 13 | Capped by ears | #43 closed without it; reopen if players complain | Dan |
| (d) | Stranger test for the one-sentence twist; three more screenshots (3-star, café, portrait) | 10, 12 | E3 evidence | Visual review at 10 of 12 | Dan |
| (d) | Cross-server save takeover | Gate | The one open gate | #31 | Dan, two accounts |

Stop rule: not met. The low total (23 of 48) is under the 29 line, and the plan-spread test and the variety audit have not run.
