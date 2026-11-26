# Topple Crew: store listing and experience settings

Written for: Dan, to paste into Creator Hub, and for whoever changes the listing later. Decisions from 26 Nov 2026; rationale in [growth-research.md](growth-research.md).

## Settings found on the live experience (read through Open Cloud, 26 Nov 2026)

| Setting | Found | Now | Why |
|---|---|---|---|
| Description | **Empty** | **Still empty: paste the text below** (#28) | Roblox uses it for search and to judge whether the game matches what it says |
| VR enabled | **Yes** | **No** (changed by Open Cloud on 26 Nov, with Dan's yes) | The game has no VR controls; a VR player would get a broken first minute and a bad first-play bounce |
| Private servers | Not set | **Free** (price 0, changed by Open Cloud on 26 Nov, with Dan's yes) | Intentional co-play is an important ranking signal (#30) |
| Audience | 16+ | Unchanged. Under-16 later (#8) | Needs Roblox Plus, ID verification and two-step verification; revisit when retention data shows it is worth it |
| Devices | Desktop, mobile, tablet on; console off | Unchanged | Console has no controls built |
| Voice chat | On | Unchanged | Not used by the game |
| Age rating field | `AGE_RATING_UNSPECIFIED` in the API | Unchanged | The Creator Hub questionnaire result is not shown in this API response; check the Maturity & Compliance page if in doubt |

To undo: VR is `vrEnabled` and private servers `privateServerPriceRobux` on `/cloud/v2/universes/10778848769` (PATCH with an `updateMask`), or the same settings in Creator Hub.

## Description (paste into Creator Hub, Experience, Description)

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

## Open

- Paste the description, check the title (#28), and confirm or add the thumbnails and icon (#7).
- Under-16 audience deferred (#8).
- Real-phone and two-player checks (#9, #14, #25).
