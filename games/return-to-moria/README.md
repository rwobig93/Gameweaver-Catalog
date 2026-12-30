# The Lord of the Rings: Return to Moria

Default profile of the Return to Moria dedicated server (Steam app 3349480, no account needed)

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- Windows only
- World `Gameweaver`; change it with the value **World name** of a profile
- A join password is made for you
- Game port UDP (7777 by default). The console shows a join code once the server runs
- Up to 8 players at the same time; the game has no setting for it
- Backups hold `Moria/Saved/SaveGamesDedicated`, `MoriaServerConfig.ini` and the permission and rule files

## Sources

- Program, settings, saves, players and stopping: [Dedicated Servers Guide](https://www.returntomoria.com/news-updates/dedicated-server) of the developer
- Key `ListenPort`: [low.ms](https://low.ms/knowledgebase/server-configuration-for-return-to-moria), compared with a [CubeCoders template](https://github.com/CubeCoders/AMPTemplates/blob/main/lotr-moriaserverconfig.ini)
- App ids: [app info of 3349480](https://api.steamcmd.net/v1/info/3349480), [store page](https://store.steampowered.com/app/2933130/)

## Known limits

- The developer says `exit` saves and stops. Whether the server reads it from Gameweaver is not checked. If it does not, the process is ended after 120 seconds without saving, so type `exit` in the console window or check the save
- The developer says that on a first start the server makes its settings file and you then edit it. What it does when the file already holds the three values of this profile is unknown
- The server has no status query that a source names, so Gameweaver shows it as ready once its port is open
- Seed, difficulty and the other settings of a new world are in `[World.Create]` of the settings file and are yours to edit before the world is made
- Steam lists a license for the dedicated server, the [Return to Moria Dedicated Server EULA](https://store.steampowered.com/eula/3349480_eula_0). Gameweaver does not ask you to accept it; read it before you host
- World names with characters such as `'` cannot be set with the value
