# Data saving and live ops

Written for: whoever touches saved data, live tuning, publishing or rollbacks, where a mistake loses a player's progress or breaks a live server. Checked against Roblox's Creator Hub and the ProfileStore docs on 1 Dec 2026.

## Pick the right store

| Need | Tool | Lasts | Topple Crew |
|---|---|---|---|
| A player's progress, forever | DataStore (through ProfileStore) | Until deleted | `packages/server/PlayerData.luau` |
| Fast shared state across live servers (queues, sorted lists, matchmaking) | MemoryStore | Until it expires (default 45 days on `AddAsync`/`SetAsync`) | Not used |
| Tell other servers something now | MessagingService | A moment, not stored | Not used |
| Change numbers on live servers | ConfigService | Until you change it in Creator Hub | `server/Tuning.luau` |
| Do any of the above from outside the game | Open Cloud | n/a | Not used in code yet |

## DataStores

`DataStoreService:GetDataStore(name)`, then:

| Call | Does | Careful |
|---|---|---|
| `GetAsync(key)` | Read | May be cached and slightly out of date |
| `SetAsync(key, value)` | Overwrite | Two servers writing one key can clobber each other. Counts only against the write limit |
| `UpdateAsync(key, fn)` | Read, change, write | Safer across servers, slower, uses read and write budgets. Return `nil` to cancel the write |
| `IncrementAsync`, `RemoveAsync` | Add to an integer, delete | |
| `GetOrderedDataStore` + `GetSortedAsync` | Sorted pages, for leaderboards | No versioning or metadata |

Rules:

- Server only. A LocalScript that touches a DataStore errors.
- Every call is a network call that can fail: wrap in `pcall` and retry with a pause (`PlayerData.readLegacy` does 3 attempts, 2 s apart).
- In Studio it is off by default. File, Experience Settings, Security, "Enable Studio Access to API Services". Roblox advises a separate test experience rather than turning it on for the live one. ProfileStore falls back to an in-memory Mock in Studio, which is why `PlayerData` works there and nothing persists.
- One key per player if it fits, with a static name such as `User_{UserId}`. Use versions rather than a key per revision. Only the latest version counts for storage.
- Save on a timer (Roblox's sample uses 180 s), on leave, on shutdown and at key moments such as a purchase.

### Limits (Roblox "error codes and limits" page)

| Limit | Value |
|---|---|
| Store, key and scope name | 50 characters each |
| Value per key | 4,194,304 characters of serialized JSON |
| Per key, rolling 60 s, all servers | read 25 MB, write 4 MB |
| Experience requests per minute | read 300 + 40 per concurrent user, write 300 + 20 per user |
| Server default requests per minute | read and write 60 + 40 per player in that server |
| Queue per request type | 30 waiting requests, then error codes 301 to 306 |
| Total storage | 500 MB + 1 MB per lifetime user |

`UpdateAsync` spends both budgets. Do not save on every coin pickup.

## ProfileStore and session locking

**The problem:** a player leaves server A and joins server B before A has saved. Both write. One wins, the other's changes vanish, or items duplicate.

**The fix:** ProfileStore takes a **session lock** per profile. Only one server holds a player's data. A server that wants it asks the holder to make a final save, then takes over. Autosave and the save at shutdown are done by the module (it exposes an `AUTO_SAVE_PERIOD` constant; the default value is not on the pages read, so unverified here, though its changelog says the default rose from 30 s to 300 s).

| API | Meaning |
|---|---|
| `ProfileStore.New(name, template)` | Like `GetDataStore`. The template is copied into new profiles only |
| `:StartSessionAsync(key, { Cancel = fn })` | Returns a profile, or `nil` if it gave up. Docs: kick the player on `nil` |
| `profile.Data` | The table you change. Saved while the session is active |
| `profile:Reconcile()` | Adds keys that are new in the template |
| `profile:EndSession()` | Final save and release. Must be called, or it keeps making requests |
| `profile.OnSessionEnd` | Fires on your own end, on a takeover, on shutdown |
| `profile:AddUserId(id)` | Links the key to a user for data-erasure requests |
| `profile:Save()` | Manual save for critical moments. One `UpdateAsync` each |
| `ProfileStore.Mock` | Fake store, forgotten at server shutdown |

It is not for leaderboards or global state, and not for fast writes from several servers to non-player data.

### What this repo does (`PlayerData.luau`)

- Key is `UserId`, store name `<storeName>_Profiles`. Old saves copied in once and never touched, so rollback is safe.
- **Kick, never play blank.** If the session cannot start or is taken, the player is kicked with a message. This is the right default.
- **Real behaviour differs from the docs.** The ProfileStore API page says `StartSessionAsync` returns `nil` and documents no error. On 26 Nov 2026 the real module **threw** when the same server already held the key. `PlayerData.load` wraps the call in `pcall` and treats a throw like `nil`. Keep that wrapper; the docs would not have warned you.
- Tests use fakes under Lune; the real module was only checked against its Mock. Still open: a real DataStore and a lock fight between two real servers (`tooling.md`, #31). Do this on a published test server before selling anything.

## MemoryStore and MessagingService

| | MemoryStore | MessagingService |
|---|---|---|
| Shape | Hash map, sorted map, queue | Publish to a topic, subscribers get it |
| Calls | Via `MemoryStoreService` | `PublishAsync(topic, message)`, `SubscribeAsync(topic, cb)` (both yield) |
| Durable | No. Evicted on expiry | No. A missed message is gone |
| Limits read | Quota 64 KB + 1.2 KB per user; request quota 1,000 + 120 per concurrent user per minute; max 32 KB per value; max 1,000,000 items and 100 MB per sorted map or queue | **Unverified.** The pages read give no message size or rate limits. Look them up before use |

Use MemoryStore for shared-between-servers state that may be lost (a round-robin lobby, a global event counter). Use MessagingService for "something happened" notices (a global announcement). Both need `pcall`. Topple Crew's rounds are per server, so it needs neither today. A "crew across servers" feature would.

## ConfigService (live tuning)

- `ConfigService:GetConfigAsync()` returns a `ConfigSnapshot`; `GetConfigForPlayerAsync(player)` returns one for a player (needed for per-player experiments). `SetTestingValue(key, value)` and `ClearTestingValue(key)` fake a value in Studio.
- Server only in practice: `docs/tuning.md` saw it throw in Edit mode ("only available in the game server").
- Values change on live servers within a few minutes (the repo notes up to 5, from earlier checks; the class page does not state an interval).
- `Tuning.luau` is a model: defaults in `Config.luau`, a `SPEC` with ranges, one warning per bad value, values applied only between rounds (`Tuning.refresh()` at round start). A bad number in Creator Hub cannot break a round. Do not store secrets in configs.
- Per-player experiments are the wrong tool for round-wide values (teammates would get different rules). `tuning.md` explains.

## Open Cloud

Roblox's REST APIs for working with an experience from outside it. Auth is an **API key** (easiest) or **OAuth 2.0**. Legacy cookie-based APIs are not recommended. Areas named: data stores, memory stores, game updates and server restarts, users and restrictions, game passes, avatars and inventory. Scopes, IP allowlists and v1/v2 versioning were not on the pages read (unverified). The Studio MCP connector's `open_cloud_invoke` and its skills (`rbx-open-cloud-usage`, `rbx-permissions`) cover game passes, developer products and settings; load the skill first. Keep keys out of git (CLAUDE.md rule); never paste a key into a doc or a prompt.

## Publishing and rollbacks

1. First publish: File, Publish in Studio. Fill name, icon, thumbnail, genre, description, save. Roblox creates the experience with its UniverseID.
2. Audience: private by default (you, editors, group roles). The Playtest tab allows up to 10 early testers. The Public tab opens it, with a Friends-only toggle.
3. Release asks the content questionnaire. "No age-restricted content" gives "Content May Vary" and reaches age-checked users 16+, which matches Topple Crew's "available to players 16+". You can release up to 5 never-released games a day.
4. Updates: publish the new version, then **restart servers** so live servers pick it up. The publish page does not say that publishing itself restarts them. How restarts treat active players was not on the pages read (unverified; the "Update games" page returned 404). Test before a risky change.
5. Version History keeps every published version. **Rollback:** Studio, Window, Version History, "Open Local Copy" on the version, then File, "Save to Roblox As" over the place. Or Creator Dashboard, Creations, Configurations, Places, Version History, Restore. **Restoring creates a version but does not publish it.** Publish it, then restart servers.
6. Publishing needs version notes; Studio can draft them from your notes since the last publish.

What rolls back and what does not: code and map roll back with the place. **Saved player data does not.** If a bad version corrupts saves, rolling back the code leaves the bad data. That is why `PlayerData` never overwrites old saves, and why a data change needs a migration with the old shape kept. ConfigService values are separate: delete the key or restore an earlier revision (`tuning.md`).

## Checklist before a publish that changes saves

- [ ] New keys added to the template (`Reconcile` fills them), no key renamed
- [ ] Old data still loads (add a test with the old shape)
- [ ] Studio's fake store used, then a published test server for the real one
- [ ] Version notes written, previous version known, restart planned

## Sources

- https://create.roblox.com/docs/cloud-services/data-stores
- https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
- https://create.roblox.com/docs/cloud-services/data-stores/best-practices
- https://create.roblox.com/docs/cloud-services/memory-stores
- https://create.roblox.com/docs/cloud-services/cross-server-messaging
- https://create.roblox.com/docs/reference/engine/classes/MessagingService
- https://create.roblox.com/docs/reference/engine/classes/ConfigService
- https://create.roblox.com/docs/cloud
- https://create.roblox.com/docs/projects/version-history
- https://create.roblox.com/docs/production/publishing/publish-games-and-places
- https://madstudioroblox.github.io/ProfileStore/
- https://madstudioroblox.github.io/ProfileStore/api/

Checked: 2026-12-01
