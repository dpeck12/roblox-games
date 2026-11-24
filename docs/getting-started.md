# Getting started

## One-time setup

### 1. Roblox account and Studio

1. Create a Roblox account with your **personal** email and turn on 2-step verification (Settings → Security). Accounts that earn Robux get targeted.
2. Install **Roblox Studio** from create.roblox.com and sign in.
3. Check the Creator Hub for current account requirements. Some features, such as publishing publicly, selling items and cashing out through DevEx, can need ID or age verification, and these rules change.

### 2. Toolchain

1. Install **Rokit** from its GitHub releases page (rojo-rbx/rokit): download the Windows zip, unzip it, then run `rokit self-install` and open a new terminal.
2. In this repo, run `rokit install` and accept the prompt to trust each tool. This installs the versions pinned in `rokit.toml`.
3. Install the Rojo plugin into Studio with `rojo plugin install`, then restart Studio. If it says "Couldn't find registry keys", download `Rojo.rbxm` from the matching Rojo release on GitHub and put it in `%LOCALAPPDATA%\Roblox\Plugins`.

### 3. VS Code

Open the repo in VS Code and install the recommended extensions when prompted (Luau LSP, Rojo, StyLua, Selene). Luau LSP gives autocomplete for the Roblox API.

## First run: Practice Obby

1. Build a place file: `mkdir build` (first time only), then `rojo build games/practice-obby -o build/practice-obby.rbxl`
2. Open `build/practice-obby.rbxl` in Studio. This is an empty place with the scripts in it. Don't use Studio's Baseplate template, because the baseplate would catch players when they fall.
3. Start live sync: `rojo serve games/practice-obby`, then in Studio open **Plugins → Rojo → Connect**.
4. Press **Play** (F5). The server builds a 10-stage course, and you spawn on the grey start pad.
5. Edit any `.luau` file in VS Code and save. Rojo pushes the change into Studio within a second. Stop and Play again to test it.

## The everyday loop

- **Code** lives in this repo. Edit in VS Code, and Rojo syncs it into Studio.
- **Maps and models** are built in Studio and saved with the place on Roblox (File → Publish to Roblox). They are not in git, so publish often.
- **Test multiplayer** with Studio's Test tab → Clients and Servers → 2 players. It opens a server window and two client windows.
- **Test on phone** with the Test tab → Device emulator, and on a real phone through the Roblox app after publishing (keep the game private while testing).

## Saving data in Studio

DataStores only work in a published place:

1. File → Publish to Roblox (as a new private experience).
2. Home → Game Settings → Security → turn on **Enable Studio Access to API Services**.

Studio then uses the same DataStores as the live game. To keep tests away from real players' saves, `Config.luau` picks a separate store name (`..._dev`) when running in Studio. Do the same in every new game.

Without API access the game still runs. It prints a warning and nothing is saved.

## Publishing checklist

1. Publish from Studio (File → Publish to Roblox).
2. On the Creator Hub (create.roblox.com → Creations → your experience):
   - Fill in the **maturity and compliance questionnaire**. It's required before the game can be public.
   - Add an icon (512×512) and at least one thumbnail (16:9).
   - Write a short, clear description.
   - Set the devices it supports (phone, tablet, computer, console).
3. Play it once on a real phone.
4. Set the experience to **Public** when you're happy with it.
5. Watch **Analytics** on the Creator Hub: retention (day 1 and day 7), average session length, and where players quit.

## Making money (later)

- **Game passes**: one-off purchases (for example a speed coil or a cosmetic trail).
- **Developer products**: things players can buy again and again (for example skip a stage).
- **Robux to real money** goes through the Developer Exchange (DevEx). It has a minimum Robux balance and verification requirements, so check the current rules on the Creator Hub before you plan around it.

Make sure the game is fun before adding any of these, and never let paying players skip the actual challenge for everyone else.
