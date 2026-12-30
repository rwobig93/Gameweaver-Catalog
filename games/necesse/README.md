# Necesse

Default profile of the Necesse dedicated server (Steam app 1169370, no account needed). It uses the Java that comes with the server

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- World `world`; change it with the value **World name** of a profile
- No password unless you set one
- The player limit is left to the server settings unless you set one
- `-localdir` keeps settings, logs and worlds in the folder of the server, so backups hold `saves` and `cfg/server.cfg`
- One UDP port, 14159 by default

## Sources

- Program and `-jar Server.jar -nogui`: [app info of 1169370](https://api.steamcmd.net/v1/info/1169370)
- Arguments, folders and console commands: [Multiplayer](https://necessewiki.com/Multiplayer) in the Necesse Wiki
- Port and the stop command `stop`: [Multiplayer-Linux](https://necessewiki.com/Multiplayer-Linux)
- `-localdir` with a new world: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/necserver/_default.cfg)
- [store page](https://store.steampowered.com/app/1169040/)

## Known limits

- That the server makes a world that does not exist yet is inferred from LinuxGSM, which starts a new server this way
- The server has no status query that a source names, so Gameweaver shows it as ready once its port is open
- Nobody has checked that the server reads `stop` from Gameweaver, or that the programs of the bundled Java start as named
- World settings are inside the world file (`worldSettings.cfg`) and cannot be edited in Gameweaver
- No source names the memory the server needs, so no limit is set
- The password is an argument, so accounts on the host that may list processes can read it
- Nobody is made owner. Use `-owner` or the console to give permissions
- No source names a public server list, so the profile does not ask for a password
