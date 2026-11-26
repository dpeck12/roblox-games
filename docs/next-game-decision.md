# Choosing the next game: decision plan

Written for: Dan, and whoever picks up issue #12 once Topple Crew has data. Prepared 26 Nov 2026, the day Topple Crew went live.

## Status: not decided, and it should not be yet

[game-types-universe.md](game-types-universe.md) and issue #12 both say to wait for a few weeks of real Topple Crew data before choosing. That still holds: the game is hours old, no player has used it, and the analytics in [analytics.md](analytics.md) only report from a published session. Anything chosen today would be a guess. This page does the preparation that does not need data, so the decision, when it comes, is made against rules written in advance rather than argued after the numbers arrive.

**Dan's lean (26 Nov 2026): extend Topple Crew first**, which matches the plan's provisional lean below; the data still decides what comes after.

**Provisional lean, low confidence:** extend Topple Crew first (new sites, a mode, a season) and treat a physics party game as the likely second game if the data shows players coming with friends. Everything below is how to confirm or overturn that.

## What changed since the shortlist was written

The Part 4 scores in the universe doc are first-pass judgement. Three things from the last few days change how to read them.

1. **Roblox's own ranking signals favour co-op and returning players.** Per [growth-research.md](growth-research.md): play-through rate, first-play bounce, play days across days 1, 2-7 and 8-28, and intentional co-play (friends, invites, private servers). Ideas scored 5 on "with others" and 4 on "come back" are not guessing about taste; they match what the algorithm rewards. Ideas that depend on solo grinding are scored on the wrong axis for Roblox.
2. **The empty-server problem.** A game that needs 4 or more players to be fun (party mini-games, 1 vs all) is unplayable on a launch day with a handful of players, and a game nobody can play gets no retention and so no recommendations. Topple Crew works with one player: a solo round finishes (the first charge starts the 5 s timer). This is reasoning, not measured data, but it is the strongest argument for "extension first" and against "party or 1 vs all first" unless the data shows servers fill. It also means any next game should have a **solo-viable mode or bots** to survive low concurrency. The shortlist did not score this.
3. **Much of a game kit now exists, so game two costs less than game one did.** Built this week inside Topple Crew: design tokens and a UI audit, a device matrix, the analytics module and its funnel pattern, the daily contract and streak, saved progress through ProfileStore, the test harness under Lune in CI, portrait framing. The catch: these sit in `games/topple-crew/src/shared` and `src/server`, not in a shared package, so game two cannot use them yet. Extracting them is the cheapest useful work available before any decision (issue created, see end).

## What to read from Topple Crew, and when

Do not read it before there is enough to read. Roblox's dashboard benchmark scorecards need about 100 daily players; below that, numbers are noise. Rule of thumb for the first look: **at least 14 days after launch and at least 7 days with 100 or more daily players, whichever is later.** If that is not reached in 4 weeks, the finding is "discovery is the problem, not the game": go to [growth-research.md](growth-research.md) items 1 to 5 (thumbnail, first minute, co-play, return hooks, title) before building anything new.

| Question | Where to look | Why it matters for the choice |
|---|---|---|
| Do people stay for the first minute? | Onboarding funnel, step 1 to 2 and 2 to 3 (analytics); Home Recommendations dashboard (first-play bounce) | Weak here means the core is unclear or unfun. A new game built on the same core inherits it |
| Do they play more than one round? | Funnel step 4; `RoundScored` events per player | Weak means rounds are not compelling alone |
| Do they come back? | Retention D1 and D7 against the dashboard benchmark; play days across D1, D2-7, D8-28 | The ranking signal that matters most |
| Does the daily contract work? | `ContractCompleted` per day against daily players; spread of streak values | A spike at streak 1 and nothing at 2 means a hook that does not hold. See [daily-contract.md](daily-contract.md) |
| Do they bring friends? | `InviteTapped` per daily player; share of `Watched` in `RoundScored`; average players per server | The deciding evidence for party and 1 vs all games |
| Which sites work? | `RoundScored` stars by site | Tells the extension where difficulty is wrong, and what a seasonal rotation can reuse |
| Is the audience big enough to test a second game on? | Daily players; impressions and play-through rate | A cross-promotion path needs an audience to cross-promote to |

## Decision rules

Fix these before looking at the numbers. Thresholds use the dashboard's own benchmark comparison, because no public "good" retention figure for this genre was found.

| If Topple Crew shows | Then | Because |
|---|---|---|
| Retention at or above benchmark, players chain several rounds, servers often have 2 or more players | Build the **physics party mini-game** as game two, reusing the kit; keep extending Topple Crew lightly (a site a week) | The audience exists, they play with others, and a party game is the largest step along the same axis |
| Retention at or above benchmark, but mostly one player per server | **Extend Topple Crew** (modes, seasons, solo-friendly goals) before any game needing 4 or more players | Co-play is not happening yet; a party game would launch into empty servers |
| Retention below benchmark with a weak first minute | **Fix the first minute and the return hooks** (tutorial, contract, thumbnail), then re-measure. Do not start a new game | A second game with the same weaknesses repeats them |
| Retention below benchmark but a strong first minute and plenty of rounds | The loop is fun but has no reason to return: prototype **what brings people back** (progression, collection, events) in Topple Crew; a game with a stronger return loop (fishing-plus-X, collect-and-grow) becomes interesting | The problem is the shape of the loop, which is what a different genre changes |
| Too few players to read anything after 4 weeks | Spend on discovery first; no second game | Nothing to learn from yet |

Whatever the outcome, apply the filter from the universe doc (Part 4, seven questions) to the finalist, and the go or no-go rule: a first playable in 2 to 3 weeks, tested with 4 to 6 friends.

## The shortlist, re-read with this week's findings

Scores for the four questions stay as in the universe doc. This adds two columns it lacked and a provisional rank. "Works solo" is whether a round is fun with one player; "kit reuse" is how much of the new kit applies.

| Idea | Works solo | Kit reuse | Fits what Roblox ranks | Provisional rank | What would move it |
|---|---|---|---|---|---|
| Topple Crew follow-ups | Yes | Full | Co-play and return days, if hooks work | 1 | Weak core retention drops it (see rules) |
| Physics party mini-games | No (needs 4+) unless bots | High (physics, UI, analytics, saving) | Strong on co-play and clips | 2 | Servers regularly have 4+ players, or a solo or bot mode is designed |
| Asymmetric 1 vs all with physics | No (needs a team and a hunter) | Medium | Strong on co-play | 3 | Same as party, and balance risk is higher |
| Steal-and-defend with physics | Partly (raid an AI base) | Medium | Hot loop, fast copying | 4 | A concrete twist that copies cannot match in weeks |
| Physics sports | No | Medium | Thin supply, one top-50 title already | 5 | Evidence supply stays thin |
| Fishing-plus-X hybrid | Yes | Low (new art and loop) | Deep retention if the loop lands | 6, rises if the loop-has-no-return rule fires | Core retention weak but first minute strong |
| Others (stunt driving, co-op escape, small tower defence, co-op obby) | Mixed | Low to medium | Mixed | Not ranked | Revisit only if the finalists fail the filter |

The ranking is reasoning from the framework and the findings above. It is not new evidence about the games themselves.

## What I did not do, and why

- **I did not play any top games.** The issue asks for 3 to 4 per shortlisted type with notes on loop, return reason, first purchase prompt and annoyances. That is hands-on taste work and I cannot play Roblox games, so doing it from web summaries would be second-hand. It is tracked as a `needs-human` issue and is best done just before the decision, so it reflects what is on the charts then.
- **I did not add the "Topple Crew's own numbers" section to the universe doc.** There are none. Add it from the table above once there are.
- **I did not create a per-game doc under `docs/games/`.** That follows a decision.

## Next steps that do not wait for data

1. Extract the shared kit (design tokens, UI audit, device matrix, analytics helpers, test harness, portrait framing) into `packages/` so a second game starts from it. Tracked as an issue.
2. Publish, then let the analytics run. Read it at the point in "What to read" above.
3. Play-research the finalists in the weeks before the decision (`needs-human` issue).
4. Revisit this page on **10 Dec 2026**, or when the 100-daily-players-for-7-days condition is met, whichever is later, and apply the decision rules.
