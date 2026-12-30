# V Rising

Default profile of the V Rising dedicated server (Steam app 1829350, no account needed). Windows hosts only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Settings and saves are in the folder `userdata` of the server, the log in `logs`
- Not listed: both the Steam list and the EOS list are off. Players connect with the address. Set the items **List on Steam** or **List on the in-game server list (EOS)** to `true` to be listed
- No password unless you set one. RCON stays off
- The save is called `world1`; change it with **World name** under **Game options**
- The player limit is left to the server unless you set one
- Two UDP ports: game and query

## Sources

- Arguments, settings, ports, save and settings folders: [Instructions for 1.1.x](https://github.com/StunlockStudios/vrising-dedicated-server-instructions/blob/master/1.1.x-pc/INSTRUCTIONS.md) by Stunlock Studios
- Program, save name and log file: [example start script](https://github.com/StunlockStudios/vrising-dedicated-server-instructions/blob/master/1.1.x-pc/examples/start_server_example_01.bat)
- App ids and Windows only: [app info of 1829350](https://api.steamcmd.net/v1/info/1829350), [store page](https://store.steampowered.com/app/1604030/)

## Known limits

- How to stop the server safely is not documented; the example script says Ctrl+C. Gameweaver sends Ctrl+Break, and nobody has checked that the game is saved then
- Gameweaver writes `ServerHostSettings.json` before the first start with only the items above. Stunlock says the file may hold only the values that differ from the defaults
- Game rules are in `userdata/Settings/ServerGameSettings.json`; edit it in the file manager
- Admins are added with their Steam ID in `userdata/Settings/adminlist.txt`
- Gameweaver does not ask the server for its status, because an unlisted server may not answer
