# DDNet

Default profile of the [DDNet](https://ddnet.org/) (DDraceNetwork) server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- 128 players, one UDP port (8303)
- Not listed publicly, no join password unless you set one
- Admin password for the in-game console (F2) is generated
- Cheat commands off
- Map `Tutorial`
- `storage.cfg` keeps data, ranks and settings in the folder `user`, which is in the backups
- Downloads are compared with the SHA-256 DDNet publishes

## Settings

Gameweaver writes `user/autoexec_server.cfg`, which takes the place of the file in `data`. Put your own commands and votes into `user/myServerconfig.cfg`

## Sources

- Settings and defaults: [config_variables.h](https://github.com/ddnet/ddnet/blob/20.3/src/engine/shared/config_variables.h), [autoexec_server.cfg](https://github.com/ddnet/ddnet/blob/20.3/data/autoexec_server.cfg)
- Order of the config files and stop signals: [main.cpp](https://github.com/ddnet/ddnet/blob/20.3/src/engine/server/main.cpp)
- Data folders: [storage.cfg](https://github.com/ddnet/ddnet/blob/20.3/storage.cfg)
- Folder of the Windows zip: [Scoop manifest](https://github.com/ScoopInstaller/Games/blob/master/bucket/ddnet.json) and the file list of 20.3
- Versions and hashes: [update.json](https://update.ddnet.org/update.json), [sha256sums](https://ddnet.org/downloads/sha256sums.txt)

## Known limits

- The download is the whole game, which holds the server
- The folder of the Linux archive is inferred from the Windows one
- The Linux server needs libraries of the distribution, which are not listed here
- LAN lists show only ports 8303 to 8310
