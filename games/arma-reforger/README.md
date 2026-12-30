# Arma Reforger

Default profile of the Arma Reforger dedicated server (Steam app 1874900, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Read the [Arma Reforger Server EULA](https://store.steampowered.com/eula/1874900_eula_1) before you install. Gameweaver links it but does not ask you to accept it for a server of a Steam game
- Conflict on Everon, 64 players, no join password unless you set one, an admin password is made for you
- Not listed in the server browser. Change **List in the server browser** to `true` to list it
- UDP on the game port (2001) and on the query port (17777). RCON is off
- The server is limited to 60 frames per second. Its files are in the folder `profile`, which is in the backups

## Sources

- Program and EULA: [app info of 1874900](https://api.steamcmd.net/v1/info/1874900)
- Arguments and Linux program: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/armarserver/_default.cfg)
- Windows program, arguments and ports: [setup guide](https://www.ionos.com/digitalguide/server/know-how/arma-reforger-server/) of a hosting company
- Keys and defaults of `config.json`: [config reference](https://xgamingserver.com/docs/arma-reforger/server-config-reference) of a hosting company, a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/armar/server.json)

## Known limits

- The pages of Bohemia Interactive refuse automated access, so no value is confirmed by them
- No source says how to stop the server. This profile sends the default signal, on Windows Ctrl+Break, and nobody has checked that progress is saved then
- The public address is left out, which a source says is detected. Set `publicAddress` in `config.json` if players cannot join
- Gameweaver changes only its own keys of `config.json`. Add mods and further settings to the file
- The scenario is the value **Scenario** in the settings of the file
- A source says that the admin password cannot hold spaces
