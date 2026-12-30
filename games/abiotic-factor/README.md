# Abiotic Factor

Default profile of the Abiotic Factor dedicated server (Steam app 2857200, no account needed). Windows hosts only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server is listed publicly, so Gameweaver generates a join password unless you set one
- No admin password unless you set one. Without it nobody becomes admin by password
- The world is called `Cascade`; change it with the value **World name** of a profile
- The player limit is 6 unless you set one, as in the developer example. The server takes up to 24
- Two UDP ports: game and query
- Backups hold `AbioticFactor/Saved/SaveGames/Server` with the worlds and `Admin.ini`

## Sources

- Install, program, arguments and `Admin.ini`: [Quickstart](https://github.com/DFJacob/AbioticFactorDedicatedServer/wiki/Guide-%E2%80%90-Quickstart) on the server wiki
- Arguments, player range and default world: [Launch parameters](https://github.com/DFJacob/AbioticFactorDedicatedServer/wiki/Technical-%E2%80%90-Launch-Parameters)
- World folder: [Migrating saves](https://github.com/DFJacob/AbioticFactorDedicatedServer/wiki/Guide-%E2%80%90-Migrating-Saves)
- App ids and Windows only: [app info of 2857200](https://api.steamcmd.net/v1/info/2857200), [store page](https://store.steampowered.com/app/427410/)

## Known limits

- A server name or a server folder path with spaces may arrive cut short. This is inferred from how Unreal games read arguments
- The passwords are arguments, so accounts on the host that may list processes can read them
- How to stop the server safely is not documented. Gameweaver sends Ctrl+Break, and nobody has checked that the world is saved then
- The wiki names no protocol for the ports; UDP is inferred. Gameweaver does not ask the server for its status
- Steam starts `AbioticFactorServer.exe`; this profile starts the program the wiki names
- World settings are in `SandboxSettings.ini` in the folder of each world; edit it in the file manager
- The wiki gives no setting to hide the server from the list, except `-LANOnly`, which this profile does not set
