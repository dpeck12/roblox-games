# Growth research: what drives plays and retention on Roblox

Written for: whoever decides what to build or change in Topple Crew to get more players and keep them. Research done 26 Nov 2026; this is the Roblox counterpart of the itch.io growth notes in the browser-games repo.

**How far to trust it.** The ranking facts come from Roblox's own Creator Hub pages, which carry no update date (they show only "©2026 Roblox Corporation") and give no numeric weights. Roblox says it adds, removes and re-weights signals over time. Anything from forums or third-party reports is marked as such. Nothing here is a measurement of Topple Crew; the analytics added in [analytics.md](analytics.md) will show that once the game is published and has players.

## What Roblox says drives discovery

The main surface is the **Recommended for You** sort on Home. Roblox describes two stages: retrieval picks games a user might like, then ranking orders them for that user. Ranking uses these signals, grouped by importance (the page does not rank items inside a group):

| Tier | Signal | Notes |
|---|---|---|
| Most important | Play-through rate | How often users play after seeing the game in Recommended |
| Most important | First-play bounce rate (negative) | Measured as leaving within 60 s, and within 61 to 180 s |
| Most important | Play days per user | Averaged over day 1, days 2 to 7, and days 8 to 28 |
| Most important | Playtime per user | Capped at **60 minutes per user, per game, per day** |
| Important | Intentional co-play days per user | Playing together through joining friends, invites or private servers |
| Important | Qualified play sessions per user | A meaningful session; filters out accidental clicks and quick bounces |
| Important | Spend days and Robux spent per user | Not relevant yet: Topple Crew has no purchases |

Other facts from the same page:

- **Only organic players count in ranking.** Engagement, retention and spend from players first acquired through ads, curation, friends, search or social media are not counted in the ranking stage. Those sources can speed up retrieval ("accelerate your consideration"). The ads page adds that running ads does not change Recommended ranking.
- **A custom thumbnail is required.** "If your game only has a default thumbnail, it is not eligible" for homepage recommendations.
- **Titles and metadata:** keep them accurate and free of irrelevant keywords. A title that leads with a reward ("Robux! Play now!") gets less exposure. A game whose title and visuals copy an existing game ranks lower. Search now understands natural-language queries in all supported languages ("food games"), not only exact titles.
- **Quality warnings:** the Creator Dashboard can show a "Quality Reduced Exposure" banner; there is an appeal route through Support.
- **Where to look:** the Home Recommendations dashboard (Analytics, Acquisition) shows which signals are below benchmark. Roblox states benchmarks do not affect ranking.

## Icon and thumbnails

| Item | Rule (Roblox) |
|---|---|
| Icon | Square, at least 512 x 512 px; shown as small as about 150 x 150 px, so preview it at that size. Express theme, tone or genre. Avoid ambiguous graphics and a default icon. Must pass moderation |
| Thumbnails | Up to 10 images or videos, 16:9, ideally 1920 x 1080 px. Formats jpg, gif, png, tga, bmp. Keep key content away from the bottom edge (player count covers it) |
| Videos | Free; 3 uploads per month, rejected ones count. Must show real gameplay; no voice-over, music lyrics or promotional text |
| Personalization | Starts only with 2 or more active thumbnails (Roblox suggests 2 to 5, each under 3 MB). Shows each user the thumbnail most likely to give a **qualified** play. Roblox's own test average was +8.5% in qualified play-through rate, some games +50% (their figures, not a promise). Wait about 7 days or a content update before changing the setup |

I found no published click-through benchmarks for Roblox thumbnails. Anything on what style works best is community opinion, not data.

## Ads

- Ads Manager runs a paid **sponsored tile on Home that also appears in search**, using your thumbnails (up to 10 per campaign, spread evenly). Goals: Plays, (limited) Earnings, or Qualify for Kids and Select. Auto-bidding turns a budget and duration into a bid; reporting shows cost per play. Targeting covers all, new, recent or lapsed players plus location, age, gender, genre and device.
- **Cost:** the page states no per-play price and no minimum daily budget. The Creator Hub "Manage audience" screen shows "Ads start at $5", and a first-time card user is charged $5 at submission. Forum posts mention a 10-ad-credit minimum for a campaign; that is older and unconfirmed, so check Ads Manager before spending.
- **What ads do for ranking:** nothing directly (see above). They are for finding out whether the thumbnail and first minute work, and for reaching players the game cannot reach yet. Moderation of a campaign aims for 24 hours; reporting lags up to 48 hours; plays are attributed for 30 days.

## Audience size: who can play

Reaching players aged 16 and over needs the creator to verify their age and complete the Maturity and Compliance Questionnaire; Topple Crew is at this stage (Creator Hub: "available to players ages 16+"). Reaching **under 16** (Roblox's Kids and Select account types, introduced April 2026) needs ID verification, two-step verification and an active Roblox Plus subscription, plus a maturity rating that fits. Roblox reports more than 50% of daily users globally, and 65% in the US, are age-verified. I found no figure for how much of Topple Crew's potential audience is under 16, so the size of that gain is unknown. This is issue #8.

## Retention and returning

- Roblox's analytics define D1 as the share of players back on their second day and D7 as back after 7 days. **No published "good" number was found.** If the game has 100 or more daily players, the benchmark scorecards compare it with similar games; those are the useful numbers for Topple Crew.
- One secondary source (GameAnalytics' 2025 Roblox report, read only as a search summary, not the full report) says short-session games (0 to 6 minutes) struggle, with day-1 retention under 10%, and that hits tend to have sessions of 19 minutes or more. Treat as a rough pointer. Topple Crew rounds last about 40 to 60 seconds, so session length depends on how many rounds people chain.
- **Daily rewards:** Roblox's Daily Engagement Rewards pay a bonus to paying players who play 10 or more minutes. I did not find evidence that a login-streak mechanic, on its own, raises retention. Not verified for a game without purchases.

## What this means for Topple Crew

Ranked by expected effect and by how much is in our hands:

| # | Action | Why (source above) | Tracked as |
|---|---|---|---|
| 1 | **Confirm a custom thumbnail exists, and add 2 to 5** (16:9, gameplay, nothing important at the bottom) plus a 512 px icon | Without a custom thumbnail the game gets no homepage impressions. Play-through rate is the top signal and the thumbnail drives it | #7 (needs-human: art) |
| 2 | **Make the first 60 seconds work.** The first-play bounce signal measures leaving within 60 s and within 3 minutes | The onboarding funnel (join, first charge, first round) in [analytics.md](analytics.md) shows where people leave; fix the biggest drop first | #2 done; read data once published |
| 3 | **Build for intentional co-play:** a friend-invite prompt and private servers | Co-play days is an "important" ranking signal and the game is co-op by design | #26 |
| 4 | **Give a reason to return on days 2 to 28** | Play days per user across D1, D2-7 and D8-28 is a top signal. The design doc's crew levels, daily contract and new sites are the candidates; stack them for session length too (60 min a day is the cap that counts) | #27 |
| 5 | **Review title and description** for accuracy, uniqueness and natural-language search phrases ("co-op physics demolition puzzle with friends"); no reward bait | Search is now semantic; non-unique or mismatched games rank lower | #28 (needs-human: wording) |
| 6 | **Open to under-16s** after the Plus, ID and two-step steps | Larger audience, but the gain is not sized | #8 (needs-human: account) |
| 7 | **Keep the Game Details Page current** (events, groups, passes) and watch for a Quality Reduced Exposure banner | Roblox lists these as discovery surfaces | Part of #28 |
| 8 | **Try ads last, and small**, goal Plays, to test the thumbnail and first minute, not to rank | Ad-acquired players do not count for ranking; $5 first charge | After #1 and #2 |

What not to do: reward-bait titles, copying an existing hit's name or art (ranks lower and the design doc already rules it out), and judging by one day of numbers.

## Open questions

- Is the first-minute drop-off a problem? Needs a published session and a few days of data.
- How many players does Roblox send a 16+ game with no custom thumbnail? Likely none from Home; confirm in the Home Recommendations dashboard.
- Is there a good retention number for physics co-op games? None found; use the in-dashboard benchmarks at 100 or more daily players.

## Sources

- [Roblox Creator Hub: Discovery](https://create.roblox.com/docs/production/promotion/discovery) and [Discovery FAQ](https://create.roblox.com/docs/en-us/discovery-faq)
- [Roblox: optimizing discovery so great games reach millions of players (June 2026)](https://about.roblox.com/newsroom/2026/06/optimizing-discovery-great-games-reach-millions-players-roblox) (read as a search summary only)
- [Creator Hub: experience icons](https://create.roblox.com/docs/production/publishing/experience-icons) and [thumbnails](https://create.roblox.com/docs/production/publishing/thumbnails)
- [Creator Hub: Ads Manager](https://create.roblox.com/docs/production/promotion/ads-manager); [DevForum: Sponsored Experiences moving to Ads Manager](https://devforum.roblox.com/t/sponsored-experiences-moving-to-ads-manager/2661756) (minimum-budget posts, older)
- [Creator Hub: retention analytics](https://create.roblox.com/docs/production/analytics/retention)
- [GameAnalytics 2025 Roblox report](https://www.gameanalytics.com/cn/reports/2025-roblox-report) (search summary only)
- [Creator Hub: Kids and Select accounts](https://create.roblox.com/docs/production/publishing/kids-and-select) and [Roblox newsroom, April 2026](https://about.roblox.com/newsroom/2026/04/introducing-roblox-kids-and-select-accounts)
- [DevForum: thumbnail personalization tips from Roblox staff](https://devforum.roblox.com/t/5-tips-from-roblox-staff-to-get-the-most-out-of-thumbnail-personalization/3471689)
