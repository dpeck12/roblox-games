# Visual review

Written for: whoever (or whichever agent) changes how Topple Crew looks and has to say whether it looks good enough. Adapted from the browser-games visual quality rubric. Part of the [design system](design-system.md).

The numeric checks (unit tests, the [device matrix](display-testing.md), contrast pairs) say the game is **legal and readable**. This review says whether it **looks made**. A change to the look should pass both.

**Status: run twice on the world, 3 Dec 2026: 6 of 12 (fail) before the fixes, 8 of 12 (pass, provisional) after.** Screenshots came from playing the private test place in Chrome (see step 2 below), at a 999 x 522 desktop window. Plan view, one charge planted, a 0-star result and the next round were captured; the countdown, mid-collapse and a 3-star result were **not** (each tool call takes 2 to 3 s, so the 3 s countdown and short collapse were missed). Re-run those three, and a phone portrait size, next time.

## How to run it

1. Start a Play session. Wait for a Plan phase, then capture: the plan view, the first-round guide, the countdown, mid-collapse, and the results card (3 stars and 0 stars). Do it at a phone-landscape size and a phone-portrait size (Device Simulator).
2. **Best route (found 3 Dec 2026, loads in about 2 to 5 minutes the first time): play the published test place in Chrome and screenshot it.** `https://play.roblox.com/games/start?placeId=<place>` runs Roblox in the browser (beta), and Chrome's screenshot tool returns the real 3D scene, HUD and effects. Publish the build to the test experience first (Topple Crew Test, universe 10780788080, place 71297841922508, private). Studio's own capture tools below still do not work.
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

## Scores after the fixes (3 Dec 2026, test place, same desktop window): 8 of 12, pass with no 0, provisional

| Dimension | Score | Evidence |
|---|---|---|
| Hierarchy | **2** | The tower stands centre stage fully below the HUD with its top in view; the mint target ring is clear; DETONATE is the one bright control when ready. Not 3: no phone-portrait capture and no far-start check on a phone |
| Depth | **2** | Unchanged: soft shadow, layered hills and haze |
| Cohesion | **2** | Unchanged |
| Polish | **2** | Framing fixed, music button clear of chat and DETONATE, DETONATE back in round 2, countdown markers swell and whiten across 3, 2, 1. Not 3: guide arrows unseen (the guide only shows on a first round, so a new account is needed), collapse and a 3-star result not captured with the new framing |

**Still to capture** to make it firm: the collapse, a 3-star result with confetti, a phone-portrait size, and the guide arrows on a fresh account.

## Scores before the fixes (3 Dec 2026, test place, desktop window)

| Dimension | Score | Evidence |
|---|---|---|
| Hierarchy | **1** | Plan view: DETONATE (orange, glossy when ready) is the loudest thing, then the navy chip and daily line, and only then the tower. The chip and daily line sit **over the tower's middle**, and tall sites (Chimney, Tall, Skyline) run off the top of the screen at the start camera. The mint target ring is clear but small |
| Depth | **2** | Soft shadow grounds the tower, hills and trees layer into the haze, clouds float; the tower reads against the sky |
| Cohesion | **2** | Navy and orange HUD, one rounded font, orange crew avatar and pastel world agree. Roblox's own top bar, chat and player list are the only borrowed pieces |
| Polish | **1** | The results card and states are clean and the stars pop. But the Roblox chat window covers the music button at join on a desktop window, the bottom half of the screen is empty tiles, and the guide's glowing blocks are tiny at 100 studs |

**Fixes found** (ticket #51): frame tall towers, move the HUD stack off the tower, move the music button away from the chat, use the empty foreground, make the guide highlight readable at distance.

**Fixes built 3 Dec 2026, not yet re-captured:** the camera starts far enough back for the tallest tower (`Config.SITE_HEIGHT`, `Framing.distanceForHeight`) and every round it is lifted (`Effects.frameTower`, `Framing.liftToPlace`) so the top of the tower sits just under the HUD. **First version was wrong in the browser:** GUI coordinates start below Roblox's top bar (a 58 px inset on a desktop window) but `WorldToViewportPoint` measures from the very top, so the tower top was placed 58 px too high, behind the HUD (the Studio numbers could not show it, because they used the same wrong reference). Fixed by adding `GuiService:GetGuiInset().Y`. Measured in Studio Play after the fix, the tower top lands at 43 to 44% of the viewport height on five sites (lift 37 to 64 studs, cap 80, camera 73 studs out); the target is (HUD bottom 102 + inset 58 + 12) / 388. The music button is now bottom right, 24 px left of DETONATE. The guide points with a bobbing orange arrow above each block. Matrix: 0 failing on the checked devices. Re-capture to confirm by eye, then re-score.

**Seen in the browser after the inset fix (3 Dec 2026):** the whole tower sits below the HUD with its top in view, with the target ring, the avatar and the pad in frame; the music button is clear of DETONATE and the chat; countdown frames "Blast in 3…" and "Blast in 2…" show the two planted charges and the chip. **A second bug the browser found:** from round 2 on, DETONATE was missing while planning (until a charge was placed), because a fade-out from the end of the last round was still running when the new round showed the button and finished by hiding it. Fixed (`Ui.setDetonate` now shows it with `fade(detonate, true)`, which cancels the old fade); proved with a matrix state (`detonate-after-hide`) and three real rounds in Studio Play.

## Earlier self-assessment (1 Dec 2026, not from pictures of the world)

| Dimension | Score | Evidence |
|---|---|---|
| Hierarchy | unscored | Needs a plan-view picture. The HUD alone is clear: DETONATE is the biggest and only bright control |
| Depth | unscored | The far haze may hide the tower at the camera's start distance (a centre ray measured 114 studs to the tower); unverified. On 2 Dec 2026 the bare slab was replaced by a pad, lawn, hills, trees and buildings and the haze was cut (see the design system), checked only by projection, not by picture |
| Cohesion | 1 | HUD, tokens and effects are consistent; the default Roblox avatar (red cap, blue shirt) is not part of the look |
| Polish | 2 | Transitions and 100 ms tap feedback exist (#13); the top-bar overlap and washed-out disabled button were found and fixed on 1 Dec 2026, not yet seen on a real phone |
