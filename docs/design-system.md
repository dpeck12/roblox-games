# Design system

Written for: whoever builds UI or art for a Roblox game here, human or agent. Every rule is one a script can check.

Adapted from the browser-games design system (derive a look from rules, check it automatically). Roblox is smaller in scope: one game, one look, so there is no theme generator, only named tokens and checks. If a second game needs its own look, add a second `Theme` and keep the roles the same.

## Principle

Code reads **roles**, never raw hex or numbers. `Theme.colour.primary` says what it is for; the hex is one line in one file. That lets an agent make or change art by role and a script check it.

Source of truth: [games/topple-crew/src/shared/Theme.luau](../games/topple-crew/src/shared/Theme.luau). The look itself (soft minimal: flat pastel blocks, white cards, one bright colour) is in [games/topple-crew.md](games/topple-crew.md).

## Colour roles

| Role | Hex | Used for |
|---|---|---|
| `surface` | `#FFFFFF` | Cards and chips |
| `text` | `#2B2D33` | Body text and titles |
| `textMuted` | `#6B7280` | Secondary text (4.8:1 on surface) |
| `primary` | `#FF6A3D` | The one bright colour: DETONATE, charges, stars. Nothing else is this colour |
| `onPrimary` | `#2B2D33` | Label on `primary` |
| `track` | `#E3E0D9` | Empty dots and stars. Decorative, exempt from contrast |
| `wood` `brick` `steel` | `#E9C99A` `#E88F7E` `#7D94B5` | Block materials: breaks easily, heavy, never breaks |
| `ground` `target` `cafe` | `#F4F1EA` `#8FD6B4` `#F6D776` | Ground, target zone, protected building |

**Found by the checks:** white on the orange `primary` is 2.85:1, so the DETONATE label is now dark (`onPrimary`, 4.8:1). The old muted grey `#8A8F99` was about 3.3:1 on white and is now `#6B7280`. Both would have passed by eye.

## Type, space, shape

| Token | Values |
|---|---|
| `Theme.textSize` | title 28, heading 22, body 18, caption 14 (px). One font, `BuilderSans`, Bold and Medium only |
| `Theme.space` | xs 4, sm 8, md 14, lg 24 |
| `Theme.radius` | card 20, pill fully round |
| Motion | 0.15 to 0.25 s ease-out; stars pop in one at a time |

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
3. Build UI through the helpers in `Ui.luau` (`card`, `label`, `padding`) so shadows, radii and fonts stay consistent.
4. Run the [device matrix](display-testing.md) after any UI change. It must report 0 failing.
5. Meaning is never colour alone: pair colour with text, an icon or a shape (the café is also a different shape, DETONATE is also labelled).
6. World parts: `SmoothPlastic`, no textures or meshes in the prototype, colours from the material roles.

## Not yet covered

- **Thumbnail and icon rules** (the game's icon and 3 or more thumbnails drive clicks on Roblox; the browser-games repo found cover art drives plays on itch). Needs a size, a text-size and a look-alike check against other games.
- **Material distinctness for colour-blind players.** Wood, brick and steel are told apart by hue and lightness; not checked under colour-blind simulation.
- **World and character art rules** (scale, silhouette, outline), which matter for agent-made art.
- **A second look.** One theme only for now.
