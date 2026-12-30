# Minecraft Geyser

Default profile of [Geyser Standalone](https://geysermc.org/), which lets Bedrock Edition players join a Java Edition server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Set the address and port of your Java server

## Defaults

- Needs Java 21 or newer on the host
- Bedrock port 19132 over TCP and UDP
- Java server at `127.0.0.1:25565`
- Players sign in with their Java account (`online`), or through Floodgate
- These values are given as start arguments, which win over `config.yml`
- Stopped with the console command `geyser stop`
- Downloads are compared with the SHA-256 GeyserMC publishes
- `config.yml`, `packs` and `extensions` are in the backups

## Sources

- Start arguments: [GeyserStandaloneBootstrap.java](https://github.com/GeyserMC/Geyser/blob/master/bootstrap/standalone/src/main/java/org/geysermc/geyser/platform/standalone/GeyserStandaloneBootstrap.java)
- Settings and defaults: [GeyserConfig.java](https://github.com/GeyserMC/Geyser/blob/master/core/src/main/java/org/geysermc/geyser/configuration/GeyserConfig.java), [ConfigLoader.java](https://github.com/GeyserMC/Geyser/blob/master/core/src/main/java/org/geysermc/geyser/configuration/ConfigLoader.java)
- `geyser stop`: [commands](https://geysermc.org/wiki/geyser/commands/)
- Java version: [supported versions](https://geysermc.org/wiki/geyser/supported-versions/)
- Builds and hashes: [latest build](https://download.geysermc.org/v2/projects/geyser/versions/latest/builds/latest)

## Known limits

- All other settings are in `config.yml`, a YAML file that has no form in Gameweaver. Use the file editor
- For `floodgate`, copy the `key.pem` of the Java server as the [Floodgate setup](https://geysermc.org/wiki/floodgate/setup/) says. It is not in the backups
- The Java server is separate and needs its own profile
- Java itself is not installed for you
