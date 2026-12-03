# North star (Roblox)

Set 2026-12-01. Review monthly. ROADMAP.md says what is happening; this page says why and what counts as progress.

## Purpose

Learn Roblox properly and make one game really good: Topple Crew. A second game waits until Topple Crew has been improved a lot (decision by Dan, 2026-12-01; this replaces the earlier "wait for retention data, then choose" plan in docs/next-game-decision.md, which still holds for the data rules).

## Decision (2026-12-01)

- Improve Topple Crew first. No second game until the goals below are met.
- Build a learning library in `docs/learn/` so decisions rest on checked facts, as `browser-games/docs` does.
- Publish the current build first (#35). Without it there is no player data and the 26 Nov work does nothing.

## Goals

| ID | Goal | Done when |
|---|---|---|
| R1 | **Be live and measured.** Current build published, analytics flowing | Place and config published; funnel and D1 readable in Creator Hub |
| R2 | **Know the platform.** Learning library written and linked from this repo | `docs/learn/` index complete; each doc has sources and a checked date |
| R3 | **Make Topple Crew much better**, ranked by evidence, one change at a time | Top items from `docs/learn/22-topple-crew-improvement-options.md` shipped, each with a before and after number or a stated reason it cannot be measured yet |
| R4 | **Keep quality gates green.** Tests, device matrix, perf budgets, and the [quality framework](game-quality-framework.md) gates | 0 failing on every change; Stage 1 gates all Yes before a publish |

## Metrics (all from Creator Hub, read after publishing)

| Metric | Baseline |
|---|---|
| Daily players | none yet (unpublished build) |
| First-round completion (funnel) | none |
| Day-1 and day-7 return | none |
| Average session length | none |
| Rounds per session | none |

## Operating rules

1. One change at a time, so a before and after number means something.
2. Claude verifies with the simulator, matrix, tests and analytics; people are only asked for logins, account actions and real-device checks ([docs/learn/07-what-claude-can-test.md](learn/07-what-claude-can-test.md)).
3. Every board item links to R1 to R4. No link, no ticket.
4. Not goals: Robux, follower counts, number of games.
