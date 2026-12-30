# Conan Exiles Enhanced

Default profile of the Conan Exiles Enhanced dedicated server (Steam app 443030, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- 40 players. A join password and an admin password are made for you, because this profile cannot hide the server from the server list
- TCP and UDP on the game port (7777), UDP on the port after it and on the query port (27015)
- RCON stays as the game has it. This profile does not set it up
- The world is in `ConanSandbox/Saved`, which is in the backups

## Sources

- Ports, arguments, Windows files and keys: [Dedicated Servers](https://www.conanexiles.com/dedicated-servers/) of Funcom
- Programs: [app info of 443030](https://api.steamcmd.net/v1/info/443030)
- Linux arguments and settings folder, player limit: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/ceserver/_default.cfg)
- Save database `ConanSandbox/Saved/game.db`: [save import guide](https://xgamingserver.com/docs/conan-exiles/import-save) of a hosting company

## Known limits

- The page of Funcom shows Windows only. The settings folder `LinuxServer` comes from LinuxGSM
- The Linux program is the one Steam names. LinuxGSM starts `ConanSandboxServer-Linux-Shipping` instead
- No source of Funcom says how to stop the server. This profile sends the default signal, on Windows Ctrl+Break
- Players download mods over TCP on the game port
- This profile cannot hide the server from the server list
- The server is not asked for its status
