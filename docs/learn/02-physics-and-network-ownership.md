# Physics and network ownership

Written for: whoever changes how blocks fall, break or settle in Topple Crew, and needs to know what the engine does underneath. Checked against Roblox's Creator Hub on 1 Dec 2026. Measured numbers about this game live in [../performance.md](../performance.md); this page explains why they look the way they do.

## The model in five lines

- Every part is either **anchored** (never moves) or **unanchored** (the engine simulates it).
- Parts joined by a rigid weld or a joint form an **assembly**. Physics treats an assembly as one rigid body.
- The engine steps physics many times a second. Default (Fixed) is 240 Hz, about 4 steps per frame at 60 fps.
- Each simulated assembly is **owned** by the server or by one client, and the owner computes its physics.
- Assemblies that stop moving go to **sleep** and cost almost nothing.

## Assemblies, welds and constraints

| Thing | What it does | Notes |
|---|---|---|
| WeldConstraint | Fixes two parts' relative position and rotation, even when not touching | No Attachments needed. The page for it has no cost or break notes |
| Other constraints (Hinge, Spring, Rope, Rod, Ball Socket, Prismatic, Cylindrical, Universal, Plane, Rigid, No Collision) | Model real connections | Most need one or two Attachments |
| Assembly | One or more parts rigidly joined (WeldConstraint or Motor6D) | `AssemblyRootPart`, `AssemblyLinearVelocity`, `AssemblyCenterOfMass`, `AssemblyMass` |
| Root part | The part the assembly is "about" | Chosen by the engine: anchored first, then non-Massless, then higher `RootPriority`, then largest face. You cannot set it |

Rules that bite:

- Welds and joints only work inside Workspace (or a WorldModel).
- `ApplyImpulse` pushes at the assembly's centre of mass, so impulsing one welded block pushes the whole chunk.
- Setting velocity directly can look unrealistic. Roblox prefers `ApplyImpulse`, `LinearVelocity` or `VectorForce`. Topple Crew sets `AssemblyAngularVelocity` once at the blast for the tipping start, which is a one-off nudge and fine.
- Anchoring one part of an assembly makes the rest implicitly anchored. Anchoring several splits the assembly into separate ones. Roblox says to anchor only the root part of an assembly, because anchoring every part makes more assemblies.
- `AssemblyMass` is infinite if any part is anchored.

Turn on **Assemblies** and **Awake parts** in Studio's Visualization Options (top right of the viewport during playtest) to see these. Studio's Mechanisms option outlines groups that share a step and an owner.

## Network ownership

| Fact | Detail |
|---|---|
| Default | Server owns any BasePart by default. Anchored parts are always the server's and cannot be changed |
| Automatic | For unanchored parts the engine may hand ownership to a nearby client, based on hardware capacity and how close the player's character is |
| Whole mechanism | With no anchored part, setting ownership on one assembly sets it for every assembly in the mechanism |
| Set it | `BasePart:SetNetworkOwner(player)` from a server script. `SetNetworkOwner(nil)` makes the server the owner. `SetNetworkOwnershipAuto()` goes back to automatic. `CanSetNetworkOwnership()` returns a boolean plus a reason. `GetNetworkOwner()` and `GetNetworkOwnershipAuto()` read it |
| Why it exists | Client-owned physics feels instant for that player and spreads CPU away from the server |
| Cost of server ownership | Roblox warns it can look jittery for clients and tells you to use it conservatively, for gameplay-critical objects |
| Security | The server cannot verify physics a client owns. An owner can teleport parts, fling others and fire `Touched` without a touch |

Studio draws ownership outlines in playtest: green means your client owns and simulates it, red means your client simulates it in a buffer zone but another owner holds it, white or grey means the server or another client, black means nobody (physics does not apply).

The requirement is "do not let one player's device decide where debris lands", and Topple Crew meets it: everyone must see and score the same collapse.

## Sleeping

An assembly sleeps when it is below all of these (values from Roblox's sleep page):

| Threshold | Value |
|---|---|
| Linear velocity | 0.33 studs/s |
| Rotational velocity | 0.42 studs/s (measured on the bounding sphere, so big assemblies need to turn more slowly) |
| Linear and rotational acceleration | 0.24 studs/s² |

Things that wake it: a hit from something faster than 1 stud/s, changing `Anchored`, `CanCollide`, `Massless` or `AssemblyLinearVelocity`, any non-zero impulse, changing gravity or wind, creating or changing an attached constraint, and being inside an Explosion's `BlastRadius`. A neighbour joined by a constraint that wakes keeps a sleeping assembly in a "sleep-checking" state (wakes at 0.48 studs/s linear, 0.59 rotational, or 16.9 studs/s² acceleration).

Why it matters here: `docs/performance.md` found one 86-block welded chunk rocking in and out of "still" (issue #24). The engine's own threshold (0.33) is lower than the game's `SETTLED_SPEED = 1` stud/s, so a chunk can be "still" to the game while the engine still counts it awake. That is not a bug, it is a different question: the game asks "is the collapse over?", the engine asks "is this safe to skip?".

## Step rate

| Mode | Rate | Notes |
|---|---|---|
| Fixed (default) | 240 Hz for everything | Roblox suggests it for racing, destruction and tank-style mechanisms that need accuracy |
| Adaptive | 240, 120 or 60 Hz by island | "Up to 2.5 times" faster physics, recommended in most cases. Mixing 240 Hz islands with slower ones pulls those up to 240 Hz and can cancel the gain |

Set `Workspace.PhysicsSteppingMethod` to `Adaptive` to switch. Topple Crew does not set it, so it runs Fixed. That fits "destruction" by Roblox's advice. It also means the server pays 4 steps per frame, which `performance.md` saw as the 37 to 52 ms spike on the blast frame.

## Determinism: do not count on it

- The Topple Crew design doc says physics is "not exactly repeatable". Week 2 measured 48 to 56 percent on the same plan.
- The Roblox adaptive page does not discuss determinism, and no page read states a guarantee either way. Treat it as **not deterministic** (unverified in the docs).
- So a bot or test cannot replay a collapse and expect the same score. The repo handles this correctly: unit tests cover the star rules with fake sites, and physics is checked with a settle rig and measured ranges (`tools/settle-rig.luau`).
- Tune so a good plan clears a threshold comfortably (the star bar is 0.4, zone radius 16 studs).

## Cost of moving parts

- Cost scales with awake assemblies, constraints and contacts, not with total parts. Sleeping and anchored parts are cheap.
- Roblox's tips: anchor parts that do not need simulation, reduce joints and constraints, set `CanCollide`, `CanTouch` and `CanQuery` to false on parts that do not need them (collision geometry still uses memory), use `Box` or `Hull` collision fidelity for small or medium meshes.
- Topple Crew's blocks are plain Parts (no MeshParts), so fidelity does not apply. The marker, target zone and ghost parts already turn `CanCollide`, `CanQuery` and `CanTouch` off.

## What Topple Crew does today

| Choice | Where | Verdict |
|---|---|---|
| Blocks are unanchored Parts joined by `WeldConstraint` | `Site.buildGrid` | Right tool. Welds make the tower stand as one body |
| `CustomPhysicalProperties` per material (density 0.6 or 1.8, friction 0.6, elasticity 0.05) | `Site.makeBlock` | Fine. Check on the engine that elasticity 0.05 is what you want for landing |
| Server owns every block: `SetNetworkOwner(nil)` at build, then again every 0.5 s | `Site.build`, `Demolition.watchCollapse` | Needed because cut chunks can be auto-assigned to a nearby client |
| Break welds, pulverise, `ApplyImpulse`, wait one `Heartbeat` for regrouping | `Demolition.detonate` | Matches the docs: assemblies are rebuilt on the next step |
| Rest by drift: `RestTracker` (0.75 studs for 1.5 s) | `packages/server/RestTracker.luau` | Good answer to the rocking chunk |
| After settle, `Anchored = true` on every block | end of `watchCollapse` | Works. See idea 2 |
| Fixed 240 Hz | not set | See idea 3 |

## What could be improved

1. **Set ownership per chunk, not per block, and not blindly.** The refresh loop calls `SetNetworkOwner(nil)` inside a `pcall` with a new closure for every block (up to about 300) every 0.5 s. Ownership applies to the whole assembly, and the loop already groups blocks by `AssemblyRootPart`. Calling it once per root, and skipping roots where `GetNetworkOwnershipAuto()` is already false, would cut that work. Measure first with the MicroProfiler (see doc 03).
2. **Anchor the root, not every block.** Roblox says anchoring every part of an assembly makes more assemblies than anchoring the root. At the end of a round this is cheap, but if frozen chunks are ever kept for long, anchor each chunk's root.
3. **Test Adaptive against Fixed.** One A/B on the six sites (collapse seconds, score range, server frame max) would show if Adaptive saves time without changing scores. Roblox's advice leans Fixed for destruction, so expect to stay on Fixed; the measurement is cheap.
4. **Align the settle rule with the engine.** A chunk at 0.33 studs/s sleeps, so a very slow chunk costs nothing. The 1.5 s stillness window mostly pays for flung single blocks. A debris grace period (idea in `performance.md`) is the next step if capped rounds show up in the `CollapseTimed` analytics.
5. **Eight players.** Nothing here changes with more players because the server owns all blocks, but the blast frame lands on everyone at once. This is still unmeasured.

## Sources

- https://create.roblox.com/docs/physics/assemblies
- https://create.roblox.com/docs/physics/network-ownership
- https://create.roblox.com/docs/physics/mechanical-constraints
- https://create.roblox.com/docs/physics/sleep-system
- https://create.roblox.com/docs/physics/adaptive-timestepping
- https://create.roblox.com/docs/scripting/security/network-ownership
- https://create.roblox.com/docs/workspace/collisions
- https://create.roblox.com/docs/performance-optimization/improve
- https://create.roblox.com/docs/reference/engine/classes/BasePart
- https://create.roblox.com/docs/reference/engine/classes/WeldConstraint

Checked: 2026-12-01
