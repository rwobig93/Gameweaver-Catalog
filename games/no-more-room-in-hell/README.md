# No More Room in Hell

Default profile of the No More Room in Hell dedicated server (Steam app 317670, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `nmo_broadway`, 8 players. Change the map with **Map** under **Game options**
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 224260): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `nmrih/cfg/gameweaver.cfg` on every change. It runs your `nmrih/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder

## Sources

- Windows and Linux program, game folder and map: [app info of 317670](https://api.steamcmd.net/v1/info/317670)
- Arguments, players, port, login token and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/nmrihserver/_default.cfg)
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/nmrih/server.cfg)
- `-norestart`: [LinuxGSM Team Fortress 2 defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg), a game on the same engine
- The token is made for the app id of the game, not of the server: [LinuxGSM on login tokens](https://docs.linuxgsm.com/steamcmd/gslt)
- [Store page](https://store.steampowered.com/app/224260/)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)

## Known limits

- **The server can be listed publicly.** No source of this entry names a setting that hides it and still lets players join over the internet, so keep the join password if strangers should stay out
- No document of Valve or of the developer that could be opened describes the arguments, the port or the stop command. They are what LinuxGSM does. Valve's developer wiki refuses automated requests, so no value here comes from it
- The server is stopped by writing `quit` to its console. On Windows `srcds.exe` may not read it; Gameweaver then ends the process after 30 seconds
- On Linux the server needs 32-bit libraries
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- A map name may only have letters, digits, single spaces, `_`, `-` and `.`
- That the server answers the status query on its game port is inferred
- The token is optional here, as in the LinuxGSM settings of the game. The LinuxGSM page on login tokens marks it as required; set one if players cannot find or join the server
- The 8 players are the LinuxGSM default, not a value of the developer
- `-norestart` keeps `srcds_run` from starting the server again by itself. It is taken from another game on the same engine
- The login token is an argument, so accounts on the host that may list processes can read it
