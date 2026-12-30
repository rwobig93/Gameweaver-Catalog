# MORDHAU

Default profile of the MORDHAU dedicated server (Steam app 629800, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `FFA_ThePit`, 16 players. Change the map with **Map** under **Game options**
- A join password is made for you, because no source names a way to hide the server from the list
- The admin password is optional. While none is set, the profile leaves `AdminPassword` out of `Game.ini`
- Server name, password, players and admin password are written into `Game.ini`; your other settings there stay
- Three UDP ports: game, query and beacon (the developer's default for the beacon is 15000)

## Sources

- `BeaconPort=` and that the beacon port has to be reachable: [Patch #4](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896205272611) by Triternion
- `Game.ini` and that the server saves its default config on the first run: [Patch #22, Hotfix 1](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4020014731795242687) by Triternion
- Programs: [app info of 629800](https://api.steamcmd.net/v1/info/629800)
- Linux binary, map, ports and arguments: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/mhserver/_default.cfg)
- Section and keys: [LinuxGSM Game.ini](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/mh/Game.ini), [hosting guide](https://xgamingserver.com/docs/mordhau/configure-your-server)
- Windows config folder: [Pelican egg](https://github.com/pelican-eggs/eggs/blob/master/game_eggs/steamcmd_servers/mordhau/egg-mordhau-wine.json)
- [Store page](https://store.steampowered.com/app/629760/)

## Known limits

- No complete server guide of Triternion was found. The section, keys, `-Port`, `-QueryPort`, the start map and the stop method come from community sources
- **The Windows config folder `WindowsServer` rests on one community source**
- No source says what the server does when `Game.ini` holds only these keys before its first start
- The map rotation and the admin list are not set up; edit them in `Game.ini`
- Stopped with the default signal (`SIGTERM` on Linux, where LinuxGSM uses Ctrl+C; Windows gets Ctrl+Break). Nobody has checked a clean shutdown
- MORDHAU may overwrite `Game.ini` when it stops; change it only while the server is stopped
- That the query port answers the Steam status query is inferred
- The 16 players are the value of the LinuxGSM example, not a documented default of Triternion
- Mods from mod.io need your own token in `Game.ini` (`ServerModAuthToken`); the profile does not set it
