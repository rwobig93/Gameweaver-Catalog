# Insurgency

Default profile of the Insurgency dedicated server (Steam app 237410, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `embassy_coop` in mode `checkpoint`, 32 players. Change them with **Map** and **Game mode** under **Game options**
- A join password is made for you, because no source names a way to hide the server from the list and still let players join over the internet
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 222880): enter it for the server and Gameweaver passes `+sv_setsteamaccount`. Without one the argument is left out
- The server name and password are written to `insurgency/cfg/gameweaver.cfg` on every change. It runs your `insurgency/cfg/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one
- Option you can turn on per server: **Steam Workshop content**
- On Linux, Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam` below the server folder

## Sources

- Windows program: [app info of 237410](https://api.steamcmd.net/v1/info/237410)
- Linux program, arguments, map and mode, players, port, login token, `-norestart`, workshop switch and stop command: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/insserver/_default.cfg)
- `hostname` and `sv_password`: [LinuxGSM server.cfg](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/ins/server.cfg)
- The token is made for the app id of the game, not of the server: [LinuxGSM on login tokens](https://docs.linuxgsm.com/steamcmd/gslt)
- [Store page](https://store.steampowered.com/app/222880/)
- `steamclient.so` in `.steam` on Linux: [LinuxGSM SteamCMD fix](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_steamcmd.sh)

## Known limits

- **The server can be listed publicly.** No source of this entry names a setting that hides it and still lets players join over the internet, so keep the join password if strangers should stay out
- No document of Valve or of the developer that could be opened describes the arguments, the port or the stop command. They are what LinuxGSM does. Valve's developer wiki refuses automated requests, so no value here comes from it
- The server is stopped by writing `quit` to its console. On Windows `srcds.exe` may not read it; Gameweaver then ends the process after 30 seconds
- On Linux the server needs 32-bit libraries
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- A map name may only have letters, digits, single spaces, `_`, `-` and `.`
- That the server answers the status query on its game port is inferred
- This is Insurgency from 2014, not Insurgency: Sandstorm
- Steam starts the Windows program from the folder `bin`; this profile starts it from the server folder, as for other Source games. Nobody has checked that
- The 32 players, map and mode are the LinuxGSM defaults, not values of the developer
- The profile sets no `sv_playlist`; add it to `server.cfg` if you want one
- The login token is an argument, so accounts on the host that may list processes can read it
