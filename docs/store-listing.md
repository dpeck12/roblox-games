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
| Age rating field | `AGE_RATING_UNSPECIFIED` in the API | Unchanged | Questionnaire submitted 3 Dec 2026: global rating **Minimal**, IARC "Assigned" (ESRB Everyone, PEGI 3, USK 0). Audience setting unchanged at 16+ |
| Genre | None | **Simulation, Physics Sim** (3 Dec 2026) | Needed to unlock the content-rating questionnaire. Best fit among Roblox's genres ("physics and interactions within the environment"); locked for 3 months |

To undo: VR is `vrEnabled` and private servers `privateServerPriceRobux` on `/cloud/v2/universes/10778848769` (PATCH with an `updateMask`), or the same settings in Creator Hub.

## Description (live since 26 Nov 2026)

> Plant charges with your crew, hit DETONATE, and drop the whole tower onto the target — without flattening the café next door. Topple Crew is a co-op physics demolition puzzle: every round is a new building, three charges and 30 seconds to plan. Land the tower on the target, save the café and keep a charge spare for 3 stars. There is a new site every day, so finish the daily contract to build a streak. Play solo or with friends: tap on phone, click on computer.

Checked against the game: three charges per site, a 30-second plan, stars for the target zone, a safe café and a spare charge, a daily contract with a streak, tap on phone and click on computer (`Config.CHARGES_PER_SITE`, `PLAN_SECONDS`, [daily-contract.md](daily-contract.md)). It names no rewards, has no keyword list and no claim the game cannot keep.

**Title: keep "Topple Crew" (checked 26 Nov 2026).** A Roblox search for "Topple Crew" (through Roblox's own omni-search, 40 results) returns exactly one game with that name: this one. Close neighbours exist, none identical: **Topple Crew: Island Clash** (another creator, universe 10774470868, 0 players and 0 votes), Topple Royale, Topple a Tower, Topple Tower: Tower Smash, Topple a Domino, and Destruction Crew and Demolition Crew. So the plain title is free, but **avoid the "Topple Crew: ..." subtitle form**: "Topple Crew: Co-op Demolition" would sit right beside "Topple Crew: Island Clash" in search, which is the look-alike Roblox ranks lower. The title is still a working title, so a more distinctive name is worth considering before the game has fans; renaming later is possible but loses recognition.

## Thumbnails and icon (#7)

A custom thumbnail is required for any homepage recommendation, so this is the first thing to confirm in Creator Hub.

| Item | Spec | Brief |
|---|---|---|
| Thumbnails | 3 images (2 to 5 turns on personalization), 16:9, 1920 x 1080, jpg or png, under 3 MB, key content away from the bottom edge | 1: the tower mid-topple onto the mint target zone. 2: charges planted beside the orange DETONATE button, or the 3-star results card. 3: the saved café with a crew of players |
| Icon | Square, at least 512 x 512; shown as small as about 150 px, so check it at that size; no text | The tower toppling plus one orange charge, in the game's soft pastel palette (`Theme.colour`) |
| Video (optional) | Free, 3 uploads a month, real gameplay only, no voice-over or promo text | A 10 to 15 second round: plant, countdown, collapse, stars |

Screenshots staged and captured in Studio are viewport resolution (about 1450 x 965), so for 1920 x 1080 they need re-rendering or upscaling.

## Thumbnail drafts (26 Nov 2026)

Made through the Studio connector; **drafts for Dan to approve, nothing uploaded.**

| File | What | Size | Use |
|---|---|---|---|
| [thumbnail-1-topple-1920x1080.jpg](store/thumbnail-1-topple-1920x1080.jpg) | The tower mid-topple, falling toward the mint target zone, blocks flying, no HUD, avatar hidden | 1920 x 1080 (upscaled from 1383 x 778, lightly sharpened) | Thumbnail 1 (the hero) |
| [hero-topple-1383x778.jpg](store/hero-topple-1383x778.jpg) | The same frame, as captured | 1383 x 778 | Source, if you would rather upscale it yourself |
| [icon-draft-512.jpg](store/icon-draft-512.jpg) | A square crop of that frame: tower, debris, target, no text | 512 x 512 | Icon draft. The brief asked for an orange charge as well; this frame has none |
| [draft-hud-shot.jpg](store/draft-hud-shot.jpg) | Planning view, three charges placed (orange dots), DETONATE lit, "Daily: 2 stars on Skyline" | 1443 x 965 | Thumbnail 2 draft; below the spec and it shows the HUD, not the charges |

**How the hero shot was made, so it can be repeated:** the capture tool returns several seconds late, so the topple was missed three times (it caught the results card). What worked: set the device to HD 1080 in the simulator (renders 1920 x 1079), run a round with the three base charges, set the camera to a fixed side-on position with the HUD and avatar hidden, and have the server call `RunService:Pause()` 1.6 s after the collapse starts (with gravity lowered to 40 for the collapse so the topple lasts longer). With the simulation frozen the screenshot cannot miss, and the camera can be re-aimed and re-shot at the same instant. `RunService:Run()` resumes.

**Live on the experience (26 Nov 2026, with Dan's yes).** The icon and the detail-page thumbnail were added through Creator Hub in Dan's logged-in Chrome (the Open Cloud route could not attach them, see below), then read back through the assets API and checked for moderation:

| What | Where | Asset | Moderation |
|---|---|---|---|
| Icon | Place icon | `assets/70623473426657` (Roblox's hosted copy of `icon-draft-512.jpg`) | Approved |
| Thumbnail 1 | Experience Detail Page, the only entry in `previews` | `assets/84972237410675` (`thumbnail-1-topple-1920x1080.jpg`) | Approved |

The Home Page tab (thumbnail personalization) was **deliberately left empty**: Roblox says it starts only with two or more thumbnails and begins its own statistics, so it should be set up once the charge and café shots exist. Earlier Open Cloud uploads of the same two images exist as unattached assets (`115856286965076` thumbnail, `105631813686642` icon); they are harmless and can be ignored. Attaching through Open Cloud failed because the Update Asset PATCH needs a multipart form and the Studio connector only sends one when a real asset file is attached.

**Still missing:**
- **Thumbnail 3** (the saved café with players) and a **better thumbnail 2** with the charges visible. The same pause trick was tried for the charge close-up but the capture ignored the scripted camera and the round was not actually frozen when the camera was set during planning (the HUD advanced to "Blast in 1…"), so it was dropped. The café is not in the topple frame because it sits behind the tower.
- **Native 1920 x 1080 detail.** The hero is an upscale of a 1383 x 778 capture; the art is flat colour so it holds up, but it is softer than a native render.
- **Video.** `video_capture` clips had black borders that shifted frame to frame and a 30 s cap, so no clip.
- **Approval.** Look at the images before anything is uploaded. Upload is Creator Hub, Thumbnails (or I can do it through Open Cloud once you say yes).

## Live tuning keys (#35)

The seven keys from [tuning.md](tuning.md) are **staged as a draft** at their current defaults (30, 3, 3, 5, 0.4, 6, 2), through Open Cloud on 26 Nov 2026 and read back. Nothing is published, so the game still uses `Config.luau`; publish the draft in Creator Hub, Configs, when you want a value to apply. Before the draft was staged the config repository did not exist (404).

## Open

- Take the second and third thumbnails (#7). The description, icon, first thumbnail and title check are done.
- Under-16 audience deferred (#8).
- Real-phone and two-player checks (#9, #14, #25).

## New-look drafts (4 Dec 2026, #7) - not uploaded

The icon and thumbnail 1 that are live show the **old look**. These are fresh frames of the current build (live version 66), taken in Chrome from the live game, which gives real 3D screenshots at 2500 px wide. Each is cropped to a 16:9 box that leaves out Roblox's own menu, the player list and the corner buttons, then scaled to 1920 x 1080 (about 17% up). The game's HUD pills ("Here it goes...", "Plant more, or detonate", "Blast in 3...") stay in on purpose: they show what the game is.

| File | Shows |
|---|---|
| [thumbnail-1-collapse-1920x1080.jpg](store/thumbnail-1-collapse-1920x1080.jpg) | The tower cracking with smoke puffs and debris at the base ("Here it goes...") |
| [thumbnail-2-plant-arch-1920x1080.jpg](store/thumbnail-2-plant-arch-1920x1080.jpg) | A different site, the arch, with three orange charges planted ("Plant more, or detonate") |
| [thumbnail-3-countdown-arch-1920x1080.jpg](store/thumbnail-3-countdown-arch-1920x1080.jpg) | The arch with glowing charges ("Blast in 3...") |
| [icon-512-v2.jpg](store/icon-512-v2.jpg) | Tight square crop of the cracking tower, smoke and debris; no text; checked at 150 px and 64 px |

**Limits, said plainly:** thumbnails 2 and 3 are the same site a second apart, so a set with more variety would want another site's collapse. The arch collapse and a 3-star result were missed (screenshots lag a second or two behind the game, so the timing is luck). No avatar crowd or saved cafe. The avatar is small in thumbnail 1. How to take more: join with `play.roblox.com/games/start?placeId=72333323853992`, keep that tab in front (a background tab shows stale frames), plant by synthetic pointer events on the canvas, park the pointer at (1,1), and take PNG screenshots in a burst around the countdown.

**To go live (needs Dan):** Creator Hub, the experience, Places, the start place: replace the Icon with `icon-512-v2.jpg` and replace or add the Thumbnails (Roblox's page needs 2 or more thumbnails for Home Page personalization).

**Uploaded 4 Dec 2026 (with Dan's yes), in Creator Hub in Dan's logged-in Chrome:**
- **Icon:** `icon-512-v2.jpg` saved as the place icon; a fresh page load shows it (Save and Cancel greyed out).
- **Home Page thumbnails:** all three (`thumbnail-1-collapse`, `thumbnail-2-plant-arch`, `thumbnail-3-countdown-arch`) uploaded, ticked Active, saved, and the "start a new test?" dialog confirmed. After a reload all three show Active and the page says "Personalization is on. Data will appear in a few hours." Moderation status was not shown on that page; check that they appear on the game page.
- **Not changed:** the **Experience Detail Page** tab still has the old-look thumbnail 1 (asset `84972237410675`). Replacing it means removing the old one, so it was left for Dan to say.
- **Quirks worth knowing:** the Upload button takes one file at a time; the Save button can sit off-screen so click it through the page; the first Save opens "Are you sure you want to start a new test?" and the change only sticks after Start; Roblox suggests waiting 7 days between thumbnail tests.

**Detail Page swapped 4 Dec 2026 (Dan said "swap it"):** on the Experience Detail Page tab, uploading `thumbnail-1-collapse-1920x1080.jpg` replaced the old-look thumbnail (asset `84972237410675`, a plank toppling) in one step; the tab has no Save step for an upload (Save Changes stays greyed out), and after a reload it still shows only the new collapse thumbnail. The old asset is no longer used on the page. Nothing in the live listing now shows the old look.
