# Satisfactory

Default profile of the Satisfactory dedicated server (Steam app 1690800, no account needed). Linux hosts only.

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The server is claimed, named and protected with passwords from the Server Manager in the game
- The game port uses TCP and UDP, the reliable messaging port TCP
- The player limit goes into `Game.ini`; the default of the game is 4
- Backups hold the save folder, which is `.config/Epic/FactoryGame/Saved/SaveGames` in the server folder, and the settings files

## Sources

- Programs: [app info of 1690800](https://api.steamcmd.net/v1/info/1690800)
- Arguments, ports and save folder: [Dedicated servers](https://satisfactory.wiki.gg/wiki/Dedicated_servers) on the official wiki
- Player limit: [Configuration files](https://satisfactory.wiki.gg/wiki/Dedicated_servers/Configuration_files)
- Stop behavior: [Running as a service](https://satisfactory.wiki.gg/wiki/Dedicated_servers/Running_as_a_Service)
- Start and ports compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/sfserver/_default.cfg)
- [store page](https://store.steampowered.com/app/526870/)

## Known limits

- Windows is left out: there the saves lie in the profile of the Windows account, outside the server folder, where Gameweaver cannot back them up
- Gameweaver sets `HOME` to the server folder. It is inferred that the server follows it for `~` in the save path. Check that your first backup holds the saves
- Claim the server right after its first start: until then, whoever connects first can set the admin password
- The server does not save when it stops, says the wiki, so save in the game first or turn on **Auto-Save on Player Disconnect**. The wiki wants `SIGINT`; Gameweaver sends `SIGTERM`, which ends the server at once
- The game port cannot be changed by a router: forward it with the same number
- Join and admin passwords of Gameweaver are not used
- Gameweaver does not ask the server for its status
