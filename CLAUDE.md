# roblox-games

Roblox games written in Luau, synced into Studio with Rojo. See `README.md` for setup and `ROADMAP.md` for status. First game: Topple Crew (published, available to players 16+ as of 26 Nov 2026).

## Task tracking: GitHub Project

Work is tracked on the GitHub Project board **roblox-games**: https://github.com/users/dpeck12/projects/2 (owner `dpeck12`, project number 2, private). Repo: `dpeck12/roblox-games`. Same rules as the browser-games board.

- `gh` is at `C:\Program Files\GitHub CLI\gh.exe`, not on the Git Bash PATH. Use PowerShell or the full path. Logged in as `dpeck12` with the `project` scope.
- Start of a session: `gh project item-list 2 --owner dpeck12 --limit 100`. Pick up In Progress first, then Todo.
- Each task is an issue added to the project: `gh issue create --repo dpeck12/roblox-games --title "..." --body "..." --project "roblox-games"`.
- Status field: Todo, In Progress, Done. Set In Progress when you start; set Done and close the issue when it is finished and verified.
- Reference the issue in commits (`Refs #3`, `Closes #3`).
- Creating, moving and closing items is routine. Deleting items or issues asks first.
- Things that need a person (real-phone tests, art and music taste, Creator Hub settings and logins) go on the board as Todo with the label `needs-human`. Do not work on them; say they are waiting.
- The board is the source of truth for what is next. `ROADMAP.md` is the narrative (resume-here notes, decisions). When they disagree, trust the board and fix the roadmap at the end of the session.

## Conventions

- Run tools by full path: `C:\Users\DanPeck\.rokit\bin` has rojo, selene and stylua. Before committing: `selene games packages tools`, `stylua --check games packages tools`, `rojo build games/topple-crew -o build/topple-crew.rbxl`.
- Verify with Studio bots and the matrix, not by asking a person to play. Run the **device matrix** ([docs/display-testing.md](docs/display-testing.md)) after any UI change; it must report 0 failing. Run the **unit tests** ([docs/testing.md](docs/testing.md)) after any change to scoring, sites, config, theme or analytics; 0 failing. New rules get a test that was seen to fail first.
- UI reads colours, sizes and spacing from `Theme` ([docs/design-system.md](docs/design-system.md)), never raw hex or numbers.
- Game-neutral code lives in the shared kit (`packages/shared`, `packages/server`, `packages/test`; [docs/kit.md](docs/kit.md)). A game requires the kit, never the reverse; a kit change needs a test seen failing first and a green run for every game that maps it (`lune run tools/test` and `GAME=practice-obby lune run tools/test`). Do not move code into the kit on speculation.
- Studio blocks localhost HTTP (not on its allowlist). To load new code into the open place without Rojo, paste modules through the Studio connector (`execute_luau`, Edit). Rojo for Topple Crew is port 34873.
- Server decides. Never lose player progress (`packages/server/PlayerData`).
- Commit, merge and push without asking. Keep secrets out of git.
