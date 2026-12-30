# Minecraft Fabric

Default profile of the Fabric server for Minecraft Java Edition

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Install a version

Fabric publishes no hash, so Gameweaver only tells you about a new version. Download the server launcher from [fabricmc.net](https://fabricmc.net/use/server/), rename it to `fabric-server.jar` and upload it

Put mods into the folder `mods`. Most also need Fabric API

## Defaults

- Needs Java 25 or newer on the host
- Starts only after you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula) in Gameweaver
- 20 players, RCON on with a generated password, saving paused during a backup

## Sources

- Versions: [Fabric Meta](https://meta.fabricmc.net/v2/versions), [its documentation](https://github.com/FabricMC/fabric-meta)
- Server launcher: [Minecraft server](https://fabricmc.net/use/server/)
- `server.properties` and `stop`: [Server.properties](https://minecraft.wiki/w/Server.properties) in the Minecraft Wiki, and the Minecraft Java Edition profile

## Known limits

- The check reports the newest stable Minecraft version. Your mods may not support it yet
- Java 25 is taken from the requirement of current Minecraft versions, not from a Fabric document
- Backups hold the folder `world`. A server with another `level-name` needs a changed profile
