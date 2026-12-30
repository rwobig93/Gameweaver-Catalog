# Sven Co-op

Default profile of the Sven Co-op dedicated server (Steam app 276060, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `svencoop1`, 12 players. Change the map with the value **Map** of a profile
- The server is not put in the server browser (`sv_region -1`). To list it, set the item **Server browser region** in a profile to `sv_region 255` for all regions
- A join password is made for you unless you set one
- The server name and password are written to `svencoop/gameweaver.cfg` on every change. It runs your `svencoop/server.cfg` first, so put your other settings there. Do not edit `gameweaver.cfg`
- One UDP port for players and the status query
- The profile sets no RCON password, so RCON stays off unless your `server.cfg` sets one

## Sources

- Programs for SteamCMD, `-console`, `-port`, `+maxplayers` with its default of 12, `+map` and the port 27015: [Running a server (basic installation)](https://svencoop.com/manual/server-basic.html)
- `hostname`, `sv_password`, `rcon_password` and `sv_region`: [server config](https://svencoop.com/manual/server-config.html)
- `svends.exe`, `svends_run`, `+servercfgfile` and the server folder as working folder: [Running a server (advanced topics)](https://svencoop.com/manual/server-advanced.html)
- Program names: [app info of 276060](https://api.steamcmd.net/v1/info/276060)
- `-strictportbind`, map and the restart on `quit`: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/svenserver/_default.cfg)
- How LinuxGSM stops the server: [stop module](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/command_stop.sh)

## Known limits

- That `sv_region -1` still keeps the server out of today's Steam server browser is what the manual says and has not been checked, which is why the join password stays
- The manual starts its examples on the map `_server_start`. A value of a profile cannot begin with `_`, so the profile starts `svencoop1` as LinuxGSM does
- The server is stopped with a signal, not with a console command: LinuxGSM notes that `quit` makes GoldSrc servers restart. No source says how the server reacts to the signal. A process that does not end is ended after 10 seconds
- On Linux the server may need 32-bit libraries
- Gameweaver refuses a server name or password that holds a `"` or ends with `\`, so neither can add a console command
- That the server answers the status query on its game port is inferred
- The manual also names UDP 26900 for Valve anti-cheat, which the server moves up by itself if it is taken. The profile does not reserve it
