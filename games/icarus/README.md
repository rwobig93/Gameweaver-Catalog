# ICARUS

Default profile of the ICARUS dedicated server (Steam app 2089300, no account needed). Windows hosts only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Settings, saves and logs are in the folder `userdata` of the server
- Two UDP ports: game and query
- Join password, admin password and player limit (1 to 8) go into `ServerSettings.ini`
- The join password and the admin password are generated unless you set them. Choose **Show** next to them on the **Config** tab to read them
- Players create or load a prospect from the game. The server resumes the last one by default

## Sources

- Arguments, settings and folders: [Server Config & Launch Parameters](https://github.com/RocketWerkz/IcarusDedicatedServer/wiki/Server-Config-&-Launch-Parameters) by RocketWerkz
- Ports and program: [Server Setup](https://github.com/RocketWerkz/IcarusDedicatedServer/wiki/Server-Setup)
- Section name of the settings file: [ServerSettings.ini](https://github.com/RocketWerkz/IcarusDedicatedServer/blob/main/ServerSettings.ini)
- Program: [app info of 2089300](https://api.steamcmd.net/v1/info/2089300)
- [store page](https://store.steampowered.com/app/1149460/)

## Known limits

- The server starts only with an admin password. Without one every player could take admin rights with `/AdminLogin`, and admins can delete prospects
- The server starts only with a join password, because it is shown in the server list and no setting to hide it is documented. Without a password any stranger could join
- A server name with spaces may arrive cut short. This is inferred from how Unreal games read arguments
- RocketWerkz limits the server name to 64 characters. Gameweaver refuses a longer one
- It is inferred that a server folder with spaces in its path breaks `-UserDir`, and the saves then lie outside the server folder
- RocketWerkz documents `Saved` below the `-UserDir` folder. That the prospects are below `userdata/Saved/PlayerData` follows from it; check that your first backup holds them
- How to stop the server safely is not documented. Gameweaver sends Ctrl+Break, and nobody has checked that the prospect is saved then
- Gameweaver does not ask the server for its status
