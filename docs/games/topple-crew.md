# Topple Crew (co-op physics demolition)

**Subgenre:** Physics Sim (see [choosing-a-game.md](../choosing-a-game.md)) · **Target:** public launch in about 6 weeks · **Title:** working title, check it's free before release

## Pitch

Your crew gets one building and a few charges. Plant them together, hit detonate, and drop the whole thing into the target zone without flattening the café next door.

This adapts the browser-games Topple Crew idea for Roblox: 3D, multiplayer, and played in shared rounds.

## Why it should work on Roblox

- **The data backs it.** Physics Sim gets 460 players per game, against 189 for Simulation overall and 101 for obbies. Physics and ragdoll games are entering the top 50 right now.
- **It's better with friends.** Planning where to plant charges and then watching the collapse together is the social moment. The game is built around a shared "3, 2, 1…".
- **It's quick to understand.** You see a building and a target circle, and you know what to do without reading anything.
- **It's original.** It's a co-op demolition puzzle, not a ragdoll sandbox, and copies none of the current hits.

## Player experience

- **First 15 seconds:** you spawn on a site and a player who has never finished a round sees three pulsing outlines spread across the base face that points at the target ("Tap the glowing blocks"). After the third charge DETONATE pulses ("Now press DETONATE"). Built in #39 as a view-only guide: the site is shared, so nothing is planted for anyone. Following it earns at least one star about 80% of the time on the final layouts (Studio, small samples, `docs/performance.md`), and usually exactly 2 because it uses every charge; the results card says why and how to get the third ("Leave a charge unused for a bonus star").
- **Round (60–120 s), everyone in the server together:**
  1. **Plan (30 s):** the crew shares a small stock of charges, about one per player. Tap a block to plant one. Everyone sees where the others have planted.
  2. **Detonate:** detonation happens when everyone has planted or the timer runs out. There's a 3-2-1 countdown, then the camera pulls back.
  3. **Score:** 1–3 stars for debris in the target zone, no damage to the protected building, and spare charges. Everyone gets the same score, which makes it co-op, not competitive.
- **Session (10+ min):** about 6 rounds on rotating sites that get harder: taller, wider, more protected buildings next door.

## Look and feel: lightweight and beautiful

**Style: "soft minimal".** Flat pastel blocks with soft light and lots of empty space, like a tidy toy model of a city. It looks good because of colour and light, not detail. That also keeps it fast on cheap phones.

### World

- **Materials:** `SmoothPlastic` only, with no textures and no meshes during the prototype. Blocks are plain parts, so they're cheap to draw and to simulate.
- **Palette:** one colour per material, so you can tell what a block will do at a glance.

| Thing | Colour | Hex |
|---|---|---|
| Wood (breaks easily) | warm sand | `#E9C99A` |
| Brick (heavy) | soft coral | `#E88F7E` |
| Steel (never breaks) | slate blue | `#7D94B5` |
| Ground | warm off-white | `#F4F1EA` |
| Target zone | mint ring on the ground | `#8FD6B4` |
| Protected building | butter yellow | `#F6D776` |
| Charges and DETONATE button (the only bright colour) | hot orange | `#FF6A3D` |

- **Lighting:** use the `ShadowMap` lighting technology (soft shadows, much lighter than `Future`), a pale sky gradient and gentle fog to blur the distance. Add a little `ColorCorrection` and low `Bloom`. No other post-processing.
- **Effects:** a short orange glow, a particle burst (sparks and warm-grey dust, at most 40 particles per charge and 120 per blast), a camera shake and a small field-of-view punch that grow with the number of charges, and a dust puff where a big chunk lands (at most 6 a round, 0.3 s apart). No screen flash. The collapse itself is the show, so effects stay inside the budget (`FxPlan`, docs/performance.md).

### UI

- **One font:** `BuilderSans` (Roblox's own), using 2 weights and 3 sizes only.
- **Cards:** white rounded cards (`UICorner` 16px) with soft shadows and generous padding. No borders, no gradients and no bevelled buttons.
- **At most 3 things on screen while playing:** a charge counter, a round timer, and DETONATE in the bottom-right thumb zone. Everything else (menus, shop, crew level) sits behind one small button.
- **Big touch targets:** at least 48px for anything you tap. DETONATE is the biggest thing on screen.
- **Motion:** every UI change animates in 0.15–0.25 s with ease-out (`TweenService`). Stars pop in one at a time on the results card.
- **Results card:** stars, one line of text ("Café saved!") and two buttons (Next site, Replay). Nothing else.
- **Built in code** (Rojo-synced `ScreenGui`s from a few small helper functions), so the whole UI stays consistent and lives in git.

### Performance budget (checked every site)

| Budget | Limit |
|---|---|
| Blocks per site | about 300 |
| Moving blocks at once | about 300, settling to under 50 within about 5 s |
| Particles per charge | 40 (up to 120 when three charges blast together) |
| Textures and meshes | none during the prototype |
| Target | 60 fps on a mid-range phone, smooth server with 8 players |

## Controls

| Platform | Control |
|---|---|
| Phone / tablet | Tap a block to plant or remove a charge, tap DETONATE, drag to orbit the camera |
| Computer | Click to plant, Space to detonate, right-drag to orbit |
| Console | Later, not in the first release |

## Why players come back

- **Crew level:** XP from every round unlocks new charge types (cutter, pusher, a delayed charge) and cosmetics (hard hats, hi-vis colours, charge trails).
- **Daily contract:** one hand-picked site per day with a bonus for 3 stars. It's the same for everyone, so friends can compare.
- **Site collection:** each site keeps your best star rating, and 3-starring all of them is the long-term goal.
- **Sandbox yard (later):** free-for-all demolition with every unlocked charge.

## Making money (after the game is fun, never pay-to-win)

- **Cosmetics:** hard hats, explosion effects and trails, sold as game passes or developer products.
- **"Extra charge" developer product:** gives one extra charge to the whole crew for one round. It helps everyone, so it feels generous, not unfair. At most one per round.
- **VIP pass:** double crew XP plus a VIP hard hat.

## Tech plan (Roblox)

- **Buildings:** prefab models of unanchored blocks joined by `WeldConstraint`s. Each block has a material (wood breaks easily, brick is heavy, steel never breaks). Budget: **about 300 blocks per site** to start. Measure server frame time in Studio and adjust.
- **Breaking** (built in week 1, tuned in Studio):
  1. Blocks within 4.5 studs of a charge are destroyed (pulverised), and the flash hides it.
  2. Welds within 6.5 studs are cut, and those loose blocks are thrown out of their building. Without this, cut blocks stay wedged under the building and hold it up.
  3. **Implosion rule:** anything still standing near a charge starts rotating over its base edge on the charge side, like a hinge, and gravity does the rest. Players learn "blast the side you want it to fall towards".
  4. While pieces fall, any chunk that suddenly slows down (it hit something) loses the welds on its lowest blocks, so buildings crumble on landing.
  - Roblox only regroups welded blocks one physics step after welds are cut, so the code waits a step before pushing anything.
  - Results vary a little between runs with the same charges (Roblox physics isn't exactly repeatable). Tune sites so a good plan clears the star threshold comfortably. Week 2 measured this: at a 50% bar the same plan scored 48–56%, so the bar is now 40% and the zone radius is 16 studs. Six rounds then scored 62–66%.
- **Slow motion:** dropped. Roblox can't slow down server physics. The camera shake and glow carry the moment instead.
- **Fairness and sync:** the server owns all debris physics (`SetNetworkOwner(nil)`), so every player sees the same collapse and nobody can push blocks from their device. Plans are sent with RemoteEvents, and the server checks every placement.
- **Clean-up:** blocks that settle are anchored, debris that leaves the site is removed, and each site is rebuilt from its prefab every round.
- **Scoring:** after things settle (no block moving for about 1.5 s, or 8 s at most), count blocks inside the target zone and check whether the protected building has moved.
- **Reuse:** progress saving uses `packages/server/PlayerData`, and round logic is a small server state machine (Lobby → Plan → Detonate → Score).

## Prototype scope (weeks 1–3)

**In:** 1 then 6 hand-built sites, one charge type, a shared plan/detonate/score round for 1–8 players, stars, and phone controls.
**Out:** progression, shop, daily contract, sandbox, art beyond coloured blocks.

## Milestones

1. **Week 1:** one tower collapses convincingly from server-owned charges, and it's playable on a phone in Studio's device emulator.
2. **Week 2:** the full round loop with 2–8 players (tested with Studio's multi-client test), plus scoring and stars.
3. **Week 3:** 6 sites. Playtest with 4–6 friends on the private experience. Use the go / no-go test in [choosing-a-game.md](../choosing-a-game.md).
4. **Weeks 4–5:** crew level, 2 new charge types, cosmetics, daily contract, analytics events.
5. **Week 6:** icon, thumbnails, description and the maturity questionnaire, then release publicly. Watch day-1 retention and session length in Creator Hub Analytics.

## Risks

| Risk | Mitigation |
|---|---|
| Too many physics blocks slow the server | Strict block budget per site, anchor blocks that settle, measure every site in Studio |
| Collapses look different on each player's screen | The server owns all debris, so clients only watch |
| Griefing: one player detonates early | Detonation only when everyone has planted or the timer ends, plus a vote-skip option |
| Physics trend fades | The puzzle and star goals stand on their own, so the game doesn't depend on the trend |
| Building sites takes too long | Make a simple site template (blocks on a grid) so a new site takes under 30 minutes |

## Decisions

- **Theme:** soft minimal, meaning a lightweight look with a beautiful, uncluttered UI (see "Look and feel").
- **Early detonate (Dan, 2026-12-01):** any one player pressing DETONATE ends planning (a 3-2-1 countdown still runs). This supersedes the "only when everyone has planted" griefing mitigation in the Risks table. `RoundShape` CustomField03 (`Pressed`) shows how often it happens; revisit if it dominates in servers with 2+ players.
- **Crews:** the people in the server for now. Private servers for friends can come after launch.
