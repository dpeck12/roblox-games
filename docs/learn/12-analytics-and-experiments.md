# Analytics and experiments

What the Creator Hub measures, what "good" looks like (very little is published), how to A/B test Topple Crew's tuning values, and how much data is enough. Written 2026-12-01. Builds on [../analytics.md](../analytics.md) (what Topple Crew logs) and [../tuning.md](../tuning.md) (the seven live keys).

## What the dashboard gives you

| Tool | What it does | Limits (Roblox pages) |
|---|---|---|
| Analytics Home | Watchlist: DAU, new users, session time, D1 retention, daily revenue | Up to 9 games |
| Overview and Explore | Retention, engagement, monetization, acquisition, performance; Insights flags big moves in DAU, new users, revenue | Full KPIs need more than 10 DAU and 10 play hours for 7 days in a row |
| Funnels | Step-by-step drop-off. One-time (`LogOnboardingFunnelStepEvent`) or recurring (`LogFunnelStepEvent`) | 10 funnels; a saved step expires after 180 days idle; server only, published games only |
| Custom events | `LogCustomEvent(player, name, value?)` | Up to 100 event names; names have a tighter cardinality limit than fields, so prefer fields; charts lag up to 24 hours |
| Economy events | `LogEconomyEvent` with Source or Sink, currency, amount, balance, transaction type, SKU | Up to 5 currencies; filters on up to 3 custom fields |
| Benchmarks | Your game against peers | See below |

Funnel notes that matter: filters apply only to step 1; funnels group by the date the player entered; if you log step 3 without 1 and 2, they count as done; only the first instance of a step counts; validate step numbers on the server. The funnel rate limit is on the "Event types" page, which was not read.

Topple Crew uses 1 funnel, 4 custom event names, 0 currencies. There is no economy yet, so economy events stay unused until [11](11-monetization-and-economy.md) is acted on.

## What "good" looks like

**Roblox publishes no target numbers.** The retention page gives definitions, no thresholds. The Analytics page says to aim "comparable to or above" similar games. Only these exist:

- **Benchmark scorecard** compares your game with a peer group, shown as the 50th to 90th percentile range. Example on the dashboard page: Day 1 retention 12.11% to 18.73% means half of similar games are at or below 12.11% and 10% are at or above 18.73%. That example is an illustration, not a general target.
- **Peer groups:** similar-player games, then genre, then all experiences. Benchmark games need at least 100 DAU. Your game can move between sets.
- **Overall success tiers** (Top 200, 500, 1,000 by 30-day playtime) exclude games under 30 days old.
- Benchmarks do **not** affect discovery.
- Roblox's retention page suggests reaching the fun "ideally in 5 minutes or less", small updates every 2 to 4 weeks, bigger ones every 2 to 3 months.
- One secondary source (GameAnalytics, see [../growth-research.md](../growth-research.md)) says short-session games see day-1 retention under 10%. Read only as a search summary; treat as a loose pointer.

So: for Topple Crew, use the in-dashboard benchmark once DAU reaches 100. Before that, compare the game with itself week on week.

## Reading D1 and D7 with small numbers

Definitions: D1 is the share of a cohort (grouped by first play date) back the next day; D7 back on the 8th day. Daily cohorts show 10 days, weekly 10 weeks. Recent cohorts are incomplete (a 20 June cohort shows D7 on 27 June, D30 on 20 July). A drop across all retention charts after a big influx of new users is "typical and temporary".

Roblox gives no minimum cohort size. These are my own normal-approximation figures for a true rate of 10%, 95% interval, so only roughly right:

| Cohort size | D1 reading of 10% really means | Meaning |
|---|---|---|
| 50 | about 2% to 18% | Noise |
| 100 | about 4% to 16% | Noise |
| 400 | about 7% to 13% | Fine for "is it near 10 or near 20" |
| 1,000 | about 8% to 12% | Good |

Practical rules:

1. **Pool cohorts.** Add a week of daily cohorts before reading D1. Do not react to one day.
2. **Split by source** only when each slice has several hundred players. Ad traffic and organic players behave differently; Roblox ranks only organic.
3. **A tiny game can still read funnel steps.** "20 of 40 joiners never planted" is a big gap, visible with a few dozen players. Fine differences are not.
4. **D7 needs a full week of waiting** and a larger cohort, because the 7th-day count is small.
5. The daily-contract question (does streak 2 happen at all?) needs only counts, not rates. See [../daily-contract.md](../daily-contract.md).
6. Compare like with like: not a weekend cohort against a weekday one (Saturday is the weekly peak per the Discovery page).

## Running an A/B test

Experiments build on ConfigService. Roblox's steps (Experiments page):

1. Create a config key (Creator Hub, Configs). Topple Crew's seven keys are staged as a draft but not published (store-listing.md).
2. Experiments, Create experiment, type In-experience.
3. Choose a metric set (Default, Rewarded Video, or Custom) and a goal metric. Custom metrics: up to 3, built from custom, economy or funnel events (for example funnel completion).
4. Duration **14 to 60 days**. Set the rollout percent, and variants: up to 2 variants plus control. Roblox suggests a simple 50/50.
5. Optional targeting by player attributes. Schedule. After scheduling you cannot change duration, rollout or variants.

In code, use `ConfigService:GetConfigForPlayerAsync(player)` per player, then `snapshot:GetValue(key)`. The first `GetValue` enrols the player and the assignment is sticky; call it only when the player reaches the relevant moment. `GetConfigAsync()` does **not** apply experiments, and Topple Crew's `Tuning.luau` should be checked for which one it uses (**unverified**: not read for this page).

Rules and traps:

| Rule | Detail |
|---|---|
| One experiment per config key | The key is locked while it runs |
| Do not change analytics code mid-test | Also avoid content changes |
| SRM alert | Enrolment not splitting as expected: stop and restart; do not decide on it |
| Significance | A metric is significant only if its percent-change interval excludes 0%. Do not act otherwise |
| Early harm | First 24 hours: playtime -10%, ARPU -20%, payer conversion -20%. Not checked below 10,000 players in total |
| Sample size | Check the **minimum detectable effect** before launch. Games under 1,000 DAU "may struggle" to get useful data |
| New events | Can take 24 hours to appear as metrics |
| Hypothesis first | Write it down; run the full duration to avoid novelty effects |

**Honest verdict for Topple Crew today:** formal experiments are probably not worth it until DAU is near 1,000. For my own rough sums, telling a 10% rate from a 12% rate needs about 3,900 players per arm, and 10% from 15% about 700 per arm (rule of thumb 16 x p(1-p) / difference squared). Until then: change one tuning key at a time, publish it, watch `RoundScored` by site for a week, and keep a note. Config changes reach players in about 15 seconds to 1 minute, but running servers only see them after `Refresh()` or `UpdateAvailable`; [../tuning.md](../tuning.md) says "up to 5 minutes" and applies between rounds, which is safe and slower than the page states.

## Sources

- https://create.roblox.com/docs/production/analytics
- https://create.roblox.com/docs/production/analytics/analytics-dashboard
- https://create.roblox.com/docs/production/analytics/funnel-events
- https://create.roblox.com/docs/production/analytics/custom-events
- https://create.roblox.com/docs/production/analytics/economy-events
- https://create.roblox.com/docs/production/analytics/retention
- https://create.roblox.com/docs/production/experiments
- https://create.roblox.com/docs/production/configs
- https://create.roblox.com/docs/discovery-faq
- Not opened: the benchmarking page (404) and Event types page; GameAnalytics report seen only as a search summary

Checked: 2026-12-01
