# Sound

Written for: whoever swaps, adds or mixes a sound in Topple Crew. Added 1 Dec 2026 (issue #40).

## Rule

Only Roblox's own audio and the licensed libraries it hosts (Pro Sound Effects, APM Music). Not community uploads: many of those are ripped from other games, and ownership can change or be removed. `SfxPlan.sources` lists the source of every id in use, and a unit test fails if a sound has no source there.

## What plays

Defined in [SfxPlan.luau](../games/topple-crew/src/shared/SfxPlan.luau), played by [Sfx.luau](../games/topple-crew/src/client/Sfx.luau) on each player's own device. The server plays nothing.

| Event | Sound | Source | Pitch and volume |
|---|---|---|---|
| Plant a charge (tap) | Roblox_UI_Bright_Click `15675059323` | Roblox | normal, 0.7 |
| Remove a charge | clickfast.wav `12221976` | Roblox | lower (0.8), 0.6 |
| Press DETONATE | clickfast.wav `12221976` | Roblox | higher (1.1), 0.8 |
| Countdown 3, 2, 1 | Roblox_UI_Bright_Click | Roblox | rises: 1.0, 1.2, 1.4 |
| Blast | Shale Break 15 `9119037874` | Pro Sound Effects | slightly low (0.9); louder with more charges |
| Debris | Rock Drops Smashes Impacts `9125869804` | Pro Sound Effects | 0.35 s after the blast |
| Each earned star | Magic Glows Soft Clusters Of Chiming Hits 1 `9116394545` | Pro Sound Effects | rises per star: 1.0, 1.12, 1.24; lines up with the star pop |

## Music (#50, 3 Dec 2026)

| | |
|---|---|
| Track | **Citrus Daydream** `84797666595507`, 166 s, looped. Free audio from the verified creator DistrokidOfficial on the Creator Store. **A placeholder chosen from its name and length, not by ear** (six candidates were checked to load: 62 to 219 s). The licence terms for use in a published game are **unverified**, and it is not in Roblox's own or a Pro Sound Effects / APM library like the rest of this page's rule, so decide before publishing whether to keep it |
| Plan | `MusicPlan` (volume per moment, tested), played by `client/Music.luau` |
| Volume | 0.22 while planning and on the results card; 60% of that under the countdown; 35% under the collapse, so the blast carries. Fades over 0.6 s |
| Mute | A 48 px round button, top left, a note that is struck through when off. It turns the **music** off, not the effects. Saved with progress (`muted` in the saved data; old saves read as on), through the `SetMuted` remote (boolean only, one per 0.3 s per player) and the `Muted` player attribute |

To swap the track: change `MusicPlan.id` and `source`, check it loads (Edit mode: a `Sound`, `ContentProvider:PreloadAsync`, `TimeLength`), and update this table.

## What was checked, and what was not

- **Checked (1 Dec 2026):** all five assets load in Studio. In a Play session each event made the right sound once (3 ticks at 1.0, 1.2 and 1.4; one blast; one debris; one chime per earned star) and the Output showed no audio errors. Unit tests check the pitch and volume rules and that every id has a source.
- **Decision (Dan, 3 Dec 2026): ship without a listen.** The sounds and the music are accepted as chosen; swap any that players or later listening show to be wrong. What stays open is the music's licence for a published game (see the Music section).
- **Not checked:** how it sounds. These were chosen from names and descriptions, and nobody has listened through speakers in a build. Expect to swap some. To audition: use the Audio Discovery window in Studio, or press play and listen; to swap, change the id in `SfxPlan.sounds`, add its source to `SfxPlan.sources`, and add it to the table above.
- **Not checked:** volume balance on a phone speaker, and whether the Pro Sound Effects assets stay available in a published experience (Roblox-hosted library audio is meant to be, but this has only been seen in Studio).

## Not planned yet

Debris thuds that scale with how many blocks land, and a sound for a zero-star result.
