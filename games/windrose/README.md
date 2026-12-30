# Windrose

Default profile of the Windrose dedicated server (Steam app 4129620, no account needed). Windows hosts only. The developer asks for at least 8 GB of memory and 35 GB of disk space, more for more players

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Players join with the invite code that the console shows. It is also in `R5/ServerDescription.json`
- The server creates its settings and a world on the first start. To change the server name, password or player limit, stop the server, edit `R5/ServerDescription.json` and start it again
- No ports to open: the server uses NAT punch-through unless you turn on direct connection
- Backups hold `R5/Saved/SaveProfiles` and `R5/ServerDescription.json`

## Sources

- Program, settings, saves, ports and requirements: [Dedicated server guide](https://playwindrose.com/dedicated-server-guide/) by the developer
- Program and `-log`: [app info of 4129620](https://api.steamcmd.net/v1/info/4129620), [store page](https://store.steampowered.com/app/3041230/)

## Known limits

- The server name, password and player limit cannot be set in a form: the server creates the file itself, and a partial file written before that is not documented to work
- Set `IsPasswordProtected` to `true` when you set a password, and to `false` when you remove it
- Direct connection (`UseDirectConnection`) needs a port for TCP and UDP, 7777 by default. Gameweaver does not reserve it
- How to stop the server safely is not documented; the developer says to close its window. Gameweaver sends Ctrl+Break, and nobody has checked that the world is saved then
- After a change of world settings the developer says to run `R5WorldDescriptionUpdater.exe`, which Gameweaver does not do
- Gameweaver does not ask the server for its status and counts it as started once it runs
