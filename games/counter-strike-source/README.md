# Counter-Strike: Source

Default profile of the Counter-Strike: Source dedicated server (Steam app 232330, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server starts on `de_dust2`; change it with the value **Map** of a profile
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 240): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `cstrike/cfg/gameweaver.cfg` on every change. It runs your `cstrike/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- The server can be listed publicly, so Gameweaver generates a join password unless you set one
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one

## Sources

- Arguments, map, port and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/cssserver/_default.cfg)
- `-norestart`: [LinuxGSM Team Fortress 2 defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/tf2server/_default.cfg), a game on the same engine
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/css/server.cfg)
- Start line, config folder, port and token app id: [ZAP-Hosting guide](https://zap-hosting.com/guides/docs/dedicated-linux-css)
- `srcds.exe` on Windows: [Windows dedicated server](https://wiki.teamfortress.com/wiki/Windows_dedicated_server) of Team Fortress 2, a game on the same engine
- App ids and systems: [app info of 232330](https://api.steamcmd.net/v1/info/232330), [store page](https://store.steampowered.com/app/240/)

## Known limits

- **The server can be listed publicly.** No source names a setting that hides it and still lets players join over the internet, so keep the join password if strangers should stay out
- Valve's developer wiki refused automated requests, so no value here comes from it
- The Windows program `srcds.exe` is inferred from the Team Fortress 2 server
- `-norestart` keeps `srcds_run` from starting the server again by itself. It is taken from the Team Fortress 2 defaults of LinuxGSM
- The server is stopped by writing `quit` to its console, as LinuxGSM does. On Windows `srcds.exe` may not read it; Gameweaver then ends the process after 30 seconds
- On Linux the server needs 32-bit libraries, and may need `steamclient.so` in `.steam` below its home folder, which is the server folder. Use a copy, not a link: Gameweaver removes links on each install and update
- The login token is an argument, so accounts on the host that may list processes can read it
- Do not use `"` in the server name or password: it ends the value in the config file early, and the rest can run as a command
- A map name may only have letters, digits, spaces, `_`, `-` and `.`
- That the server answers the status query on its game port is inferred
