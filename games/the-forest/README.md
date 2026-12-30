# The Forest

Default profile of The Forest dedicated server (Steam app 556450), for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. After you create the server, open its configuration and set **Local IP address of the host** under **Game options** to the address of the host in your network. Then start or restart it. The guide says it must be set

The profile adds the game port to that address, as the sample file of the guide does

## Defaults

- 8 players, Normal difficulty, slot 1, autosave every 15 minutes
- `Continue` loads the save of the slot. `New` starts over at each start
- A join password and an admin password are made for you, because the server cannot be hidden from the public list
- TCP and UDP on the game port (27015), the query port one above it (27016) and the Steam port (8766)
- Settings are in `config/Server.cfg`, saves in `saves`
- A Steam game server token is optional

## Sources

- Arguments, `Server.cfg`, ports and token: [Dedicated Server Tutorial](https://steamcommunity.com/sharedfiles/filedetails/?id=907906289), a Steam community guide
- Program: [app info of 556450](https://api.steamcmd.net/v1/info/556450)
- Ports compared with a [setup guide](https://www.ionos.com/digitalguide/server/know-how/the-forest-dedicated-server) of a hosting company

## Known limits

- The guide does not say that Endnight Games wrote it, and it was written for version 1.07
- No source says how to stop the server. This profile sends Ctrl+Break, so changes since the last autosave may be lost
- Whether `Continue` works while there is no save is not confirmed. Choose `New` for the first start if it does not
- The public server list cannot be turned off by this profile
- `config/Server.cfg` belongs to Gameweaver. Lines you add to it are removed
- The server is not asked for its status
