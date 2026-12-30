# Soulmask (Windows)

Default profile of the Soulmask dedicated server for Windows (Steam app 3017310, no account needed). Linux has its own server app and its own entry, **Soulmask (Linux)**

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map Cloud Mist Forest (`Level01_Main`)
- A join password and an admin password are made for you. The server shows up in the server browser and no source names a way to hide it
- Game port and query port, both UDP (the game's defaults are 8777 and 27015)
- The player limit is left to the game unless you set one
- RCON is not set up
- Stopped with Ctrl+C (`SIGINT`) on Linux, which guides describe as save and quit
- Backups hold `WS/Saved/Worlds/Dedicated` and `WS/Saved/GameplaySettings/GameXishu.json`

## Sources

- Program: [app info of 3017310](https://api.steamcmd.net/v1/info/3017310)
- Arguments and ports: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/smserver/_default.cfg), [Survival Servers guide](https://www.survivalservers.com/wiki/index.php?title=Soulmask_Server_Setup_Guide), [low.ms](https://low.ms/knowledgebase/soulmask-server-configuration)
- World folder: [Survival Servers guide](https://www.survivalservers.com/wiki/index.php?title=Soulmask_Server_Setup_Guide)
- Settings file: [low.ms](https://low.ms/knowledgebase/soulmask-server-configuration)
- Ctrl+C saves and quits, and the telnet console listens on the host only: [Sara Serenity guide](https://saraserenity.net/soulmask/dedicated_server_guide.php), compared with the [Survival Servers guide](https://www.survivalservers.com/wiki/index.php?title=Soulmask_Server_Setup_Guide) and [Chieftain's Field Guide](https://www.gazlabs.co.uk/Soulmask/server-settings.html); used from outside: [Docker project](https://github.com/indifferentbroccoli/soulmask-server-docker)
- [store page](https://store.steampowered.com/app/2646460/)

## Known limits

- No document of CampFire Studio about the dedicated server was found, so every setting comes from hosting guides and LinuxGSM
- **The stop is not confirmed on Windows.** Gameweaver sends Ctrl+Break, not Ctrl+C, and nobody has checked that the server saves then. Guides also name a telnet console (`saveworld 1`, then `quit 1`) that Gameweaver cannot use. The game saves at intervals (the guides name 300 or 600 seconds), so progress since the last save can be lost
- The profile starts `WSServer.exe`, the program Steam names. Guides start `WS\Binaries\Win64\WSServer-Win64-Shipping.exe`; whether a stop through `WSServer.exe` reaches the server is unchecked
- The server has a telnet console on TCP 18888 that asks for no password. Guides say it listens on `127.0.0.1` only, so it cannot be reached from another computer, but **every account on the host can control the server with it**. Gameweaver opens no firewall port for it; **never forward or open 18888**. One Docker project shows it used from outside, so check what your server listens on
- The profile leaves the telnet port at the game's default, so a second Soulmask server on the same host would want the same port
- One guide says the server reads `GameXishu.json` only when the map on the command line ends in `?ND=5`, which this profile does not add
- The default player limit differs between sources (20, 50, 60), so none is set
- Passwords are arguments, so accounts on the host that may list processes can read them
- Whether `GameXishu.json` is the only settings file worth keeping is unknown
