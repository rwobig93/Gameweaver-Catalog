# Day of Defeat: Source

Default profile of the Day of Defeat: Source dedicated server (Steam app 232290, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `dod_Anzio`, 16 players. Change the map with **Map** under **Game options**
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 300): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `dod/cfg/gameweaver.cfg` on every change. It runs your `dod/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder

## Sources

- Linux program, arguments, map, players, port and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/dodsserver/_default.cfg)
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/dods/server.cfg)
- `-norestart`: [LinuxGSM Team Fortress 2 defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg), a game on the same engine
- `srcds.exe` on Windows: [Windows dedicated server](https://wiki.teamfortress.com/wiki/Windows_dedicated_server) of Team Fortress 2, a game on the same engine
- Login token for this game, made for the app id of the game: [LinuxGSM on login tokens](https://docs.linuxgsm.com/steamcmd/gslt)
- App ids and systems: [app info of 232290](https://api.steamcmd.net/v1/info/232290), [store page](https://store.steampowered.com/app/300/)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)

## Known limits

- **The server can be listed publicly.** No source of this entry names a setting that hides it and still lets players join over the internet, so keep the join password if strangers should stay out
- No document of Valve or of the developer that could be opened describes the arguments, the port or the stop command. They are what LinuxGSM does. Valve's developer wiki refuses automated requests, so no value here comes from it
- The server is stopped by writing `quit` to its console. On Windows `srcds.exe` may not read it; Gameweaver then ends the process after 30 seconds
- On Linux the server needs 32-bit libraries
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- The login token is an argument, so accounts on the host that may list processes can read it
- A map name may only have letters, digits, single spaces, `_`, `-` and `.`
- That the server answers the status query on its game port is inferred
- The Windows program `srcds.exe` is inferred from the Team Fortress 2 server
- The 16 players and the map are the LinuxGSM defaults, not values of Valve
- `-norestart` keeps `srcds_run` from starting the server again by itself. It is taken from another game on the same engine
