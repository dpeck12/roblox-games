# How Roblox works

Written for: Dan, new to Roblox, who wants the mental model behind every other doc here. Checked against Roblox's Creator Hub on 1 Dec 2026. Each idea is tied to a file in this repo.

## The shortest version

A Roblox game is a tree of objects (the **data model**). Roblox runs one copy of it on a **server** and one copy on each player's **client** (their phone, PC or console). The server decides what is true. Clients show it and ask for things. Scripts are objects in the tree, and where a script sits decides where it runs.

## Words you will see

| Word | Meaning | In this repo |
|---|---|---|
| Experience (also called "game") | The thing players find and join. Roblox's own docs mostly say "game" or "project". | Topple Crew, Practice Obby |
| Place | One 3D space with its own parts, scripts and UI, like a scene or a map. An experience holds one or more. | One place per game, built by `rojo build games/topple-crew` |
| Universe | The id Roblox gives an experience when you first publish ("a unique UniverseID"). | Shown in Creator Hub, not stored in git |
| Studio | Roblox's editor. Build, script, test, publish. Has playtest modes and a device simulator. | Opened on the Rojo-built place |
| Data model | The object tree for a place. Services are its top branches. | `default.project.json` maps our folders onto it |

The projects page says a project holds places, assets and settings, and that each place is represented by a data model. It does not define "experience" or "universe", so those two rows lean on the publishing page and common use (partly unverified).

## Edit, server, client

| Copy | Exists when | What it is |
|---|---|---|
| Edit data model | You are editing in Studio, or published | The saved place |
| Server (runtime) data model | A live server or a Studio Play session | Roblox copies the published place and runs it on its servers |
| Client data model | Each connected player | A copy the server keeps in sync |

Studio's Play mode runs a server and a client together on your machine. The MCP connector's `execute_luau` can target the **Server** or **Client** datamodel separately. Our docs say "run it in the Server datamodel" for that reason (`docs/testing.md`).

Real players have 100 to 300 ms of latency. Studio defaults to none. Add 50 to 150 ms each way in Studio Settings, Network to feel what players feel. `docs/testing.md` measured this on 3G, 4G and Wi-Fi presets.

## Replication and filtering

The server keeps clients in sync: the world, physics and chat. Three directions matter:

1. **Client to server:** the player asked for something. Always untrusted.
2. **Server to one client:** private data, such as a player's own inventory.
3. **Server to all clients:** shared moments, such as a countdown.

Changes made on a client do not go back to the server. Roblox docs now say this as "never trust the client" and "the server is the source of truth". The old name for the setting was FilteringEnabled. The pages read for this doc do not use that word, so treat it as history: it is always on in practice (unverified wording).

## Where scripts run

| Script type | Runs on | Where it sits | In this repo |
|---|---|---|---|
| Script (default RunContext is Legacy) | Server | ServerScriptService, Workspace | `games/topple-crew/src/server/init.server.luau` calls `Round.start()` |
| LocalScript | The player's device | StarterPlayerScripts, StarterGui, StarterCharacterScripts | `src/client/init.client.luau` |
| ModuleScript | Whoever calls `require` on it | Anywhere | `Config.luau`, `Round.luau`, `Demolition.luau` |

A Script can also be set to RunContext `Client` and run from ReplicatedStorage, but this repo does not do that. Rojo file names decide the type: `.server.luau` is a Script, `.client.luau` a LocalScript, plain `.luau` a ModuleScript (README).

Why modules matter: Roblox advises putting as much shared code as possible into ModuleScripts. Topple Crew does this. `shared/Config.luau` holds remote names, phases and tuning defaults, and both sides require it so a typo cannot make them disagree (a test checks unique names).

## Services and what replicates

| Service | Visible to | Use | In Topple Crew |
|---|---|---|---|
| Workspace | Everyone, 3D world | Things you see and that move | `Site` folder, `Ground`, `Spawn` built by `Site.luau` |
| ReplicatedStorage | Server and clients | Shared modules, remotes | `Shared` (game), `Kit` (shared package), `Remotes` folder made at runtime |
| ReplicatedFirst | Client, first | Loading screen code | Not used |
| ServerScriptService | Server only | Server Scripts, never sent to clients | `Server` folder |
| ServerStorage | Server only | Server modules and things to clone later | `Packages` (kit server modules), `ServerPackages` (ProfileStore), `UnitTest` |
| StarterGui | Copied to each client's PlayerGui | UI, resets on respawn unless the gui sets `ResetOnSpawn = false` | Only `ScreenOrientation = Sensor` is set; the HUD is built in code by `Ui.luau` |
| StarterPlayer, StarterPlayerScripts | Copied to client | Client scripts | `Client` folder |
| Lighting | Everyone | Sky, shadows, post effects | Set in `default.project.json` (ShadowMap, Atmosphere, Bloom) |

Security rule from this table: anything in ReplicatedStorage or Workspace can be read by an exploiter. Roblox says exploiters can decompile any replicated script. Keep secrets and rules in ServerScriptService or ServerStorage. That is why `UnitTest` sits in ServerStorage, not ReplicatedStorage.

## Remotes: how client and server talk

| Tool | Direction | Waits? | Use for |
|---|---|---|---|
| RemoteEvent | Either way | No | Almost everything. `FireServer`, `OnServerEvent` (first argument is always the Player), `FireClient`, `FireAllClients`, `OnClientEvent` |
| RemoteFunction | Request and reply | Yes | Rare. `InvokeClient` is risky: a client error becomes a server error, a disconnect throws, no reply hangs the server |
| UnreliableRemoteEvent | Either way | No | Frequent, loss-tolerant data. Messages over 1,000 bytes can be dropped |

What survives the trip: functions arrive as `nil`, tables are copied, metatables are lost, and an Instance only one side can see arrives as `nil`. Roblox also throttles client-to-server remotes (the rate is not on the page read, so unverified).

### Validate every remote, in this order

From Roblox's "Securing the client-server boundary" page:

1. Is it the right moment and does the player have permission (phase, alive, near)?
2. Right type and shape? Reject a table where an Instance should be. Check the Instance is in the expected place and class.
3. Sane values? Range checks, and `math.isfinite()` because NaN fails every comparison and slips past a range check.
4. Rate limit on the server (Roblox provides a token bucket example; drop the bucket when the player leaves).
5. Server state check (cooldown, count left).
6. Do not relay blindly with `FireAllClients`.

## In Topple Crew this is...

- **Four remotes**, created by the server in `Round.makeRemotes` from the list `Config.REMOTES`: `PlantCharge`, `Detonate`, `Blast`, `Invite`.
- **`PlantCharge` handler** (`Round.luau`) checks phase and `site`, then `Demolition.toggleCharge` checks the block is a real site block (`isSiteBlock`), the position is a `Vector3`, the hit is near the block, and the charge cap (`Tuning.get("CHARGES_PER_SITE")`). Good: type, ownership and state checks.
- **Gap 1:** the distance check `(position - block.Position).Magnitude > block.Size.Magnitude` is false for NaN, so a NaN position passes and a marker is made there. A `math.isfinite` check on the three components closes it. A test would need to be seen failing first (CLAUDE.md rule).
- **Gap 2:** no per-player rate limit on `PlantCharge`. A client can toggle charges thousands of times a second; each toggle creates or destroys a Part.
- **Gap 3:** `Detonate` accepts any player once one charge exists. The design doc's griefing mitigation says detonation happens when everyone has planted or the timer ends. The code allows any one player to end planning early. Decide which is intended and fix the doc or the code.
- **Server to clients:** state goes out as **attributes** on ReplicatedStorage (`Phase`, `Countdown`, `ResultStars`) and on each Player (`DailyStreak`). Clients listen with `GetAttributeChangedSignal` and re-render (`init.client.luau`). Attributes are a light way to publish small state without a remote. `Blast` is a RemoteEvent because it is a one-off event with positions for effects.
- **Client feedback before the server answers:** `showTapFeedback` draws a ghost charge at once, then the server decides. This is the usual pattern for hiding latency without trusting the client.

## Sources

- https://create.roblox.com/docs/projects
- https://create.roblox.com/docs/projects/client-server
- https://create.roblox.com/docs/projects/data-model
- https://create.roblox.com/docs/scripting/locations
- https://create.roblox.com/docs/scripting/events/remote
- https://create.roblox.com/docs/scripting/security/security-tactics
- https://create.roblox.com/docs/scripting/security/client-server-boundary
- https://create.roblox.com/docs/production/publishing/publish-games-and-places
- https://create.roblox.com/docs/studio/testing-modes

Checked: 2026-12-01
