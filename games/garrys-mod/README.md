# Garry's Mod

Default profile of the Garry's Mod dedicated server (Steam app 4020, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The server starts the sandbox gamemode on `gm_construct`. Change them with **Gamemode** and **Map** under **Game options**
- No Workshop collection. Enter the number of a public or unlisted one as **Workshop collection** under **Game options** to load it
- [Game server login token](https://steamcommunity.com/dev/managegameservers) (app id 4000): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `garrysmod/cfg/gameweaver.cfg` on every change. It runs your `garrysmod/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- No password unless you set one
- **Hide from the server list** is on. Turn it off to be listed
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is the one you choose for the server. The Facepunch examples use 20 and 32
- Backups hold `server.cfg`, the folder `garrysmod/data` and the database `garrysmod/sv.db`
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder

## Sources

- Programs, arguments, `hide_server`, login token: [Downloading a Dedicated Server](https://wiki.facepunch.com/gmod/Downloading_a_Dedicated_Server) by Facepunch
- Data of addons: [sql](https://wiki.facepunch.com/gmod/sql) and [file.Write](https://wiki.facepunch.com/gmod/file.Write) by Facepunch
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/gmod/server.cfg)
- `+servercfgfile`, config folder, port and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/gmodserver/_default.cfg)
- App ids: [app info of 4020](https://api.steamcmd.net/v1/info/4020), [store page](https://store.steampowered.com/app/4000/)
- Login tokens: [Steam game server accounts](https://steamcommunity.com/dev/managegameservers)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)
- Workshop collection: [Workshop for Dedicated Servers](https://wiki.facepunch.com/gmod/Workshop_for_Dedicated_Servers) by Facepunch

## Known limits

- Facepunch calls the login token mandatory and ranks servers without one lower. The server still starts without one
- The login token is an argument, so accounts on the host that may list processes can read it
- If you added `+sv_setsteamaccount` to a server as an extra argument before, remove it when you enter the token, or the server gets it twice
- If you added `+host_workshop_collection` to a server as an extra argument before, remove it when you set **Workshop collection**, or the server gets it twice
- Addons that save outside `garrysmod/data` and `sv.db` are not in the backup
- A backup taken while the server runs may catch `sv.db` in the middle of a write
- `-norestart` keeps `srcds_run` from starting the server again by itself. No document of Facepunch names it
- The server is stopped by writing `quit` to its console, as [LinuxGSM](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/gmodserver/_default.cfg) does. No document of Valve that could be opened confirms it
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- That the server answers the status query on its game port is inferred; no source of this entry says so
