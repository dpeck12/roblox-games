# Topple Crew

Co-op physics demolition. The design is in [docs/games/topple-crew.md](../../docs/games/topple-crew.md).

## Run it

```sh
rojo build games/topple-crew -o build/topple-crew.rbxl   # then open it in Studio
rojo serve games/topple-crew --port 34873                # live sync (the obby uses the default port)
```

In Studio, open **Plugins → Rojo**, set the port to `34873` and click **Connect**, then press Play.

## Code

| File | Job |
|---|---|
| `src/shared/Config.luau` | Palette, phases, attribute and remote names, tuning |
| `src/server/Site.luau` | Ground, spawn, and each round's tower, café and target zone |
| `src/server/Demolition.luau` | Charges, blast, implosion tip, crumbling, settling, scoring |
| `src/server/Round.luau` | Plan → Collapse → Score loop, remotes, server-side checks |
| `src/client/init.client.luau` | Input (tap or click to plant, Space or the button to detonate), camera |
| `src/client/Ui.luau` | Soft minimal HUD: status chip, charge dots, DETONATE, results card |
| `src/client/Effects.luau` | Blast glow, sparks, camera shake |

## Week 1 status

- One site (tower, café, target) with the full round loop, tested in Studio through the Studio connector.
- Two charges at the base on the target side bring the tower down onto the target. In testing that scored between 40% and 50% on target, so it's close to the 50% star line. Tune in week 2.
- To do: test on phone in the device emulator, a 2–8 player test, more sites, and a countdown when everyone has planted.
