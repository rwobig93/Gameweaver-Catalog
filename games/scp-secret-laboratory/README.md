# SCP: Secret Laboratory

Default profile of the SCP: Secret Laboratory dedicated server (Steam app 996560, no account needed). Northwood asks for at least 3 GB of memory and 4 GB of disk space

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- You have to accept the [SCP:SL EULA](https://link.scpslgame.com/eula) for the server. Gameweaver then passes your answer to LocalAdmin. Without it, LocalAdmin asks in the console and waits
- LocalAdmin starts with its default configuration and without its own automatic restarts
- Settings stay in the server folder: below `profile/AppData/Roaming/SCP Secret Laboratory` on Windows and `.config/SCP Secret Laboratory` on Linux
- Edit the server name, player limit and other settings in `config/<port>/config_gameplay.txt` of that folder after the first start, then restart
- One UDP port
- Backups hold the `config` folder

## Sources

- Arguments, EULA, stop commands and how the settings folder is found: [LocalAdmin](https://github.com/northwood-studios/LocalAdmin-V2) by Northwood, its README and source code
- Install, programs and requirements: [How to create a dedicated server](https://techwiki.scpslgame.com/books/server-guides/page/1-how-to-create-a-dedicated-server) on the Northwood TechWiki
- Port and protocol: [Port forwarding](https://techwiki.scpslgame.com/books/common-debugging-steps/page/port-forwarding)
- Settings file: [Gameplay config setup](https://techwiki.scpslgame.com/books/server-guides/page/2-gameplay-config-setup)
- App ids and systems: [app info of 996560](https://api.steamcmd.net/v1/info/996560), [store page](https://store.steampowered.com/app/700330/)

## Known limits

- The server name, player limit and passwords cannot be set in a form: the settings file sits in a folder named after the port
- The server is in the public list only after Northwood [verified it](https://techwiki.scpslgame.com/books/server-guides/page/4-how-do-i-verify-my-server-a-step-by-step-guide)
- Linux hosts need the .NET runtime and libraries the TechWiki lists; Windows hosts need .NET Framework 4.8 and the Visual C++ Redistributable
- LocalAdmin ends the game shortly after `exit` if it has not closed by itself
- LinuxGSM lists the port as TCP; the profile follows Northwood (UDP)
- On Windows it is inferred that the game finds the profile folder Gameweaver gives it; check that your first backup holds the settings
- Gameweaver does not ask the server for its status
