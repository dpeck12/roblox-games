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
| 11 | **The countdown builds**: each count swells and whitens the charge markers, adds a low rumble sound and a small camera shake, all under a third of a blast's | `Effects.anticipate`, `Sfx.rumble`, `FxPlan.anticipation` | `FxPlan_Test`, `SfxPlan_Test`; Play check |
| 12 | **A perfect round is celebrated**: on 3 stars, 30 confetti pieces fall (opaque, once, no flash) and two higher chimes follow the third star | `Ui.confetti`, `Sfx.fanfare`, `FxPlan.confettiPieces`, `SfxPlan.fanfare` | `FxPlan_Test`, `SfxPlan_Test`; the matrix skips the confetti layer (decoration) |
| 13 | **Phones answer in the hand**: a short pulse on plant, remove, detonate, each tick and each star, and a blast pulse that grows with charges | `Haptics`, `FxPlan.haptics`, `FxPlan.blastHaptic` | `FxPlan_Test` (every pulse is short and in range). Cannot be felt in Studio |
| 14 | **The crew looks like a crew**: every avatar is stripped of clothing and accessories and takes the palette (orange torso and legs, sand head and arms) | `server/Crew.luau` | `Crew_Test` |

## Adding something new

1. Say which rule it follows, or add a rule here first.
2. Give it a picture and a sound, and put the numbers in a plan module (`FxPlan`, `SfxPlan`) so a unit test can hold them.
3. If it moves, animate it with a `Theme.motion` token. If it costs particles, keep the budget.
4. Run the unit tests and the device matrix, play a round, and update this table.

## Checked in Play (3 Dec 2026, Studio, one player, #46)

A bot played rounds with the guide plan. Countdown: charge markers grew from 1.6 to 1.86 studs at the first count and 2.13 at the second, turning from orange (`ff825d`) towards white (`ff9b7d`), with a camera rumble of 0.035 to 0.065 studs and back to exactly 0 after the blast. Results: 3-star rounds showed the confetti layer with 30 pieces, 2-star rounds none, and the layer was gone after 3 s. Avatar: no shirt, pants or accessory, torso `ff6a3d`, head `e9c99a`. No errors or warnings on server or client. Device matrix: 162 checks, 0 failing, with a new confetti state. Edit-mode caveat: the matrix must `require` fresh clones of any module it reads that changed (the Ui, Theme, FxPlan, Config) or it audits a stale copy.

## Not yet there

- **A camera pull-back during the countdown.** The countdown now swells the markers and rumbles; the camera does not move back.
- **A crew-wide moment.** Confetti and a fanfare play for everyone who sees a 3-star result, but nothing names the crew.
- **Music**, and any way to mute it (#50).
- **A feel check on a real phone** (haptics included). Built 3 Dec 2026 and unit-tested only for the numbers; whether the rumble, the confetti and the pulses *feel* right needs a person, and haptics cannot run in Studio. The avatar restyle is also unseen by eye.
