# open.mp

Default profile of the [open.mp](https://open.mp/) server for GTA San Andreas multiplayer

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

The server starts the gamemode `gungame` of the download. To run your own, put the compiled file (`.amx`) into the folder `gamemodes` and set its name

## Defaults

- 50 players, UDP and TCP on the game port (7777)
- Not listed publicly
- Remote console off, with a generated RCON admin password
- Stopped with the console command `exit`
- Downloads are compared with the SHA-256 GitHub publishes
- Gamemodes, filterscripts, `scriptfiles`, bans and `config.json` are in the backups

## Sources

- Files of the server: [installation](https://open.mp/docs/server/Installation)
- Settings and defaults: [config.json](https://open.mp/docs/server/config.json)
- `exit`: [core_impl.hpp](https://github.com/openmultiplayer/open.mp/blob/v1.6.7.3218/Server/Source/core_impl.hpp), [console_impl.hpp](https://github.com/openmultiplayer/open.mp/blob/v1.6.7.3218/Server/Components/Console/console_impl.hpp)
- Folder of the archives: [build workflow](https://github.com/openmultiplayer/open.mp/blob/v1.6.7.3218/.github/workflows/build.yml)
- Releases: [latest release](https://github.com/openmultiplayer/open.mp/releases/latest)

## Known limits

- The program is 32-bit. A Linux host needs the 32-bit libraries
- The Windows zip of v1.6.7.3218 holds `derby`, `gungame` and `simpletdm` (file list). That the Linux archive holds them too is inferred. The built-in default `test` is in neither list of the zip
- To list the server publicly, change the `announce` item in a profile
- The custom model download also uses the game port
