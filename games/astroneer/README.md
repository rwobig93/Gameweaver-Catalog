# ASTRONEER

Default profile of the ASTRONEER dedicated server (Steam app 728470), for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. After you create the server, open its configuration and set **Public IP address** under **Game options** to the public IPv4 address of your host. Then start or restart it. Players cannot find the server without it
2. To be the owner, stop the server after its first start and set `OwnerName=` to your Steam name and `OwnerGuid=0` in `Astro/Saved/Config/WindowsServer/AstroServerSettings.ini`

## Defaults

- UDP on the game port (8777), 8 players, a join password is made for you so that no stranger can become the owner
- The remote console gets a password that is made for you. Do not forward its TCP port
- Saves are in `Astro/Saved/SaveGames`

## Sources

- `Engine.ini`, port, public IP, owner and editing only while stopped: [Dedicated server details](https://blog.astroneer.space/p/astroneer-dedicated-server-details/) of System Era
- Program: [app info of 728470](https://api.steamcmd.net/v1/info/728470)
- Keys, section, save folder and console port: [server settings](https://xgamingserver.com/docs/astroneer/server-settings) of a hosting company, [settings overview](https://nodecraft.com/support/games/astroneer/general-settings-overview) of another one

## Known limits

- If nobody is set as owner, [a hosting company](https://xgamingserver.com/docs/astroneer/server-owner) says the first player who connects becomes the owner. Give the join password only to people you trust until you are the owner
- Whether the server keeps these settings when it completes its settings files on the first start is not confirmed
- The player limit key is `MaxPlayerCount` in two sources and `MaximumPlayerCount` in [a third](https://www.ionos.com/digitalguide/server/know-how/astroneer-dedicated-server/). This profile uses the first
- Guides mention that encryption settings of server and players must match. This profile changes none
- No source says how to stop the server. This profile sends Ctrl+Break, and nobody has checked that the game saves then
- The server is not asked for its status
