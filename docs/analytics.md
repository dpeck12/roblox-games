# Analytics

Written for: whoever reads the Creator Hub dashboards for Topple Crew, or adds an event.

All events are sent from [Analytics.luau](../games/topple-crew/src/server/Analytics.luau) (server only). Round.luau calls it at three points. Every call is wrapped in `pcall`, so analytics can never break a round.

Roblox already reports joins, session length, DAU, retention, revenue, crashes and FPS on its own dashboards, so none of those are logged here.

## Events

| Type | Name | Fires when | Fields |
|---|---|---|---|
| Onboarding funnel | step 1 `Player Joined` | Player joins (or is already in the server when it starts) | |
| Onboarding funnel | step 2 `First Charge Planted` | First time their click adds a charge | |
| Onboarding funnel | step 3 `First Round Scored` | A round scores and they planted in it | |
| Onboarding funnel | step 4 `Planted In Two Rounds` | They have planted in 2 scored rounds | |
| Custom | `RoundScored` | Each round, once per player in the server | value = stars (0 to 3); CustomField01 = site (Classic, Tall, Wide, Far, Protected, Skyline); CustomField02 = `Planted` or `Watched`; CustomField03 = `CafeSafe` or `CafeHit` |
| Custom | `ContractCompleted` | A player finishes today's daily contract ([daily-contract.md](daily-contract.md)) | value = streak in days; CustomField01 = site |
| Custom | `InviteTapped` | A player opens the friend-invite prompt (at most once per player per 5 s) | value = 1 |
| Custom | `CollapseTimed` | Once per round (attached to the first player in the server) when the collapse has settled or hit the cap | value = seconds (to a tenth); CustomField01 = site; CustomField02 = `Under5`, `5to8`, `8to10` or `Cap` (ran to the 10 s cap and was frozen where it stood) |
| Custom | `RoundShape` | Once per round when planning ends (attached to the first player in the server) | value = players in the server; CustomField01 = site; CustomField02 = round bucket (`1`, `2`, `3`, `4to6`, `7plus`; the server's round count); CustomField03 = how planning ended: `Everyone` (all planted, grace over), `Timer` (ran out) or `Pressed` (a player pressed DETONATE first) |
| Custom | `FirstPlant` | The first time a player adds a charge in a round | value = seconds since planning started (to a tenth); CustomField01 = site; CustomField02 = round bucket |

Steps are player actions, not engine moments, so a drop between them means something. Steps are kept per server session; Roblox counts each player once per step.

Not logged on purpose: **charge type** (there is one charge type; add it as a field when a second exists, issue #38), and per-player round index (the server's round count is used; a late joiner's first round shows as a higher bucket, so read `1` as "the server's first round").

Limits used: 1 funnel of the 10 allowed, 6 custom event names of 100, 0 currencies (the game has no economy yet).

## What to look at first

1. **Onboarding funnel, step 1 to 2.** If many joiners never plant, the first 15 seconds do not explain the game. Fix with the tutorial prompt, not the tower.
2. **Step 2 to 3.** Players who plant but are gone before the result: rounds too slow, or the countdown loses them.
3. **`RoundScored` by site (CustomField01), average stars.** A site far below the others is too hard; one at 3.0 is too easy. This is the data for tuning the six sites.
4. **`Watched` share (CustomField02).** High means many players idle while others plant; consider making planting more rewarding for everyone.

Events appear under Creator Hub, Analytics, Custom and Funnel, "View Events", within about a minute of a **published** session. Charts fill in after about 24 hours. Studio runs log to the Output window (`LogCustomEvent event fired.`) but do not reach the dashboards.

5. **Time to first plant (`FirstPlant` value), by round bucket.** Round `1` is the new-player number. A median over about 20 seconds says the first screen does not say what to do (see issue #39).
6. **How planning ends (`RoundShape` CustomField03).** Mostly `Pressed` with 2 or more players means one person ends planning for everyone; mostly `Timer` means players wait. Players per server (the value) says how often a round is solo.

## Checked

Play test in Studio (1 Dec 2026, one player, issues #37 and #38): events fired in the order funnel step 2, `FirstPlant`, `RoundShape`, `RoundScored`, funnel step 3, `CollapseTimed`. The Output window does not name the events, so the order is the check. Dashboards not seen (needs a published session).

Play test in Studio (26 Nov 2026, one player): joined, planted, detonated, scored. Output showed `LogOnboardingFunnelStepEvent` three times (steps 1, 2, 3) and `LogCustomEvent` once, with no `Analytics ... failed` warnings. Not checked: the dashboards themselves (needs a publish), and two-player behaviour (`Watched` rows).

## Add an event

Add it to `Analytics.luau`, not at the call site. Log on success, not on intent. Prefer a custom field over a new event name. Update the table above.

**Why a separate event for collapse time (#36).** Roblox gives custom events only three fields (`CustomField01` to `03`) and `RoundScored` uses all three, so the duration cannot ride on it. It also belongs to the round, not a player, so it is logged once per round. Read it as: the share of rounds in each bucket per site. `Cap` should be rare; if more than a few percent of a site's rounds hit it, look at that site's chunks (see [performance.md](performance.md)).

