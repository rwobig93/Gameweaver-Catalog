# Arma 3

Default profile of the Arma 3 dedicated server (Steam app 233780)

**Use a Steam account that owns Arma 3.** Steam may refuse an anonymous login

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Read the [Arma 3 Server EULA](https://store.steampowered.com/eula/233780_eula_0) before you install. Gameweaver links it but does not ask you to accept it for a server of a Steam game
- 32 players. A join password and an admin password are made for you, because this profile cannot hide the server from the public list
- BattlEye and signature check on
- UDP on the game port (2302) and the two ports after it. The second is the Steam query port
- `mpmissions`, the user profile of the server and `server.cfg` are in the backups

## Sources

- EULA: [app info of 233780](https://api.steamcmd.net/v1/info/233780)
- Linux program, `-port`, `-config` and account: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/arma3server/_default.cfg)
- Settings of `server.cfg`: a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/arma3/server.cfg), [configuration guide](https://xgamingserver.com/docs/arma-3/configure-your-server) of a hosting company
- Windows program: [setup guide](https://zap-hosting.com/guides/docs/server-windows-arma3) of a hosting company
- Ports: [port reference](https://xgamingserver.com/docs/arma-3/server-ports) of a hosting company, [another guide](https://www.ionos.com/digitalguide/server/know-how/create-arma-3-server/)

## Known limits

- The pages of Bohemia Interactive refuse automated access, so no value is confirmed by them
- Sources disagree on whether an anonymous login gets the server
- Open UDP 2302 to 2306 in your firewall. Ports 2305 and 2306 (BattlEye) are not reserved
- LinuxGSM creates the folder `.local/share/Arma 3 - Other Profiles` to avoid a crash on Linux. Create it if the server crashes at the start
- No mission is set. An admin picks one in the game, and missions and mods are added by hand
- `server.cfg` belongs to Gameweaver. Lines you add to it are removed
- No source of Bohemia says how to stop the server. This profile sends the default signal
- The public server list cannot be turned off by this profile
- The LinuxGSM sample also sets `battleyeLicense = 1`. This profile leaves it out because it reads like an acceptance of a license. Whether BattlEye needs it is not confirmed
