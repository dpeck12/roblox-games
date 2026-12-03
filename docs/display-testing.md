# Display testing

Written for: whoever builds or changes UI in a Roblox game here and wants to know it works on every screen size without picking up a phone.

The HUD is mounted on a list of simulated devices, in every HUD state, and checked automatically by `UiAudit`. It catches off-screen UI, text under the size floor, cut-off text, tap targets that are too small or too close to the screen edge, overlaps and low contrast. It does not replace a real phone for feel; see [Limits](#limits). The same idea as the browser-games repo's Playwright display tests, built on Studio's Device Simulator.

## Run it

1. Open the place in Studio with the game's code in it (Rojo connected: `rojo serve games/topple-crew --port 34873`, then Plugins, Rojo, Connect).
2. Run [tools/device-matrix.luau](../tools/device-matrix.luau) in **Edit** mode: paste it in the command bar, or ask Claude to run it through the Studio connector (`execute_luau`, Edit).
3. Read the report. Each line is `PASS` or `FAIL` for one device, orientation and HUD state, with one indented line per issue. The first line is the totals. The viewport is reset to default at the end.

It takes about 40 seconds for 9 devices and 9 states (162 checks, 0 failing on 1 Dec 2026).

**Leftover HUDs.** If a run errors part-way, the HUD it mounted stays in `StarterGui` and Studio saves it into the place, so a published build shows a stray results card (found 3 Dec 2026). The runner now clears any `Hud` in `StarterGui` before and after; if you write your own run, check `StarterGui` is empty before publishing.

**Edit mode caches modules.** Requiring `Ui` again in the same Studio session returns the old copy after you change it, so a new `Ui` function shows as nil. Require a clone instead: `local m = ...Client.Ui:Clone(); m.Parent = ...Client; local Ui = require(m)`, and destroy it at the end.

## What is checked

| Rule | Fails when |
|---|---|
| `offscreen` | A visible element reaches outside the screen (only the top-most element is reported) |
| `edge` | A tappable element is closer than 8 px to the screen edge |
| `text-size` | Text is under 14 px |
| `text-fit` | Text is cut off (`TextFits` is false) |
| `tap-size` | A button is under 48 px on either side |
| `overlap` | Two tappable elements overlap, or two cards overlap |
| `contrast` | Text against its nearest solid background is under 4.5:1 (3:1 at 24 px and up) |
| `THEME` | A colour pair the design relies on fails contrast (`Theme.checkTheme`) |

The limits live in `Theme.min` ([Theme.luau](../games/topple-crew/src/shared/Theme.luau)); change them there, not in the audit.

To skip a rule on one element (for example decorative empty stars), set the attribute `AuditSkip` to a comma list of rules or `"all"`. Say why in a comment next to it.

## Devices

The list is `DEVICES` at the top of the runner. Names are the display names from `StudioDeviceSimulatorService` (ids are internal and change). Current set:

| Device | Viewport | Why |
|---|---|---|
| iPhone 7 | 666 x 374 | Smallest iPhone still in use |
| Samsung Galaxy A06 | 705 x 338 | Low-end Android, the shortest screen in the list |
| iPhone 16 | 733 x 391 | Common notched phone |
| iPhone 17 Pro | 750 x 381 | Current phone |
| iPhone 16 Pro Max | 830 x 439 | Largest phone |
| iPad 10th Generation | 1179 x 819 | Tablet |
| Average Windows | 1365 x 768 | Laptop |
| HD 1080 | 1919 x 1079 | Desktop |
| Xbox One | 1919 x 1079 | Console (not a launch target; catches large-screen scaling) |

Portrait runs only if `StarterGui.ScreenOrientation` allows it. Topple Crew is `Sensor` (both orientations, see [portrait.md](portrait.md)), so the runner checks every device in landscape and portrait. Desktop profiles cannot rotate and stay landscape (the simulator refuses; wrap that in the runner if it shows as an error).

To add a device, add its name to `DEVICES`. To add a HUD state (a new panel, a new status line), add an entry to `STATES` that drives the real `Ui` api the way `init.client.luau` does, and a `settle` time if it animates.

## How it works, and what to know

- `Ui.mount(onDetonate, parent)` takes an optional parent. The runner passes `StarterGui`, so the real HUD builds in Edit mode and `AbsolutePosition` and `AbsoluteSize` are readable there. In Play mode they are not available to `execute_luau`, which is why the matrix does not play the game.
- `StudioDeviceSimulatorService` setters fail in a Play session, so the device is always set in Edit mode.
- Fades and pop-ins must finish before the audit looks, or sizes read as 0. States that animate carry a `settle` time (results card: 1 s).
- The first run caught nothing real on the HUD, and a test of the audit itself (a 30 px button, white label on orange, a chip pushed off the top, 10 px text) caught all four with the right numbers. Re-do that negative test if you change the audit.
- The HUD uses `ScreenInsets = DeviceSafeInsets`, so notches and home bars are handled by the engine; the `edge` rule is the safety net.

## Limits

Emulation cannot tell you:

- how touch feels (latency, missed taps, accidental drags, thumb reach on a real hand)
- the 3D scene: the camera, the tower and the target zone are not in the audit, only 2D UI
- real GPU, memory and heat on a phone, or frame rate with eight players
- Roblox's own top bar and chat on a real device (the simulator shows them but the audit ignores them)

Those stay on a real phone and a two-player Studio test; they are on the roadmap as `needs-human` items.

## Known problems

None open. When one is found and not fixed straight away, give it a GitHub issue and list it in the roadmap with the issue number; do not silence it with `AuditSkip`.
