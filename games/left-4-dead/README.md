# Left 4 Dead

Default profile of the Left 4 Dead dedicated server (Steam app 222840, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server starts on `l4d_hospital01_apartment`. Change it with the value **Map** of a profile
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- The server name and password are written to `left4dead/cfg/gameweaver.cfg` on every change. It runs your `left4dead/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is left to the game mode

## Sources

- Windows program and systems: [app info of 222840](https://api.steamcmd.net/v1/info/222840)
- Linux program, arguments, map, port and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/l4dserver/_default.cfg)
- `hostname`, `sv_password` and config folder: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/l4d/server.cfg)
- `-norestart`: [LinuxGSM defaults of another Source server](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg)
- Linux install failure of the sequel: [steam-for-linux issue 11522](https://github.com/ValveSoftware/steam-for-linux/issues/11522)
- [store page](https://store.steampowered.com/app/500/)

## Known limits

- **The Linux install may fail.** SteamCMD on Linux answers `Invalid platform` for the server of Left 4 Dead 2. Whether it does for this one is unknown
- Whether matchmaking or lobby joins ask for the password is not confirmed
- The server is stopped by writing `quit` to its console, as LinuxGSM does
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- Valve's developer wiki refused automated requests, so no value here comes from it
- That the server answers the status query on its game port is inferred; no source of this entry says so
