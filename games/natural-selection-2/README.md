# Natural Selection 2

Default profile of the Natural Selection 2 dedicated server (Steam app 4940, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `ns2_summit`, 20 players. Change the map with the value **Map** of a profile
- A join password is made for you, because the server is listed publicly
- `ServerConfig.json`, `MapCycle.json` and the other settings are kept in `configs` below the server folder (on Linux in `x64/configs`) and are backed up
- Web admin and the mod backup server are off
- Two UDP ports: the game port and the one after it for the status query
- Option you can turn on per server: **LAN server** (`-hidden`). Players then get a LAN id, so admin rights, bans and stats by Steam id do not apply

## Sources

- `-hidden`, clean shutdown on Ctrl+C and `systemctl stop` on Linux, quoting of arguments and `ServerConfig.json`: [Build 345](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1849458702692250) by Unknown Worlds
- Windows program: [app info of 4940](https://api.steamcmd.net/v1/info/4940)
- `-name`, `-port`, `-limit`, `-map`, `-config_path`, the config files and web admin arguments: [forum thread](https://forums.unknownworlds.com/discussion/128570/dedicated-server-setup) (community)
- Linux program and folder, `-password`, players and map: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/ns2server/_default.cfg)
- `-password`, as a second source: [container image of a community member](https://github.com/awlsring/natural-selection-2-container)
- Query port: [FireDaemon guide](https://kb.firedaemon.com/support/solutions/articles/4000086989-natural-selection-2)
- [Store page](https://store.steampowered.com/app/4920/)

## Known limits

- **Server names with `-`, `+` or `;` may be rejected**: the developer says such values must be quoted on the command line, and the profile passes the name and password as they are. Use letters, digits and spaces
- No source says whether `-config_path` may be a relative path as used here. If your settings do not appear in `configs`, the server uses another folder and they are not backed up
- `-password` comes from community projects only; no document of the developer names it. Check that the server asks for it
- On Windows Gameweaver sends Ctrl+Break, and nobody has checked a clean shutdown there
- That the server answers the status query on the port after the game port is inferred
- Linux needs glibc 2.34 or newer (developer)
- The password is an argument, so accounts on the host that may list processes can read it
