# Counter-Strike 2

Default profile of the Counter-Strike 2 dedicated server (Steam app 730, the same app as the game, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The server starts on `de_dust2` with the game mode the server picks itself. Change the map with **Map** under **Game options**
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 730): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `game/csgo/cfg/gameweaver.cfg` on every change. It runs your `game/csgo/cfg/server.cfg` first, so put your other settings there, but not `hostname` or `sv_password`. Do not edit `gameweaver.cfg`
- No password unless you set one
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is the one you choose for the server

## Sources

- Programs: [app info of 730](https://api.steamcmd.net/v1/info/730), which Steam publishes (`cs2.exe`, `cs2.sh`)
- Arguments, ports, config folder, login token: [Setting up a Counter-Strike 2 server](https://community.hetzner.com/tutorials/game-server-cs2/) by the Hetzner community
- Arguments, port, program and stop command compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/cs2server/_default.cfg)
- Login tokens: [Steam game server accounts](https://steamcommunity.com/dev/managegameservers)
- [store page](https://store.steampowered.com/app/730/)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)

## Known limits

- Without a login token the server does not appear in the public server list
- The login token is an argument, so accounts on the host that may list processes can read it
- If you added `+sv_setsteamaccount` to a server as an extra argument before, remove it when you enter the token, or the server gets it twice
- A map name may only have letters, digits, spaces, `_`, `-` and `.`, so a map path with `/` cannot be set
- The game mode is not set
- The server is stopped by writing `quit` to its console, as [LinuxGSM](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/cs2server/_default.cfg) does. No document of Valve that could be opened confirms it
- On Windows it is unknown whether `cs2.exe` reads `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- On Linux the start script `game/cs2.sh` is run with Bash
- The download is very large, about 60 GB according to Hetzner
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- Valve's developer wiki refused automated requests, so no value here comes from it
- Do not set `hostname` or `sv_password` in `server.cfg`. Source servers can run it again when a map loads ([TF2 Wiki](https://wiki.teamfortress.com/wiki/Windows_dedicated_server), `+servercfgfile`), which would replace the values from Gameweaver; an empty `sv_password` there would remove the password. Not confirmed for CS2
- That the server answers the status query on its game port is inferred; no source of this entry says so
