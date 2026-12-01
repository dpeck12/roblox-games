# Monetization and economy

How money works on Roblox, what Roblox keeps, how to cash out, and where the ethical and legal lines are. Written 2026-12-01. Every number has a source in brackets; anything not confirmed is marked **unverified**. Topple Crew has no purchases today (see [../growth-research.md](../growth-research.md)).

## Important correction: Premium payouts are gone

Engagement-based (Premium) payouts were **deprecated on 24 July 2025** and replaced by **Creator Rewards** [EBP page]. Older guides, and some AI answers, still describe Premium payouts. Ignore them.

| Creator Reward | Pays | Conditions |
|---|---|---|
| Daily Engagement | 5 Robux per qualifying user per day per experience | An "Active Spender" (at least $9.99 of qualifying purchases in the past 60 days) plays 10+ minutes, and it is one of their first 3 experiences that day |
| Audience Expansion | 35% share of the first $100 of a user's purchases in their first 60 days (max $35 of purchase value) | New or returning user arrives via your share link, or direct/search as first session of the day; plays 10+ minutes; experience averages 100+ DAU for the next 60 days; creator is ID-verified |

Both are credited as Earned Robux with a **60-day hold**. Bots, alts and teleport tricks forfeit rewards [Creator Rewards page]. Daily Engagement needs no sign-up and **no purchases in your own game**: it pays for Active Spenders' time. That makes it the only revenue Topple Crew can earn today.

## What you can sell

| Product | Notes | Source |
|---|---|---|
| Game pass | One-time Robux purchase. Promoted passes (Buy Robux page) must cost more than 49 and less than 801 Robux and cannot grant paid random items. Cross-game pass sales off since 30 May 2026. Free trials: disabled by default; usable from 2 Dec 2026 on passes that enable them | Passes |
| Developer product | Repeatable (currency, boosts). Price 1 Robux to 1 billion. Must handle `ProcessReceipt` and return `PurchaseGranted`. You track per-user history yourself | Dev products |
| Subscription | Monthly. Robux price 49 or more; local-currency tiers $2.99, $4.99, $7.99, $9.99, $14.99. Up to 50 per game. Robux price can change once per 60 days, 30 days' notice for rises | Subscriptions |
| Private servers | Monthly Robux fee or free. Changing price cancels active subscriptions. Cannot combine with paid access. Roblox Plus members play paid servers free | Private servers |
| Paid access | One-time fee to enter (Robux or local currency) | Monetization overview |
| Immersive ads | Billboards and portals in your world | see Ads |

## Roblox's cut

| Case | Creator keeps | Source and caveat |
|---|---|---|
| Robux sales inside your game | "Generally" 70% | Economics page. Passes and private servers are not named there |
| Robux subscriptions | 70% (Roblox keeps 30%) | Subscriptions page |
| Local-currency subscription | 70% in month 1, 100% after | Subscriptions page |
| Real-money sales (paid access, plugins) | "Up to" 90% | Economics page; the exact rate is **unverified** |
| Pass made by someone else, sold in your game | 10% affiliate; the pass creator gets 60% | Search summary only, **unverified** |

A search summary mentioned a "25% after DevEx" figure from a forum post. I could not confirm it; it is probably the combined effect of the 70% share and the DevEx rate, not a separate fee. The price players pay per Robux was not read, so no sticker-price-to-dollars figure is given here. Check before using any such number in a plan.

## Cashing out: DevEx

| Item | Rule (DevEx page) |
|---|---|
| Minimum | 30,000 Earned Robux |
| Age and paperwork | 13+, verified email, DevEx Portal account, IRS W-9 (US) or W-8 (non-US) |
| Frequency | One completed request per calendar month |
| Standard rate | $0.0038 per Earned Robux: $114 for 30,000 |
| Legacy rate | $0.0035 for Robux earned before 5 Sep 2025 10am PT; those must be cashed out first |
| U.S. 18+ rate | $0.0054: $162 for 30,000. Effective 8 June 2026 for developer products, passes, subscriptions and private servers bought by U.S. players verified 18+ |
| Processing | About 10 business days first time, about 5 after; not weekends or holidays |
| Counts as Earned | Product, pass, subscription and marketplace sales, private servers, paid access, ads, Plus incentives, Creator Rewards |
| Does not count | Bought, gifted, gift-card or transferred Robux; trading and resale; template-game passes with no real visits |

The 18+ rate needs **100% of active playtime on an R15 character** (no R6 spawn or swap at any point) or a qualifying custom character. Topple Crew's avatar setup is **unverified**; check Studio, Avatar, Avatar Settings, R15 Only. DevEx fees and Roblox's share are not stated on the DevEx page.

Rule of thumb from these rates (my arithmetic): at the standard rate, 30,000 Earned Robux is $114. At 5 Robux per Active Spender per day, that is 6,000 qualifying player-days. No income figure for a typical small game is published.

## Ads

- **Sponsored (Ads Manager):** costs you money; see [../growth-research.md](../growth-research.md). Ad-credit price is not in the page text. First card use charges $5 up front.
- **Immersive ads:** you earn. Needs a public game, owner 13+, ID-verified, two-step on, an approved questionnaire, and **2,000 unique visitors per month**. Roblox may still serve nothing. Billboards 8 x 4.5 to 32 x 18 studs; paid on the 25th of the following month. No revenue share is stated. Use `PolicyService` `AreAdsAllowed` to hide units for ineligible users. A billboard in a tidy demolition sandbox is plausible; whether it hurts the "3 things on screen" design is untested.

## Roblox Plus

You earn 250 Robux a month for 3 months (max 750) per new subscriber you prompt, with a 60-day hold. Paid private servers pay up to 100 Robux per subscriber per month if they play 60+ minutes in one of their top five servers. Transfers earn 10% on 10 to 500 Robux. Plus discounts are funded by Roblox, so your take stays the same [Plus page].

## What players pay for in physics and co-op games

No published Roblox data on spend by genre was found. The evidence is design guidance only:

- Roblox groups items as **Enhancement** (gameplay help) and **Expression** (skins, emotes, pets), and durable versus consumable [Monetization foundations].
- Roblox says to give non-paying players a real way to earn, and to rotate shop stock.
- For Topple Crew, **Expression** fits: charge colours, blast effects, hard-hat skins, camera trails, target-ring styles. A "VIP private server" fits the co-op pitch (private servers already free). New demolition sites as a pass is **untested** and risks splitting the crew.
- Do not add any of this before retention data exists; [../next-game-decision.md](../next-game-decision.md) already says to wait.

## Ethical and legal lines

| Line | Rule |
|---|---|
| Pay to win | Not addressed by Roblox's doc. Our rule: no paid item changes stars, scoring or charge count. Cosmetics only |
| Honesty | Describe items accurately. Do not claim false scarcity ("almost sold out") [Passes/guidance] |
| Dark patterns | Notifications may not use false time pressure or bait-and-switch rewards |
| Paid random items | Must show every outcome and its numeric odds before purchase, summing to 100%; an (i) icon alone is not enough. Check `PolicyService:GetPolicyInfoForPlayerAsync()` for `ArePaidRandomItemsRestricted`; restricted users need one of six treatments (unpaid path, fixed order, direct purchase at expected value, hide, block, remove) |
| Trading | Do not let restricted users trade paid-item outcomes (`IsPaidItemTradingAllowed`) |
| Under 13 | The random-item page gives no age cut-off; eligibility comes from the API flag. Topple Crew is 16+ today. Simplest rule: **no random paid items at all** |
| Gambling | Simulated or real gambling is banned in the Community Standards |

## Sources

- https://create.roblox.com/docs/production/monetization
- https://create.roblox.com/docs/production/monetization/passes
- https://create.roblox.com/docs/production/monetization/developer-products
- https://create.roblox.com/docs/production/monetization/subscriptions
- https://create.roblox.com/docs/production/monetization/private-servers
- https://create.roblox.com/docs/production/monetization/immersive-ads
- https://create.roblox.com/docs/production/monetization/roblox-plus
- https://create.roblox.com/docs/production/monetization/economics
- https://create.roblox.com/docs/production/monetization/developer-exchange
- https://create.roblox.com/docs/production/monetization/18-plus-devex-rate
- https://create.roblox.com/docs/production/monetization/engagement-based-payouts
- https://create.roblox.com/docs/en-us/creator-rewards
- https://create.roblox.com/docs/production/monetization/paid-random-items
- https://create.roblox.com/docs/production/monetization/managed-pricing
- https://create.roblox.com/docs/production/game-design/monetization-foundations
- https://create.roblox.com/docs/production/promotion/ads-manager
- https://about.roblox.com/community-standards
- Search summaries only (not opened): affiliate 10%/60% split; "25% after DevEx" forum comment

Checked: 2026-12-01
