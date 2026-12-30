# Assetto Corsa

Default profile of the Assetto Corsa dedicated server (Steam app 302550), for Windows hosts

**Steam may refuse an anonymous login.** Use a Steam account then

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Not listed in the public lobby. Set **List in the public lobby** to 1 to list it
- No join password unless you set one, an admin password is made for you
- TCP and UDP on the game port and TCP on the HTTP port
- Track, cars, sessions and player slots stay as they are in `cfg`

## Sources

- Program: [app info of 302550](https://api.steamcmd.net/v1/info/302550)
- Keys of `server_cfg.ini` and `entry_list.ini`: [configuration guide](https://xgamingserver.com/docs/assetto-corsa/configure-your-server) of a hosting company, a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/ac/server_cfg.ini)
- Files in `cfg` that are edited after the download: [Linux guide](https://www.itechguides.com/how-to-run-an-assetto-corsa-dedicated-server-on-linux/), [community guide](https://steamcommunity.com/app/244210/discussions/0/2828702373004724010)
- Steam account: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/acserver/_default.cfg)

## Known limits

- The server manual of Kunos did not load, so no value is confirmed by the developer
- The profile expects the server files to hold `cfg/server_cfg.ini` and `cfg/entry_list.ini`, which is not confirmed
- `MAX_CLIENTS` must not be higher than the number of car slots in `entry_list.ini`
- Cars and tracks that the server files lack must be copied from your own game
- Whether players can join an unlisted server from the game itself is not confirmed
- No source says how to stop the server. This profile sends Ctrl+Break
- The server is not asked for its status
