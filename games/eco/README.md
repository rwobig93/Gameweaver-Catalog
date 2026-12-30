# Eco

Default profile of the Eco dedicated server (Steam app 739590, no Steam account needed, but a play.eco account)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server needs a user token of your own: make it after signing in at [play.eco](https://play.eco). Gameweaver passes it as `-userToken=`
- Not listed publicly. To list it, set the item **Show in the public server list** in a profile to `true`
- No password unless you set one
- The maximum number of players (`DefaultSlots`) is only written while you set one; else the game's setting stays
- Game port over UDP and the web interface over TCP one above it (3000 and 3001 by default)
- The world is in `Storage`, the settings in `Configs`; both are backed up

## Sources

- `-userToken=` and where tokens are made: [Hotfix 11.0.3](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/6240387642469780740) by Strange Loop Games
- Ports 3000 (UDP) and 3001 (TCP): [Beta 7.4.0](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394104918721649561)
- The server shuts down cleanly on `SIGINT` and `SIGTERM`, and on Ctrl+C on Windows: [Eco 8.0](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2480825216194710406) and [0.8.0.2](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2465061982068963984)
- The save folder `Storage` below the server folder: [Eco 14 Preview](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1839041357030427)
- Programs: [app info of 739590](https://api.steamcmd.net/v1/info/739590)
- `-nogui`: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/ecoserver/_default.cfg)
- `DefaultSlots`, the new name of `MaxConnections`: [Update 9.7](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4836332027647690279) by Strange Loop Games
- Keys of `Network.eco`: [LinuxGSM Network.eco](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/eco/Network.eco)
- [Store page](https://store.steampowered.com/app/382310/)

## Known limits

- The pages at docs.play.eco and wiki.play.eco refused automated requests, so nothing here comes from them
- The developer names the save folder for the server that ships with the game; that the dedicated server uses the same layout is inferred
- No source says what the server does when `Network.eco` holds only these keys before its first start
- On Windows Gameweaver sends Ctrl+Break, not Ctrl+C, and nobody has checked that the world is saved then. Make backups
- The status query of Eco is not supported; the server counts as started once the web port listens
- The other keys of `Network.eco` come from a community copy of the file, which may be out of date
- The token is an argument, so accounts on the host that may list processes can read it
- The server router setting `UPnPEnabled` of the game stays as it is
