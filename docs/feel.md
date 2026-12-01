# Feel

Written for: whoever adds an interaction, an effect or a sound to Topple Crew. Part of the [design system](design-system.md); the research behind it is in [learn/21-game-design-principles-roblox.md](learn/21-game-design-principles-roblox.md) (principle 6, juice and feel; most of its claims are opinion, which it says).

Feel is what the player notices without being able to say why: the click when a charge goes in, the weight of the collapse, a result that explains itself. It is built from small, consistent rules, so each can be checked.

## Rules

| # | Rule | Where it lives | Checked by |
|---|---|---|---|
| 1 | **Every tap answers inside 100 ms**, before the server confirms: a ghost charge, a click | `Effects.pendingPlant`, `Sfx.plant` (#13, #40) | Real clicks under the 3G preset ([testing.md](testing.md)) |
| 2 | **Every important event has a picture and a sound together**: plant, remove, DETONATE, each countdown number, the blast, each star | `Effects`, `Sfx`, `SfxPlan` | `SfxPlan_Test` (every event has a sound); Play check that each plays once |
| 3 | **Pitch carries meaning**: countdown ticks rise 3, 2, 1; star chimes rise per star; the blast is louder with more charges | `SfxPlan.tickSpeed`, `starSpeed`, `blastVolume` | `SfxPlan_Test` |
| 4 | **The payoff scales with the player's effort**: more charges shake harder and throw more dust, inside the particle budget | `FxPlan` | `FxPlan_Test` (at most 40 particles per charge, 120 per blast) |
| 5 | **No flashing**: shake and a small field-of-view punch, never a screen flash | `Effects.blast`, `FxPlan` | Review ([visual-review.md](visual-review.md)) |
| 6 | **Every state change animates** with a `Theme.motion` token: `quick`, `pop` or `pulse` | `Ui.luau`, `Theme.motion` | `Theme_Test` (durations in range) |
| 7 | **A result says why**: one line naming the next thing that would add a star | `ResultText` | `ResultText_Test` |
| 8 | **A new player is guided, once**: outlined blocks, then a pulsing DETONATE, gone after the first scored round | `Guide`, `Ui.setDetonatePulse` | `Guide_Test`; the plan beat four others in a measured test (#44) |
| 9 | **Ready and disabled look different, and both are readable** | `Theme.colour.disabled` | `Theme_Test` (10:1 label) |
| 10 | **The effect never costs the round**: audio and effects are protected calls, and the server owns all physics | `Sfx.play`, `Demolition` | Play check |

## Adding something new

1. Say which rule it follows, or add a rule here first.
2. Give it a picture and a sound, and put the numbers in a plan module (`FxPlan`, `SfxPlan`) so a unit test can hold them.
3. If it moves, animate it with a `Theme.motion` token. If it costs particles, keep the budget.
4. Run the unit tests and the device matrix, play a round, and update this table.

## Not yet there

- **Anticipation before the blast.** The countdown ticks, but nothing builds: no rumble, no charge glow rising, no camera pull-back.
- **A reward moment on a 3-star result.** Stars pop in one by one with rising chimes; there is no confetti or crew-wide moment (the design doc promised confetti).
- **Haptics on phones** (`HapticService`).
- **Music**, and any way to mute it.
- **The avatar.** Players see the default Roblox character standing in the field, which does not match the soft toy-model look.
- **A feel check on a real phone.** The simulator sends perfect clicks and does not play sound through a phone speaker.
