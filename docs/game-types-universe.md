# Roblox game types universe

Written 26 Nov 2026 to help choose the next Roblox game after Topple Crew. It maps the kinds of game found on Roblox, what makes each one work, and how well each fits a solo developer working in Luau with Rojo, simple art and no big team.

**How to read it.** Part 1 is the platform in numbers. Part 2 is the catalogue of game types (the main part). Part 3 is the mechanics toolbox. Part 4 is a shortlist of ideas scored with the four questions from [choosing-a-game.md](choosing-a-game.md). Part 5 lists sources and gaps.

Related docs: [choosing-a-game.md](choosing-a-game.md) (the scoring questions and the usage data behind the Topple Crew decision), [games/topple-crew.md](games/topple-crew.md), [../ROADMAP.md](../ROADMAP.md). The browser-games equivalent is `docs/game-types-universe.md` in that repo.

**Confidence.** Every figure comes from third-party trackers, blogs and press coverage found by web search on 25-26 Nov 2026. None comes from Roblox's own dashboards. Trackers disagree with each other (one source's genre shares do not add up), so quote nothing from here outside this repo without re-checking. Genre descriptions, build costs and fit ratings in Part 2 are my judgement, not measured data. Before committing to an idea, check the live Discover charts and your own Creator Hub analytics.

---

## Part 1. The platform in numbers

### Size and direction

- **Q3 2026** (quarter to 30 Sep): 138M daily active users, down 9% year on year but up 12% on the previous quarter. Hours engaged were nearly 34bn, down 15% year on year. Bookings were $1.70bn, down 12%. Roblox's own outlook assumes a seasonal dip in Q4 ([GamesBeat](https://gamesbeat.com/roblox-grows-revenues-in-q3-by-16-but-stock-falls-in-after-hours-trading/), [Gaming.net](https://gaming.net/roblox-q3-revenue-rises-16-as-bookings-fall-12-to-1-7-billion)). The platform is smaller than at the 2025 peak, so growth is no longer a tailwind.
- **2025** was the boom year: hours 71bn to 124bn (+75%), bookings $6.8bn (+55%), developer payouts about $1.5bn (+~70%) ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)). The top 1,000 creators averaged about $1.3M each; over 1,500 experiences had more than 1M monthly users.
- **October 2026** (Bloxodes, 1-31 Oct): an average of 11.1M players online, 30.7bn visits, 29% of players in just 10 games, 18 new games in the top 100 ([Bloxodes](https://bloxodes.com/stats/reports/roblox-october-2026)). The weekend average was about 49% higher than weekdays.
- **Audience is ageing up.** One source says 44% of users are over 17 and users 25+ spend about 40% more than younger players ([RoWatcher](https://rowatcher.com/news/roblox-genre-opportunity-map-2026-where-smart-developers-are-building-next), unsourced, treat with care). Roblox's Incubator and Jumpstart programmes (March 2026) target RPG, strategy and shooter games for older players.

### Genre shares (October 2026, share of players)

From the [Bloxodes October report](https://bloxodes.com/stats/reports/roblox-october-2026). Its "Other" row is inconsistent between two tables, so treat the shares as approximate. Compare with the 24 Nov snapshot in [choosing-a-game.md](choosing-a-game.md), which uses a different tracker and different genre boundaries.

| Genre | Share | Change | Games in top 100 |
|---|---|---|---|
| Simulation | 37.1% | -3.8 pts | 25 |
| Survival | 15.1% | +2.6 | 15 |
| Roleplay & Avatar Sim | 10.8% | +0.4 | 12 |
| Action | 7.3% | -0.5 | 10 |
| Obby & Platformer | 4.1% | -0.5 | 3 |
| Shooter | 4.0% | -0.1 | 6 |
| RPG | 3.8% | -1.5 | 4 |
| Sports & Racing | 2.7% | +0.6 | 5 |
| Adventure | 2.7% | -0.5 | 4 |
| Party & Casual | 2.6% | 0.0 | 3 |
| Strategy | 1.8% | +0.2 | 4 |
| Puzzle, Social, Shopping, Entertainment | each under 1% | | 0-2 |

### What the top of the chart looks like (October 2026, average players online)

Steal an Egg 1.28M (simulation), Murder Mystery 2 423K (survival), Brookhaven RP 362K (roleplay), Adopt Me 228K, 99 Nights in the Forest 194K (survival horror), Blox Fruits 174K (RPG), RIVALS 162K (shooter), Steal a Brainrot 159K, Jujutsu Shenanigans 131K (action), Dandy's World 111K (survival, up 19 places). Two of the top 20 are new games created in Aug-Sep 2026.

### Takeaways

1. **The platform is a power-law with fast churn.** A handful of games hold a large share, but the top changes every few months. Half of 2025 revenue came from games made in 2025 ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)). New games can reach the top; old ones fall off.
2. **Virality drives breakouts.** Hits are short-build games that make "TikTokable" moments: meme themes, steal-from-friends mechanics, admin-event chaos. A single video can send a game to millions of players. Discovery is not only an algorithm problem; it is a content-creator problem.
3. **Social play is rewarded.** Roblox's December 2025 recommendation update reportedly weights "intentional co-play" days heavily ([RoWatcher](https://rowatcher.com/news/roblox-genre-opportunity-map-2026-where-smart-developers-are-building-next), second-hand). Games that are better with friends get more recommendation.
4. **Most spending growth is now outside the top 10** ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)), so mid-size games can earn well.
5. **Most players are on phones and young.** A game must be understood without reading, with one thumb plus a jump button.
6. **Monetisation is mostly free-to-play with Robux purchases** (game passes, developer products, boosts). Paid access has seen much softer adoption. Ads inside Roblox are small. See the monetisation list in Part 3.

---

## Part 2. Catalogue of game types

For each type: what it is, examples, why it works, build cost, and fit for this repo. **Cost** is effort to a polished first version for a solo developer (S = 1-2 weeks, M = 3-6 weeks, L = 2+ months). **Art** is the art burden (low, med, high). **Fit** is my judgement for a solo developer who has shipped one physics game. Example game names are from the October 2026 charts or well-known titles; some will have faded by the time you read this.

### A. Simulators and collectors (the biggest block)

| Type | What it is | Examples | Why it works | Cost | Art | Fit |
|---|---|---|---|---|---|---|
| Clicker / "+1" simulator | Do a simple action, earn a number, buy upgrades and zones | +1 Speed Keyboard Escape, many "[Verb] Simulator" games | Fast to understand, long grind, endless reskins | S-M | low | Medium: open but crowded and trend-led |
| Collect-and-hatch (pets, eggs, brainrots) | Open eggs, collect rare creatures, trade and show off | Steal an Egg, Pet Simulator 99, Adopt Me | Rarity and status; Roblox's core spending loop | M-L | high | Low: needs a lot of creature art; big games own it |
| Steal / raid-your-base hybrid | Earn passively, defend a base, raid others | Steal a Brainrot, Steal an Egg, Break and Steal an Egg | Tension plus idle gain; very clip-friendly | M | med | Medium: hot and fast-moving, copies appear in weeks |
| Garden / farm / cosy simulators | Plant, wait, harvest, sell, socialise | Grow a Garden | Calming loop, return visits, gifting | M | med | Medium |
| Fishing | Cast, reel, sell, upgrade rods | Fisch, Fish It | Same loop as above in a new skin; hit 1M CCU within months | M | med | Medium: strong 2026 trend |
| Tycoon | Build a factory or business that earns money | Classic Roblox tycoons | Well documented template | S-M | low | Low: template so copied that differentiation is hard |
| Pet care | Look after a pet | Adopt Me style | Highest players per game of any subgenre in the 24 Nov data (3,030) | L | high | No |

Simulation took about 37-43% of players, but the top few games in each subgenre take most of the revenue ([RoWatcher](https://rowatcher.com/news/roblox-genre-opportunity-map-2026-where-smart-developers-are-building-next)). **Hybrids** (fishing plus RPG, steal plus idle) are where new hits keep appearing, so a fresh combination can break in; a straight copy cannot.

### B. Survival, horror and "1 vs all"

| Type | What it is | Examples | Cost | Art | Fit |
|---|---|---|---|---|---|
| Co-op survival horror | Survive nights or rooms as a group | 99 Nights in the Forest, Doors-style | M-L | med | Medium: strong with groups and streamers |
| Asymmetric / 1 vs all | One killer or monster hunts a team | Murder Mystery 2, Dandy's World, Violence District, Forsaken | M | med | **Good**: 339 players per game in the 24 Nov data; simple rules, replayable rounds, clip-friendly |
| Social deduction | Hidden roles, find the culprit | Murder Mystery 2 | M | low | Good: low art, needs enough players |
| Escape / "Escape [X]" | Run from a chaser through levels | Escape Tsunami for Brainrots, Evade | S-M | low | Good for a quick first test |
| Last-man-standing / wave survival | Survive a round | Natural-disaster style | S-M | low | Good |

Survival gained 2.6 points of share in October partly from Halloween events. Seasonal swings are real; check a longer window than one month.

### C. Obbies, platformers and "escape" runs

- **What:** Obstacle courses, tower climbs, difficulty-ladder games. Examples: Tower of Hell (200-400K daily players in one report), Escape-style runs, co-op push obbies.
- **Why it works:** Instant to understand; works on phones; easy to build.
- **Reality:** 5,166 games share about 4-5% of players, about 101 per game ([choosing-a-game.md](choosing-a-game.md)). Skilled solo developers are said to earn $20-28K a month, but discovery is hard because of volume.
- **Cost:** S. **Fit:** Low as a straight obby. Medium if it carries a real twist (physics, two-player cooperation, one-touch movement). Chunky co-op obbies ("two-player push obby", up 943% in November) are the live exception.

### D. Action, fighting and anime combat

- **What:** Anime-themed fighting and power-grinding RPGs (Blox Fruits, Jujutsu Shenanigans, Anime Vanguards), arena brawlers, sword games.
- **Why it works:** Huge for the 10-16 audience; deep power progression drives spending.
- **Cost:** L. Content volume (moves, bosses, zones) is the cost.
- **Fit:** No for a solo developer, unless it is a small arena brawler. Networked combat feel is hard to get right. Ragdoll duels were already scored 2 on "ships in 6 weeks" in the choosing-a-game doc.

### E. Shooters

- **Types:** Deathmatch and duel shooters (RIVALS), tactical shooters, zombie shooters, FPS-lite.
- **Data:** 4.0% of players, 321 per game, but the top game owns about 30% ([choosing-a-game.md](choosing-a-game.md)).
- **Cost:** L (netcode, weapon balance, anti-cheat).
- **Fit:** No, apart from small arcade variants. Roblox says it wants more older-player shooters (Jumpstart programme), but that is a well-funded space.

### F. Roleplay, avatar and social

| Type | Examples | Cost | Fit |
|---|---|---|---|
| Life / town roleplay | Brookhaven RP | L | No: needs big maps and many systems; one game dominates |
| Fashion / dress-up and avatar | Dress To Impress, Catalog Avatar Creator | M-L | Low: high art and UGC content volume |
| Hangouts and social spaces | Many small hangouts | M | Low discovery unless a creator community brings players |

Roleplay and avatar games take about 10-11% of players with about 440 per game, but the top game owns about 25%.

### G. Sports and racing

- **What:** Football/soccer, basketball, boxing, driving, stunts, racing, train and truck sims.
- **Data:** Sports & Racing is a small share (2.7%) but rising (+0.6 pts in October; 249K to 313K players Aug-Oct). RoWatcher calls sports "perhaps the single largest opportunity" because the supply of good titles is thin, and cites Roblox's 2024 search data for 13.5M quarterly sports searches and 12.5M driving/racing searches. That is editorial opinion, based on old Roblox data.
- **Cost:** M for a simple sport or driving game; L for full league features.
- **Fit:** **Medium-good.** Physics-driven sports and driving games build on the physics skills from Topple Crew and Stunt Builder. Check the actual top sports games before assuming the gap is real.

### H. Physics, destruction and ragdoll (Topple Crew's home)

- **Physics Sim** was the best-fit subgenre in the 24 Nov data: 626 games, 460 players per game, 2.4x the Simulation average ([choosing-a-game.md](choosing-a-game.md)).
- **Examples in the November top 50:** a hyper-realistic ragdoll game, a crash-physics game, ragdoll soccer, a two-player push obby.
- **Why it works:** Funny failure, great clips, instantly watchable, and Roblox's engine does physics for free.
- **Cost:** M. The real cost is keeping the part count and network ownership under control.
- **Fit:** **Good**, and already the chosen lane. Risk: physics trends can be short-lived.

### I. Strategy, tower defence and base building

- **Tower defence:** 473 games, 680 players per game; hard solo because of units and balance.
- **Strategy overall:** 1.8-3.9% of players depending on the tracker; falling week on week in one.
- **Cost:** M-L. **Fit:** Medium for a small co-op tower defence. Roblox wants more strategy for older players, so editorial support exists.

### J. Party, casual and mini-games

- **What:** Rounds of short mini-games, ball and arena games, "X vs Y" casual games (Ball VS Ball rose 29 places to #37 in October).
- **Cost:** S-M per mini-game, so it scales by adding more. **Art:** low.
- **Fit:** **Good** for a solo developer: small scope, easy to extend, works on phones, naturally multiplayer. Risk: needs enough players in a server.

### K. RPGs and adventure

- **What:** Story RPGs, grinding RPGs, open-world adventures, explore-and-collect.
- **Data:** RPG share fell 1.5 points to 3.8% in October; one game owns about half. Open-world action is a top search term but has a high technical bar.
- **Cost:** L. **Fit:** No for a first solo game.

### L. Puzzle, trivia, building and education

- Puzzle is 0.6% of players, with no games in the top 100. Building, education and trivia are under 0.1% each in the October report.
- **Fit:** Low for discovery. Roblox's audience comes to play together, not to solve alone. The one useful angle is co-op puzzle rooms that need two players.

### M. Brand, UGC-tools and "game-as-platform"

- **Brand integrations:** the top 10 brand integrations into existing hits generated twice the impressions of the top 10 standalone brand games ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)).
- **Creation tools and UGC avatar items:** a separate business from games.
- **Fit:** Out of scope for now.

---

## Part 3. Mechanics and design toolbox

Most hits are a known type plus one twist, built fast and tuned live.

**Core loops that retain players on Roblox:**
- *Progress and grind:* numbers go up, zones unlock (simulators).
- *Collect and show off:* rarity, trading, display (pets, brainrots).
- *Short rounds:* a 3-8 minute round with a result, then another (survival, party, Topple Crew).
- *Rank and skill:* a ladder or leaderboard (shooters, obbies).
- *Live events and updates:* new content on a schedule. Blox Fruits doubled its players after an update on 31 Oct. Admin-abuse style events drove the platform's record concurrency.
- *Daily rewards, streaks, quests:* cheap to build, measurable return rate.

**What makes a game spread** ([Naavik](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/)):
- unscripted, meme-able moments that people want to film
- a theme people already search for or joke about
- a reason to invite friends (co-op, stealing, gifting)
- creator-friendly features (replay moments, spectator camera, funny fail states)

**Twists that refresh an old type:**
- Add physics to a collect-and-grind loop, or a grind to a physics game.
- Make a solo genre co-op, or a co-op genre competitive.
- Add a "steal / raid / sabotage" layer to any passive loop.
- Mix two genres (fishing plus RPG, racing plus open world). RoWatcher says hybrids beat pure genres.
- Put a timer, a limited budget or a rising hazard on a calm loop.
- Add a seasonal or admin-event layer so the game changes monthly.

**Monetisation shapes on Roblox:**
- Game passes: one-off perks (2x speed, VIP, extra slot).
- Developer products: repeatable purchases (boosts, revives, currency packs).
- Private servers and cosmetics.
- Premium Payouts: engagement-based income from Premium subscribers.
- Paid access and ads: small. Paid UA via Ads Manager (average cost per play about $0.008 for "maximise plays") is best used to jump-start the recommendation algorithm, not as steady spend.
- Roblox keeps a large share of Robux; creators receive about $0.0038 per earned Robux via DevEx (2025 figure).
- Use **Experiments and Configs** (ConfigService) to A/B test prices and difficulty.

**Safety and rules to design around:** a large share of players are under 13. Chat, content and monetisation rules apply, and age-gating is needed for some features. Topple Crew is currently 16+. Check Roblox's current policy pages before designing anything that touches chat, trading, randomised paid items (loot boxes carry odds-disclosure rules) or real-world brands.

---

## Part 4. Idea shortlist

Portfolio today: **Topple Crew** (co-op physics demolition) and a practice obby. Scores use the four questions in [choosing-a-game.md](choosing-a-game.md): with others, phone in 30 s, ships in about 6 weeks, reason to return. 1 is poor, 5 is excellent. Scores are my first-pass judgement and are meant to be changed after research.

| Idea | Type | With others | Phone, 30s | 6 weeks | Come back | Notes / risk |
|---|---|---|---|---|---|---|
| **Topple Crew follow-ups** (new sites, modes, seasons) | Physics, destruction | 5 | 4 | 5 | 3 | Lowest risk: extends what exists. Best first move is to measure whether players return before building something new. |
| **Asymmetric 1 vs all with physics** (a monster or wrecking ball vs a team) | Survival, 1 vs all | 5 | 3 | 3 | 4 | 339 players per game in the data. Hook: physics makes the hunter funny. Needs player count balance. |
| **Physics party mini-games** (rounds of short, silly physics challenges) | Party, physics | 5 | 4 | 4 | 4 | Scales by adding mini-games; clip-friendly. Needs 4+ players per server. |
| **Steal-and-defend with physics** (build a base that stands, raid others' with charges) | Steal hybrid | 4 | 3 | 3 | 4 | Combines the hottest 2026 loop with Topple Crew tech. Risk: copies of "Steal a ..." appear within weeks. |
| **Physics sports** (ragdoll soccer, push-ball, sumo) | Sports, physics | 5 | 4 | 4 | 3 | Thin supply per RoWatcher; ragdoll soccer is already in the top 50. |
| **Stunt driving / crash playground** | Racing, physics | 3 | 3 | 3 | 3 | Reuses stunt work from browser-games; driving is large and not saturated. Vehicle physics and replication are the risk. |
| **Fishing-plus-X hybrid** | Cosy sim | 3 | 4 | 3 | 5 | Strong 2026 trend with deep retention. Needs fish art and a fresh angle; Fisch and Fish It exist. |
| **Co-op escape / "Escape X" run** | Survival, escape | 4 | 4 | 4 | 3 | Cheap first test; brainrot theme is already saturated. |
| **Small co-op tower defence** | Strategy | 4 | 3 | 2 | 4 | 680 players per game but needs many units. |
| **Chunky two-player co-op obby** | Obby, co-op | 4 | 5 | 4 | 3 | Fits the push-obby riser; needs the twist from the one-touch idea. |

**Suggested filter before starting any idea** (extends [choosing-a-game.md](choosing-a-game.md)):
1. Does it score at least 3 on all four questions?
2. Is there one moment per round a player would film and send to a friend?
3. Is the genre one a single game does not own (check top game share)?
4. Can the core loop run on a phone with one thumb and a jump button?
5. Part count and network cost: will it hold at the full server size?
6. Can a first playable be built in 2-3 weeks, then play-tested with 4-6 friends (the go / no-go rule)?
7. Does it avoid art, content or live-ops volume you cannot keep up with?

**Suggested next step.** Do not start a second game until Topple Crew has real retention data. The plan for making that choice, with decision rules written in advance, is [next-game-decision.md](next-game-decision.md). Then pick between a Topple Crew extension, a physics party game and a 1 vs all game. All three share tech and audience, and they score best here.

---

## Part 5. Sources, gaps and how to extend this

**Sources** (all found 25-26 Nov 2026; all third party):
- [Bloxodes: Roblox in October 2026](https://bloxodes.com/stats/reports/roblox-october-2026) (page updated 16 Nov; first part read verbatim, genre tables from a model summary and not fully verified)
- [Naavik: The State of UGC Games 2026](https://naavik.co/deep-dives/the-state-of-ugc-games-2026/) (1 Mar 2026; 2025 figures)
- [RoWatcher: Genre Opportunity Map 2026](https://rowatcher.com/news/roblox-genre-opportunity-map-2026-where-smart-developers-are-building-next) (undated, no byline, editorial; leans on Roblox's mid-2024 genre report)
- [Statroblox: most popular Roblox genres](https://statroblox.com/guides/most-popular-roblox-genres) and [RoStats November 2026](https://rostats.io/charts/2026-11), via [choosing-a-game.md](choosing-a-game.md)
- Roblox Q3 2026 results coverage: [GamesBeat](https://gamesbeat.com/roblox-grows-revenues-in-q3-by-16-but-stock-falls-in-after-hours-trading/), [Gaming.net](https://gaming.net/roblox-q3-revenue-rises-16-as-bookings-fall-12-to-1-7-billion)

**Gaps and conflicts:**
- Nothing here comes from Roblox's own Creator Hub or shareholder letter. The developer exchange fee figure for Q3 was reported as both $363M and $403M, so it is left out.
- Genre boundaries differ between trackers (Statroblox and Bloxodes disagree on shares); compare trends, not exact percentages.
- Peak concurrency for the big 2025 hits is quoted differently across sources (Steal a Brainrot 25M in September or October; Grow a Garden 21.3M or 22.3M).
- I found no data on earnings of a typical solo-developer game. The only solo figure ($20-28K a month for skilled obby developers) is an unsourced claim.
- Part 2 build costs, art burden and fit ratings, and all Part 4 scores, are my judgement.
- Ads, brand deals and age-rating rules change often; re-check Roblox's creator documentation.

**Ways to extend it:**
- Add a per-type page under `docs/games/` for any idea that moves from the shortlist to the board.
- Record a dated top-30 snapshot from the Discover charts each month, with genre and release date, to see what is rising and how long hits last.
- Follow the research steps in [choosing-a-game.md](choosing-a-game.md): play 3-4 top games per target type and write down the loop, return reason, first purchase prompt and annoyances.
- Once Topple Crew has a few weeks of analytics, add a section on what its own numbers say about which type fits this portfolio.
