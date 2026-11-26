# Topple Crew: store listing and experience settings

Written for: Dan, to paste into Creator Hub, and for whoever changes the listing later. Decisions from 26 Nov 2026; rationale in [growth-research.md](growth-research.md).

## Settings found on the live experience (read through Open Cloud, 26 Nov 2026)

| Setting | Found | Now | Why |
|---|---|---|---|
| Description | **Empty** | **Set on 26 Nov** through Open Cloud (on the root *place*; the universe endpoint ignores it) and read back (#28) | Roblox uses it for search and to judge whether the game matches what it says |
| VR enabled | **Yes** | **No** (changed by Open Cloud on 26 Nov, with Dan's yes) | The game has no VR controls; a VR player would get a broken first minute and a bad first-play bounce |
| Private servers | Not set | **Free** (price 0, changed by Open Cloud on 26 Nov, with Dan's yes) | Intentional co-play is an important ranking signal (#30) |
| Audience | 16+ | Unchanged. Under-16 later (#8) | Needs Roblox Plus, ID verification and two-step verification; revisit when retention data shows it is worth it |
| Devices | Desktop, mobile, tablet on; console off | Unchanged | Console has no controls built |
| Voice chat | On | Unchanged | Not used by the game |
| Age rating field | `AGE_RATING_UNSPECIFIED` in the API | Unchanged | The Creator Hub questionnaire result is not shown in this API response; check the Maturity & Compliance page if in doubt |

To undo: VR is `vrEnabled` and private servers `privateServerPriceRobux` on `/cloud/v2/universes/10778848769` (PATCH with an `updateMask`), or the same settings in Creator Hub.

## Description (live since 26 Nov 2026)

> Plant charges with your crew, hit DETONATE, and drop the whole tower onto the target — without flattening the café next door. Topple Crew is a co-op physics demolition puzzle: every round is a new building, three charges and 30 seconds to plan. Land the tower on the target, save the café and keep a charge spare for 3 stars. There is a new site every day, so finish the daily contract to build a streak. Play solo or with friends: tap on phone, click on computer.

Checked against the game: three charges per site, a 30-second plan, stars for the target zone, a safe café and a spare charge, a daily contract with a streak, tap on phone and click on computer (`Config.CHARGES_PER_SITE`, `PLAN_SECONDS`, [daily-contract.md](daily-contract.md)). It names no rewards, has no keyword list and no claim the game cannot keep.

**Title:** keep **Topple Crew**. It is marked a working title in the design doc, so search Roblox once for "Topple Crew" to confirm nothing else uses it; Roblox ranks a game with a copied title and visuals lower. An alternative is **Topple Crew: Co-op Demolition**.

## Thumbnails and icon (#7)

A custom thumbnail is required for any homepage recommendation, so this is the first thing to confirm in Creator Hub.

| Item | Spec | Brief |
|---|---|---|
| Thumbnails | 3 images (2 to 5 turns on personalization), 16:9, 1920 x 1080, jpg or png, under 3 MB, key content away from the bottom edge | 1: the tower mid-topple onto the mint target zone. 2: charges planted beside the orange DETONATE button, or the 3-star results card. 3: the saved café with a crew of players |
| Icon | Square, at least 512 x 512; shown as small as about 150 px, so check it at that size; no text | The tower toppling plus one orange charge, in the game's soft pastel palette (`Theme.colour`) |
| Video (optional) | Free, 3 uploads a month, real gameplay only, no voice-over or promo text | A 10 to 15 second round: plant, countdown, collapse, stars |

Screenshots staged and captured in Studio are viewport resolution (about 1450 x 965), so for 1920 x 1080 they need re-rendering or upscaling.

## Thumbnail attempt (26 Nov 2026)

What was tried through the Studio connector, and what came of it:

- **One usable draft still:** [draft-hud-shot.jpg](store/draft-hud-shot.jpg) (1443 x 965): the planning view with three charges placed and DETONATE lit. It shows the HUD, not the charges or a collapse. It is a draft, not final art, and is below the 1920 x 1080 spec.
- **The topple shot could not be captured.** `screen_capture` takes several seconds to return, so by then the round had finished (twice it caught the results card). Slowing the collapse with low gravity and a longer planning window did not close the gap enough.
- **Video did not work either.** `video_capture` produced a 30 s, 1280 x 864 clip, but with black borders that change from frame to frame (the Studio viewport resizing under the recorder), and the 30 s cap ended before the tower fell. A clip recorded just before DETONATE might work; not retried.
- **Recommendation:** take the three shots yourself in Studio (Play, a normal-size window, the in-Studio screenshot or Windows Game Bar for a clip), using the brief above. I can stage the scene (plant the charges, hold the round open) so you only have to press capture.

## Live tuning keys (#35)

The seven keys from [tuning.md](tuning.md) are **staged as a draft** at their current defaults (30, 3, 3, 5, 0.4, 6, 2), through Open Cloud on 26 Nov 2026 and read back. Nothing is published, so the game still uses `Config.luau`; publish the draft in Creator Hub, Configs, when you want a value to apply. Before the draft was staged the config repository did not exist (404).

## Open

- Check the title is free on Roblox (#28; the description is live), and take the thumbnails and icon (#7).
- Under-16 audience deferred (#8).
- Real-phone and two-player checks (#9, #14, #25).
