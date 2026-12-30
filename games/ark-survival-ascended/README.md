# ARK: Survival Ascended

Default profile of the ARK: Survival Ascended dedicated server (Steam app 2430930, no account needed). The server runs on Windows only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The map is The Island (`TheIsland_WP`). Change it with the value **Map** of a profile
- Server name, join password and admin password are written to `GameUserSettings.ini`
- No join password unless you set one
- The player limit is 70 unless you set one, and is passed as `-WinLiveMaxPlayers`
- The folder `ShooterGame/Saved` with the world, players, tribes and settings is backed up, without the logs
- UDP ports: the game port and the one after it. RCON is off
- Option you can turn on per server: **Turn off BattlEye anti-cheat**

## Sources

- Program, arguments, ports, save folder, the 15-minute autosave and the license terms for hosts: [Dedicated server setup](https://ark.wiki.gg/wiki/Dedicated_server_setup) in the official community wiki
- Settings, sections, defaults and map names: [Server configuration](https://ark.wiki.gg/wiki/Server_configuration) in the official community wiki
- The `SaveWorld` command: [Console commands](https://ark.wiki.gg/wiki/Console_commands) in the official community wiki
- Start arguments, program, app ids and systems: [app info of 2430930](https://api.steamcmd.net/v1/info/2430930), [store page](https://store.steampowered.com/app/2399830/)

## Known limits

- No document of Studio Wildcard on how to run the server was opened. The values come from the sources above
- The wiki lists the port after the game port for both ARK games and does not say whether Ascended uses it. It is kept free so that two servers on one host do not clash
- A player limit already set for a server now applies. If you added `-WinLiveMaxPlayers` to a profile yourself, remove it, or the server gets it twice
- No source for a safe way to stop the server was found, so Gameweaver sends its default stop signal. The server saves every 15 minutes by default, so progress since the last save can be lost. To keep it, set an admin password and run `cheat SaveWorld` in the game before you stop or back up
- The server is shown in the server lists. No setting that hides it was found, so set a join password for a private server
- No status query is set, and the server counts as started once its port is open. That can be well before the map is loaded
- According to the wiki, the license allows personal, non-commercial hosting only, unless you have a server license from Nitrado
- How much memory the server needs depends on the map. No figure from the developer was found, so none is set
- The wiki names runtimes and certificate steps that Windows may need. They are not installed for you
