# UI, input and mobile

Written for: whoever builds or changes the HUD or controls and wants to know what Roblox gives you and what phones limit. Checked against Roblox's Creator Hub on 1 Dec 2026. The repo's own rules are in [../design-system.md](../design-system.md), [../display-testing.md](../display-testing.md) and [../portrait.md](../portrait.md); this page is the engine side.

## Where UI lives

- A **ScreenGui** draws 2D UI over the game. Put it in `StarterGui` and Roblox copies it into each player's `PlayerGui` (and again on respawn unless `ResetOnSpawn = false`).
- `ResetOnSpawn` defaults to true. Setting it false only works when the gui is a direct child of StarterGui, not inside a Folder there.
- `DisplayOrder` layers several ScreenGuis: higher number in front.
- `ZIndexBehavior = Sibling` (Topple Crew uses it) makes layering follow siblings rather than parent-above-child.
- UI scripts are LocalScripts. The server never sees the UI.

In Topple Crew the HUD is built in code by `Ui.mount` in `src/client/Ui.luau`, parented to the local player's `PlayerGui` (or `StarterGui` when the device matrix audits it in Edit mode). Only `ScreenOrientation = Sensor` is set in the project file.

## Safe areas and the top bar

`ScreenGui.ScreenInsets` decides how much of the screen the gui keeps clear of:

| Value | Number | Meaning |
|---|---|---|
| `None` | 0 | Not defined on the pages read |
| `DeviceSafeInsets` | 1 | Not defined on the pages read. Name suggests notches and rounded corners |
| `CoreUISafeInsets` | 2 | Default. Roblox: inside the core UI safe area, clear of the top bar buttons and other screen cutouts. Recommended for interactive UI |
| `TopbarSafeInsets` | 3 | Not defined on the pages read |

**Check for this repo:** `Ui.luau` sets `DeviceSafeInsets` with the comment "keep the HUD out of notches, rounded corners and home bars". Roblox recommends `CoreUISafeInsets` for interactive UI because it also clears the top bar buttons (menu, chat). The HUD's status chip is pinned top centre, close to where the top bar controls can sit (where exactly they sit per device is not on the pages read). The device matrix reports 0 failing, but the Device Simulator page read does not mention emulating notches or safe areas, so a real phone check is still the only proof. Tracked as needing a person (docs/portrait.md "not checked").

## Sizing: scale, offset, anchors

- `UDim2` has two parts per axis: **Scale** (a share of the parent, 0 to 1) and **Offset** (pixels). They add.
- `AnchorPoint` (0 to 1) says which point of the object sits at Position. (0.5, 0) pins the top centre, as the status chip does.
- Scale adapts to screen size, offset does not. A mix is normal: scale for layout, offset for fixed things like a 48 px tap target.

| Object | Does | Notes |
|---|---|---|
| `UIListLayout` | Rows or columns of siblings. `FillDirection`, `Padding`, `SortOrder`, alignment, `Wraps` | Overrides sibling Position (and sometimes Size). Padding is between items only |
| `UIPadding` | Space inside the edges | Use it for outer margins |
| `UIFlexItem` and flex on a list layout | `Fill`, `Grow`, `Shrink`, `Custom` | Slight cost, use when needed |
| `UISizeConstraint` | `MinSize`, `MaxSize` | Overrides a layout's control of size. Topple Crew caps the contract line at 420 px width |
| `UIAspectRatioConstraint` | Fixed width to height ratio | Default 1 |
| `UITextSizeConstraint` | `MinTextSize`, `MaxTextSize` | Roblox advises against a minimum below 9 (this repo's floor is 14 px) |
| `UIScale` | Multiplies size, including children and UIStroke/UICorner | Topple Crew uses it for button press and star pop animation |
| `UIGridLayout`, `UITableLayout`, `UIPageLayout` | Grids, tables, pages | Not used yet |
| `AutomaticSize` | Object grows to fit its content | Used in `Ui.luau` on text rows so content sets the width. The pages read do not describe it, so verify behaviour in Studio |

## Input: three ways to read it

| Tool | Good for | Notes |
|---|---|---|
| `UserInputService` | Raw events: `InputBegan`, `TouchTapInWorld`, `TouchTap`, gestures `TouchSwipe` and `TouchPinch`, `PreferredInput` | The handler gets `processed`; ignore input the UI already used |
| `ContextActionService` | Named actions with priority and an on-screen touch button | `BindAction(name, fn, createTouchButton, ...inputs)`, `BindActionAtPriority`, `UnbindAction`, `SetPosition/SetTitle/SetImage`. Return `Sink` (or nothing) to stop later handlers, `Pass` to let them run |
| Input Action System | Map actions ("jump", "shoot") to many inputs, including virtual buttons | Roblox's current pitch for cross-platform. Not used in this repo |

`UserInputService.PreferredInput` is `Touch`, `Gamepad` or `KeyboardAndMouse`. Connect to `GetPropertyChangedSignal("PreferredInput")` to switch prompts when the player changes device ("Pinch" on touch, a key on keyboard, a face button on pad).

What Topple Crew does (`init.client.luau`):

- `UserInputService.InputBegan`: mouse button 1 plants (`tryPlant`), Space detonates. Both skip `processed` input.
- `UserInputService.TouchTapInWorld`: a tap that no UI used plants. This is how phone players play.
- `tryPlant` casts a ray from the tap with `camera:ScreenPointToRay`, excludes the character, and only acts on a hit part that has the `Role` attribute. The server then validates again (doc 01).
- No gamepad path and no `ContextActionService`. The design doc says console is "later". The cheapest start is a `ContextActionService:BindAction` for detonate with a touch button, which would also give phones a second route if the HUD button is hard to reach.

## Orientation

`StarterGui.ScreenOrientation` options: `LandscapeSensor` (default), `Sensor`, `LandscapeLeft`, `LandscapeRight`, `Portrait`. Upside-down portrait is not supported. `PlayerGui.ScreenOrientation` changes it in play and `PlayerGui.CurrentScreenOrientation` reports it. Topple Crew uses `Sensor` and reframes the camera when `ViewportSize` changes (`Framing.startZoom`, doc `portrait.md`).

## Testing without a phone

| Tool | Gives you | Does not give you |
|---|---|---|
| Studio Device Simulator (File, Beta Features, "New Device Simulator", restart Studio) | Screen size, pixel density, on-screen keyboard, touch (Alt-drag pinch), rotate, Phone/Desktop/Console/Headset presets (Flagship, Mid-range, Entry level phones) | Page makes no claim about memory, speed or safe-area accuracy. Roblox says elsewhere it is not accurate for memory |
| Network Simulator (Studio settings) | Latency, jitter, loss | Real mobile networks. `testing.md` found it caps loss at 0.5% here |
| Server and Clients test (up to 8 clients) | Several players locally | A real phone's thumb reach |
| Repo's device matrix (`tools/device-matrix.luau`, `Kit.UiAudit`) | 5 devices, both orientations, off-screen, edge, text size, tap size, overlap and contrast checks | Anything needing a real GPU or finger |

## What phones constrain

| Constraint | What it means for design |
|---|---|
| Small, tall screens | Few things on screen. Topple Crew's rule of 3 HUD items is right |
| Thumbs cover the screen | Put actions in thumb zones, keep taps forgiving. This repo's floor: 48 px targets, 14 px text, 8 px from the edge |
| Notches and home bars | Insets above, and test on a device |
| Memory | Low-end phones can crash from out-of-memory; Studio memory proves nothing |
| Latency 100 to 300 ms typical | Show feedback at once (ghost charges), let the server confirm |
| Touch has no hover | Never hide information behind a hover state |
| Haptics | `HapticEffect` with a `Type` such as `UIClick` or `GameplayCollision`, then `Play()`. Supported on most iPhone, Pixel and Galaxy phones. Cheap feel-good for DETONATE |
| Motion sensors | `AccelerometerEnabled`, `GyroscopeEnabled` exist; not needed here |

Roblox's adaptive design page gives no pixel minimums or safe-area numbers (the 48 px and 14 px floors in this repo come from the design system, not from Roblox).

## Sources

- https://create.roblox.com/docs/ui/on-screen-containers
- https://create.roblox.com/docs/ui/position-and-size
- https://create.roblox.com/docs/ui/size-modifiers
- https://create.roblox.com/docs/ui/list-flex-layouts
- https://create.roblox.com/docs/reference/enums/ScreenInsets
- https://create.roblox.com/docs/input
- https://create.roblox.com/docs/input/mobile
- https://create.roblox.com/docs/reference/engine/classes/UserInputService
- https://create.roblox.com/docs/reference/engine/classes/ContextActionService
- https://create.roblox.com/docs/studio/device-simulator
- https://create.roblox.com/docs/studio/testing-modes
- https://create.roblox.com/docs/production/publishing/adaptive-design
- https://create.roblox.com/docs/performance-optimization/design

Checked: 2026-12-01
