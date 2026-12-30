# FiveM

Default profile of the FiveM server (FXServer) from Cfx.re, for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Make a license key in the [Cfx.re portal](https://portal.cfx.re/servers/registration-keys) and enter it for the server
2. Download the server files the version check names and upload the zip
3. Upload the folder `resources` of [cfx-server-data](https://github.com/citizenfx/cfx-server-data) into `server-data`
4. Put your own resources and admins into `server-data/custom.cfg`, with lines such as `ensure myresource`

## Defaults

- Installs only after you accept the [Cfx.re terms](https://fivem.net/terms) in Gameweaver. The answer is noted in `license-acceptance.txt`, which the server does not read
- 48 players, private in the server browser (`sv_master1 ""`), Script Hook off, OneSync on, RCon off
- TCP and UDP on the game port (30120)
- txAdmin, the web panel, is not started
- `server-data` is in the backups

## Sources

- Setup, `server.cfg` and start: [vanilla server](https://docs.fivem.net/docs/server-manual/setting-up-a-server-vanilla/)
- Settings and `quit`: [server commands](https://docs.fivem.net/docs/server-manual/server-commands/)
- txAdmin starts only without `+exec`: [txAdmin](https://github.com/citizenfx/txAdmin)
- `FXServer.exe` at the top of the zip: the file list of the recommended build 38435
- Versions and downloads: [version list](https://changelogs-live.fivem.net/api/changelog/versions/win32/server)

## Known limits

- Linux is not covered: its archive has links, some absolute, which Gameweaver refuses
- No hash is published, so a new version is only announced. Old server builds stop being supported
- `server.cfg` belongs to Gameweaver. Change `custom.cfg` instead
- Private only turns off the join button of the server browser. The server still appears in the list
- The server name is set in the Cfx.re portal
- `sessionmanager` and `hardcap` come from the official example, but neither [cfx-server-data](https://github.com/citizenfx/cfx-server-data) nor the server zip of build 38435 has them, so expect the console to report them as missing
- This is FiveM for GTA V Legacy. The server for GTA V Enhanced is a different download
