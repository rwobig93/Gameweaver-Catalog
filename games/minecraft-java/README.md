# Minecraft Java Edition

Default profile of the Minecraft Java Edition server from Mojang. It is the profile Gameweaver 0.2.0 has built in.

Nobody has recorded a test of this profile in the catalog yet. Please [report problems](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- Needs Java 25 or newer on the host
- Starts only after you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula) in Gameweaver. The profile never accepts it for you
- Finds new versions through Mojang's version list and downloads `server.jar`. The download is compared with the SHA-1 hash Mojang publishes, which finds damaged files
- Turns on RCON with the password Gameweaver makes, and pauses saving during a backup

## Sources

- Versions, download and hash: [version manifest](https://piston-meta.mojang.com/mc/game/version_manifest_v2.json) of Mojang
- Settings in `server.properties` and the start command: [server.properties](https://minecraft.wiki/w/Server.properties) and [Tutorial: Setting up a server](https://minecraft.wiki/w/Tutorial:Setting_up_a_Java_Edition_server) in the Minecraft Wiki

## Known limits

- Backups hold the folder `world`. A server with another `level-name` needs a changed profile
- Java itself is not installed for you
- Mod loaders such as Fabric, Forge and NeoForge are not covered
