# TeamSpeak 3

Default profile of the TeamSpeak 3 voice server, for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

TeamSpeak [plans to end TeamSpeak 3](https://www.teamspeak.com/en/terms-and-conditions/) by December 31, 2027

## First start

The server prints a privilege key in the console once. Keep it: enter it in your TeamSpeak client to become server admin. It also prints a ServerQuery password. Anybody who can read the console or the log files can see both. The ArchWiki says the first output is also kept in the log files, here in the folder `logs`

## Defaults

- Installs only after you accept the [TeamSpeak terms](https://www.teamspeak.com/en/terms-and-conditions/) in Gameweaver. The server then gets `license_accepted=1`
- Voice on the game port (UDP, default of TeamSpeak 9987), file transfer on a second TCP port
- ServerQuery listens only on the host itself (`127.0.0.1`)
- Downloads are compared with the SHA-256 TeamSpeak publishes
- The database `ts3server.sqlitedb` and the folder `files` are in the backups

## Sources

- Version, download and hash: [version list](https://www.teamspeak.com/versions/server.json)
- Settings of `ts3server.ini`: [entrypoint of the official container image](https://github.com/TeamSpeak-Systems/teamspeak-linux-docker-images/blob/master/alpine/entrypoint.sh) and its [description](https://github.com/docker-library/docs/blob/master/teamspeak/content.md)
- `license_accepted=1` and privilege key: [Hetzner tutorial](https://community.hetzner.com/tutorials/install-teamspeak3-server), [ArchWiki](https://wiki.archlinux.org/title/TeamSpeak)
- Folder of the Windows zip, `ts3server.exe`, `files` and `logs`: [VeryCloud guide](https://verycloud.fr/en-US/docs/article/teamspeak-windows-vps)

## Known limits

- Linux is not covered: its archive is a tar.bz2, which Gameweaver cannot unpack
- The save paths come from third-party guides, not from TeamSpeak. The folder of the zip and `ts3server.exe` are in the file list of 3.13.9
- The zip holds the server license as `license.txt`. Read it along with the terms
- The settings are documented for the Linux container. That the Windows server reads the same file is inferred
- No stop command is documented, so the server gets the default stop signal
- A backup of a running server may miss the latest database changes
- Server name, join password and slots are set in the TeamSpeak client. Without a license key the server is limited to one virtual server with 32 slots
- A changed voice port does not move a virtual server that already exists
