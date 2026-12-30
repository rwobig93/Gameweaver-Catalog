# Left 4 Dead 2

Default profile of the Left 4 Dead 2 dedicated server (Steam app 222860, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- Windows only
- The server starts on `c1m1_hotel`. Change it with the value **Map** of a profile
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 550): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `left4dead2/cfg/gameweaver.cfg` on every change. It runs your `left4dead2/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- No password unless you set one
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- The player limit is left to the game mode

## Sources

- Program: [app info of 222860](https://api.steamcmd.net/v1/info/222860), which Steam publishes
- Arguments, map and config folder: [ZAP-Hosting guide](https://zap-hosting.com/guides/docs/dedicated-windows-l4d2)
- Arguments, port and stop command compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/l4d2server/_default.cfg)
- Server app id: [AlliedModders setup guide](https://wiki.alliedmods.net/User:Nosoop/Guide/Setup)
- `hostname`, `sv_password` and `sv_lan`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/l4d2/server.cfg)
- Linux install failure: [steam-for-linux issue 11522](https://github.com/ValveSoftware/steam-for-linux/issues/11522)
- [store page](https://store.steampowered.com/app/550/)

## Known limits

- There is no Linux profile. The game has a Linux server, but SteamCMD on Linux answers `Invalid platform` for app 222860 (the issue was open in December 2026). The known way around it installs the Windows files first, which Gameweaver cannot do
- The starting map differs between sources: ZAP-Hosting uses `c1m1_hotel`, LinuxGSM `c5m1_waterfront`
- ZAP-Hosting names app 222840 for the server. The Steam list of this catalog and AlliedModders name 222860, which this profile uses
- **The server can be listed publicly.** No source names a setting that hides it from the list and still lets players join over the internet, so strangers may find it. Whether matchmaking or lobby joins ask for the password is not confirmed
- A map name may only have letters, digits, spaces, `_`, `-` and `.`
- The server is stopped by writing `quit` to its console, as [LinuxGSM](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/l4d2server/_default.cfg) does. No document of Valve that could be opened confirms it
- On Windows `srcds.exe` may not read `quit` from Gameweaver. Gameweaver then ends the process after 30 seconds
- Do not use `"` in the server name or password: it ends the value in the config file early, and the rest can run as a command
- Valve's developer wiki refused automated requests, so no value here comes from it
- ZAP-Hosting says other players need a login token
- The login token is an argument, so accounts on the host that may list processes can read it
- If you added `+sv_setsteamaccount` to a server as an extra argument before, remove it when you enter the token, or the server gets it twice
- That the server answers the status query on its game port is inferred; no source of this entry says so
