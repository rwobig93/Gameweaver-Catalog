# tModLoader

Default profile of the tModLoader server (Terraria with mods), from the GitHub releases of the tModLoader team

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Needs the .NET 8 runtime on the host
- Worlds and mods are in the folder `saves` of the server. A small world called `World` is created if it does not exist
- 16 players, no join password unless you set one, UPnP off, Steam support off
- One TCP port
- New versions are downloaded from GitHub and compared with the SHA-256 GitHub publishes

## Mods

Upload your `.tmod` files and `enabled.json` to `saves/Mods`

## Sources

- Releases and hashes: [latest release](https://api.github.com/repos/tModLoader/tModLoader/releases/latest)
- World and mod folders: the [management script](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/DedicatedServerUtils/manage-tModLoaderServer.sh) keeps `Worlds` and `Mods` below `-tmlsavedirectory`
- How it starts: [ScriptCaller.sh](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/LaunchUtils/ScriptCaller.sh), [management script](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/DedicatedServerUtils/manage-tModLoaderServer.sh)
- .NET version: [tMLMod.targets](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/tMLMod.targets)
- Arguments and settings: [command line](https://github.com/tModLoader/tModLoader/wiki/Command-Line), [starting a modded server](https://github.com/tModLoader/tModLoader/wiki/Starting-a-modded-server), [serverconfig.txt](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/serverconfig.txt)
- Port: [docker-compose.yml](https://github.com/tModLoader/tModLoader/blob/stable/patches/tModLoader/Terraria/release_extras/DedicatedServerUtils/docker-compose.yml)
- `exit` saves and stops: [command list](https://wabbanode.com/help/terraria/all-tmodloader-server-commands) of a hosting company, and [Server](https://terraria.wiki.gg/wiki/Server) for Terraria

## Known limits

- The stop command is not confirmed by a document of the tModLoader team
- The start scripts of tModLoader install their own .NET. This profile starts `tModLoader.dll` with the .NET of the host
- To use a world you already have, upload it to `saves/Worlds` and set its file name as the world name
- Steam Workshop mods are not downloaded, and Gameweaver does not manage mods for this game
- Gameweaver may also list tModLoader from Steam. This profile is the download from GitHub
