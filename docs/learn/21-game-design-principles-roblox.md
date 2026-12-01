# Game design principles for Roblox, and what backs them

Written 2026-12-01 for Dan. Each principle says where it comes from. **Roblox docs** means a create.roblox.com page I read on 1 Dec 2026; those pages carry no update date. **Data** means a figure from a named report. **Opinion** means widely held but I found no source for it, so treat it as a bet.

Roblox's own pages give almost no numbers. Where a number exists, it is quoted. Where one is missing, that is said.

## 1. The first minute decides a lot

- **Roblox ranks on it.** First-play bounce (leaving within 60 s, and within 61 to 180 s) is in the top tier of Home ranking signals. Source: [Discovery](https://create.roblox.com/docs/production/promotion/discovery), summarised in [growth-research.md](../growth-research.md).
- **Roblox's advice:** get players to the fun within about 5 minutes, keep tutorials brief, and measure each step. Source: Roblox docs, [Retention](https://create.roblox.com/docs/production/analytics/retention) and [Engagement](https://create.roblox.com/docs/production/analytics/engagement). The [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding) page itself gives no time target.
- **Data on session length and day-1 return.** GameAnalytics' 2025 Roblox report (median, game level, data Jan 2023 to Jul 2025; page last updated 24 Aug 2026):

| Average session | D1 | D7 | D30 |
|---|---|---|---|
| 0 to 3 min | 4.31% | 0.41% | 0.13% |
| 4 to 6 min | 6.20% | 0.88% | 0.28% |
| 7 to 12 min | 7.91% | 0.90% | 0.24% |
| 13 to 18 min | 10.24% | 1.20% | 0.34% |
| 19 to 24 min | 11.46% | 1.61% | 0.46% |
| 25+ min | 10.76% | 1.82% | 0.50% |

Source: [GameAnalytics 2025 Roblox report](https://www.gameanalytics.com/cn/reports/2025-roblox-report). The platform median session in 2025 was 6.62 min. These are medians across games, not targets, and long sessions and good retention move together without either proving the other.

- **For Topple Crew:** a round is 40 to 60 s, so a 13 minute session means 10 or more rounds back to back. The "one more round" principle below matters more than any single round.

## 2. Remove friction between joining and playing

- **Roblox's own example.** A Roblox staff post (12 Jul 2024) shows an onboarding funnel where only 29.52% of players reached step 2, a 70.48% drop at one step, and under 3% reached the last. The fix was an icon showing where to act. No before-and-after numbers were given. Source: [DevForum, Improving Onboarding through Funnel Events](https://devforum.roblox.com/t/improving-onboarding-through-funnel-events/3064458).
- **Roblox's advice:** start funnels with onboarding, use steps that match player actions. Source: [Roblox docs, funnel events](https://create.roblox.com/docs/production/analytics/funnel-events).
- **Opinion:** every menu, loading step or wait before the first action costs players. Topple Crew spawns players on the site, which is good. A solo player waits for the first charge to start the 5 s timer, which is also fine.
- **Topple Crew has the funnel** (join, first charge, first round scored, planted in two rounds). It has not been read yet because the game has no published data.

## 3. Teach with the game, not with text

- **Roblox docs, [Onboarding techniques](https://create.roblox.com/docs/production/game-design/onboarding-techniques):** three techniques: visual elements (arrows, glows, signs), contextual "just in time" tutorials, and timed hints for players who seem stuck.
- **Roblox docs, [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding):** teach controls and the core loop (what to do and why), then end onboarding with a deliberate "moment of joy" such as a reward, animation or effect. Use Experiments to A/B test tutorial steps.
- **Opinion:** many Roblox players are young and on phones, so the best tutorial is one that needs no reading: a pulsing target and one highlighted block.

## 4. Progression: small early wins, a visible path, then fresh content

- **Roblox docs (Retention):** day 1 is about the core loop, first-time experience and performance. Day 7 is about progression: clear short and long goals, content variety, balanced difficulty, and tracking how many users reach each level. Day 30 is about "the ending system": small updates to existing mechanics every 2 to 4 weeks and larger feature updates every 2 to 3 months, plus social mechanics. There are no numeric targets.
- **Roblox docs (Onboarding):** XP levelling with low thresholds for early levels so progress shows at once; starter items or currency to try systems early; goals in visible places. Configs can tune thresholds live. Topple Crew already has ConfigService wired ([tuning.md](../tuning.md)).
- **Evidence from the teardown** ([20-genre-teardown.md](20-genre-teardown.md)): the long-lived hits have a collection or roster (202 blocks, 40 toons, 171 toys, classes) and dated events. That is observation of eight games, not proof of cause.
- **Careful:** playtime counts for ranking only up to 60 minutes per user per game per day ([growth-research.md](../growth-research.md)). Stacking return days matters more than one very long session.

## 5. Social and co-op loops

- **Roblox ranks on it.** "Intentional co-play days per user" (joining friends, invites, private servers) is in the second tier of ranking signals. Source: [Discovery](https://create.roblox.com/docs/production/promotion/discovery). The Dec 2025 weighting claim in [game-types-universe.md](../game-types-universe.md) is second hand.
- **Roblox docs (Engagement):** "remove unnecessary barriers to socializing and group play."
- **Roblox docs (Onboarding):** if the game leans on social play, test matchmaking parameters during onboarding with Experiments.
- **Roblox docs (Events):** events can be scheduled with a start time; opted-in players are notified, and event pages are shareable. Players who join through an event carry an event ID in their join data, so the game can treat them differently. At most 10 ongoing or upcoming events at once; update announcements are limited to one every 3 days. Source: [Experience events](https://create.roblox.com/docs/production/promotion/experience-events).
- **Evidence from the teardown:** Dandy's World keeps co-op optional (two-person machines that one player can finish alone). A solo player is never stuck.
- **Opinion:** co-op should make each person's action visible to the others. In Topple Crew every charge is shown to all players, but nothing says who planted what.

## 6. Juice and feel

- **Roblox docs (Onboarding):** "moment of joy" at the end of onboarding. That is the only feel-related guidance on the Roblox pages I read.
- **Roblox docs (performance):** juice has a cost. Keep draw calls under about 1,000 and triangles under about 1,000,000 on a baseline device (the docs' example figure), avoid partial transparency (overdraw), and check one chosen low-end device throughout. Source: [Performance, design](https://create.roblox.com/docs/performance-optimization/design). Topple Crew measured 9,425 triangles and 9 draw calls ([performance.md](../performance.md)), so it has a very large budget left.
- **Opinion (widely taught, no source fetched):** "juice" means many small cues for each action: sound, particles, screen shake, pop animations, stars one at a time. Sound is the cheapest large gain. Check: **Topple Crew has no audio in the code** (searched `client`, `server` and `shared` for "sound" and "audio", 1 Dec 2026: no hits).
- **Opinion:** a physics game's payoff is the collapse. Anything that makes the collapse louder, clearer and easier to watch (camera, dust, impact sound) earns more than UI polish.

## 7. Difficulty: fair, readable, tunable

- **Roblox docs (Retention):** balance difficulty so users neither run out of content nor get frustrated.
- **In this repo:** physics is not repeatable (the same plan scored 48 to 56%, see [topple-crew.md](../games/topple-crew.md)), so the star bar has to leave margin. `targetShareForStar` is the live dial ([tuning.md](../tuning.md)).
- **Opinion:** physics games feel unfair when the player cannot see why they failed. Showing the blast radius before planting and a one-line reason after the result costs little.

## 8. "One more round"

- **Evidence is indirect.** Roblox's ranking counts qualified sessions and play days; GameAnalytics shows longer sessions go with better return rates (table above). No source I found studies "one more round" on Roblox itself.
- **Opinion:** the loop works when the result screen already shows the next thing ("Next site in a moment"), the next round starts on its own, and a near miss feels fixable ("you needed 40%, you got 36%"). Topple Crew's results card does the first two.
- **Also from Roblox docs (Retention):** short, mid and long-term goals visible at once.

## 9. Performance and stability are retention features

- **Roblox docs (Retention, Engagement):** test across devices, watch crash rate and frame rate after each update, check onboarding changes first if new-user retention drops.
- **Roblox docs ([Network ownership](https://create.roblox.com/docs/physics/network-ownership)):** the server owns anchored parts and by default unanchored ones; clients can be given ownership of unanchored parts, which saves server work but cannot be verified. Setting ownership to the server with `SetNetworkOwner(nil)` "can cause jittery physics for clients", so the docs say to use it sparingly. Topple Crew sets it on all debris on purpose (fairness, same collapse for everyone), so its cost must be measured at 8 players, which has not been done.
- **Roblox docs (performance design):** at 60 fps a frame is 16.67 ms; split long work across frames.

## 10. Monetise content and cosmetics, not the right to win

- **Roblox docs ([Monetization](https://create.roblox.com/docs/production/monetization)):** passes (one-time), developer products (repeatable), subscriptions, private servers, immersive ads, paid access, catalogue items. No revenue shares are stated on that page.
- **Teardown observation:** the games above sell packs and cosmetics (Dandy's World: cosmetic-only), convenience (Fling), or boosts (2x Gold, 2x Embers). Several sell dozens of developer products. That is what is common; it is not evidence that it is the best choice for a co-op puzzle.
- **From Naavik on Blox Fruits (23 Jan 2024):** permanent paid items and temporary boosts that do not change the end-game, in a game that was free to play. No revenue figures were given. Source: [Naavik](https://naavik.co/digest/blox-fruits-lessons/).
- **Opinion (and Dan's rule):** an item that helps the whole crew for a round is acceptable; one that decides stars is not. Keep monetisation until retention is known.

## 11. Measure, then change one thing

- **Roblox docs (funnel events):** after changing funnel steps, set the date range after the change or the dashboard mixes old and new data. Events can only be sent from the server in a published game.
- **Roblox benchmarks need about 100 daily players** ([growth-research.md](../growth-research.md)); below that, numbers are noise.
- **Opinion:** change one dial per week so a movement can be traced.

## Summary: what to take from this

| Principle | Strength of evidence | Topple Crew today |
|---|---|---|
| First minute and bounce | Roblox ranking signal, Roblox docs | Funnel built; not read |
| Remove friction | Roblox example, one funnel | Good (spawns on site) |
| Teach by doing | Roblox docs | No tutorial, hint or pulse found in the code (searched 1 Dec 2026); the design doc's pre-planted first charge and pulsing DETONATE are not built |
| Progression and updates | Roblox docs, teardown | Streak and best stars only |
| Co-op | Roblox ranking signal | Invite after results; no in-round co-op cues |
| Juice | Opinion plus performance docs | Particles and shake; no sound |
| Difficulty | Roblox docs | Live dial exists |
| One more round | Opinion | Auto next site |
| Performance | Roblox docs | Good on paper; 8-player and phone unmeasured |
| Monetisation | Observation | None yet |
