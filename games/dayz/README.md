# DayZ

Default profile of the DayZ dedicated server (Steam app 223350)

**You need a Steam account that owns DayZ.** Steam does not give the server to an anonymous login

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Store the Steam account in Gameweaver and choose it for the server, then install. This is done through the API and is described under Steam games and Steam accounts in the Gameweaver guide

## Defaults

- Read the [DayZ Server EULA](https://store.steampowered.com/eula/223350_eula_0) before you install. Gameweaver links it but does not ask you to accept it for a server of a Steam game
- Chernarus, 60 players, no join password unless you set one, an admin password is made for you
- UDP on the game port (2302) and the second and third port after it. The third is the Steam query port
- BattlEye RCon is not set up
- World data is in `mpmissions`, logs and BattlEye files in `profiles`, both in the backups

## Sources

- App ids, systems, Windows program and EULA: [app info of 223350](https://api.steamcmd.net/v1/info/223350)
- Settings in `serverDZ.cfg`: a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/dayz/server.cfg)
- Linux program, arguments, ports and `SIGINT`: [setup guide](https://hanhosting.com/en/how-to-set-up-a-dayz-dedicated-server-on-a-vps-steamcmd) and [port guide](https://hanhosting.com/en/dayz-server-port-forwarding-and-dzsa-launcher-setup) of a hosting company, compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/dayzserver/_default.cfg)
- Map names and mission folders: [map guide](https://hanhosting.com/en/how-to-install-custom-maps-on-a-dayz-dedicated-server)
- Save folder `storage_1`: [wipe guide](https://hanhosting.com/en/how-to-wipe-a-dayz-dedicated-server-full-reset), [low.ms](https://low.ms/knowledgebase/dayz-save-location-how-to-upload)

## Known limits

- The pages of Bohemia Interactive refuse automated access, so no value is confirmed by them
- Steam lists only Windows for this app, but has Linux files. The Linux program name comes from other sources
- `serverDZ.cfg` belongs to Gameweaver. Lines you add to it are removed, and settings not listed use the game's default
- Community DayZ servers are listed in the server browser. This profile cannot hide yours
- The port after the game port (2303) is not reserved. Open UDP 2302 to 2305 in your firewall
- The guides recommend a timed shutdown through `messages.xml` as the safest stop. This profile sends `SIGINT`, and on Windows Ctrl+Break, which nobody has checked
- Whether the status query answers is inferred
- If `mpmissions` has no folder for the map you pick, copy it from [DayZ-Central-Economy](https://github.com/BohemiaInteractive/DayZ-Central-Economy) of Bohemia
- Mods are not managed
