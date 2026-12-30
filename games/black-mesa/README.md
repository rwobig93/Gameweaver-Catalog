# Black Mesa

Default profile of the Black Mesa dedicated server (Steam app 346680, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Deathmatch map `dm_bounce`, 16 players. Change the map with **Map** under **Game options**
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 362890). Without one the argument is left out
- The server name and password are written to `bms/cfg/gameweaver.cfg` on every change. It runs your `bms/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one

## Sources

- Windows program and `-steam -game bms`: [app info of 346680](https://api.steamcmd.net/v1/info/346680)
- Linux program, arguments, map, players, port, login token and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/bmdmserver/_default.cfg)
- `hostname`, `sv_password` and config folder: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/bmdm/server.cfg)
- `-norestart`: [LinuxGSM defaults of another Source server](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg)
- [store page](https://store.steampowered.com/app/362890/)

## Known limits

- No document of Crowbar Collective about the dedicated server was found
- The 16 players are the LinuxGSM default, not a value of the developer
- The server is stopped by writing `quit` to its console, as LinuxGSM does
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- Co-op needs community add-ons, which this profile does not install
- The login token is an argument, so accounts on the host that may list processes can read it
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- Valve's developer wiki refused automated requests, so no value here comes from it
- That the server answers the status query on its game port is inferred; no source of this entry says so
