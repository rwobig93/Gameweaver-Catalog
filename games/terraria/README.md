# Terraria

Default profile of the Terraria dedicated server from Re-Logic, from the official download. No Steam account needed

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- A small world called `World` is created in the folder `worlds` if it does not exist. The world file is passed with `-world`
- 16 players, no join password unless you set one, UPnP off
- One TCP port
- Stopped with the console command `exit`, which saves the world
- Gameweaver only tells you about a new version, because no hash is published. Download the zip and upload it

## Sources

- Version list: [dedicated server names](https://terraria.org/api/get/dedicated-servers-names)
- Settings, programs, folders of the zip, console commands, port and requirements: [Server](https://terraria.wiki.gg/wiki/Server) in the Official Terraria Wiki
- `-world`: [Command-line parameters](https://terraria.wiki.gg/wiki/Command-line_parameters)
- Folders and programs of the zip: the file list of `terraria-server-1462.zip` from terraria.org
- World size and other sample values compared with the [LinuxGSM config](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/terraria/serverconfig.txt)

## Known limits

- Windows hosts need .NET Framework 4.0 and the XNA Framework, which Gameweaver does not install
- The wiki names TCP 7777, and UDP as well for cloud hosts. Only TCP is opened
- To use a world you already have, upload it to `worlds` and set its file name as the world name
- That the folder `worlds` is created by the server is inferred. If the first start cannot save the world, create it
- Setting size, difficulty or seed changes only a world that does not exist yet
- It counts as started when the port is open, which can be before the world is ready
