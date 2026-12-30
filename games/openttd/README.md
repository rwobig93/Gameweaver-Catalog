# OpenTTD

Default profile of the [OpenTTD](https://www.openttd.org/) dedicated server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

OpenTTD does not start without a graphics set, and the download holds none. Unpack [OpenGFX](https://www.openttd.org/downloads/opengfx-releases/latest) into the folder `baseset` of the server

## Keep your game

A restart makes a new game. After the first stop, turn on the option **Continue the game saved at the last stop**. Do not turn it on before `save/autosave/exit.sav` exists

## Defaults

- 25 players, port 3979 over TCP and UDP
- Visibility `local`: the server is not announced
- No join password and no RCON unless you set them
- The game is saved on stop, and the server is stopped with the console command `quit`
- Downloads are compared with the SHA-256 OpenTTD publishes
- The folder `save` is in the backups

## Sources

- Start and settings: [dedicated server](https://wiki.openttd.org/en/Manual/Dedicated%20server)
- Graphics set: [readme](https://github.com/OpenTTD/OpenTTD/blob/16.0/README.md) and [bootstrap_gui.cpp](https://github.com/OpenTTD/OpenTTD/blob/16.0/src/bootstrap_gui.cpp)
- Options, `quit` and save on exit: [openttd.cpp](https://github.com/OpenTTD/OpenTTD/blob/16.0/src/openttd.cpp), [console_cmds.cpp](https://github.com/OpenTTD/OpenTTD/blob/16.0/src/console_cmds.cpp)
- Folders and settings files: [directory structure](https://github.com/OpenTTD/OpenTTD/blob/16.0/docs/directory_structure.md), [settings.cpp](https://github.com/OpenTTD/OpenTTD/blob/16.0/src/settings.cpp)
- Folder of the Windows zip: [Scoop manifest](https://github.com/ScoopInstaller/Games/blob/master/bucket/openttd.json)
- Versions and hashes: [releases](https://github.com/OpenTTD/OpenTTD/releases/latest), [file list](https://cdn.openttd.org/openttd-releases/16.0/manifest.yaml)

## Known limits

- Name, passwords and RCON are written to `openttd.cfg` for the first start, and to `private.cfg` and `secrets.cfg` for later ones
- What OpenTTD does with these partial files is read from its source, not documented
- The folder of the Linux archive is inferred from the Windows one
- What happens when the option is on and the save is missing is unknown
- The Linux build needs the usual libraries of the distribution, which are not listed here
