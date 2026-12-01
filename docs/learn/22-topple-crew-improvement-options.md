# Topple Crew: 20 improvement options, and which to do first

Written 2026-12-01 for Dan. Built from [20-genre-teardown.md](20-genre-teardown.md), [21-game-design-principles-roblox.md](21-game-design-principles-roblox.md), the existing docs ([analytics.md](../analytics.md), [growth-research.md](../growth-research.md), [daily-contract.md](../daily-contract.md), [next-game-decision.md](../next-game-decision.md)) and a read of `games/topple-crew/src`.

## Read this first

- **What exists today** (from the code and docs, 1 Dec 2026): 6 hand-built sites (Classic, Tall, Wide, Far, Protected, Skyline), one charge type, 3 shared charges per site, a 30 s plan phase, 3-2-1 countdown, stars from target share, café safety and spare charges, a daily contract with a saved streak, an invite button on the results card, seven live tuning keys, four analytics steps and four custom events. Saves go through ProfileStore.
- **What does not exist:** sound (no `Sound` or audio in the code), a tutorial or hint (none found), crew levels, unlocks, cosmetics, badges, events, a shop. The design doc describes a pre-planted first charge and a pulsing DETONATE; neither is in the code.
- **Publish state:** the roadmap (26 Nov) says the live game is behind the repo and the latest build was not yet published pending a phone test (#35, #9). Check the board before you rely on any line below that says "needs player data". **No player data exists yet.** Every "measure" cell below is what we would read once there is some.
- **The measuring tools we have** are the existing events only: onboarding funnel steps 1 to 4; `RoundScored` (value = stars, field 1 = site, field 2 = Planted or Watched, field 3 = CafeSafe or CafeHit); `ContractCompleted`; `InviteTapped`; `CollapseTimed`. Roblox gives custom events only three fields and `RoundScored` uses all three, so most new ideas need a new event name (4 of 100 used).
- **Evidence strength.** "Roblox docs" and "Data" items are cited. "Opinion" items are bets. Nothing here is proven for Topple Crew.
- **Can Claude build and verify without a person?** We have Studio MCP, Lune tests, the device matrix, the MicroProfiler, and bots. We do not have real phones, real players, or real ears. So each row says Yes, Partly or No, and what is left for you.
- **Effort:** S about a day, M two to four days, L a week or more, for one session of Claude work plus review. Risk is the chance it makes the game worse or breaks something.

## Group A. Feel and juice

| # | What | Why (evidence) | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 1 | **Sound.** Plant click, countdown ticks, blast boom, debris thuds that scale with how many blocks land, a star chime per star, a soft music bed with a mute toggle | The game has none (code search, 1 Dec). Sound is the cheapest large feel gain (opinion, see principle 6 in doc 21). Roblox's onboarding page asks for a "moment of joy" at the end of onboarding | S to M | Low. Roblox audio assets have access limits, so the choice of asset has to be checked. Loud = annoying: a mute option is required | Indirect only: funnel step 2 to 3 and 3 to 4, rounds per player (`RoundScored` count per player), D1 retention in Creator Hub, before and after. Cannot isolate sound from other changes | **Partly.** Claude can add the sounds, wire them to events and verify they play (console, `Sound.IsPlaying`). It cannot judge taste or loudness. Picking or approving the sounds by ear needs you |
| 2 | **A bigger collapse payoff.** Dust clouds, debris trails, a ground-impact puff, shake scaled to block count, a short camera cut to the falling side. No slow motion (Roblox cannot slow server physics, per the design doc) | The collapse is the whole show; the teardown's biggest hits are all spectacle. Opinion, no direct data | M | Medium. Particle budget is 40 per charge, 120 per burst (performance.md); more effects could cost frames on phones. The blast frame already spikes the server to 37 to 52 ms | `CollapseTimed` buckets unchanged; frame time and particle counts measured in Studio. Player effect: rounds per player, D1 | **Partly.** Build and frame-cost check yes (MicroProfiler, `screen_capture`). Whether it feels better, no. Low-end phone cost needs hardware (#25) |
| 3 | **Stronger plant, countdown and star feedback.** Pop on plant, a punch on each countdown number, haptics on phones, stars land with a sound each | Tap feedback was already improved (#13). Roblox docs: celebratory effect at the end of onboarding. Opinion for the rest | S | Low. Haptics (`HapticService`) cannot be tested on a real phone here | Same indirect measures as #1 | **Partly.** Visuals and timing yes. Haptics: code yes, feel no |
| 4 | **Blast preview ring.** When a player taps a block, show the pulverise (4.5 studs) and weld-cut (6.5 studs) radius on the ground, and a tip arrow for the fall direction | Players have to learn "blast the side you want it to fall towards" by failing. Roblox's own funnel example fixed a 70% drop with an icon showing where to act (doc 21, principle 2). Opinion on this exact fix | S to M | Low. Needs care not to clutter the HUD (3 items on screen rule) | Funnel step 3 to 4; `RoundScored` average stars on each site for players in their first 1 to 3 rounds (needs a round index, see #19) | **Yes**, mostly. The radii are code constants, so geometry is checkable; Lune can test the numbers. The "does it help" question needs players |

## Group B. Content (sites, charges, materials)

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 5 | **New charge types.** Cutter (cuts welds, no push), pusher (strong push, no destroy), delayed (fires 1 to 2 s late) | Already in the design doc; gives the plan phase real choices. The long-lived games in the teardown all have a roster or collection to grow (observation, doc 20) | M per type | Medium to high. Physics balance; every type changes how all six sites play; sites were tuned to a 40% bar with one charge type | New event `ChargePlanted` (type, site) once #19 exists; `RoundScored` stars by site before and after; share of rounds using each type | **Partly.** Build, Lune tests, replay all sites in Studio with scripted bots (the roadmap shows this was done before for settle time). Whether the choices are fun, no |
| 6 | **More and different sites.** Grow from 6 to 12+ using the site template. Vary silhouettes (bridge, chimney, water tower, L-shape, a building next to a cliff) and materials (glass that shatters, steel beams that never break). Today every site is a hollow-square tower | Six sites is about one 6-round session. A return hook needs new things to see (Roblox docs, Retention: content variety at day 7, small updates every 2 to 4 weeks). Dandy's World, 100 Miles and Build A Boat all run regular updates (doc 20) | M for 4 sites, L with new materials | Medium. Block budget (~300), settle time and the 40% bar must be re-tested per site; new shapes change how the Implosion rule behaves | `RoundScored` average stars per new site (data from analytics.md "what to look at first": a site far below the others is too hard, one at 3.0 too easy); `CollapseTimed` `Cap` share | **Yes** for build, block count, settle and star-rate checks with bots (`tools/settle-rig.luau`, the performance audit method). Difficulty "feel" needs players |
| 7 | **Objective variety.** Not only "land it on the target": keep the bridge standing, save N windows, finish with spare charges, demolish everything, or a daily contract with a modifier (fewer charges, no steel, protect the café) | A single star rule gets repetitive. Roblox docs: short, mid and long-term goals. The daily contract is built and can carry a modifier cheaply (daily-contract.md). Opinion on the rest | M | Medium. More rules to explain (tutorial load) | `ContractCompleted` per day and the spread of streak values (a spike at 1 and nothing at 2 means the hook does not hold); `RoundScored` by site | **Partly.** The scoring and tests yes; whether it is more fun, no |

## Group C. Progression and return hooks

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 8 | **Crew level and unlocks.** XP per round, low thresholds early, unlock hard hats, hi-vis colours and charge trails (and later #5's charge types) | In the design doc. Roblox docs (Onboarding): "XP-based leveling with low thresholds for early levels". Retention docs: progression drives day 7 | M | Medium. A new save schema (migration), a new UI surface, and "cosmetic" unlocks need art | New events `LevelUp` (value = level) and a level distribution; Creator Hub retention (D1, D7) and "play days" across D1, D2-7 and D8-28, the signal Roblox ranks (growth-research.md) | **Partly.** Save logic and tests yes (ProfileStore mock, Lune); UI via the device matrix. The look of hats and trails needs art, probably yours or generated. Save migration on a real DataStore is #31 and needs a published test |
| 9 | **Collection screen.** One page showing all sites with best stars, and a goal ("3-star all 6") | `Progress` already saves best stars per site (daily-contract.md), so the data exists. Roblox docs: visible long-term goals | S to M | Low | New event `CollectionOpened`; share of players with 3 stars on 2 or more sites; D7 | **Yes** for build and layout checks (device matrix); usefulness needs players |
| 10 | **Weekly events and mutators.** A scheduled Roblox event ("Heavy Week": bricks only; "Low Gravity Friday") plus a featured site, announced with Roblox's event feature | 100 Miles, Dandy's World and Build A Boat run dated events (doc 20). Roblox docs ([Experience events](https://create.roblox.com/docs/production/promotion/experience-events)): opt-in notifications, shareable pages, event ID in join data, at most 10 live events, one update announcement per 3 days | M | Medium. Needs Dan to create the event in Creator Hub (a login step). Roblox may not surface a small game's events | Join-data event ID logged by us as a new event; RSVPs shown in Creator Hub; `RoundScored` volume on event days | **Partly.** The in-game mutator logic yes (Lune, Studio). Creating events needs you. Reach cannot be tested |
| 11 | **Badges.** First 3 stars, 3-day streak, 7-day streak, all sites cleared, first crew win | Cheap goals that show on the player's profile. Roblox docs: goals and achievements reward the core loop. I did **not** fetch the badge docs, so how much discovery badges give is unverified | S | Low. Badges are created in Creator Hub (cost and moderation of icons: check) | Badge award counts in Creator Hub (unverified that this is shown per badge); `ContractCompleted` streak spread | **Partly.** The award code yes. Creating the badges and icons needs you |

## Group D. Social and co-op

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 12 | **Show the crew.** Give each player a charge colour, show names on their charges, and add a quick ping ("plant here") so a crew can coordinate without chat | `Watched` players idle while others plant (analytics.md says to watch that share). Roblox docs: remove barriers to group play. Dandy's World's co-op is a visible two-person action (doc 20). Opinion on the fix; many players have chat restricted, so a ping needs no text | M | Medium. Remote spam must be rate-limited (as done for `Invite`); clutter | `RoundScored` `Watched` share (field 2); average stars for crews of 2 or more against solo; new event `PingUsed` | **Partly.** Single-client logic and tests yes. Two-client behaviour: the roadmap lists a two-player test as needing you (#14); Studio can start extra clients but the shipped flow was never verified with two real people |
| 13 | **Earlier, smarter invite prompt.** Show "Invite friends" when a player is alone in the server (not only on the results card), and after a 3-star result | Intentional co-play is a second-tier ranking signal (Roblox docs, Discovery). Empty servers are the main risk for any co-op game (next-game-decision.md) | S | Low. Nagging players hurts. The prompt only appears when Roblox allows it | `InviteTapped` per daily player; average players per server (needs a new event, #19); funnel joins in the days after | **Partly.** Logic and UI checks yes. The Roblox invite prompt itself is not testable in Studio (daily-contract.md "Not checked") |

## Group E. Onboarding

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 14 | **A guided first round.** Pre-plant the first charge, pulse DETONATE, a single highlighted block and one line of text, then fade the hints after the first round. Use a timed hint if the player has not planted after 8 to 10 s | The design doc describes it but it is not built (code search 1 Dec). First-play bounce within 60 s and 3 min is a top Roblox ranking signal. Roblox docs name visual elements, contextual tutorials and timed hints. Roblox's own funnel example shows one step losing 70% | S to M | Low to medium. Over-hinting annoys returning players; hide it after round 1 | Onboarding funnel step 1 to 2, 2 to 3 and 3 to 4 (exists). Compare date ranges either side of the change (Roblox warns the dashboard mixes data otherwise). Roblox Experiments could A/B test it later | **Yes** for build and screenshots across the device matrix. Whether new players understand it needs real new players |
| 15 | **"Why this score" on the result card.** One line: "38% on target, you needed 40%" or "Café hit". Plus one tip tied to the cause ("blast the side you want it to fall towards") | Shown numbers make failure feel fixable (opinion). The HUD already reads `StarShare` and shows "need 40%" | S | Low | `RoundScored` average stars by round index for players in their first 3 rounds (needs #19); step 3 to 4 | **Yes** (text, fit checks via the device matrix) |

## Group F. Monetisation (non-pay-to-win only)

Do these last. Roblox's ranking counts organic engagement first, and there is no player data yet. All three also need Robux testing that is not possible here.

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 16 | **Cosmetic shop.** Hard hats, blast colours and charge trails as passes or developer products; a "VIP" with a hat and double crew XP | The design doc plan. Teardown: Dandy's World sells cosmetics, Fling sells convenience, Hyper Realistic Ragdoll sells content packs (doc 20). Roblox docs list passes and developer products | M, plus art | Medium. Needs #8's cosmetics to exist; policy and moderation checks | Roblox's revenue and conversion dashboards (not custom events); optionally `AnalyticsService` economy events. Before the game has about 100 daily players this is noise | **Partly.** Purchase-prompt code and a mock purchase flow yes. Creating the products and a real purchase need you |
| 17 | **"Extra charge" crew product.** One extra charge for the whole crew for one round, at most once per round | The design doc's idea. It helps everyone, but it also makes the puzzle easier, which changes the stars | S | Medium. Weakens the puzzle and the star bar; can look pay-to-win | `RoundScored` stars for rounds with and without it; revenue | **Partly.** Code yes. **Not recommended before #16.** Listed so the idea is not lost |

## Group G. Technical and performance

| # | What | Why | Effort | Risk | How we would measure | Claude without a human? |
|---|---|---|---|---|---|---|
| 18 | **Soften the blast frame, add a low-end quality tier.** Spread the destroy, weld-cut and impulse work across 2 to 3 frames; lower particle counts and effects on low graphics quality | Server heartbeat spikes to 37 to 52 ms on the blast frame on 4 of 6 sites (performance.md); at 8 players that frame lands on everyone. Roblox docs: split long work across frames; test one baseline device | S to M | Medium. Changing the order of blast steps could change results (physics scoring is tuned to it); needs the settle rig | Heartbeat max per site in the MicroProfiler; `CollapseTimed` buckets; star rate per site unchanged | **Partly.** Build, measure server frame time and score drift in Studio: yes. Phone frame rate: no (#25) |
| 19 | **Fill the analytics gaps.** New events: round index per player, players in server per round, charge type and position, time from join to first plant, leave-in-phase, device class. Keep within 10 funnels and 100 custom events | Almost every other item here needs one of these to be measured. Roblox funnel filters apply only to the first step, so device or cohort fields must be set at entry (Roblox docs) | S | Low. Events can only be sent from the server in a published game; add them in `Analytics.luau` (analytics.md rules) | Itself: events appear in Creator Hub within about a minute of a published session | **Yes**, tests in Lune and a Studio play test confirm the calls. Dashboards need a publish |
| 20 | **Real-phone and 8-player test.** A phone frame-rate pass, a thumb-reach pass, and a load test of 8 clients | Open since the performance audit (#25, #9, #14). Roblox docs: test on a baseline device. Network ownership set to the server on all debris has an unmeasured cost at 8 players | S (for you) | Low | Server heartbeat with 8 players; client fps on the chosen phone; MicroProfiler | **No.** Needs a phone, and several real clients or people. Claude can write the test script and read the numbers if you run it |

## Ranked top 8, and the order to do them in

| Rank | # | Item | Why this position | Needs player data first? |
|---|---|---|---|---|
| 1 | 19 | Fill the analytics gaps | Small, safe, and it makes everything after it measurable. It should ship in the same publish as the first tuning changes | No |
| 2 | 14 | Guided first round (with 15, the score reason) | The first minute is a top-tier Roblox ranking signal, and the design doc's own first-15-seconds plan is unbuilt. Cheap | No to build; **yes** to judge, using funnel steps 1 to 4 |
| 3 | 1 | Sound | Zero audio today; cheapest large feel gain; no balance risk. Needs your ears for the choice | No |
| 4 | 2 | Bigger collapse payoff | The collapse is the product; builds on #1; mind the blast-frame cost (#18) | No |
| 5 | 6 | More and different sites | The main way to give return days a reason, and the 6-round session is short. Tuning each needs star-rate data, but a first batch of 3 to 4 sites can be built and bot-checked now | Partly: difficulty tuning needs `RoundScored` by site |
| 6 | 13 | Earlier invite prompt | Co-play days is a second-tier ranking signal and an empty server kills a co-op game; very small | Partly: shows value only once players and servers exist |
| 7 | 8 | Crew level and unlocks (with 9, the collection screen, as its cheap first half) | Progression is what Roblox's docs tie to day 7; but it adds a save schema and art, so do it after the first-minute fixes | **Yes.** Read D1 and D7 before choosing between this and #5 or #10 |
| 8 | 5 | New charge types | Gives the plan phase depth and feeds #8's unlocks; highest balance risk, so last of the eight | **Yes.** Needs star-rate data on all sites with the current charge first |

**Suggested order and reasons**

1. **Now, no data needed:** 19, 14 and 15, 1, then 2 (and 18 alongside, since juice adds blast-frame load). These fix the first minute, add measurement, and cost little.
2. **Publish and wait.** You and next-game-decision.md already say not to judge before about 14 days and 7 days with 100+ daily players. If the game never reaches that, discovery is the problem (thumbnails and title, growth-research.md), not these items.
3. **Build in parallel with the wait:** a first batch of new sites (6), the earlier invite prompt (13) and the collection screen (9). They are low risk.
4. **After the first data read, choose by what it says:**
   - Weak first minute: stay on #14 and #15 and re-measure.
   - Good first minute, weak D7: do #8, #10 and #11 (return hooks).
   - Good retention, mostly solo servers: do #12 and #13 (co-op cues).
   - Good retention, many players: #5, then #16 (monetisation).
5. **Items 16 and 17 last,** and 17 only if #16 shows demand. **#20 (real phones and 8 players) is a human step you can do any time** and should happen before any big marketing push.

## Items that depend on data that does not exist yet

| Item | What data it needs |
|---|---|
| 5 | `RoundScored` stars by site with the current single charge type |
| 6, 7 | `RoundScored` average stars per site, `CollapseTimed` `Cap` share |
| 8, 9, 10, 11 | D1 and D7 against the Creator Hub benchmark, play days across D1, D2-7, D8-28, `ContractCompleted` streak spread |
| 12, 13 | `Watched` share, average players per server (not logged yet, see #19), `InviteTapped` per daily player |
| 16, 17 | About 100 daily players, a revenue baseline |

## What I could not verify

- Badge discovery value and whether Creator Hub shows per-badge award counts (docs not fetched).
- Roblox's rules on audio asset access for the sound items.
- Whether Roblox surfaces a small game's events to non-followers.
- Any benchmark for a "good" retention figure in this genre. None was found; use the Creator Hub benchmark scorecards at 100+ daily players.
- Real phone frame rate, haptics and 8-player load: no hardware or players available.
- Whether the game was published after 26 Nov. The roadmap said not; check the board.
