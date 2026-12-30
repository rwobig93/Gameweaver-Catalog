# Killing Floor 2

Default profile of the Killing Floor 2 dedicated server (Steam app 232130, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- The server starts on `KF-BioticsLab`; change it with **Map** under **Game options**
- Server name, join password and admin password go into `PCServer-KFGame.ini` (Windows) or `LinuxServer-KFGame.ini` (Linux)
- The server is listed publicly, so Gameweaver generates a join password and an admin password unless you set them
- Web admin stays as the server has it, which is off
- Two UDP ports: game and query
- Backups hold `KFGame/Config`

## Sources

- Linux program, map, `-QueryPort`, ports and query: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/kf2server/_default.cfg)
- Sections and keys: [LinuxGSM sample config](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/kf2/LinuxServer-KFGame.ini), [Citadel Servers guide](https://client.citadelservers.com/knowledgebase/29/Killing-Floor-2-Basic-Server-Configuration.html)
- `-Port`: [XGamingServer](https://xgamingserver.com/docs/killing-floor-2/configure-your-server)
- Default ports, protocol and first start: [ITECHGuides](https://www.itechguides.com/how-to-host-a-killing-floor-2-server-in-2026/)
- Windows settings file: [PingPerfect guide](https://pingperfect.com/knowledgebase/537/Killing-Floor-2--Server-Configuration.html)
- Windows program, app ids and systems: [app info of 232130](https://api.steamcmd.net/v1/info/232130), [store page](https://store.steampowered.com/app/232090/)

## Known limits

- No document of Tripwire could be read (its wiki refused automated requests), so all settings come from community sources
- **Stop and start the server once right after the first start.** A guide says the first start creates the settings files anew and can overwrite what was there, so the join password may not apply until the second start. Then check the name and passwords
- The player limit cannot be set in a form: sources disagree on where it is read
- The server is shown in the server list; no setting to hide it is documented
- How to stop the server safely is not documented. LinuxGSM uses Ctrl+C; Gameweaver sends `SIGTERM` on Linux and Ctrl+Break on Windows
- Sources disagree on the query port (27015 or 7778). Gameweaver assigns it and passes it on
