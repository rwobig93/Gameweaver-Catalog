# Voyagers of Nera

Default profile of the Voyagers of Nera dedicated server (Steam app 3937860, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- 10 players, the default of the developer
- A join password is made for you, because the server is listed publicly and no setting hides it
- Server name, password and players are written into `CustomHostServerUserSettings.ini`. Gameplay settings are in `CustomGameUserSettings.ini`, which you edit yourself; set `DifficultyPreset=Custom` there before changing single values
- Two UDP ports: the game port and the one after it (7777 and 7778 by default)
- Saves and settings are in `BoatGame/Saved/PersistedData`, which is backed up
- Option you can turn on per server: **Write log files**

## Sources

- Programs, arguments, ports, config files, keys, limits, save folder and listing: [How to Host Dedicated Servers](https://treehousegames.notion.site/How-to-Host-Dedicated-Servers-1debc50b8edb803b9d5bd4dbfdb32c2c) by Treehouse Games
- App id, program and Windows only: [app info of 3937860](https://api.steamcmd.net/v1/info/3937860)
- [Store page](https://store.steampowered.com/app/2686630/)

## Known limits

- The developer does not say how to stop the server. It gets the default signal, which on Windows is Ctrl+Break, and may lose progress since the last automatic save (every 5 minutes by default)
- The developer recommends starting the server once before editing its settings. This profile writes the name, password and players before the first start, and no source says whether the game keeps them then. Check after the first start
- The developer says names and passwords may only have letters and digits, and names at most 30 characters. Gameweaver refuses other text when you set it, spaces included
- Some players needed the ports over TCP as well. The profile opens them over UDP only
- The server uses Epic Online Services and needs their root certificates on the host; see the developer's guide if it fails to start
- Steam has no status query for this server; it counts as started once the game port is bound
- If clients should connect to another address, the developer names the environment variable `EOS_OVERRIDE_HOST_IP`, which the profile does not set
