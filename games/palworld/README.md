# Palworld

Default profile of the Palworld dedicated server (Steam app 2394010, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- Server name, join password, admin password and player limit go into `PalWorldSettings.ini`; all other settings stay as the server has them
- The server uses one UDP port, the game port
- Not listed as a community server. Turn on the option **List as a community server** to change that
- RCON and the REST API are not turned on
- Backups hold `Pal/Saved/SaveGames`, `PalWorldSettings.ini` and `GameUserSettings.ini`
- The host needs 8 GB of free memory. Pocketpair lists 16 GB, recommends more than 32 GB and says 8 GB can start but may crash

## Sources

- Programs: [Deploy a dedicated server](https://docs.palworldgame.com/getting-started/deploy-dedicated-server), [app info of 2394010](https://api.steamcmd.net/v1/info/2394010)
- Arguments: [Arguments](https://docs.palworldgame.com/settings-and-operation/arguments), [community servers](https://docs.palworldgame.com/getting-started/deploy-community-server)
- Settings file and names: [Configuration](https://docs.palworldgame.com/settings-and-operation/configuration), section name compared with a [sample file](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/pw/PalWorldSettings.ini)
- Port and memory: [Requirements](https://docs.palworldgame.com/getting-started/requirements)
- Save folder: [community wiki](https://palworld.wiki.gg/wiki/Dedicated_server), [ZAP-Hosting guide](https://zap-hosting.com/guides/docs/palworld-server-savegames)
- Start and stop compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/pwserver/_default.cfg)
- [store page](https://store.steampowered.com/app/1623730/)

## Known limits

- Pocketpair says to copy `DefaultPalWorldSettings.ini` before changing settings. This profile writes only its own values, and it is inferred that the server uses its defaults for the others
- Pocketpair does not document the save folder; it comes from community sources. `GameUserSettings.ini` is backed up because community guides say it names the world folder
- How to stop the server safely is not documented. Gameweaver sends `SIGTERM` on Linux and Ctrl+Break on Windows, and nobody has checked that the world is saved then. LinuxGSM uses Ctrl+C
- Gameweaver does not ask the server for its status, and counts it as started once the port is open
- Without an admin password the admin commands in the game cannot be used
- The server name and passwords cannot contain `"`
- LinuxGSM also passes `-queryport=27015`, which Pocketpair does not document and this profile does not set. Whether the server opens that port by itself, and clashes with a second server on the host, is unknown
