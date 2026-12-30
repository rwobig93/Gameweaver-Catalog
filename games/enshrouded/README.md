# Enshrouded

Default profile of the Enshrouded dedicated server (Steam app 2278520, no account needed). Windows hosts only, because Keen Games has no Linux server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Name, port and player limit go into `enshrouded_server.json`; worlds are in `savegame`, logs in `logs`
- One UDP port, which the settings file calls the query port
- One player group, **Friend**, with the join password. It can use containers and build, but not kick or ban
- A second group, **Admin**, which can also kick and ban, while an admin password is set. Without one the group is not there
- The join password is generated unless you set one. Choose **Show** next to it on the **Config** tab to read it
- The player limit is 16 unless you set one: the developer default, and the most the server takes
- The host needs 6 GB of free memory, the most Keen Games says the server should use. It recommends 16 GB

## Sources

- Settings file: [Dedicated Server Configuration](https://enshrouded.zendesk.com/hc/en-us/articles/16055441447709) and [Server Roles Configuration](https://enshrouded.zendesk.com/hc/en-us/articles/19191581489309) by Keen Games
- Ports, log line and memory: [Dedicated Server FAQ](https://enshrouded.zendesk.com/hc/en-us/articles/16056312924957)
- Recommended 16 GB: [Recommended Server Specifications](https://enshrouded.zendesk.com/hc/en-us/articles/16055628734109)
- Program and Windows only: [Installation](https://enshrouded.zendesk.com/hc/en-us/articles/16051370691485), [app info of 2278520](https://api.steamcmd.net/v1/info/2278520)
- Save folder: [Save Game Management](https://enshrouded.zendesk.com/hc/en-us/articles/17764283835677)
- [store page](https://store.steampowered.com/app/1203620/)

## Known limits

- The server starts only with a join password. Every player can see the server in the server list, and without a password everybody could join and build
- It is inferred that the server fills in the settings this profile does not write before the first start
- The player groups in the file are replaced by the values of this profile each time the settings are applied, including the random passwords the server makes
- How to stop the server is not documented. Gameweaver sends Ctrl+Break, and nobody has checked that the world is saved then. The server saves every 5 minutes
- Gameweaver does not ask the server for its status
- The join password cannot be read from the start arguments, but it is stored as text in the settings file and in backups
