# Sons Of The Forest

Default profile of the Sons Of The Forest dedicated server (Steam app 2465200, no account needed). Windows hosts only.

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- Settings, saves and logs are in the folder `userdata` of the server
- Three UDP ports: game, query and blob sync
- The player limit is 8 unless you set one: the developer default, and the most the server takes
- Listed publicly, as in the developer default. Without a join password anyone can join

## Sources

- Program, arguments, ports, settings and folders: [Dedicated Server Configuration Guide](https://steamcommunity.com/sharedfiles/filedetails/?id=2992700419) on Steam
- Windows only: [app info of 2465200](https://api.steamcmd.net/v1/info/2465200)
- [store page](https://store.steampowered.com/app/1326470/)

## Known limits

- Before it starts, the server tests that its ports are reachable from the internet and stops if not. Forward all three ports, or set `SkipNetworkAccessibilityTest` or `LanOnly` in `dedicatedserver.cfg`
- The guide says the first start creates missing files and reports them as a failed test, so start the server a second time if the first one stops
- The only documented way to keep the server out of the list is `LanOnly`, which also limits who can join, so it is not set
- To give yourself admin rights, add your Steam ID to `userdata/ownerswhitelist.txt`. Gameweaver passes on no admin password
- How to stop the server safely is not documented. Gameweaver sends Ctrl+Break, and nobody has checked that the game is saved then. The server saves every 10 minutes by default
- Gameweaver does not ask the server for its status
- The guide was found by name, not through a page of Endnight that links it
- Passwords can have up to 40 characters
- A `MaxPlayers` you wrote into `dedicatedserver.cfg` by hand is replaced by 8. Set the player limit of the server instead
- Steam starts the server with `StartSOTFDedicated.bat`. This profile starts `SonsOfTheForestDS.exe`, which the guide uses in its command line examples, so anything else the batch file does is left out
