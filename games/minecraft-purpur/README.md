# Minecraft Purpur

Default profile of the [Purpur](https://purpurmc.org/) server for Minecraft Java Edition 26.3

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Why version 26.3

It is the version the Purpur download service names as current. A newer Minecraft version arrives with an update of this profile

## Defaults

- Needs Java 25 or newer on the host
- Starts only after you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula) in Gameweaver
- 20 players, RCON on with a generated password, saving paused during a backup
- Gameweaver only tells you about a new build. Download the jar and upload it
- World, `plugins`, `config`, `purpur.yml`, settings and player lists are in the backups

## Sources

- Builds and download addresses: [Purpur API](https://api.purpurmc.org/v2/purpur) and the [readme](https://github.com/PurpurMC/Purpur/blob/ver/26.3/README.md)
- Same setup as Paper: [installation](https://purpurmc.org/docs/purpur/installation/), [getting started](https://docs.papermc.io/paper/getting-started/)
- `purpur.yml`: [configuration](https://purpurmc.org/docs/purpur/configuration/)
- `server.properties`, `stop` and saving during backups: as in the Minecraft Paper profile

## Known limits

- Purpur publishes only MD5 hashes, which Gameweaver does not accept, so nothing is downloaded by itself
- Backups hold the folder `world`. A server with another `level-name` needs a changed profile
- Do not go back to an older Minecraft version with a world a newer one has opened
- Java itself is not installed for you
