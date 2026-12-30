# Valheim

Default profile of the Valheim dedicated server (Steam app 896660, no account needed).

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- The world is called `Dedicated`; change it with **World name** under **Game options**. Worlds and the admin, ban and permitted lists are in the folder `saves` of the server
- The password argument is left out while no password is set
- On Linux, Gameweaver stops the server with `SIGINT`, which is what Ctrl+C sends
- The server uses two UDP ports: the game port and the one after it, where Steam asks for the status
- Options you can turn on per server: **Crossplay**, and **Hide from the server list**

## Sources

- Arguments, ports, save folder and how to stop: [A guide to dedicated servers](https://www.valheimgame.com/support/a-guide-to-dedicated-servers/) by Iron Gate
- App ids and systems: [app info of 896660](https://api.steamcmd.net/v1/info/896660), [store page](https://store.steampowered.com/app/892970/)
- Port and stop method compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/vhserver/_default.cfg)

## Known limits

- The program names, the two environment variables and the log line that marks a started server come from common knowledge of the start scripts, not from a document of Iron Gate
- Iron Gate says to stop the server with Ctrl+C. On Windows Gameweaver can only send Ctrl+Break, and nobody has checked that the world is saved then
- The password is an argument, so accounts on the host that may list processes can read it. Valheim refuses passwords that are too short or part of the server name
- If you replaced the launch arguments and yours hold `-password`, remove it there: the password option adds it a second time
- Whether the server starts without a password is not confirmed
- With crossplay or a hidden server the status query may stay without an answer. Gameweaver then shows the server as unresponsive although it runs
- Several crossplay servers on one host need an `-instanceid` each, which this profile does not set
