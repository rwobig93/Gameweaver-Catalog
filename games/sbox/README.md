# s&box

Default profile of the s&box dedicated server (Steam app 1892930, no account needed), for Linux hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server starts the game package `facepunch.sandbox` on the map `facepunch.flatgrass`; change them with **Game package** and **Map package** under **Game options**
- Optional [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 590830): enter it for the server and Gameweaver passes `+net_game_server_token`
- A game port and a query port
- Gameweaver puts a copy of `steamclient.so` of SteamCMD into `.steam/sdk64` below the server folder, where Facepunch says to link it

## Sources

- Programs, arguments, token and Linux steps: [Dedicated servers](https://sbox.game/dev/doc/networking/dedicated-servers) by Facepunch
- App ids and systems: [app info of 1892930](https://api.steamcmd.net/v1/info/1892930), [store page](https://store.steampowered.com/app/590830/)

## Known limits

- **No Windows:** Facepunch says to run registry commands for the account that runs the server, or to install the Steam client. Neither works for the game account of Gameweaver
- Facepunch documents no join password and no setting to hide the server, so anyone may join
- Where the server saves is not documented, so backups hold nothing of it
- How to stop the server safely is not documented. Gameweaver sends `SIGTERM` on Linux and Ctrl+Break on Windows
- Facepunch gives no default ports and no protocol; UDP is inferred. Gameweaver does not ask the server for its status and counts it as started once it runs
- The login token is an argument, so accounts on the host that may list processes can read it
- A package name may only have letters, digits, spaces, `_`, `-` and `.`
