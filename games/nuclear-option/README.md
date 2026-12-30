# Nuclear Option

Default profile of the Nuclear Option dedicated server (Steam app 3930080, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server is listed publicly, and Gameweaver generates a join password unless you set one. It is not hidden by default because players join through the server list
- Player limit 16
- Missions: Escalation, Terminal Control and Cold Front in order
- Two UDP ports: game and query. Remote commands are off
- Logs are in `logs/server.log`
- Backups hold `DedicatedServerConfig.json` and `ban_list.txt`

## Sources

- Programs, arguments, ports and settings: [Dedicated server guide](https://github.com/Shockfront-Studios/Nuclear-Option-Server-Tools/blob/main/DedicatedServerGuide.md) by Shockfront Studios
- Missing list paths: [Changelog](https://github.com/Shockfront-Studios/Nuclear-Option-Server-Tools/blob/main/CHANGELOG.md)
- Remote commands: [Server commands](https://github.com/Shockfront-Studios/Nuclear-Option-Server-Tools/blob/main/ServerCommands/Readme.md)
- Linux start line: [Pelican egg](https://github.com/GetParanoid/NuclearOption-Pelican/blob/main/start.sh)
- No direct connect by address: [PingPlayers guide](https://pingplayers.com/knowledgebase/nuclear-option/how-to-join-your-nuclear-option-server)
- App ids and systems: [app info of 3930080](https://api.steamcmd.net/v1/info/3930080), [store page](https://store.steampowered.com/app/2168680/)

## Known limits

- Gameweaver writes the settings it manages on every start, the mission rotation included. Change them in a profile, not in the file
- The developer says the server creates the file on its first run. Gameweaver writes it first with only the settings it manages, so the file lacks the others, such as vote kick and the delays between missions. The developer only says that missing list paths count as empty; what the server does with the other missing settings is unknown. To be safe, add them from the default config in the guide
- How to stop the server safely is not documented. Gameweaver sends `SIGTERM` on Linux and Ctrl+Break on Windows
- Custom missions need `MissionDirectory` with a full path, which you add in the file
- The developer guide names the query port 7778; Gameweaver assigns both ports
