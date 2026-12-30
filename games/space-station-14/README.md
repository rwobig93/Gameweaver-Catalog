# Space Station 14

Default profile of the [Space Station 14](https://spacestation14.com/) server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Install the .NET 10 runtime on the host, and on Windows the Visual C++ Redistributable
2. Download the server zip for the host from the [builds page](https://wizards.cdn.spacestation14.com/fork/wizards). On the Games page add it as a file version for that system and make it current

## Defaults

- 30 players, port 1212 over UDP (game) and TCP (status for the launcher)
- Not on the public hub. The option to list it accepts the [hub rules](https://docs.spacestation14.com/en/general-development/setup/server-hosting-tutorial.html)
- Players need an account
- Connections from the host itself do not get full rights (`console.loginlocal` off). Type `promotehost <name>` in the console to make a player an admin for the session
- `data` and `server_config.toml` are in the backups

## Sources

- Setup, ports, settings and hub: [server hosting tutorial](https://docs.spacestation14.com/en/general-development/setup/server-hosting-tutorial.html)
- `--cvar`: [CommandLineArgs.cs](https://github.com/space-wizards/RobustToolbox/blob/master/Robust.Server/CommandLineArgs.cs)
- Defaults: [CVars.cs](https://github.com/space-wizards/RobustToolbox/blob/master/Robust.Shared/CVars.cs), [CCVars.Game.cs](https://github.com/space-wizards/space-station-14/blob/master/Content.Shared/CCVar/CCVars.Game.cs)
- Content of the zip and program names: [ServerPackaging.cs](https://github.com/space-wizards/space-station-14/blob/master/Content.Packaging/ServerPackaging.cs), [run_server.bat](https://github.com/space-wizards/RobustToolbox/blob/master/Robust.Server/run_server.bat)
- Folders next to the program: [BaseServer.cs](https://github.com/space-wizards/RobustToolbox/blob/master/Robust.Server/BaseServer.cs)

## Known limits

- No version check: the list of builds does not say which is the newest. Players need a server of the current build, so update often
- Other settings are in `server_config.toml`, a TOML file that has no form in Gameweaver. Use the file editor
- That the programs are at the top of the zip is read from the packaging script, not from a downloaded zip
- No stop command is documented, so the server gets the default stop signal
