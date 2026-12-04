# Live publish checklist

Written for: Dan, before the first publish of Topple Crew since 25 Nov 2026 (#35), and whoever publishes later. Prepared 3 Dec 2026. **Published by Dan the same evening: live version is now 66** (see "Result" at the end).

## What is live now, and what would go live

- **Live now:** published version **7**, 25 Nov 2026 9:48 AM (the published versions are 2, 4, 6 and 7; versions 8 to 66 are saves Studio made on its own, not published). The listing already has the custom icon, one thumbnail, the description and private servers.
- **Would go live:** everything on `main` (commit `994a09b` or later), already in the open Studio place (five key scripts checked byte for byte against the repo on 3 Dec). In plain words: ten sites, the daily modifier, the chunky HUD and the lush world, the crew avatar, sound, music with a mute button, the countdown build-up and 3-star confetti, haptics, saved progress (ProfileStore), the daily contract and streak, analytics, and the tuning code.

## Gates (docs/game-quality-framework.md, Stage 1)

| Gate | State on 3 Dec 2026 |
|---|---|
| No errors in a 10-minute play | Pass: a bot played 36 rounds, no errors or warnings, server and client |
| Content rating | Pass: submitted, global rating Minimal (ESRB Everyone, PEGI 3, USK 0) |
| Player text filtered | N/A: the game shows no player text |
| Honest metadata, icon, thumbnail | Pass, but the icon and thumbnail show the **old look** (#7) |
| Remotes validated, server owns physics | Pass |
| Saves | **Partly:** a real DataStore write is verified on the test place, and a rejoin came back with the saved round count. **Old-save migration verified 4 Dec 2026** (see below). Cross-server takeover is **not** verified |
| Devices | Pass: matrix 0 failing on the devices checked (both orientations) |
| Tests, lint, types | Pass: 271 tests, selene, stylua, typecheck |
| First round unaided | Partly: bot-measured about 80% get a star; no recorded new human |
| Personal data and deletion | Pass: RTBF templates `ToppleCrew_v1_Profiles / {UserId}` and `ToppleCrew_v1 / player_{UserId}` |
| Budgets | Within on the server; rendering 107k triangles (inside Roblox's guide); **phone frame rate and 8 players unmeasured** (#25) |

**Decision under the framework:** quality score 24 of 40 (low) and 26 (high): *publish and keep updating, do not promote yet*. The open gate is the partly verified save path. A new player's saves are the one thing that would hurt if wrong, so the risk is writing a profile and failing to read it later; the evidence so far says it works.

## Known things, not blockers

- **Music licence unverified.** The track is Citrus Daydream from DistroKidOfficial on the Creator Store, a placeholder chosen without listening. Decide to keep it, or the music bed and mute button work with any track (`MusicPlan.id`).
- **Icon and thumbnail are stale** against the new look. Players see them in search and on the page. #7 covers new ones (needs you for the upload).
- **Guide arrows** (the first-round pointer) have not been seen on a real screen. A new account shows them.
- **Audience stays 16+** (#8).
- **Collapse and a 3-star result** were not captured with the new camera; seen working in Studio only.
- **Config keys:** not needed for the game to run (every value has a default in `Config.luau`), but the live Error Report filled with "not found" warnings, so the seven keys were published at their defaults on 3 Dec (see Result).

## Before you publish (done, 3 Dec 2026)

- Studio place is the live place (`PlaceId 72333323853992`), `StarterGui` empty, no stray attributes or objects in Workspace or ReplicatedStorage.
- `ServerStorage.UnitTest` is in the place: server only, never sent to players, harmless.
- Rojo is connected and the place matches `main`.

## Your steps (about 2 minutes)

1. In the Studio window that has Topple Crew open (**not** the Topple Crew Test one), click **File, then Publish to Roblox**. This is the plain publish to the live place, not "Publish to Roblox As…". If a dialog asks which game, it must say **Topple Crew** (place 72333323853992), not the Test one.
2. Wait for "published".
3. Tell me "published". I will:
   - Open the live game in Chrome (`play.roblox.com/games/start?placeId=72333323853992`), play a round, and check the HUD, the framing, DETONATE in round 2, and that it saves.
   - Read **Creator Hub, Monitoring, Error Report**, filtered to errors new since the published version, and the Performance page.
   - Record the new published version number here.

## If something is wrong: roll back

1. Creator Hub, the place, **Version History**, find published version **7** (25 Nov 9:48 AM) and click **Restore**. That only saves it.
2. In Studio, open the restored version and **File, Publish to Roblox**. (Roblox's page says restore does not publish by itself.)
3. A save-format problem is the one thing a rollback cannot undo: profiles written by the new build stay in the data store. The new build keeps the old fields and adds `muted`, which old code ignores, so a rolled-back build still reads them.

## After publishing: what to read (analytics.md)

- **First day:** Error Report (new errors), Performance (crashes, out-of-memory exits; charts need 100 daily players).
- **First week:** funnel steps (where joiners stop), `RoundScored` by site, `Watched` share, daily contract completion and streak spread, `CollapseTimed` capped share. One change at a time.
- **Day-1 return** only once a pooled cohort is around 400 players; before that read counts, not rates.

## Result (3 Dec 2026, after Dan published)

- **Version:** the live published version is **66** (3 Dec, 6:58 PM). Version 7 (25 Nov, 9:48 AM) is the rollback target.
- **The live game runs the new build** (checked in Chrome, `play.roblox.com/games/start?placeId=72333323853992`): ten-site build, chunky HUD, tower framed under the HUD, music button beside DETONATE, DETONATE present, and, because this live profile was new, the **first-round guide with its orange bobbing arrows** over the base blocks (the arrows are clearly readable).
- **A full round ran live** and showed the results card.
- **Saves work live:** after leaving, the live data store holds `ToppleCrew_v1_Profiles`, 1 key, 307 B. The deletion template points at that store name.
- **Error Report (Creator Hub, Analytics, Error report):** one entry, **14 server warnings**, "ConfigService: Config value not found for key", first seen 7:26 PM. It is the seven tuning keys not existing in Creator Hub yet (7 keys x 2 refreshes); the game uses the defaults, so nothing is wrong, but it fills the Error Report with noise. Fix chosen by Dan: publish the seven keys at their defaults. **Done 3 Dec, 11:29 PM:** all seven are in Creator Hub, Configs, Active configs, with the default values from docs/tuning.md. Checked at about 11:50 PM, after a fresh live server started and ran two rounds: the Error Report total is still 14 (all first seen 7:26 PM, V66), so no new warnings so far. The report can lag, so rechecked 4 Dec about 12:10 PM: total still 14, none added after the publish. #35 closed.
- **Seen live 3 Dec, 11:40 PM (browser):** a collapse with the new camera (tower breaking up, debris, "Here it goes..."), a second site with the tall thin tower, and the results card ("So close, 3% on target, need 40%", daily line, Invite friends). The "need 40%" matches the published `targetShareForStar`. A 3-star result was not captured: blind taps score 0 stars.
- **Not yet checked live:** Performance page (needs 100 daily players for charts), the collapse and a 3-star result on the live game, a phone.

## Old-save migration check (4 Dec 2026, test place only, #31)

- **Setup:** the test profile for talan_2000 (`global/12053421256`, 4 rounds, already migrated) was marked for deletion with Dan's go-ahead (30-day undo). A temporary server script wrote an old-format save `{ rounds = 12, streak = 2, bestStars = {3,2,1}, lastDay = 5 }` to `ToppleCrew_v1` at `player_12053421256`, and Dan published the test place.
- **Result:** joining the test place in Chrome created a fresh profile, and after leaving, `ToppleCrew_v1_Profiles` held `rounds 12, streak 2, bestStars [3,2,1], lastDay 5, muted false` with `RobloxMetaData.legacyMigrated = true`. The session was released (no `ActiveSession`).
- **Cleanup:** the temporary script was removed and the place saved (version 9). **Dan still needs to publish the test place once more** so the published copy no longer has the script. The old key stays in the test store and is harmless; the code never changes it.
- **Still not verified:** cross-server takeover (needs two accounts or two servers).
