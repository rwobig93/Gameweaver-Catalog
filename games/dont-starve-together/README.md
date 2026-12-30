# Don't Starve Together

Default profile of the Don't Starve Together dedicated server (Steam app 343050, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Get a [server token](https://accounts.klei.com/account/game/servers?game=DontStarveTogether) from your Klei account and enter it for the server. The server does not start without one

## Defaults

- Two processes: the surface (`Master`) and the caves (`Caves`), in the cluster `klei/DoNotStarveTogether/Gameweaver`
- A join password is generated for a new server. Choose **Show** next to it on the **Config** tab to read it, or clear it to let everybody join
- Game mode `survival`, players cannot hurt each other, and the world pauses while nobody plays
- Three UDP ports: surface, caves and the Steam port of the surface
- Four more port numbers are fixed values you can change: `10888` between the two processes, `8766` and `8767` for Steam authentication and `27017` as the Steam port of the caves. Change them for every further server on the same host
- Gameweaver sends `c_shutdown()` to the surface and then to the caves, which saves and closes them, and `c_save()` to both before a backup
- Backups hold the whole cluster folder, without the token

## Sources

- Arguments, folders, player limit and ports: [Dedicated Server Command Line Options Guide](https://support.klei.com/hc/en-us/articles/360029556192-Dedicated-Server-Command-Line-Options-Guide) by Klei
- Memory: [System Requirements](https://support.klei.com/hc/en-us/articles/360029556072) by Klei
- Token, folder layout and world settings: [dedicated server guide](https://dontstarve.wiki.gg/wiki/Guides/Don%E2%80%99t_Starve_Together_Dedicated_Servers) of the Don't Starve wiki
- The token file holds the token alone, without a line end, because the guide of the wiki warns about extra characters
- `c_save` and `c_shutdown`: [console commands](https://dontstarve.wiki.gg/wiki/Console/Don%27t_Starve_Together_Commands) of the same wiki
- Settings and their names: LinuxGSM [cluster.ini](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/dst/cluster.ini) and [server.ini](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/dst/server.ini)
- Program on Linux, caves and stopping, compared with the [Pelican egg](https://github.com/pelican-eggs/games-steamcmd/tree/main/dont_starve)
- Programs and working folder on Windows: [app info of 343050](https://api.steamcmd.net/v1/info/343050), [store page](https://store.steampowered.com/app/322330/)

## Known limits

- Whether the server reads commands from Gameweaver is not known, above all on Windows. If not, Gameweaver ends each process after 2 minutes without saving
- The Klei forum, which holds Klei's setup and settings guides, refused automated access, so no value comes from those guides
- Steam's app info starts a script on Linux. This profile starts the program itself, as the Pelican egg does
- Linux hosts need the library `libcurl-gnutls`
- The server is shown in the server list; no setting that hides it and still lets friends join over the internet was found
- The file `Caves/worldgenoverride.lua` is written again on every change. Change it in the profile
- The world settings of the surface are the defaults of the game. Mods need their files in the cluster folder and are not set up
- A server without the caves needs an admin to remove the two caves steps, to take them out of the save steps of the backup and to set `shard_enabled` to `false`
