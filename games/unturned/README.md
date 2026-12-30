# Unturned

Default profile of the Unturned dedicated server (Steam app 1110390, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- A LAN server with the ID `Gameweaver`. It is not in the internet server list. Players on your network join by address, others with the Server Code shown in the console. **Server type** under **Game options** makes it `InternetServer`
- Gameweaver writes `Servers/Gameweaver/Server/Commands.dat`: server name, port, join password, player limit (8 unless you set one), map (`PEI`) and difficulty (`Normal`). Map and difficulty are under **Game options**. Change nothing in the file, because it is replaced
- No join password unless you set one
- An internet server needs a [Game Server Login Token](https://steamcommunity.com/dev/managegameservers) for app 304930: set **Server type** to `InternetServer` and enter the token for the server. Gameweaver writes it as the `GSLT` line of `Commands.dat`, and leaves the line out while no token is set
- The folder `Servers/Gameweaver` with the saves and settings is backed up. Gameweaver sends `Save` before a backup
- The server uses two UDP ports: the port you set, which also answers status queries, and the one after it
- Gameweaver sends `Shutdown` to stop the server. The developer says it saves and closes the server

## Sources

- How to start and stop, `Commands.dat`, LAN and internet servers, saves and autosave: [Setting up a server](https://docs.smartlydressedgames.com/en/stable/servers/server-hosting.html) and [Using SteamCMD](https://docs.smartlydressedgames.com/en/stable/servers/steamcmd.html) by Smartly Dressed Games
- Ports: [Port forwarding](https://docs.smartlydressedgames.com/en/stable/servers/port-forwarding.html)
- Server Codes and login tokens: [Server Codes](https://docs.smartlydressedgames.com/en/stable/servers/server-codes.html), [Game Server Login Tokens](https://docs.smartlydressedgames.com/en/stable/servers/game-server-login-tokens.html)
- Command defaults and limits: [Commands](https://unturned.wiki.gg/wiki/Commands) in the Unturned wiki
- Start scripts, app ids and systems: [app info of 1110390](https://api.steamcmd.net/v1/info/1110390), [store page](https://store.steampowered.com/app/304930/)

## Known limits

- The server has no autosave. If it is stopped in any other way than `Shutdown`, or does not receive that command, progress since the last `Save` is lost
- Whether the server reads commands from Gameweaver is not known, above all on Windows
- What the start scripts `ServerHelper.bat` and `ServerHelper.sh` do inside is not documented. If the script ends while the server still runs, Gameweaver loses track of it
- The server name needs 5 to 50 characters. Gameweaver refuses a longer one, not a shorter one
- A player limit already set for a server now goes into `Commands.dat`, where the earlier version of this profile wrote 8
- The wiki says `/` separates the parameters of a command, so Gameweaver refuses it in the server name and password
- The line for the join password stays in the file when no password is set. How the game reads it is not known
- That a LAN server answers the status query is inferred. Without an answer Gameweaver shows the server as unresponsive although it runs
- Backups hold the whole server folder, so also the join password and the login token in `Commands.dat`
