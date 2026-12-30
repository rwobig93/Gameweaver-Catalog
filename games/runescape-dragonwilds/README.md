# RuneScape: Dragonwilds

Default profile of the RuneScape: Dragonwilds dedicated server (Steam app 4019830, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Enter your **Player ID** when you create the server. Copy it from the bottom of the Settings menu in the game. It is not a secret, and you can change it later under **Game options**

## Defaults

- An admin password and a join password are made for you, because the server cannot be hidden. The join password replaces the one stored in the world
- UDP on the game port (7777). Up to 6 players, with no setting for it
- A host needs 4 GB of free memory. Jagex names 2 GB plus 1 GB per player
- The newest `.sav` file in `RSDragonwilds/Saved/Savegames` is loaded. Without one a world with the name **Name of a new world** is created

## Sources

- Settings, files, port, memory, saves and logs: [Dedicated Servers - A How-To Guide](https://dragonwilds.runescape.com/news/how-to-dedicated-servers) of Jagex
- Programs: [app info of 4019830](https://api.steamcmd.net/v1/info/4019830)
- Key names and the `-Port` argument: [Linux page](https://dragonwilds.runescape.wiki/w/Dedicated_Servers/Linux) of the community wiki
- Section name and Linux file: [config reference](https://xgamingserver.com/docs/runescape-dragonwilds/config-reference) of a hosting company

## Known limits

- Jagex names the Windows program `RSDragonwilds.exe`, Steam starts `RSDragonwildsServer.exe`. This profile uses the one of Steam
- On Linux the settings are written to `Saved/Config/Linux`, as Jagex says. If the server ignores them, check for a folder `LinuxServer`
- No source of Jagex says how to stop the server. This profile sends the default signal
- Players find the server by the exact world name. It cannot be hidden
- The community wiki says that **Name of a new world** must match the name of the save file when you load an existing world. Jagex says that the newest save is loaded
- The developer does not describe the form of the Player ID. Gameweaver takes up to 64 letters, digits, spaces, `_`, `-` and `.`
- The server is not asked for its status
