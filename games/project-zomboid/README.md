# Project Zomboid

Default profile of the Project Zomboid dedicated server (Steam app 380870, no account needed). Linux hosts only

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server is called `servertest` (`-servername`); its data is in the folder `Zomboid` of the server
- Two UDP ports: the game port and the one after it
- Not listed in the public server browser, and UPnP is off
- The admin account is `admin`. Its password is generated unless you set one. Choose **Show** next to it on the **Config** tab to read it
- Backups hold the worlds, the player database and the server settings files

## Sources

- Programs: [app info of 380870](https://api.steamcmd.net/v1/info/380870)
- Arguments `-servername`, `-adminpassword`, stop with `quit` and file locations: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/pzserver/_default.cfg) and [stop command](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/command_stop.sh)
- Arguments `-cachedir` and `-adminusername`, `quit` and the log line: [Pelican egg](https://github.com/pelican-eggs/games-steamcmd/blob/main/project_zomboid/egg-project-zomboid.json), [Steam discussion on moving the data folder](https://steamcommunity.com/app/108600/discussions/0/3198117849813691780/)
- Setting names: [sample server.ini](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/pz/server.ini)
- First start asks for an admin password: [IONOS guide](https://www.ionos.com/digitalguide/server/know-how/project-zomboid-server-setup/)
- [store page](https://store.steampowered.com/app/108600/)

## Known limits

- The wiki of The Indie Stone could not be opened by the author of this profile, so no value comes from the developer. All arguments, paths, ports and setting names are from community sources
- Windows is left out: no source was opened that shows the Windows start file passing on `-cachedir`. Without it the world lies outside the server folder, where Gameweaver cannot back it up
- A forced stop or kill may lose progress or damage the world (inferred). Gameweaver types `quit` and waits 3 minutes before it ends the process
- The game starts only with an admin password, because without one it may wait in the console for a password and never finish starting. The game keeps the password of the first start in its player database, so a password you change later in Gameweaver may not count (inferred)
- Without a join password, anyone who knows the address can join
- The admin password is an argument, so accounts on the host that may list processes can read it
- It is inferred that the server adds the settings this profile does not write at its first start
- The memory of the server is set in its own start files, not by this profile
- Gameweaver does not ask the server for its status
- The sandbox settings are a Lua file, which cannot be edited in a form
