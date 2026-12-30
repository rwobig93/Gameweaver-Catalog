# Avorion

Default profile of the Avorion dedicated server (Steam app 565060, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Galaxy `avorion_galaxy` in the folder `galaxy` of the server; backups hold that folder
- **Hide from the server list** is on
- A join password is made for you and written to `galaxy/avorion_galaxy/server.ini`
- Game port (27000 by default, TCP and UDP), query port and Steam master port (LinuxGSM uses 27020 and 27021)
- The player limit is left to the game (10) unless you set one
- RCON stays off, as long as `rconPassword` is empty
- Gameweaver writes `/save` before a backup
- **Open UDP 27003 yourself** when players join over the internet. It is a fixed port of the game that the profile cannot list

## Sources

- App ids and systems: [app info of 565060](https://api.steamcmd.net/v1/info/565060), [store page](https://store.steampowered.com/app/445220/)
- Arguments, `server.ini` sections and defaults: [Nodecraft reference](https://nodecraft.com/support/games/avorion/avorion-console-commands-and-configuration-settings)
- `--listed false` and ports: [IONOS guide](https://www.ionos.com/digitalguide/server/know-how/avorion-dedicated-server/)
- Linux program, data folder, Steam ports, library path, `/save` and `/stop`: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/avserver/_default.cfg) and its [stop script](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/command_stop.sh)
- UDP 27003 and clean shutdown: [Primcast guide](https://primcast.com/workloads/avorion-dedicated-server), [IONOS guide](https://www.ionos.com/digitalguide/server/know-how/avorion-dedicated-server/)
- `/stop` and `/save`: [LogicServers commands](https://my.logicservers.com/knowledgebase/344/Commands-for-your-Avorion-server.html)

## Known limits

- The community wiki of Avorion refused automated access, so no value is confirmed by Boxelware
- **Save before you stop.** Gameweaver writes only `/stop` when it stops the server. Guides say to type `/save` first, and whether `/stop` saves by itself is not confirmed. Progress since the last autosave (every 300 seconds by default) can be lost
- The Windows program name comes from community guides, not from Steam, whose app info names `bin/ServerRunner`
- Sources disagree on whether `--listed` takes a value. Check that the server is not listed
- What the server does when `server.ini` only holds the password, as on a first start, is unknown. Check after the first start that the password is asked for
- No admin is set. The argument `--admin` takes a SteamID, and this profile does not pass it
- UDP 27003 cannot be moved, so a second Avorion server on the same host needs an address of its own
- The server name and player limit are arguments; other settings are yours to edit in `server.ini`
