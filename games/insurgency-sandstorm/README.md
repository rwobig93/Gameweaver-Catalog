# Insurgency: Sandstorm

Default profile of the Insurgency: Sandstorm dedicated server (Steam app 581330, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Map `Oilfield`, scenario `Scenario_Refinery_Push_Security`, 28 players. Change the map and scenario together with the values **Map** and **Scenario**
- A join password is made for you
- Not in the server list until you enter a [game server login token](https://steamcommunity.com/dev/managegameservers) (app id 581320)
- Game port and query port, both UDP (the usual ports are 27102 and 27131)
- RCON is off
- Backups hold `Game.ini`, `Engine.ini` and the lists in `Insurgency/Config/Server` (admins, map cycle, mods)

## Sources

- Windows program and app id: [app info of 581330](https://api.steamcmd.net/v1/info/581330)
- Linux program, arguments, map, ports, players, login token and `SIGINT` (Ctrl+C): [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/inssserver/_default.cfg)
- Program names, arguments, `?password=`, config folders and ports: [GameTeam guide](https://gameteam.io/blog/insurgency-sandstorm-dedicated-server-guide/)
- Login token and listing: [SurvivalConfigs](https://survivalconfigs.com/insurgency-sandstorm)
- [store page](https://store.steampowered.com/app/581320/)

## Known limits

- The server admin guide of New World Interactive refused automated access, so no value is confirmed by the developer
- `SIGINT` comes from LinuxGSM. On Windows Gameweaver sends Ctrl+Break, which nobody has checked
- A server name with spaces may be cut off on the command line. This is unknown
- Do not use `?` or spaces in a password you choose, because it is part of the map address
- The password and the login token are arguments, so accounts on the host that may list processes can read them
- Mods from mod.io are not set up
- The profile does not pass `-AdminList` or `-MapCycle`, so lists you write in `Insurgency/Config/Server` are kept but not used. An admin can add the arguments
- The 28 players are the LinuxGSM default, not a value of the developer
- Whether the status query answers is inferred
