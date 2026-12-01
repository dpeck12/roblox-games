# Discovery and recommendation

How players find a Roblox game, what Roblox measures, and what to do about it for Topple Crew. Written 2026-12-01 from Roblox's own Creator Hub pages. Roblox publishes no weights, so read the tiers as ordering, not maths.

This extends [../growth-research.md](../growth-research.md) (26 Nov), which has the signal table, the icon and thumbnail specs and the ranked action list. Read that first. This page adds the surfaces, the Discovery FAQ and the age-rating route.

## Where players find a game

| Surface | What it is | Can a solo developer influence it? |
|---|---|---|
| Home, Recommended for You | Personalised list. Two stages: retrieval, then ranking | Yes, through player behaviour (below) |
| Search | Now semantic: natural-language queries work in all supported languages | Yes: accurate title and description |
| Charts / Discover sorts | Top and trending lists | Only after the game is already doing well |
| Sponsored (Ads Manager) | Paid tile on Home and in search | Yes, with money. Does not change ranking |
| Standout Games | Hand-picked by Roblox: novel mechanics, distinct visuals, under-served genres | No application route was found |
| Live Events and Trending Events | Time-limited events; Trending needs 1,000+ RSVPs | Yes, see [14](14-community-and-marketing.md) |
| Game Details page | Events, Groups, passes, similar games | Yes: keep it current |
| Notifications | Opt-in milestones, friend activity, events | Yes, see [14](14-community-and-marketing.md) |
| Friends and links | Join a friend, share links | Yes: co-play counts as a signal |

Source: Discovery page and Discovery FAQ.

## The signals, and the facts people miss

The signal tiers are in growth-research.md. Extra points from the FAQ:

- **Signals are averages per user, not totals.** Big games get no head start. A small game with a high play-through rate and strong day 2 to 7 return can win impressions.
- **No 28-day wait.** Signals arrive in stages: play-through and bounce (first session), then day 1, days 2 to 7, days 8 to 28. A strong day 8 to 28 is "unlikely" if day 1 and days 2 to 7 are weak.
- **Roughly 100 games per user.** The algorithm narrows millions down to about 100 per user's Home.
- **A weak start is not permanent.** Signals use a moving window, so fixing onboarding gets the game retested. An old game can grow again.
- **Genre tags are not a ranking factor.** Accurate tags still matter because a mismatch causes first-play bounces.
- **Only organic users count.** Ad, curated, friend, search and social traffic is excluded from ranking signals. Benchmarks in your dashboard do not affect ranking either.
- **Four things move impressions:** your updates, platform algorithm changes, total Home traffic and seasonality, and competitors. Traffic peaks on Saturdays, plus summer, back-to-school and holiday patterns (Discovery page).
- **Reduced exposure causes:** giveaway-led titles, misleading metadata, non-unique games, safety violations. Check the banner on the Creator Dashboard (updates daily). Report problems to Support with the Universe ID.

## Title, icon and thumbnails

Specs (checked again 2026-12-01, match growth-research.md):

| Item | Rule |
|---|---|
| Icon | Square, at least 512 x 512 px, shown as small as about 150 x 150 px. Show theme, tone or genre. Not the default icon. Must pass moderation |
| Thumbnails | Up to 10 images or videos, 16:9, ideally 1920 x 1080. jpg, gif, png, tga, bmp |
| Video | 3 uploads a month, rejected ones count. Real gameplay only: no voice-over, lyrics, real-life footage or promo text |
| Personalisation | Needs 2 to 5 active thumbnails, each under 3 MB. Roblox's own test: +8.5% qualified play-through on average, up to +50% for some (their figures). Table shows impressions, qualified plays, qualified play-through rate |
| Title | Accurate, unique, no irrelevant keywords. "Metadata that implies any type of monetary reward is not prioritized" |

Roblox says to keep several thumbnails active and re-test them with major updates, not to pick one winner. The Discovery FAQ says reusing old thumbnails does not hurt.

## Age rating, audience and regions

- **Content maturity labels** decide which account types can reach the game by default.

| Label | Who can access by default |
|---|---|
| Minimal or Mild | Roblox Kids (5 to 8) and Select (9 to 15) |
| Moderate | Select (9 to 15) and standard Roblox (16+) |
| Content May Vary | Age-checked 16+ only |
| Restricted | Age-verified 18+ only |

- The questionnaire (Creator Dashboard, game, Publish settings, Content ratings) takes about 15 minutes to 1 hour. Answer for "the most mature or extreme content players can encounter". It asks about violence (who it targets, setting, art style, reactions, frequency, camera view), blood, fear, language, gambling, digital purchases and chat.
- **Without a rating, Roblox restricts playability for all players.** Topple Crew is live to 16+, so it has some rating. Which label it holds is **unverified** (the Open Cloud age-rating field reads `AGE_RATING_UNSPECIFIED`, see [../store-listing.md](../store-listing.md)). Open Publish settings, Content ratings and write the label down.
- **Kids and Select** need: age-checked, ID-verified, two-step-protected creator; a refundable per-game fee or a Plus/Premium subscription at least 2 months old; a Minimal/Mild (Kids) or up to Moderate (Select) label; and an evaluation of 100 unique plays by highly engaged, age-checked users within 60 days. Expedited review is 50,000 Robux, refundable. The per-game fee amount is not on the page.
- **Regions:** Roblox can make a game undiscoverable and unplayable in a country when local rules require it. Creators cannot opt out or appeal on that page. No country list or numbers are given.
- **Languages:** semantic search works in all supported languages. Localisation (automatic text translation) is offered; whether it lifts non-English discovery is **unverified**.
- **Audience size:** one third-party report says 45% of 144M daily users had completed age checks by 31 Jan 2026. Roblox's own figure, quoted in growth-research.md, is more than 50% globally. Treat both as approximate.

## Checklist for Topple Crew

| # | Check | Status source |
|---|---|---|
| 1 | Custom icon and at least one custom thumbnail live | Done 26 Nov (store-listing.md) |
| 2 | Add thumbnails 2 and 3 (charges planted, saved cafe), then turn on personalisation with 2 to 5 active | Open, #7 |
| 3 | Thumbnails show real gameplay, key content clear of the bottom edge, no promo text on videos | Spec above |
| 4 | Title stays "Topple Crew" (no "Topple Crew: ..." subtitle; a look-alike exists) | store-listing.md |
| 5 | Description names the real mechanics, no reward words | Live since 26 Nov |
| 6 | Record the content label from Publish settings; re-answer the questionnaire after any update that changes violence, chat or purchases | Unverified today |
| 7 | Read the Creator Dashboard banner weekly for reduced-exposure warnings | New habit |
| 8 | Fix the first 60 seconds before spending on ads; ad players do not count for ranking | growth-research.md |
| 9 | After the next real update, wait about 7 days before judging a thumbnail change | Thumbnails page |
| 10 | Revisit Kids and Select only if 16+ retention is healthy | #8 |

## Sources

- https://create.roblox.com/docs/production/promotion/discovery
- https://create.roblox.com/docs/discovery-faq
- https://create.roblox.com/docs/production/publishing/thumbnails
- https://create.roblox.com/docs/production/publishing/experience-icons
- https://create.roblox.com/docs/production/promotion/content-maturity
- https://create.roblox.com/docs/production/publishing/kids-and-select
- https://create.roblox.com/docs/production/promotion/regional-content-availability
- https://create.roblox.com/docs/production/promotion/experience-events
- 45% age-check figure: news coverage seen only as a search summary (not opened), so unverified

Checked: 2026-12-01
