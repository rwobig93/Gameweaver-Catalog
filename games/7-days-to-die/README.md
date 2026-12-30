# 7 Days to Die

Default profile of the 7 Days to Die dedicated server (Steam app 294420, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Not in the server list (`ServerVisibility` 0), 8 players, world Navezgane, save game `My Game`
- Telnet and the web dashboard are off
- Worlds and saves stay in the server folder: `.local/share/7DaysToDie` on Linux, `profile/AppData/Roaming/7DaysToDie` on Windows
- TCP and UDP on the game port, UDP on the two ports after it
- Admins are listed in `serveradmin.xml` in the same folder

## Sources

- App ids, systems and names: [app info of 294420](https://api.steamcmd.net/v1/info/294420), [store page](https://store.steampowered.com/app/251570/)
- Names and meaning of the settings: a copy of the `serverconfig.xml` of the game in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/sdtd/serverconfig.xml)
- Arguments and Linux program: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/sdtdserver/_default.cfg)
- Ports, save folders, defaults and start log line: [wiki.7d2d.net](https://wiki.7d2d.net/hosting/dedicated-server/), a guide of a hosting company
- Windows program name: [WindowsGSM](https://github.com/WindowsGSM/WindowsGSM/blob/master/WindowsGSM/GameServer/SDTD.cs)
- `-logfile -`: [Unity player arguments](https://docs.unity3d.com/Manual/PlayerCommandLineArguments.html)

## Known limits

- No document of The Fun Pimps was found, so every value here comes from other sources
- How to stop the server safely rests on one hosting guide: it says `shutdown`, Ctrl+C and `systemctl stop` save the world. Gameweaver sends `SIGTERM` on Linux, as `systemctl stop` does. On Windows it sends Ctrl+Break, which no source covers, so save with `saveworld` before a stop there
- Steam itself starts `startdedicated.bat`, which this profile does not use
- That the server follows the server folder as its user profile on Windows is inferred. Check after the first start that the saves are in the folder named above
- The guide and other sources differ on whether the server also needs UDP on the third port after the game port. This profile does not open it
- The server is not asked for its status. It counts as started when the game port is open or the log says `StartGame done`
- Steam updates put `serverconfig.xml` back. Gameweaver writes its settings again, but your other changes to that file may be lost
- The gameplay rules (`SandboxCode`) are not set
