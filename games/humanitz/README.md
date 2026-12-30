# HumanitZ

Default profile of the HumanitZ dedicated server (Steam app 2728330, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Not in the default server list: the search ID is `Gameweaver_Private`. Set the value **Search ID** to `HumanitZ_Dedicated` to list the server, or to your own ID
- A join password and an admin password are made for you, 16 players
- Save `DedicatedSaveMP`; change it with the value **Save name**
- Game port and query port, both UDP (the game's defaults are 7777 and 27015)
- RCON is off
- Linux installs the Steam branch `linuxbranch`
- Backups hold `HumanitZServer/Saved/SaveGames` and `HumanitZServer/GameServerSettings.ini`

## Sources

- Settings file, keys, defaults and search ID: [Server Configuration Files](https://humanitz.wiki.gg/wiki/Server_Configuration_Files) in the official HumanitZ Wiki
- Windows program, Linux branch and arguments: [Supercraft guide](https://supercraft.host/wiki/humanitz/setup_guide/), [IONOS guide](https://www.ionos.com/digitalguide/server/know-how/humanitz-dedicated-server/)
- Linux program, branch, arguments and `SIGINT` (Ctrl+C): [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/hzserver/_default.cfg)
- Save folder: [EmeraldHost guide](https://emeraldhost.de/en/guides/gameserver/humanitz/download-savegame)
- Branches: [app info of 2728330](https://api.steamcmd.net/v1/info/2728330), [store page](https://store.steampowered.com/app/1766060/)

## Known limits

- **The Windows program name is not certain.** Supercraft, quoting the readme of the developers, and IONOS name `TSSGameServer.exe`; Steam's app info names only `TSSGameServer.sh`
- Sources disagree on the folder of the settings and saves: some name `TSSGame`. This profile follows the official wiki (`HumanitZServer`)
- The wiki says to start from `REF_GameServerSettings.ini`. Supercraft says the server creates the file when it is missing. What it does when the file only holds the lines of this profile, as on a first start, is unknown, including how often it then saves. If settings are missing, copy the reference file over it, then apply again
- The stop is not confirmed: `SIGINT` comes from LinuxGSM, and on Windows Gameweaver sends Ctrl+Break, which nobody has checked
- Whether the status query answers is inferred
- Gameweaver refuses a server name or password that holds a `"`
- World settings such as loot and difficulty are in the same file and are yours to edit
