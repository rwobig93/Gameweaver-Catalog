# Team Fortress 2

Default profile of the Team Fortress 2 dedicated server (Steam app 232250, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The server starts on `ctf_2fort`. Change it with **Map** under **Game options**
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 440): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `tf/cfg/gameweaver.cfg` on every change. It runs your `tf/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- No password unless you set one
- **Hide from the server list** is on. Players can still connect with the address. Turn it off to be listed
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is 24 unless you set one, as in the TF2 Wiki example
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder

## Sources

- Program, arguments, map, config folder: [Windows dedicated server](https://wiki.teamfortress.com/wiki/Windows_dedicated_server) and [Linux dedicated server](https://wiki.teamfortress.com/wiki/Linux_dedicated_server) on the official TF2 Wiki
- Hiding with `tf_mm_strict 2`: [Servers](https://wiki.teamfortress.com/wiki/Servers) on the official TF2 Wiki and a [list of console variables](https://gist.github.com/maximsmol/3d500140bf533ec17afad7ec1ec28060)
- `+servercfgfile`, `-norestart`, ports and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg)
- App ids and systems: [app info of 232250](https://api.steamcmd.net/v1/info/232250), [store page](https://store.steampowered.com/app/440/)
- Login tokens: [Steam game server accounts](https://steamcommunity.com/dev/managegameservers)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)

## Known limits

- The profile uses `srcds.exe` and `srcds_run` as the TF2 Wiki does. LinuxGSM starts the 64-bit `srcds_run_64` instead
- `-norestart` keeps `srcds_run` from starting the server again by itself. Only LinuxGSM names it
- The note on `tf_mm_strict` on the wiki is from 2012, and nobody has checked that it still hides the server
- The login token is an argument, so accounts on the host that may list processes can read it
- If you added `+sv_setsteamaccount` to a server as an extra argument before, remove it when you enter the token, or the server gets it twice
- A map name may only have letters, digits, spaces, `_`, `-` and `.`, so a map path with `/` cannot be set
- The server is stopped by writing `quit` to its console, as [LinuxGSM](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg) does. No document of Valve that could be opened confirms it
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- The TF2 Wiki lists 32-bit libraries that Linux hosts need
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- Valve's developer wiki refused automated requests, so no value here comes from it
- That the server answers the status query on its game port is inferred; no source of this entry says so
