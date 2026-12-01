# Live tuning

Written for: whoever tunes Topple Crew's difficulty and pacing from Creator Hub, and whoever adds a tunable value.

Seven numbers can be changed on live servers without publishing a new version, using Roblox's ConfigService (Creator Hub, Configs). The code is `games/topple-crew/src/server/Tuning.luau`; the defaults stay in `shared/Config.luau`.

## The values

| Config key | Meaning | Default | Allowed |
|---|---|---|---|
| `planSeconds` | Planning time before the blast starts (with a charge planted) | 30 | 10 to 120 |
| `chargesPerSite` | Charges each crew can plant per site | 3 | whole, 1 to 10 |
| `countdownSeconds` | The 3-2-1 before the blast | 3 | whole, 1 to 10 |
| `allPlantedGraceSeconds` | Wait after everyone has planted, before the countdown | 5 | 0 to 30 |
| `targetShareForStar` | Share of the remaining tower that must land on target for the first star | 0.4 | 0.05 to 0.95 |
| `resultSeconds` | How long the results card shows | 6 | 3 to 20 |
| `contractStars` | Stars needed to finish the daily contract | 2 | whole, 1 to 3 |

**Keys are case-sensitive.** Use the names above exactly. Set a value as a plain number in Creator Hub.

## How it behaves

- **Not set means the default.** Nothing needs to be in Creator Hub for the game to run. Delete a key and the game goes back to the `Config.luau` value.
- **A bad value is ignored.** Wrong type, out of range, not whole where whole is needed, NaN: the game uses the default and prints one warning (`Tuning: config "planSeconds" is ...`). A typo in Creator Hub cannot break a round.
- **Changes apply between rounds.** Roblox delivers a published value to servers within a few minutes (up to 5). The server then picks it up at the start of the next round, so nobody sees the rules change mid-round.
- **If ConfigService is down**, the game uses the defaults and warns once.
- **The HUD follows the numbers.** The results card ("need 40%") and the daily contract line ("Daily: 2 stars on ...") read `StarShare` and `ContractStars` attributes the server sets each round.

## Change a value

1. Creator Hub, the experience, Configs: add or edit the key from the table. It stays a draft until you publish.
2. Publish. Running servers get it after a refresh, which Roblox's configs page says takes about 15 seconds to 1 minute (checked 2026-12-01; this page said 5 minutes before), and apply it at their next round.
3. Watch `RoundScored` in [analytics.md](analytics.md): average stars by site (CustomField01) and the `Watched` share. Change one value at a time so you can tell what moved the numbers.
4. To undo, delete the key (back to the default) or roll back to the earlier revision.

**What to tune first, and why:**

- `targetShareForStar`: the main difficulty dial. If a site averages near 0 stars, lower it; near 3.0, raise it.
- `planSeconds` and `allPlantedGraceSeconds`: if players leave between joining and the first plant, or `Watched` is high, shorten the wait.
- `contractStars`: if the daily contract is done by almost everyone, or by almost no one.

## Test locally

In Studio, in the Command bar while playing (server): `game:GetService("ConfigService"):SetTestingValue("planSeconds", 15)`. It lasts for that play session. Clear it with `ClearTestingValue("planSeconds")`. Note that Tuning only reads values at the start of each round, so the new value shows from the next round.

## Why not an experiment?

ConfigService experiments enrol each **player** separately. These values are round-wide: everyone in a server plays the same round, so two teammates would play different rules. That would make the game unfair and the data meaningless. Use live tuning (one change at a time, compared by date) for these values. An experiment suits per-player things such as a tutorial prompt or a shop price.

## Add a tunable value

1. Put its default in `Config.luau`.
2. Add it to `SPEC` in `Tuning.luau` with a key, a range and `integer = true` if it must be whole.
3. Read it with `Tuning.get("NAME")` on the server, once per round if the round loop uses it. Never read it from the client; send it as an attribute (see `ContractStars`).
4. `Tuning_Test` checks that every entry exists in `Config`, has its default inside its range and has a unique key. Add the key to the table above.

## Checked in Studio

26 Nov 2026 (#34), a Play session's Server datamodel with the real ConfigService and `SetTestingValue`: 16 of 16 checks passed. With nothing set, the real `GetConfigAsync` returned the defaults with no warning. A valid value (`planSeconds` 15, `targetShareForStar` 0.25, `chargesPerSite` 5) was **not** applied until `Tuning.refresh()`, then was. A change made mid-round waited for the next refresh. Invalid values (2.5 charges, share 5, "two" stars) were ignored with exactly one warning each and did not warn again on the next refresh. A valid neighbour (`resultSeconds` 8) still applied, and clearing the testing values returned everything to the defaults. Nothing was left in the place.

- **ConfigService only works on a server.** In Edit mode it throws "ConfigService is only available in the game server", and `Tuning` then falls back to the defaults with one warning (also confirmed). Test it in a Play session's Server datamodel.
- **Not exercised in the engine:** the round loop and the HUD text (the `StarShare` and `ContractStars` attributes), because the open place does not have the current game code. The numbers they use are covered by the module checks above and by unit tests; confirm the full flow on the first publish.
