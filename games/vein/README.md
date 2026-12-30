# VEIN

Default profile of the VEIN dedicated server (Steam app 2131400, no account needed). Windows hosts only, although the server also exists for Linux

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Not listed in the server browser. Players use **Direct Connect** with the address and game port. Set the item **List in the server browser** to `True` to be listed
- No password unless you set one
- Player limit 16
- Two UDP ports: game and query
- Backups hold `Vein/Saved/SaveGames`, `Game.ini` and `Engine.ini`

## Sources

- Programs, ports, arguments and Linux steps: [Initial setup](https://ramjet.notion.site/279f9ec29f17809c9ebce81e96ec48e7) by Ramjet Studios
- Settings: [Config](https://ramjet.notion.site/Config-279f9ec29f178011a909f8ea9525936d) by Ramjet Studios
- Save folder: [post of a player on Steam](https://steamcommunity.com/app/1857950/discussions/0/594013679434954543), [ZAP-Hosting guide](https://zap-hosting.com/en/help/articles/vein-server-configuration-guide)
- Direct connect: [ZAP-Hosting](https://zap-hosting.com/en/help/articles/connect-to-your-vein-server)
- App ids and systems: [app info of 2131400](https://api.steamcmd.net/v1/info/2131400), [store page](https://store.steampowered.com/app/1857950/)

## Known limits

- **No Linux:** Ramjet says to link `steamclient.so` of SteamCMD into the server folder. Gameweaver removes links on each install and update, and the game account cannot read the SteamCMD folder
- Ramjet says a server that does not reach Steam may miss Steam library files. Whether that happens on a Windows host is unknown
- The save folder is not in the developer documents; check that your first backup holds the world
- How to stop the server safely is not documented. Gameweaver sends Ctrl+Break, and nobody has checked that the world is saved then
- Unreal removes settings that equal their default from `Game.ini`; Gameweaver writes them again
- Admins are added with `SuperAdminSteamIDs` in `Game.ini`
- Gameweaver does not ask the server for its status
