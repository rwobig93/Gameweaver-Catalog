# Minecraft Velocity

Default profile of the [Velocity](https://papermc.io/software/velocity) proxy, version 4.4.1. Players join the proxy, and the proxy sends them to your Minecraft servers

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Set up at least one Minecraft server behind the proxy
2. Name it in `velocity.toml`, or turn on the option **Use the Minecraft server set below** and set its address and port
3. On each Minecraft server, set `online-mode=false` in `server.properties`, and close its port for everybody but the proxy. A server that players can reach directly lets them join under any name
4. Recommended: set `player-info-forwarding-mode` in `velocity.toml` and give each Minecraft server the text of `forwarding.secret`, as [player information forwarding](https://docs.papermc.io/velocity/player-information-forwarding/) says

## Defaults

- Needs Java 25 or newer on the host
- One TCP port (25565), given with `--port`, so the port in `velocity.toml` is not used
- Everything else keeps the default of Velocity: players sign in with Mojang (`online-mode`), no player forwarding
- Stopped with the console command `end`
- Downloads are compared with the SHA-256 PaperMC publishes
- `velocity.toml`, `forwarding.secret` and `plugins` are in the backups

## Sources

- Java and `end`: [getting started](https://docs.papermc.io/velocity/getting-started/)
- Settings: [configuration](https://docs.papermc.io/velocity/configuration/) and the [default velocity.toml](https://github.com/PaperMC/Velocity/blob/dev/4.0.0/proxy/src/main/resources/default-velocity.toml)
- `--port`, `--add-server`, `--ignore-config-servers`: [ProxyOptions.java](https://github.com/PaperMC/Velocity/blob/dev/4.0.0/proxy/src/main/java/com/velocitypowered/proxy/ProxyOptions.java)
- Builds and hashes: [builds of 4.4.1](https://fill.papermc.io/v3/projects/velocity/versions/4.4.1/builds)

## Known limits

- Message of the day, shown player count and all other settings are in `velocity.toml`, a TOML file that has no form in Gameweaver. Use the file editor
- The default `velocity.toml` names servers on ports 30066 to 30068. Without a server there, players cannot go anywhere
- With the default forwarding mode the Minecraft servers must run without Mojang sign-in. Close their ports so that only the proxy reaches them
- A newer Velocity version arrives with an update of this profile
- Java itself is not installed for you
