# Mount & Blade II: Bannerlord

Default profile of the Mount & Blade II dedicated server (Steam app 1863440). Windows hosts only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Make a [server token](https://moddocs.bannerlord.com/multiplayer/hosting_server/) in the game and enter it for the server. It needs your own copy of Bannerlord, is tied to your account and expires after 3 months

## Defaults

- Gameweaver writes `Modules/Native/gameweaver.txt`: server name, game mode, player limit, join password, admin password and `start_game_and_mission`
- Game mode `TeamDeathmatch`. No map is set; ZAP-Hosting says the server then uses the first map of the mode
- A join password and an admin password are generated. Choose **Show** next to them on the **Config** tab to read them. Clear the join password for a public server
- The game port uses UDP for players and TCP for the web panel and map downloads. The panel is protected by the admin password
- Logs are in the folder `logs` of the server

## Sources

- Token, ports, launch arguments, config files and web panel: [Hosting a Custom Server](https://moddocs.bannerlord.com/multiplayer/hosting_server/) by TaleWorlds
- Program and working folder: [app info of 1863440](https://api.steamcmd.net/v1/info/1863440)
- Module list and the line that marks a started server: [Pelican egg](https://github.com/pelican-eggs/eggs/blob/master/game_eggs/steamcmd_servers/mount_blade_II_bannerlord/egg-mount--blade-i-i--bannerlord.json), module list also in the [GameCP guide](https://gamecp.com/games/mount-blade-bannerlord/hosting-guide)
- `GamePassword` and `MaxNumberOfPlayers`: [ZAP-Hosting guide](https://zap-hosting.com/en/help/articles/mount-blade-ii-bannerlord-server-configuration) and [its config generator](https://zap-hosting.com/en/tools/bannerlord/config-generator), which also lists the game modes
- [store page](https://store.steampowered.com/app/261550/)

## Known limits

- How to stop the server is not documented. Gameweaver sends Ctrl+Break
- The token is an argument, so accounts on the host that may list processes can read it
- TaleWorlds does not name the module list `_MODULES_*Native*Multiplayer*_MODULES_`; it comes from community sources
- With the join password cleared, the file holds an empty `GamePassword` line. How the server reads it is not known
- The file is written again on every change. Add maps and rules to it in the profile, before `start_game_and_mission`
- There is no Linux profile. TaleWorlds says Linux files exist, but Steam's app info lists them for a branch that is not there, and no source for running them was opened
- That Steam installs the server without an account is inferred from the Pelican egg
- Gameweaver does not ask the server for its status
