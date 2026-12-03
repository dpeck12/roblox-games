# Luau and performance

Written for: whoever writes or reviews Luau in this repo and wants to know which language features and performance habits matter on Roblox. Checked against Roblox's Creator Hub and luau.org on 1 Dec 2026.

## Luau in one page

Luau is Roblox's version of Lua: faster, with optional types. Things you will use daily:

| Feature | Example | Seen in this repo |
|---|---|---|
| `local` everywhere | `local Config = require(...)` | All files |
| String interpolation | `` `Blast in {countdown}…` `` | `init.client.luau`, `Tuning.luau` |
| `if` as an expression | `local direction = if outwards.Magnitude > 0.01 then outwards.Unit else Vector3.zAxis` | `Demolition.luau` |
| Compound assignment | `sum += position` | `Demolition.luau` |
| Generalized `for` | `for _, block in site.blocks do` (no `pairs` needed) | `Demolition.luau` |
| Frozen tables | `table.freeze({...})` | `Config.luau`, `Tuning.SPEC` |
| Built-in `Vector3`, `CFrame`, `UDim2` | `Vector3.one * size` | everywhere |
| `pcall` for anything that can fail | `pcall(snapshot.GetValue, snapshot, key)` | `Tuning.luau`, `PlayerData.luau` |
| Attributes | `block:SetAttribute("Role", role)` | `Site.makeBlock` |

## Modules

A ModuleScript runs once, on the first `require`, and returns one value. Every later `require` gets the same value (the cache). This is why `Config` is shared state and why modules are the default way to organise code. A module cannot be `require`d from a Parallel phase.

Layering in this repo: games require the kit (`packages/`), never the reverse. The game's `Tuning.luau` exposes `Tuning.service = nil` as a **test seam**: tests put a fake there. This is the repo's way to test code that touches Roblox services. Copy it.

## Types

Luau checks types in three modes, set by a comment on line 1:

| Mode | Behaviour |
|---|---|
| `--!nocheck` | No checking |
| `--!nonstrict` | **The default** (luau.org). Only annotated things are enforced; when the checker cannot tell, it uses `any` and stays silent |
| `--!strict` | Tracks types through the whole file and flags mismatches |

**Finding for this repo (1 Dec 2026):** a search of every `.luau` file found no `--!` line, so all code was in the default nonstrict mode and `tools/typecheck.luau` (luau-lsp) passed without really checking much.

**Done 3 Dec 2026 (#42):** 13 pure modules are `--!strict`: `Progress`, `Theme`, `Modifier`, `FxPlan`, `SfxPlan`, `Guide`, `ResultText`, `ScenePlan`, `RateLimit`, and the kit's `Contrast`, `Framing`, `Limits`, `RestTracker`. Moving them found no bug, but needed annotations (the first run gave about 80 errors, nearly all "unknown type used in an operation" on untyped parameters). Two spots changed shape: `ScenePlan.trees` used `x = nil` as a "no spot found" flag (now an explicit `found`), and `floorSpot` returns `nil, nil, nil` when it fails. A deliberate type error in a strict file fails `lune run tools/typecheck`. Rule for new pure modules: start the file with `--!strict`. Modules that touch the engine (Ui, Effects, Site, Round) stay nonstrict for now.

Syntax you need: `local x: number = 1`, `function f(a: string, b: number?): boolean`, optional with `?`, lists `{string}`, maps `{[string]: number}`, function types `(number) -> number`, `typeof(value)`, casts with `::`, generics `type List<T> = {T}`, and `export type` in a module so others write `Module.TypeName`. Roblox classes and enums are types (`Part`, `Enum.Material`).

## The task library and the frame

| Call | Does | Use it for |
|---|---|---|
| `task.spawn(f, ...)` | Runs now, through the scheduler | Start work and keep going |
| `task.defer(f, ...)` | Runs after the current code, same frame | The replacement for legacy `spawn()` |
| `task.delay(n, f, ...)` | Runs after n seconds, next Heartbeat step | One-off timers |
| `task.wait(n)` | Yields n seconds, resumes on a Heartbeat, returns real elapsed time | Loops with pauses |
| `task.cancel(thread)` | Stops a scheduled thread | Cancelling a delay |
| `task.synchronize()` / `task.desynchronize()` | Move between serial and parallel phases inside an Actor | Parallel Luau only |

Do not use the old global `wait`, `spawn`, `delay`. Roblox calls them less optimised and less configurable.

Frame events: `RunService.Heartbeat` fires after physics each frame, `RenderStepped` before drawing on the client (the doc pages read describe Heartbeat only, so the others are unverified here). Roblox says to keep work on high-frequency events (PreRender, PreSimulation, PostSimulation, Heartbeat) small, and to split large jobs across frames.

In Topple Crew: `Round.luau` waits with `task.wait()` in the plan loop and `task.wait(1)` for the countdown. `Demolition.watchCollapse` loops on `RunService.Heartbeat:Wait()` and uses `dt` from it, so it is frame-rate independent. `Effects.luau` uses `RenderStepped` for the camera shake and disconnects when done.

## Promise, Signal, Janitor

Community libraries installed with Wally. This repo has not adopted them: `docs/tooling.md` audited every connection and timer on 26 Nov 2026 and found nothing accumulating, no multi-step async flow and no event fan-out. The rule there is a good one:

| Library | Adopt when |
|---|---|
| Janitor | Objects made per round own several connections (enemies, round-scoped UI) |
| Promise | A flow chains async steps that can fail (purchases, teleports, HTTP) |
| Signal | A module must tell several listeners something happened |

Roblox's own memory advice does the same job without a library: `Disconnect()` every connection, `Destroy()` the owner (which disconnects its events), and remove player entries from tables when they leave.

## Common performance traps

| Trap | Why it hurts | In this repo |
|---|---|---|
| Heavy work every frame | At 60 fps a frame has 16.67 ms. 100 ms per frame means 10 fps | `watchCollapse` loops all blocks per Heartbeat (about 300). Fine now, the first place to look if it grows |
| Allocating in hot loops | More garbage collection | `watchCollapse` builds `chunks` and `nextVelocity` tables each frame, and a `pcall` closure per block each 0.5 s |
| Connections never disconnected | Memory leak, slower events | Audited clean in `tooling.md` |
| Replicating every frame | Network cost | Not done: state goes out as attributes only when it changes |
| Server-only things in ReplicatedStorage | Longer joins, readable by exploiters | Clean: `UnitTest` and packages are in ServerStorage |
| Partial transparency stacks | Overdraw | Target zone is 0.25 transparent, one layer, fine |
| Big textures | Memory goes with pixel count, not file size (1024×1024 is 4× 512×512) | None used |
| Per-block `Destroy` and `Instance.new` spikes | Allocation on one frame | The blast frame spikes to 37 to 52 ms (`performance.md`) |

Luau-specific tips from luau.org/performance: prefer locals to globals, build a table in one literal, `table.create(n)` when you know the size, call methods with `:`, make `__index` a table not a function, avoid allocating in tight loops. Luau has a native 3-component `vector` type for game maths. An optional native-code mode exists for x64 and arm64 and compiles only functions you mark; the syntax is not on the pages read (unverified).

## MicroProfiler

The tool for "which part of the frame is slow".

1. Studio or desktop client: **Ctrl+F6**. Phone: enable it in the in-game Settings, then open the device's IP and port in a browser on the same network (the page reads 30 frames by default; add `/90` for more).
2. Pause on a spike: **Ctrl+P**.
3. Read the bars at the top: orange means worker threads (scripts, physics, animation) are slower than render, blue means render, red means GPU wait over 2.5 ms.
4. Fix the slowest child, not its parent. Right-click a label to zoom to it. Ctrl+F searches by name.
5. Label your own code with `debug.profilebegin("Name")` and `debug.profileend()`.

Gap to close: `performance.md` lists "60 fps on a mid-range phone" as not measured. This is the tool for it, and doc 05 explains the device side.

## Parallel Luau

Scripts under an `Actor` can run on separate cores. `task.desynchronize()` moves a coroutine into a parallel phase, `task.synchronize()` returns it, `ConnectParallel` runs a callback in parallel at once. In a parallel phase you cannot change instances or call `require`, and each API member has a safety tag (Unsafe by default). Good fits: NPC logic, server raycast validation, procedural generation. **Not useful here:** the cost is engine physics, which scripts cannot move to other threads.

## Memory and streaming

- Studio runs server and client together, so its memory is far higher than a device's. The device simulator is not accurate for memory. `performance.md` already says this (3.3 GB in Studio). Judge memory on a real low-end phone.
- Watch **LuaHeap, InstanceCount and PlaceScriptMemory** in the Developer Console. Steady growth means a leak.
- **StreamingEnabled** loads only the parts of Workspace near the player. It is on by default for new places made in Studio. Defaults: `StreamingMinRadius` 64, `StreamingTargetRadius` 1024. Scripts must use `WaitForChild` and expect instances to leave. Roblox calls it the highest-impact memory fix.
- **For Topple Crew it barely matters:** the whole site is about 62 studs across and one camera sees all of it. Streaming would help a large open world. The project file does not set `StreamingEnabled`, so the value lives in the place on Roblox. Check it once in Studio: if it is on, the camera zoomed far from the character could see blocks stream in late (unverified, not checked in this repo).

## Sources

- https://luau.org/types
- https://luau.org/performance
- https://create.roblox.com/docs/luau/type-checking
- https://create.roblox.com/docs/scripting/scheduler
- https://create.roblox.com/docs/reference/engine/libraries/task
- https://create.roblox.com/docs/scripting/multithreading
- https://create.roblox.com/docs/performance-optimization/microprofiler
- https://create.roblox.com/docs/performance-optimization/improve
- https://create.roblox.com/docs/performance-optimization/design
- https://create.roblox.com/docs/workspace/streaming

Checked: 2026-12-01
