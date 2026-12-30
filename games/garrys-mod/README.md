# Garry's Mod

Default profile of the Garry's Mod dedicated server (Steam app 4020, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The server starts the sandbox gamemode on `gm_construct`. Change them with the values **Gamemode** and **Map** of a profile
- [Game server login token](https://steamcommunity.com/dev/managegameservers) (app id 4000): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `garrysmod/cfg/gameweaver.cfg` on every change. It runs your `garrysmod/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- No password unless you set one
- **Hide from the server list** is on. Turn it off to be listed
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is the one you choose for the server. The Facepunch examples use 20 and 32
- Backups hold `server.cfg`, the folder `garrysmod/data` and the database `garrysmod/sv.db`

## Sources

- Programs, arguments, `hide_server`, login token: [Downloading a Dedicated Server](https://wiki.facepunch.com/gmod/Downloading_a_Dedicated_Server) by Facepunch
- Data of addons: [sql](https://wiki.facepunch.com/gmod/sql) and [file.Write](https://wiki.facepunch.com/gmod/file.Write) by Facepunch
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/gmod/server.cfg)
- `+servercfgfile`, config folder, port and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/gmodserver/_default.cfg)
- App ids: [app info of 4020](https://api.steamcmd.net/v1/info/4020), [store page](https://store.steampowered.com/app/4000/)
- Login tokens: [Steam game server accounts](https://steamcommunity.com/dev/managegameservers)

## Known limits

- Facepunch calls the login token mandatory and ranks servers without one lower. The server still starts without one
- The login token is an argument, so accounts on the host that may list processes can read it
- If you added `+sv_setsteamaccount` to a server as an extra argument before, remove it when you enter the token, or the server gets it twice
- The Workshop collection cannot be set in a form, because the argument would have to be left out while empty. An admin can add it to the launch arguments
- Addons that save outside `garrysmod/data` and `sv.db` are not in the backup
- A backup taken while the server runs may catch `sv.db` in the middle of a write
- `-norestart` keeps `srcds_run` from starting the server again by itself. No document of Facepunch names it
- The server is stopped by writing `quit` to its console, as [LinuxGSM](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/gmodserver/_default.cfg) does. No document of Valve that could be opened confirms it
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- On Linux, the server may need `steamclient.so` in `.steam` below its home folder, which this profile does not set up
- Do not use `"` in the server name or password: it ends the value in the config file early, and the rest can run as a command
- That the server answers the status query on its game port is inferred; no source of this entry says so
