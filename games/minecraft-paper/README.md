# Minecraft Paper

Default profile of the [Paper](https://papermc.io/) server for Minecraft Java Edition 26.3

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Why version 26.3

The newest Minecraft version often has only test builds of Paper at first. This profile follows the newest stable build of 26.3, the newest version with stable builds when it was written. A newer Minecraft version arrives with an update of this profile

## Defaults

- Needs Java 25 or newer on the host
- Starts only after you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula) in Gameweaver
- 20 players, RCON on with a generated password, saving paused during a backup
- Downloads are compared with the SHA-256 PaperMC publishes
- World, `plugins`, `config`, settings and player lists are in the backups

## Sources

- Builds and hashes: [builds of 26.3](https://fill.papermc.io/v3/projects/paper/versions/26.3/builds), [downloads service](https://docs.papermc.io/misc/downloads-service/)
- Java and start: [getting started](https://docs.papermc.io/paper/getting-started/)
- World folders and backups: [migration](https://docs.papermc.io/paper/migration/), [updating](https://docs.papermc.io/paper/updating/)
- `server.properties` and `stop`: [Server.properties](https://minecraft.wiki/w/Server.properties) in the Minecraft Wiki, and the Minecraft Java Edition profile

## Known limits

- Backups hold the folder `world`. A server with another `level-name` needs a changed profile
- Do not go back to an older Minecraft version with a world a newer one has opened
- Java itself is not installed for you
- Paper does not run Fabric or Forge mods
