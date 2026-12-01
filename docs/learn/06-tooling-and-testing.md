# Tooling and testing

Written for: whoever sets up a machine, adds a tool, or wonders why a check passes or fails. Checked against each tool's own docs on 1 Dec 2026, plus this repo. Decisions and history are in [../tooling.md](../tooling.md); how to run the tests is in [../testing.md](../testing.md). This page does not repeat them. It explains what each tool is and where it stops.

## The pipeline

```
VS Code (edit .luau) -> stylua + selene + luau-lsp (check) -> Rojo (sync or build) -> Studio (run) -> publish
                              Wally installs libraries ^     Lune runs tests without Studio
```

Pinned versions are in `rokit.toml`: rojo 7.7.1, selene 0.32.0, stylua 2.6.0, lune 0.11.1, wally 0.3.2, luau-lsp 1.70.1.

## Each tool

| Tool | What it is | Command here | Where it stops |
|---|---|---|---|
| **Rokit** | Toolchain manager. Installs the pinned tools for a project | `rokit install` | Docs read list `init`, `add`, `install`, `list`, `update`, `authenticate`, `self-update`, `self-install`. `rokit.toml` format and trust prompts were not on the page (the repo's `tooling.md` says each new tool must be trusted, and CI trusts them by name; unverified against Rokit docs) |
| **Rojo** | Maps files on disk onto the Roblox tree and live-syncs them into Studio | `rojo serve games/topple-crew`, `rojo build games/topple-crew -o build/topple-crew.rbxl` | One-way in practice. Cannot sync binary data (Terrain, CSG parts), `MeshPart.MeshId` or `HttpService.HttpEnabled`. Things only in Studio are not in git |
| **Wally** | Package manager (like npm) with a registry | `wally install` inside `wally/` | Not Rojo; it only downloads. Realms: `shared` (client and server) or `server`. Sections: `[dependencies]`, `[server-dependencies]`, `[dev-dependencies]`. `wally.lock` pins exact versions |
| **StyLua** | Formatter, deterministic, rewrites from the parse tree | `stylua games packages tools`, `stylua --check ...` | Only style. `--check` exits 1 if anything needs formatting. Config in `stylua.toml` (tabs, 120 columns, double quotes) |
| **selene** | Linter: unused variables, shadowing, suspicious code | `selene games packages tools` | Does not understand types. `selene.toml` here is just `std = "roblox"`. Lint list and CLI details were not on the pages read (unverified) |
| **luau-lsp** | Luau's type checker with Roblox API types, also the VS Code language server | `lune run tools/typecheck` | Only as strict as the file's mode. All repo files are nonstrict (doc 03), so it catches little |
| **Lune** | Standalone Luau runtime. Built in Rust. Libraries: fs, net, process, regex, roblox, serde, stdio, task, datetime, luau | `lune run tools/test` | Not meant to run a real game: no physics, no rendering. It has a Roblox library to read place files, and a port of the task scheduler |
| **Studio MCP connector** | A local MCP server built into Studio. Lets an AI client read and edit scripts, run Luau in Edit, Client or Server, playtest, take screenshots and send input | Enable it in Studio, Assistant, Manage MCP Servers | Acts on the open place with your rights. Connect only trusted clients. Every call needs a `studio_id` from `list_roblox_studios` |

### Rojo project file in this repo

`games/topple-crew/default.project.json` is the map. Rules read from Rojo's project format page:

- `$path` is relative to the project file; `{ "optional": ... }` (used for `wally/Packages`) lets a build work before Wally has run.
- `$className` is optional when `$path` is set or the instance is a service. `$properties` sets values such as `Lighting.Technology`.
- `$ignoreUnknownInstances` defaults to false when `$path` is set. That is why the kit's old pasted copies survive a sync and must be deleted by hand (`kit.md`).
- File names decide script type (`.server.luau`, `.client.luau`, `init`): stated in this repo's README, not on the Rojo pages read.
- The Rojo port: CLAUDE.md says Topple Crew serves on 34873. Rojo's default is 34872. Localhost is not on Studio's HTTP allowlist from here, so new code is pasted through the connector's `execute_luau` and `multi_edit` instead.

## Test strategy: what is tested where

| Layer | Tool | Covers | Cannot cover |
|---|---|---|---|
| Pure rules | Lune (`tools/test`) | Scoring, daily contract, config ranges, theme contrast, framing maths, rest tracker, analytics funnel, saves with fakes | Anything that needs the engine |
| Engine behaviour | Studio via the connector | Collapse timing (`tools/settle-rig.luau`), rendering numbers (`SceneAnalysisService`), remotes, real ConfigService, real ProfileStore Mock | Real phones, real DataStore, two servers |
| Layout | Device matrix (`Kit.UiAudit`) | Overlap, size, contrast on 5 devices in both orientations | Thumb reach, real notches |
| Network | Studio's network simulator | Delay, jitter, small loss | Bandwidth caps, real mobile networks |
| Type | luau-lsp (`tools/typecheck`) | Obvious type errors | Most things, while code is nonstrict |

How the Lune runner works (`tools/test.luau`): `rojo build` makes a place file, Lune reads it with its `roblox` library, and the same `RunUnitTest` harness and cases run as in Studio. Lune stubs services it lacks (`Players` is a fake). Reading `part.SetNetworkOwner` outside a `pcall` fails under Lune because the method is missing, which is why `Site` and `Demolition` call it inside a function in a `pcall`. That is an example of production code shaped by the test tool, and it is harmless.

Habits that work (all from the repo's own notes):

- **Seams, not mocks of the world.** `Analytics.service`, `Tuning.service` and `deps` on `PlayerData.new` are nil in the game and filled by tests.
- **A new rule gets a test that was seen to fail first.** Break the rule on purpose, see red, restore.
- **Move logic out of untestable scripts.** `Round.luau`'s timing and `Ui.luau` are not unit tested; logic that grows there should become a module.
- **Test the real module once.** The ProfileStore check found a throw that the fakes hid (doc 04).

## What works and what does not

Works:

- Rojo plus Rokit pinned tools: a new machine is `rokit install`, `wally install`, `rojo build`.
- 125 tests in about 0.3 s under Lune for Topple Crew, plus 33 kit tests against practice-obby.
- Studio connector for runtime checks, with the Server datamodel as the place to run harness code.

Does not, or is weak:

- **Type checking is nominal** (no `--!strict` anywhere). Highest-value cleanup for the least work.
- **Docs have drifted.** `tooling.md` still says "34 of 43 tests"; `testing.md` says 125. Wally and luau-lsp are described as "blocked on trust" in one section and "Done" in the table above it. Fix when next editing.
- **CI status unclear.** `.github/workflows/ci.yml` exists, and `tooling.md` says CI runs the checks. The browser-games repo deleted its workflows on 26 Nov 2026 to save minutes. Whether this repo's workflow actually runs was not checked; confirm before relying on it.
- **Studio-only drift.** Hand-built things in Studio live in the place, not in git; Rojo does not delete unknown instances.
- **Physics is checked by measurement, not assertion.** The settle rig reports a time. A unit test for "collapse under 10 s" would be flaky by nature (doc 02).
- **No test of `Round`'s phase flow.** A fake-clock seam would let Lune cover plan, countdown and score ordering, which `testing.md` lists as a gap.

## Adding a tool: the short rule

Same as `tooling.md`: do not add on speculation. Add when a real problem appears, pin it in `rokit.toml` (or `wally.toml`), add a test or a check that shows it works, and update the CI trust list if CI exists.

## Sources

- https://rojo.space/docs/v7/
- https://rojo.space/docs/v7/project-format/
- https://rojo.space/docs/v7/sync-details/
- https://github.com/rojo-rbx/rokit
- https://github.com/UpliftGames/wally
- https://github.com/JohnnyMorganz/StyLua
- https://kampfkarren.github.io/selene/
- https://lune-org.github.io/docs
- https://create.roblox.com/docs/studio/mcp
- https://create.roblox.com/docs/studio/testing-modes
- https://create.roblox.com/docs/luau/type-checking

Checked: 2026-12-01
