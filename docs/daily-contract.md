# Daily contract and friend invites

Written for: whoever changes the retention or co-play features in Topple Crew, or reads their numbers. Built for issues #27 (a reason to come back on days 2 to 28) and #26 (co-play), from the findings in [growth-research.md](growth-research.md).

## Why these two

Roblox ranks games partly on **play days per user** across day 1, days 2 to 7 and days 8 to 28, and on **intentional co-play** (joining friends, invites, private servers). The game is co-op by design, so the cheapest wins are a reason to return daily and an easy way to bring a friend. Neither adds an economy or new art.

## The daily contract

- Each **UTC day** one site is "today's site". Everyone, on every server, gets the same one: `day number % 10 + 1` (ten sites since 3 Dec 2026, six before), where the day number is days since 1 Jan 1970.
- The **first round of every server is today's site**, then the usual rotation continues, so a player always meets it quickly.
- A player **completes the contract** by planting in a round on today's site that ends with **2 or more stars** (`Config.CONTRACT_STARS`). Watching someone else's drop does not count.
- Completing it on consecutive days builds a **streak**. Missing a whole day ends it. The streak shows as soon as it is alive (done today or yesterday), so a player who last finished yesterday sees "1-day streak" and can extend it.
- Doing it twice in a day counts once.
- Progress is saved per player (streak, last day done, best stars per site, rounds played) through `PlayerData`. If loading fails (a DataStore outage, or Studio without API access) the player plays with defaults and nothing is saved, so an outage cannot overwrite real progress with a blank save.

### Daily modifier (#48, 3 Dec 2026)

On today's site the round carries a **modifier**, picked from the UTC day (`shared/Modifier.luau`, `day % 3`), so the daily is a twist and not only the same site:

| Day type | Charges | Target zone | HUD line |
|---|---|---|---|
| Plain (every third day) | as tuned (3) | as built | `Daily: 2 stars on Skyline` |
| **Light Touch** | one fewer (2) | radius x 1.3 | `Light Touch: 2 stars on Skyline` |
| **Tight Zone** | one more (4) | radius x 0.8 | `Tight Zone: 2 stars on Skyline` |

- Each is a trade, so it is never only harder. The charge dots and the target ring change size on screen, which says what it means; the contract still needs 2 stars.
- It applies only to rounds on today's site, only on sites where it is allowed (`Site.allows`, below), and shows as the contract line's label (attribute `Modifier` on ReplicatedStorage, empty on other rounds).
- The charge count lives on the site (`site.chargesMax`), so the spare-charge star follows it (`Demolition.score` and `toggleCharge`).
- **Where each is allowed** comes from replays of all ten sites with the guide's plan using every charge (3 rounds a site, one player, Studio, [performance.md](performance.md)): Light Touch on Classic, Chimney, Water Tower, Twin Spires, Corner and Skyline (all rounds 2 stars); Tight Zone on Classic, Wide, Skyline and Water Tower. On other sites the day is plain. The bot is not a good player and samples are small, so read "allowed" as "reachable with a plain plan", not as a guarantee.
- **Replay seam:** setting the attribute `ForceModifier` (a modifier key) on ReplicatedStorage in Edit mode applies it to every site's round (clear it afterwards).

### What the player sees

| Where | Text |
|---|---|
| Under the status chip while planning | `Daily: 2 stars on Skyline`, with ` · 3-day streak` when they have one; `Daily contract done · 3-day streak` once finished |
| Bottom line of the results card | `Daily: 2 stars on Skyline`; `Daily done · 3-day streak`; `Next site in a moment` if there is no daily site |
| After finishing | The streak arrives a moment after the results, so the footer updates in place without replaying the stars |

### Where it lives

| File | Job |
|---|---|
| `server/Progress.luau` | Pure rules: day number, featured site, streak, best stars. No services |
| `server/Contract.luau` | Applies the rules to real players: saved data, who gets credit, publishes `DailyStreak` and `DailyDone` as Player attributes. Takes players, analytics and store as arguments so tests pass fakes |
| `shared/Modifier.luau` | Pure data and rules for the daily modifiers (`Modifier_Test`) |
| `server/Round.luau` | Picks the modifier for today's site, starts round one on today's site; calls the contract at the start and end of every round; sets `DailySite` on ReplicatedStorage |
| `client/init.client.luau`, `client/Ui.luau` | The contract line and the results footer |

`Contract.openStore` is the one place that knows how progress is saved. When saving moves to another package (#17) only that function changes.

## Friend invites

- After a result, the results card shows an **Invite friends** button when Roblox says the player can send invites (`SocialService:CanSendGameInviteAsync`). Tapping it opens Roblox's own invite prompt (`PromptGameInvite`). It is hidden otherwise (in Studio it usually is).
- The client also tells the server with the `Invite` remote, which logs an `InviteTapped` custom event, at most once per player per 5 seconds, because a client can send the remote as often as it likes.
- **Private servers** are a Creator Hub setting and cannot be turned on from code here. This is the remaining part of #26 and needs you: Creator Hub, the game's settings, Access, Private Servers.

## Analytics

| Event | Fires when | Fields |
|---|---|---|
| Custom `ContractCompleted` | A player finishes today's contract | value = streak in days; CustomField01 = site |
| Custom `InviteTapped` | A player opens the invite prompt | value = 1 |

That brings the game to 3 custom event names of the 100 allowed. See [analytics.md](analytics.md).

**How to judge it after publishing:** compare the share of players with `RoundScored` on 2 or more days (Roblox's retention view) before and after; `ContractCompleted` count per day against daily players, and the spread of streak values (a spike at 1 and nothing at 2 means people finish once and leave); `InviteTapped` per daily player, then whether the onboarding funnel's joins rise. Give it a week or two; there is no number to aim for yet (see the research doc).

## Checked

- 27 new unit tests (`Progress_Test` 13, `Contract_Test` 10, 3 in `Analytics_Test`, 1 in `Config_Test`), 78 in all, pass under Lune. Four deliberate breaks (a streak that survives a 4-day gap, watchers getting credit, no invite cooldown, the same site every day) each failed a test.
- The device matrix with two new states (the longest contract line, and the results card with the invite button): 63 checks on 9 devices, 0 failing.
- Play test in Studio: the first round was today's site (Skyline), the contract line showed, a qualifying result through the real `Contract` with the real player extended a 1-day streak to 2 and fired the real analytics event, and the HUD read "Daily contract done · 2-day streak". Three rapid invite remote fires logged one event.
- A bug the test run caught late: the server looks remotes up by key but they are created under their value, so `Invite = "InviteTapped"` gave nil and stopped the round loop. A new `Config_Test` case requires every remote's key to equal its name.

## Not checked

- Saving across sessions against a real DataStore (Studio has none): the same `PlayerData` and ProfileStore were checked saving and reloading in a Studio mock (see [testing.md](testing.md)), but the Topple Crew progress data itself has not been saved and reloaded on a published server.
- The invite prompt itself, and the button appearing, on a real device.
- A real 2-star finish on today's site by play (it scored 0 on Skyline in the performance audit); the path was driven through the real code instead.
- Whether the contract changes behaviour: needs players and a week or two of data.
