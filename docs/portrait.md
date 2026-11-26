# Portrait support

Written for: whoever decides how Topple Crew handles phone orientation, or changes the camera or HUD. Decision record for issue #10, 26 Nov 2026.

## Decision

**Topple Crew supports both orientations** (`StarterGui.ScreenOrientation = Sensor`, set in `default.project.json` and in the place). Landscape behaves exactly as before; portrait now works.

## Why, and what was not known

- **No data on how many Roblox players use each orientation.** The issue assumed portrait is the most common phone orientation; I searched and found no published split. What Roblox documents: more than half of sessions are on mobile, experiences default to landscape (`LandscapeSensor`), and portrait is an option developers can enable. So the choice rests on cost and fit, not on a share of players.
- **Cost was small.** Tested by switching the place to `Sensor` and running the device matrix in portrait on six phones and a tablet: the HUD was fine on every device except the daily contract line, which was 420 px wide on phones narrower than that. That is a one-line fix. The real problem was the 3D view (below).
- **Fit is good.** The game is tap to plant and DETONATE; it barely needs the joystick, so holding a phone upright in one hand is a natural way to play it.
- **Easy to undo.** If real players turn out to prefer landscape, set the property back to `LandscapeSensor` in `default.project.json` and in the place. Nothing else depends on it.

## What was wrong in portrait, and the fix

Roblox's camera field of view is vertical. At the default start distance (60 studs) a phone held sideways shows about 160 studs across the screen, but held upright only about 43. A site is about 62 studs from the tower to the far edge of the farthest target zone, so in portrait the target zone was cut off at the screen edge (32 of 277 site parts off screen on the Skyline site) and the tower ran off the top.

The fix is `Framing.startZoom` ([Framing.luau](../packages/shared/Framing.luau), part of the shared kit, see [kit.md](kit.md)): the camera starts far enough back for a 70 stud wide site to fit the screen's aspect ratio, never closer than before (60) and never past the camera's maximum zoom (128). The client calls it when the character spawns and again when the screen turns. On an iPhone 16 held upright (aspect 0.46) it chooses about 108 studs; in Studio's 391 x 758 portrait viewport 97 studs; in landscape it still returns 60.

Re-measured in portrait Play on the same viewport: **0 of 277 site parts off screen**, both edges of the target zone visible, all 36 café blocks visible.

Block size on screen is about the same as before (about 5 px per stud in both orientations at the start zoom), so tap targets are not smaller. Players can still zoom in.

Also changed: the daily contract line is now a screen wide minus a margin up to 420 px (was fixed 420), and its wording is shorter (`Daily: 2 stars on Skyline`) so it fits upright.

## Checked

- 9 unit tests for `Framing` (landscape keeps 60; portrait about 108; the visible width covers the site; zoom never decreases as the screen narrows; clamps; zero or negative aspect; the span covers the widest site). 99 tests in all pass under Lune.
- Device matrix, both orientations: 5 phones and tablets, 7 HUD states: 70 checks, 0 failing. The desktop profile cannot rotate, so it stays landscape.
- Portrait Play in the Studio simulator: scene fits (numbers above).

## Not checked

- A real phone held upright: thumb reach, whether DETONATE is comfortable, the dynamic thumbstick position (issue #9).
- Turning the phone during a round: the re-framing is wired to the viewport size changing, but the simulator cannot change orientation during Play, so it has not been seen.
- Camera behaviour when a player has already zoomed manually and then rotates: it re-frames to the start distance.
- Tablets held upright: the matrix passes, the scene framing was not played.
- Whether portrait changes who plays or for how long: needs published data (see [analytics.md](analytics.md)); there is no orientation field in the events, which would be worth adding if the question matters.
