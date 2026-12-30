# Vintage Story

Default profile of the [Vintage Story](https://www.vintagestory.at/) dedicated server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Install the .NET 10 runtime on the host
2. Download the server archive for the host from your Vintage Story account page or the CDN, add it on the Games page as a file version and make it current

## Let players in

The server uses its whitelist by default. In the console, type `/whitelist add <name>` for each player, and `/op <name>` for yourself

## Defaults

- 16 players, port 42420 over TCP and UDP
- Not listed publicly, sign-in of players checked
- World and settings are in the folder `data` of the server
- Stopped with the console command `/stop`
- `data` is in the backups, without logs and cache

## Sources

- Setup, .NET, ports, whitelist and `/stop`: [dedicated server guide](https://wiki.vintagestory.at/Guide:Dedicated_Server)
- `--dataPath`, `--port`, `--maxclients`: [server startup parameters](https://wiki.vintagestory.at/index.php/Server_startup_parameters)
- Settings and defaults: [server config](https://wiki.vintagestory.at/Server_Config)
- Versions: [latest stable](https://api.vintagestory.at/lateststable.txt) and [file list](https://api.vintagestory.at/stable.json)

## Known limits

- Vintage Story publishes only MD5 hashes, which Gameweaver does not accept, so a new version is only announced
- Server name and password have no form, because what the server does with a partial settings file is not stated. Use `data/serverconfig.json` or the commands `/serverconfig password <text>`
- The Windows zip of 1.22.8 holds `VintagestoryServer.exe` and `VintagestoryServer.dll` at the top (file list). That the Linux archive does too is inferred
- The guide names 1 GB of memory plus 300 MB per player as a rough estimate
