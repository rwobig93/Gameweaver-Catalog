# Barotrauma

Default profile of the Barotrauma dedicated server (Steam app 1026340, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- 10 players, no join password unless you set one
- Not listed in the server browser. Set **List in the server browser** to `true` to list it
- UDP on the game port (27015) and the next port for Steam queries
- Campaign saves are in the user profile of the server and in the backups, as are `serversettings.xml`, permissions and bans
- To give yourself admin rights, add yourself to `Data/clientpermissions.xml`

## Sources

- Arguments, default ports, player limit and settings file: [`GameMain.cs` of the server](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaServer/ServerSource/GameMain.cs) and [`NetConfig.cs`](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaShared/SharedSource/Networking/NetConfig.cs) of FakeFish
- Save folder: [`SaveUtil.cs`](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaShared/SharedSource/Utils/SaveUtil.cs)
- Console input is ignored when redirected: [`Program.cs`](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaServer/ServerSource/Program.cs)
- Ban list: [`BanList.cs`](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaServer/ServerSource/Networking/BanList.cs)
- Settings file, permissions and which values win: [`ServerSettings.cs`](https://github.com/FakeFishGames/Barotrauma/blob/master/Barotrauma/BarotraumaServer/ServerSource/Networking/ServerSettings.cs)
- Programs: [app info of 1026340](https://api.steamcmd.net/v1/info/1026340)

## Known limits

- The server ignores console input from Gameweaver, so it is stopped with `SIGTERM`, on Windows with Ctrl+Break. Nobody has checked that it saves then, so end the round before you stop it
- The join password is an argument, so accounts on the host that may list processes can read it
- Arguments win over `serversettings.xml`. Other settings are changed in that file or in the game
- The source code is the current one of the public repository, which may differ from the released build
- The server is not asked for its status
