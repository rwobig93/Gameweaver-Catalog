# Half-Life

Default profile of the Half-Life dedicated server (Steam app 90, no account needed). It runs Half-Life Deathmatch

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `crossfire`, 16 players. Change the map with the value **Map** of a profile
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- The server name and password are written to `valve/gameweaver.cfg` on every change. It runs your `valve/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one

## Sources

- Windows program and `-steam`: [app info of 90](https://api.steamcmd.net/v1/info/90)
- Linux program, arguments, map, players, port and the restart on `quit`: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/hldmserver/_default.cfg)
- `hostname`, `sv_password` and config folder: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/hldm/server.cfg)
- [store page](https://store.steampowered.com/app/70/)

## Known limits

- Mods such as Counter-Strike are not set up. Steam installs them for app 90 only with an extra SteamCMD setting that Gameweaver does not have
- The server is stopped with a signal, not with a console command: LinuxGSM notes that `quit` makes GoldSrc servers restart. The server has no world to save. A process that does not end is ended after 10 seconds
- No document of Valve that could be opened confirms the Linux program
- The 16 players are the LinuxGSM default, not a value of Valve
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- Valve's developer wiki refused automated requests, so no value here comes from it
- That the server answers the status query on its game port is inferred; no source of this entry says so
