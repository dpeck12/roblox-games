# Choosing what to build

The Practice Obby is for learning. This doc is for picking the first real game. For the wider map of Roblox game types and a shortlist for the next game, see [game-types-universe.md](game-types-universe.md).

## Four questions

Score each idea 1–5 on each question. Only build something that scores at least 3 on all four.

1. **Is it better with other people?** Players come to Roblox to play with friends. The best ideas get funnier, tenser or more chaotic with more players in the server.
2. **Does it work on a phone in 30 seconds?** Most players are young and on phones. They should understand the game without reading, and it should play with one thumb plus a jump button.
3. **Can it ship in about 6 weeks?** Aim for one core loop, one map and simple art. You can add more after launch, once you know people play it.
4. **Is there a reason to come back tomorrow?** Progression, unlocks, collections, daily rewards or new levels. Roblox recommends games that keep players returning.

## Usage data (November 2026)

The decision is based on usage data instead of playing games for research. All figures come from third-party trackers, not from Roblox.

**How to read it:** a big genre isn't enough. What matters is **players per game**, meaning how many players an average game in the genre gets, and **top game share**, meaning how much of the genre one game owns. Big and spread out is easier to enter than big and owned by one game.

Genres, live players on 24 Nov 2026 ([Statroblox](https://statroblox.com/guides/most-popular-roblox-genres)):

| Genre | Share of players | Games | Players per game | Top game share | Week on week |
|---|---|---|---|---|---|
| Simulation | 43.1% | 22,507 | 189 | 18% | -12.1% |
| Survival | 12.2% | 4,409 | 273 | 11% | -7.7% |
| Roleplay & Avatar Sim | 9.8% | 2,176 | 443 | 25% | +4.8% |
| Action | 6.7% | 3,070 | 215 | 8% | -6.3% |
| RPG | 5.5% | 887 | 607 | 51% | -13.3% |
| Obby & Platformer | 5.3% | 5,166 | 101 | 4% | -5.8% |
| Shooter | 4.1% | 1,255 | 321 | 30% | -3.0% |
| Strategy | 3.9% | 924 | 420 | 27% | -14.1% |

Subgenres with the most players per game (same source, at least 20 games each):

| Subgenre | Games | Players per game | Solo-buildable? |
|---|---|---|---|
| Pet Care | 83 | 3,030 | No: needs lots of art, and one big game leads |
| Action RPG | 585 | 849 | No: content-heavy |
| Life (roleplay) | 560 | 840 | No: needs big maps and lots of social features |
| Tower Defense | 473 | 680 | Hard: needs many units and balancing |
| Deathmatch Shooter | 649 | 533 | Hard: needs netcode, anti-cheat and a top game to compete with |
| **Physics Sim** | 626 | **460** | **Yes: fits the physics experience from browser-games** |
| 1 vs All (survival) | 892 | 339 | Possible |

New entries and big risers in the November top 50 ([RoStats](https://rostats.io/charts/2026-11), 1–23 Nov) include several physics and ragdoll games: a hyper-realistic ragdoll game (new at #16), a crash-physics game (#48), ragdoll soccer (#41) and a two-player push obby (+943%). Weekly swings mostly come from updates and events in the biggest games, so treat a single week as noise.

### What the data says

- **Physics Sim is the best fit.** It gets 460 players per game: 2.4× the Simulation average and 4.6× obbies. New physics games are reaching the top 50 right now. It also uses the skills already built in browser-games.
- **Obbies are crowded.** 5,166 games share 5% of players, about 101 per game. A plain obby is the weakest option, so the "one-touch obby" fallback is dropped.
- **Avoid genres one game owns** (RPG 51%, Shopping 59%) and **content-heavy subgenres** that a solo developer can't keep up with (pet care, action RPG, life roleplay).

**Decision: a co-op physics destruction game (Physics Sim).** Watch out for two things. Physics trends can be short-lived, so ship within about 6 weeks and judge the game on its own retention. And the game must be original, not a copy of the ragdoll hits above.

## Research before deciding

Spend 3–4 evenings playing the most popular games in genres that keep working on Roblox: simulators, tycoons, obbies, tower defence, social hangouts and co-op horror. For each one, write down:

- the core loop in one sentence (what you do every 30 seconds)
- why someone would come back tomorrow
- what it sells, and when it first asks you to buy
- what annoyed you

Then look for a gap, meaning something you can do differently, not a reskin of a current hit.

## Candidates

These are first scores, for you to change after research. They come from the browser-games ideas, rethought for multiplayer.

| Idea | With others | Phone, 30s | 6 weeks | Come back | Notes |
|---|---|---|---|---|---|
| **Co-op demolition**: a team knocks down structures against the clock with physics tools | 5 | 4 | 3 | 3 | Destruction is fun to watch and share. Needs care with how many loose physics parts a server can handle. |
| **One-touch obby with a twist**: Gust's one-touch movement as a race through rising courses | 3 | 5 | 4 | 4 | Builds on the Practice Obby directly. Needs a twist that makes it different from the many obbies already out there. |
| **Ragdoll duels**: physics-based fighting between players | 4 | 3 | 2 | 3 | Networked ragdoll physics is hard to make feel fair, so it's riskier as a first game. |
| **Territory battle**: teams capture islands on a shared map | 4 | 3 | 2 | 4 | Good long-term hook, but rounds, matchmaking and balance make it a big scope. |

**Decision (from usage data above):** co-op demolition. The one-touch obby fallback is dropped because obbies are the most crowded genre per game.

## Go / no-go after the prototype

Build the core loop in 2–3 weeks, with no shop and no progression yet, then play it with 4–6 friends in one server.

- **Go** if they ask for another round without you prompting them.
- **Change it** if they laugh once and then drift off. The loop needs more depth.
- **Stop** if nobody gets it without you explaining. Pick the next idea.
