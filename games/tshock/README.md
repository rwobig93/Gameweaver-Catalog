# Terraria TShock

Default profile of [TShock](https://github.com/Pryaxis/TShock), a Terraria server with admin tools and plugins, for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Install the .NET 9 runtime on the host
2. After the first start, read the setup code in the console, join the game and type `/setup <code>`

## Defaults

- A small world called `World` is created in the folder `worlds` if it does not exist
- 8 players, no join password unless you set one
- One TCP port
- Stopped with the console command `exit`, which saves the world
- Downloads are compared with the SHA-256 GitHub publishes
- `worlds` and `tshock` (settings and database) are in the backups, without its logs and own backups

## Sources

- Start arguments: [command line parameters](https://github.com/Pryaxis/TShock/blob/general-devel/docs/command-line-parameters.md)
- Defaults of `tshock/config.json`: [config file](https://github.com/Pryaxis/TShock/blob/general-devel/docs/config-file-descriptions.md)
- `exit`, setup code and folders: [Commands.cs](https://github.com/Pryaxis/TShock/blob/general-devel/TShockAPI/Commands.cs), [TShock.cs](https://github.com/Pryaxis/TShock/blob/general-devel/TShockAPI/TShock.cs)
- Folder of the zips: the file lists of the 6.2.1 release
- .NET 9 and build: [readme](https://github.com/Pryaxis/TShock/blob/general-devel/README.md), [build workflow](https://github.com/Pryaxis/TShock/blob/general-devel/.github/workflows/ci-otapi3.yml)
- Releases: [latest release](https://github.com/Pryaxis/TShock/releases/latest)

## Known limits

- Linux is not covered: its release holds a tar file inside the zip
- Players with an account can get in without the join password, unless `DisableLoginBeforeJoin` and `DisableUUIDLogin` are `true` in `tshock/config.json`
- The version check takes the last file of a release. It reports an error if that is not the Windows zip
- A new TShock release often needs a new Terraria version on the players' side
- Other settings are in `tshock/config.json`, made at the first start
