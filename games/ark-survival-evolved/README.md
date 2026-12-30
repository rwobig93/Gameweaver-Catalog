# ARK: Survival Evolved

Default profile of the ARK: Survival Evolved dedicated server (Steam app 376030, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The map is The Island (`TheIsland`). Change it with **Map** under **Game options**
- Server name, join password, admin password and player limit are written to `GameUserSettings.ini`. The player limit is 70 unless you set one
- On Linux, Gameweaver stops the server with `SIGINT`
- No join password unless you set one
- The folder `ShooterGame/Saved` with the world, players, tribes and settings is backed up, without the logs
- UDP ports: the game port, the one after it, and the query port for the Steam server browser. RCON is off
- Option you can turn on per server: **Turn off BattlEye anti-cheat**

## Sources

- Programs, arguments, ports, save folder and the 15-minute autosave: [Dedicated server setup](https://ark.wiki.gg/wiki/Dedicated_server_setup) in the official community wiki
- Settings, sections, defaults and map names: [Server configuration](https://ark.wiki.gg/wiki/Server_configuration) in the official community wiki
- The `SaveWorld` command: [Console commands](https://ark.wiki.gg/wiki/Console_commands) in the official community wiki
- Start arguments, Windows program, app ids and systems: [app info of 376030](https://api.steamcmd.net/v1/info/376030), [store page](https://store.steampowered.com/app/346110/)
- Linux program and port arguments compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/arkserver/_default.cfg)

## Known limits

- No document of Studio Wildcard on how to run the server was opened. The values come from the sources above
- The sources disagree on the Linux program. Steam's app info names `ShooterGame`, the wiki and LinuxGSM name `ShooterGameServer`, which this profile uses
- A `MaxPlayers` you wrote into `GameUserSettings.ini` by hand is replaced by 70. Set the player limit of the server instead
- No document of Studio Wildcard says which stop saves the world. The service example of the wiki stops with `SIGINT` and LinuxGSM with Ctrl+C; on Windows Gameweaver can only send Ctrl+Break. The server saves every 15 minutes by default, so progress since the last save can be lost. To keep it, set an admin password and run `cheat SaveWorld` in the game before you stop or back up
- The server is shown in the server lists. No setting that hides it was found, so set a join password for a private server
- That the query port answers Steam's status query is inferred
- How much memory the server needs depends on the map. No figure from the developer was found, so none is set
- On Linux, the wiki raises the limit of open files to 100000. This profile does not change it
- On Windows, the server needs the Visual C++ 2013 and DirectX runtimes, which are not installed for you
