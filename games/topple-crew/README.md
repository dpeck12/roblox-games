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
- Two charges at the base on the target side bring the tower down onto the target. Before tuning, the same plan scored 48–56% against a 50% star bar, which was a coin toss. Week 2 set the bar to 40% and widened the zone to radius 16. Six rounds then scored 62–66%, all 3 stars.
- Phone layout checked in Studio's Device Simulator: the status chip, charge dots and DETONATE button all fit, with DETONATE in thumb reach. Tapping to plant hasn't been tried with a real finger yet.
- Two-player test (Studio Clients and Servers, 2 players): both players joined the server, and a charge planted by one player showed for the other. A round detonated by one player scored 61% and 3 stars on both clients. Not yet confirmed: both results cards showing at the same moment. The card hides itself after 6 seconds, and the last check was too slow to see it.
- To do: more sites, and a countdown when everyone has planted.
