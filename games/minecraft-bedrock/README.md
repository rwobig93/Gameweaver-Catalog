# Minecraft Bedrock Edition

Default profile of the Bedrock Dedicated Server from Mojang

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Install a version

No hash is published, so Gameweaver only tells you about a new version. Download the zip for your system from [minecraft.net](https://www.minecraft.net/en-us/download/server/bedrock) and upload it

## Defaults

- Installs only after you accept the [Minecraft EULA](https://www.minecraft.net/en-us/eula) in Gameweaver. The answer is noted in `license-acceptance.txt`, which the server does not read
- Windows 10 (1703) or later, or Ubuntu 18 or later, the only Linux Mojang supports
- 10 players, world `Bedrock level`, sign-in required, allow list off, LAN discovery off
- UDP on the game port (19132) for IPv4 and the next port for IPv6
- Worlds, `server.properties`, `allowlist.json` and `permissions.json` are in the backups and survive updates once changed

## Sources

- Systems, start, ports and folders: [getting started](https://learn.microsoft.com/en-us/minecraft/creator/documents/bedrockserver/getting-started)
- Settings and defaults: [server.properties](https://learn.microsoft.com/en-us/minecraft/creator/documents/bedrockserver/server-properties)
- `permissions.json` and `stop`: [copy of Mojang's how-to](https://diamondda.github.io/eartholbe/bedrock_server_how_to)
- Program at the top of the zip: the file lists of both 1.26.71.1 zips from minecraft.net
- Versions: [download links](https://net-secondary.web.minecraft-services.net/api/v1.0/download/links)

## Known limits

- A backup of a running server may hold a broken world, because this profile does not use `save hold`. Stop the server first
- That the ports are UDP is not stated by the pages of Mojang
- Behavior and resource packs you add are not in the backups
- With LAN discovery on, the server also binds 19132 and 19133
