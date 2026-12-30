# Factorio

Default profile of the Factorio headless server from Wube, for Linux hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## The world

At the first start Gameweaver creates a new world in `saves/world.zip`, unless the folder `saves` already holds a save. The server loads the newest save in that folder, so after a crash it goes on from the latest autosave, and a save you upload later is loaded at the next start

To begin with a world of your own, upload the `.zip` file to the folder `saves` before the first start. Any file name works

## Defaults

- Not in the public server browser, announced on the LAN, players verified by factorio.com, no join password unless you set one
- No player limit unless you set one
- One UDP port
- RCON is off
- New versions are downloaded from factorio.com and compared with the published SHA-256

## Sources

- Versions, download and hashes: [latest releases](https://factorio.com/api/latest-releases), [SHA-256 list](https://factorio.com/download/sha256sums/)
- Settings and their defaults: [server-settings.example.json](https://github.com/wube/factorio-data/blob/master/server-settings.example.json) of Wube
- Creating a save with `--create` and starting it: [Multiplayer](https://wiki.factorio.com/Multiplayer)
- Start, port, save folder and token: [Multiplayer](https://wiki.factorio.com/Multiplayer), [command line](https://wiki.factorio.com/Command_line_parameters), [application directory](https://wiki.factorio.com/Application_directory)
- Stop with `SIGINT`, which saves the loaded game: [post on the Factorio forums](https://forums.factorio.com/viewtopic.php?p=138133) from 2016
- Headless server terms: [terms of service](https://www.factorio.com/terms-of-service)

## Known limits

- Windows is not covered, because the headless download exists for Linux only
- When the folder `saves` holds no save at all, a start you click creates a new world. Scheduled restarts and restarts after a crash never create one
- **After you restore a backup**, the saves have the times they had in the backup, and the server loads the newest one
- Map generation settings cannot be chosen; the new world uses the defaults of the game
- The settings file holds only the settings of this profile and keeps what you add. It is not confirmed that the game accepts a file without its other settings
- The source for the stop signal is old
- A public server needs your factorio.com user name and token. An empty token removes the token from the file
- Mods are not managed. The folder `mods` is in the backups
