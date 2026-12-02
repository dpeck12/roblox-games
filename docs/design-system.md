# Design system

Written for: whoever builds UI or art for a Roblox game here, human or agent. Every rule is one a script can check.

Adapted from the browser-games design system (derive a look from rules, check it automatically). Roblox is smaller in scope: one game, one look, so there is no theme generator, only named tokens and checks. If a second game needs its own look, add a second `Theme` and keep the roles the same.

## Principle

Code reads **roles**, never raw hex or numbers. `Theme.colour.primary` says what it is for; the hex is one line in one file. That lets an agent make or change art by role and a script check it.

Source of truth: [games/topple-crew/src/shared/Theme.luau](../games/topple-crew/src/shared/Theme.luau). The look itself is in [games/topple-crew.md](games/topple-crew.md): a soft, pastel toy-model world and, since 2 Dec 2026, a chunky game HUD (deep navy panels with a dark outline and a solid lip, Fredoka One, one orange accent, gold stars). The first HUD was white cards on a soft shadow; Dan said it "looks like a powerpoint presentation, it must look cooler".

## Colour roles

| Role | Hex | Used for |
|---|---|---|
| `panel` | `#222B45` | The HUD's deep navy panels: status chip, contract line, results card |
| `panelLip` | `#121829` | The solid edge under a panel, and the outline round every card and button |
| `onPanel` `onPanelMuted` | `#FFFFFF` `#C9D0E6` | Text on a panel (14:1 and 9:1). Never `text` on a panel |
| `trackOnPanel` | `#465177` | Empty charge dots and stars on a panel. Decorative |
| `star` | `#FFC83D` | Earned stars (3:1 or more on a panel) |
| `primaryLip` `disabledLip` | `#B8431B` `#B5B0A3` | The darker edge under DETONATE, ready and disabled |
| `surface` | `#FFFFFF` | Plain white; no longer used by the HUD (kept for `Config.COLOURS.card`) |
| `text` | `#2B2D33` | Dark text on a light fill (the disabled DETONATE, world checks) |
| `textMuted` | `#6B7280` | Secondary text on a light fill (4.8:1 on surface) |
| `primary` | `#FF6A3D` | The one bright colour: DETONATE, charges. Nothing else is this colour (stars are `star` gold) |
| `onPrimary` | `#2B2D33` | Label on `primary` |
| `track` | `#E3E0D9` | Empty dots and stars. Decorative, exempt from contrast |
| `wood` `brick` `steel` | `#E9C99A` `#E88F7E` `#7D94B5` | Block materials: breaks easily, heavy, never breaks |
| `ground` `target` `cafe` | `#F4F1EA` `#8FD6B4` `#F6D776` | Ground, target zone fill, protected building |
| `disabled` | `#E3E0D9` | A pale control that cannot be used now (label `text`, 10:1). The HUD's DETONATE uses `disabledOnPanel` instead; never a faded `primary` |
| `disabledOnPanel` | `#4A5578` | DETONATE while it cannot be pressed: dark slate with a white label (7.5:1) and a `panelLip` edge. The pale grey version looked dead |
| `targetEdge` | `#1F8A68` | The ring at the target's scoring edge, 3.8:1 on the ground |
| `dust` | `#C4BDB0` | Dust clouds. The ground's own colour would vanish against the ground |

**Found by the checks:** white on the orange `primary` is 2.85:1, so the DETONATE label is now dark (`onPrimary`, 4.8:1). The old muted grey `#8A8F99` was about 3.3:1 on white and is now `#6B7280`. Both would have passed by eye.

**Found on 1 Dec 2026 (numbers, then a screenshot of the HUD):** the target zone fill was 1.35:1 against the ground, so the one thing a player aims at was nearly invisible (now a 3.8:1 ring at the scoring edge, with the fill inside it); the disabled DETONATE was the orange faded to 45%, which put its label at 1.62:1 (now grey with the normal dark label, 10:1); and Roblox's own top bar (menu, chat, headset) covered the left of the status chip on a narrow window, because `ScreenInsets` was `DeviceSafeInsets` (now `CoreUISafeInsets`). The café is 1.25:1 against the ground and is still open (see the end of this page).

## Type, space, shape

| Token | Values |
|---|---|
| `Theme.textSize` | title 28, heading 22, body 18, caption 14 (px). One font, Fredoka One (`Font.fromEnum(Enum.Font.FredokaOne)`, one weight, so hierarchy is size and colour). It was `BuilderSans`; the HUD looked like a slide deck |
| `Theme.space` | xs 4, sm 8, md 14, lg 24 |
| `Theme.radius` | card 20, pill fully round |
| `Theme.motion` | `quick` 0.2 s Quad out (changes), `pop` 0.25 s Back out (things arriving, stars one at a time), `pulse` 0.6 s Sine in-out, repeating ("press this"). Build a `TweenInfo` from these; never write a duration in UI code |
| `Theme.elevation` | A card sits on a solid lip, 6 px of it showing, fully opaque: a chunky button-like edge, not a soft shadow |
| `Theme.stroke` | Outline round cards 3 px, round buttons 4 px (`panelLip` colour) |

## Hard minimums (`Theme.min` is the kit's `Limits`, shared by every game; enforced by [UiAudit](display-testing.md), see [kit.md](kit.md))

| Rule | Limit |
|---|---|
| Text the player reads | 14 px or more |
| Anything you tap | 48 x 48 px or more; DETONATE is the biggest thing on screen (128) |
| Text contrast | 4.5:1 (3:1 at 24 px and up) |
| Tappable UI from the screen edge | 8 px or more |
| While playing | At most three things on screen: status chip, charge dots, DETONATE |

## Rules for agents making UI or art

1. Pick a role. If none fits, add a role to `Theme` first and say why; do not write a hex in a script.
2. Use the type scale and spacing tokens. A new size needs a new token.
3. Build UI through the helpers in `Ui.luau` (`card`, `label`, `outline`, `wash`, `padding`) so lips, outlines, radii and fonts stay consistent. A card's fill is a token, its `Lip` the darker token under it.
4. Run the [device matrix](display-testing.md) after any UI change. It must report 0 failing.
5. Meaning is never colour alone: pair colour with text, an icon or a shape (the café is also a different shape, DETONATE is also labelled).
6. World parts: `SmoothPlastic` by default, no custom textures or meshes, colours from the material roles. Real Roblox materials are allowed where they make the world richer, tinted by the same colours: `Brick` and `WoodPlanks` on the tower's bands, `Plastic` on the café, `Concrete` on the pad, `Grass` on the lawn and hills. The material is looks only; the physics is `CustomPhysicalProperties`, so the collapse does not change.
7. A card's outline is drawn outside its frame and a `CanvasGroup` clips anything outside it, so `card()` makes the group bigger than its surface by the outline and the lip (the first version clipped DETONATE's outline flat). Size a bar to its text with `textWidth`; never a fixed width.

## World legibility

Things in the world a player must see are held to a contrast floor against the ground, checked in `Theme.pairs` (the unit test `the shipped theme has no contrast failures` fails if one is broken):

| Thing | Floor | Why |
|---|---|---|
| Target ring (`targetEdge`) | 3:1 | 3:1 is the floor for non-text graphics; it is what you aim at |
| `steel`, `brick` | 2.5:1, 2:1 | The materials you plant on |
| `dust` | 1.5:1 | Shaded and moving, so a lower bar; the ground's own colour would be 1:1 |
| `text` on `ground` and on `disabled` | 4.5:1 | Anything readable |

A tower must be at least twice as tall as it is wide, or it collapses in place and nobody can win the site (`Site_Test`, found on Wide in #44).

## The world is a diorama, not a floor

On 2 Dec 2026 Dan said the background was "barren and infinite looking": one pale 512-stud slab, heavy haze and the default sky. The world is now framed so it has an edge and a horizon:

| Layer | What | Where it lives |
|---|---|---|
| Pad | A 220-stud pale square (`ground`) where all play happens, with a low `curb` around it | `Site.buildWorld` |
| Lawn | A 1200-stud `lawn` slab 0.3 studs below the pad; the only scenery part that collides | `Site.buildWorld` |
| Floor | On the pad itself: concrete material, a checkerboard of 50 flat `tile` squares (every other 20-stud cell, so the play area is not one plain colour), a grid of 22 `paving` lines 1 stud wide between them, a 30-stud `dirt` foundation under the tower, up to 14 `lawn` grass patches toward the edge, 8 stacks of 3 `crate`s and 10 striped `steel` barriers near the edge. Flat or low, `CanCollide` off | `ScenePlan.paving/dirt/patches/props`, `Site.buildFloor` |
| Hills | Two rings: 20 near hills (alternating `hill` and the bluer `hillFar`) and 16 taller, paler `hillMist` hills behind them, so the horizon has depth | `ScenePlan.hills` |
| Plants | About 165 trees in 14 groves (round trees and pines, 14 to 32 studs), 130 bushes thickest against the pad, 160 flowers in four colours | `ScenePlan.trees/bushes/flowers` |
| Extras | 2 ponds (`water`), 12 clouds of four puffs each, 16 distant buildings (`town1` to `town3`) | `ScenePlan`, built by `Site.buildScenery` |
| Air | Atmosphere density 0.22 and haze 0.5 (was 0.32 and 0.8), so the far hills read instead of whiting out | `default.project.json` |

Rules: scenery is anchored, never collides, never answers a query and casts no shadow; nothing sits inside 135 studs of the tower (the site, the spawn and the camera's start are in there); low things (bushes, flowers) may come as close as 118 studs to make a lush border but never onto the pad, and nothing grows in a pond; the part budget is 900 (`ScenePlan.PART_BUDGET`; it uses about 810, all anchored); scenery colours are soft and low-contrast so the tower and target stay the loudest things. `ScenePlan_Test` and the world test in `Site_Test` hold all of this, and `Theme.pairs` keeps the pad distinct from the lawn and the tower's brick distinct from the hills and buildings behind it.

The first screenshot of the real game (Dan pasted it on 2 Dec 2026; no capture tool could show the 3D view) showed the sky, clouds, hills, trees, bushes and target ring working, and the pad itself as a vast empty pale floor ("quite barren and bare"). The floor layer above is the answer. Floor decoration keeps out of the play area (`ScenePlan.PLAY_RADIUS`, 78 studs from the tower; the farthest target or café is about 56), at least 20 studs from the spawn and from where the camera starts, and on the pad; `ScenePlan_Test` holds all three.

Also visible in that screenshot, not yet acted on: the camera starts close, so a Skyline tower runs off the top of the screen and the top cards sit over it. That is a framing question (`Framing`, `Config.SITE_SPAN`, [portrait.md](portrait.md)), separate from the look of the world.

Dan's follow-up the same day: "better, but can the background be more luscious". That added the second hill ring, groves, pines, bushes, flowers, ponds and clouds, and a unit-test floor on the counts (at least 120 trees, 100 bushes, 100 flowers) so a later trim cannot quietly make it bare again.

Checked by measurement, not by eye: from the camera's start point on the client, 12 hills, 104 tree canopies, 44 bushes, 75 flowers, 6 buildings and 9 cloud puffs project on screen, and their tops sit above the pad's far edge, so the horizon is filled. Server heartbeat stayed at 0.2 ms with about 58,000 instances in the Studio session. Not yet checked by eye (see below).

## Effects, sound and feel

How big the blast effects are, and how many particles they may use, is `FxPlan` (at most 40 particles per charge and 120 per blast; flash-free; shake and field-of-view punch scale with charges). Which sound plays for what, and where each id comes from, is `SfxPlan` ([sound.md](sound.md)). The rules for making the game feel good are in [feel.md](feel.md).

## Safe areas

Roblox draws its own top bar over a game. HUD `ScreenGui`s use `ScreenInsets = CoreUISafeInsets`, which keeps content clear of that bar and of notches and home bars. A HUD element that is not inside the safe area can be covered on some phones, so the device matrix checks the layout on nine devices in both orientations. The device simulator does not draw the real top bar, so a final look on a real phone is still worth ten minutes ([learn/07-what-claude-can-test.md](learn/07-what-claude-can-test.md)).

## Looking at it

Numbers say a screen is legal and readable; they do not say it looks good. Use [visual-review.md](visual-review.md): four scores (hierarchy, depth, cohesion, polish) from real screenshots, each with a line of evidence. Screenshots through the Studio connector sometimes stop refreshing the 3D view (the HUD stays, the world is frozen or blank; seen 1 Dec 2026), so check that two captures differ before trusting them.

## Not yet covered

- **The café's legibility.** Butter yellow on the ground is 1.25:1, and yellow cannot reach a useful ratio on a pale ground without turning orange. Needs a marker, not a colour change: a "keep clear" ring or outline like the target's, checked by looking at it.
- **The HUD after the second round of feedback has been through the matrix (162 checks, 0 failing) but only Dan has seen it.** The status chip is now 260 px wide (was 340) and the daily line 177 (was about 420), each as wide as its text; DETONATE's outline sits inside its card. The new block, floor and lawn materials (`Brick`, `WoodPlanks`, `Concrete`, `Grass`) were chosen without seeing them: tint and texture scale are guesses until a screenshot confirms them.
- **A visual review of the world.** Never done: the world has not been scored with [visual-review.md](visual-review.md) because the screenshots stopped refreshing (the 3D view came back blank white again on 2 Dec 2026). The scenery ring was added the same day and is only checked by projecting it through the camera, not by eye. Whether the haze still hides the far hills or the tower is unverified. The sky is still Roblox's default.
- **Thumbnail and icon rules** (the game's icon and 3 or more thumbnails drive clicks on Roblox). Needs a size, a text-size and a look-alike check against other games.
- **Material distinctness for colour-blind players.** Wood, brick and steel are told apart by hue and lightness; not checked under colour-blind simulation.
- **Character and world art rules** (scale, silhouette, outline). The player avatar is the Roblox default and has no role in the look.
- **A second look.** One theme only for now.
