# Visual review

Written for: whoever (or whichever agent) changes how Topple Crew looks and has to say whether it looks good enough. Adapted from the browser-games visual quality rubric. Part of the [design system](design-system.md).

The numeric checks (unit tests, the [device matrix](display-testing.md), contrast pairs) say the game is **legal and readable**. This review says whether it **looks made**. A change to the look should pass both.

**Status: never run on the world.** On 1 Dec 2026 the HUD was reviewed from one screenshot (three defects found and fixed, see the design system), but the screenshots then stopped refreshing the 3D view, so the world, the tower and the target have not been scored. The first job of the next person with working screenshots is to run this and file what it finds.

## How to run it

1. Start a Play session. Wait for a Plan phase, then capture: the plan view, the first-round guide, the countdown, mid-collapse, and the results card (3 stars and 0 stars). Do it at a phone-landscape size and a phone-portrait size (Device Simulator).
2. **Best route (found 3 Dec 2026): play the published test place in Chrome and screenshot it.** `https://play.roblox.com/games/start?placeId=<place>` runs Roblox in the browser (beta), and Chrome's screenshot tool returns the real 3D scene, HUD and effects. Publish the build to the test experience first (Topple Crew Test, universe 10780788080, place 71297841922508, private). Studio's own capture tools below still do not work.
3. **Check that two captures differ** before trusting them. Tried on 2 Dec 2026 and all failed the same way (the 3D area is flat white, the HUD or the editor's axis gizmo draws on top): `screen_capture` in Play, `screen_capture` in Edit mode with the world built and a set camera, the same with haze, bloom and colour correction switched off (so the haze is not the cause), and `video_capture` in Play (frames pulled out with OpenCV: all identical). The capture path does not render the 3D scene on this machine. What works: a screenshot the person pastes in, or computer use on the real desktop. On 1 Dec 2026 four captures in a row were identical while the game ran: the HUD showed, the world was frozen or blank.
4. Look at each picture. Score the four dimensions below, each with a dash and one line of evidence that names the picture (for example: "plan view: the target ring is the second brightest thing after DETONATE").
5. Fix anything scoring 0 or 1, run the device matrix, and capture again.

## The four dimensions (0 to 3 each, total 12, pass at 8 with no 0)

### Hierarchy: can the eye find the one thing that matters?

| Score | Anchor |
|---|---|
| 0 | Tower, target, charges and DETONATE all have the same weight; you cannot say where to look first |
| 1 | The tower or the target is findable but competes with the HUD or the ground |
| 2 | Plan view: tower, then target, then DETONATE, with the charge markers clearly visible on the tower |
| 3 | As 2, and it holds at phone size and at the far start distance (the camera starts about 100 studs back) |

### Depth: does it look lit, or flat fills only?

| Score | Anchor |
|---|---|
| 0 | Flat fills, no shadow, ground and sky the same value |
| 1 | Some shadow, but the tower and the ground merge, or the haze whites the distance out |
| 2 | Soft shadows ground the tower and the café; the haze separates near from far without hiding the tower |
| 3 | As 2, and the collapse reads as 3D: debris casts shadows, dust catches light, the camera angle shows the fall |

### Cohesion: does it look like one game?

| Score | Anchor |
|---|---|
| 0 | HUD, world and effects use unrelated colours, fonts or corner radii |
| 1 | Mostly consistent, with one thing that looks borrowed (the default avatar and its clothes count) |
| 2 | Everything draws from the design system: palette, one font, one corner radius, one shadow |
| 3 | As 2, and the avatar, the effects and the sound feel part of the same soft, toy-model look |

### Polish: does it feel finished?

| Score | Anchor |
|---|---|
| 0 | Overlaps, clipped text, things under the Roblox top bar |
| 1 | No defects, but states are abrupt: things appear and disappear without a transition |
| 2 | Every state transition animates, every tap answers within 100 ms, disabled and ready are clearly different |
| 3 | As 2, and the first 15 seconds are guided, the results card says why, and a win feels like one (see [feel.md](feel.md)) |

## Known scores (self-assessment, 1 Dec 2026, not from pictures of the world)

| Dimension | Score | Evidence |
|---|---|---|
| Hierarchy | unscored | Needs a plan-view picture. The HUD alone is clear: DETONATE is the biggest and only bright control |
| Depth | unscored | The far haze may hide the tower at the camera's start distance (a centre ray measured 114 studs to the tower); unverified. On 2 Dec 2026 the bare slab was replaced by a pad, lawn, hills, trees and buildings and the haze was cut (see the design system), checked only by projection, not by picture |
| Cohesion | 1 | HUD, tokens and effects are consistent; the default Roblox avatar (red cap, blue shirt) is not part of the look |
| Polish | 2 | Transitions and 100 ms tap feedback exist (#13); the top-bar overlap and washed-out disabled button were found and fixed on 1 Dec 2026, not yet seen on a real phone |
