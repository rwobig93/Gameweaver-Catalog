# RedM

Default profile of the RedM server (FXServer) from Cfx.re, for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Make a license key in the [Cfx.re portal](https://portal.cfx.re/servers/registration-keys) and enter it for the server
2. Download the server files the version check names and upload the zip
3. Upload the folder `resources` of [cfx-server-data](https://github.com/citizenfx/cfx-server-data) into `server-data`
4. Put your own resources and admins into `server-data/custom.cfg`

## Defaults

- Installs only after you accept the [Cfx.re license](https://redm.net/terms) in Gameweaver. The answer is noted in `license-acceptance.txt`, which the server does not read
- `set gamename rdr3` makes it a RedM server
- 48 players, private in the server browser, OneSync on, RCON off
- TCP and UDP on the game port (30120)
- `server-data` is in the backups

## Sources

- Setup, `server.cfg`, `gamename rdr3` and start: [vanilla server](https://docs.fivem.net/docs/server-manual/setting-up-a-server-vanilla/)
- Settings and `quit`: [server commands](https://docs.fivem.net/docs/server-manual/server-commands/)
- Versions and downloads: [version list](https://changelogs-live.fivem.net/api/changelog/versions/win32/server)
- Start and layout as in the FiveM profile

## Known limits

- Linux is not covered, for the same reason as in the FiveM profile
- No hash is published, so a new version is only announced. Old server builds stop being supported
- The list of default resources is the one of the FiveM example. `sessionmanager` and `hardcap` are in neither [cfx-server-data](https://github.com/citizenfx/cfx-server-data) nor the server zip of build 38435, so expect the console to report them as missing
- `mapmanager` and `spawnmanager` name RedM in their manifests and `basic-gamemode` is for every game. Whether they do something useful in RedM is not stated
- The server commands name no join password
- `server.cfg` belongs to Gameweaver. Change `custom.cfg` instead
- Private only turns off the join button of the server browser. The server still appears in the list
- The server name is set in the Cfx.re portal
