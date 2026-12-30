# Xonotic

Default profile of the [Xonotic](https://xonotic.org/) dedicated server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Download the zip from the [download page](https://xonotic.org/download/) (about 1.2 GB). On the Games page add it as a file version and make it current. One zip serves Windows and Linux

## Defaults

- 8 players, UDP port 26000
- Not listed publicly
- Rcon off unless you set an admin password
- Settings and data are in the folder `userdir`, which is in the backups
- Your own settings go into `userdir/data/custom.cfg`

## Sources

- Setup: [server readme](https://gitlab.com/xonotic/xonotic/-/blob/master/server/readme.txt), [server.cfg](https://gitlab.com/xonotic/xonotic/-/blob/master/server/server.cfg)
- Programs: [Linux script](https://gitlab.com/xonotic/xonotic/-/blob/master/server/server_linux.sh), [FAQ](https://xonotic.org/faq/)
- `-userdir`: [fs.c](https://gitlab.com/xonotic/darkplaces/-/blob/div0-stable/fs.c)
- Folder of the zip and program names: [Scoop manifest](https://github.com/ScoopInstaller/Games/blob/master/bucket/xonotic.json) and the file list of 0.8.6
- Versions: [tags](https://gitlab.com/xonotic/xonotic/-/tags)

## Known limits

- Xonotic publishes SHA-512, which Gameweaver does not accept, so a new version is only announced
- The Windows script of the developer starts `xonotic.exe -dedicated`. This profile starts `xonotic-dedicated.exe`, which the FAQ names and the zip holds
- No stop command is used, so the server gets the default stop signal
- The Linux program needs libraries of the distribution, such as libcurl for map downloads
- There is no join password in this profile
