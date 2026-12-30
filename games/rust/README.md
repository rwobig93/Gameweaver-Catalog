# Rust

Default profile of the Rust dedicated server (Steam app 258550, no account needed). Facepunch asks for at least 12 GB of free memory and 15 GB of disk space.

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem).

## Defaults

- A procedural map, with the size and seed the server picks itself
- World, settings and admin lists are in `server/gameweaver`, which backups hold
- Put other settings, such as `server.worldsize`, `server.seed` or `server.description`, in `server/gameweaver/cfg/server.cfg`. Settings there win over the ones Gameweaver sets
- UDP game port, UDP query port and TCP RCON port
- Web RCON with a generated password, unless you set your own
- The player limit is the one you choose for the server
- The console output goes to `gameweaver.log`

## Sources

- Arguments, ports, folders, memory and RCON: [Creating a server](https://wiki.facepunch.com/rust/Creating-a-server) by Facepunch
- Linux program, port, folder, stop command and automatic saving compared with the [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/rustserver/_default.cfg)
- Linux library path: [LinuxGSM fix for Rust](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/modules/fix_rust.sh)
- App ids and systems: [app info of 258550](https://api.steamcmd.net/v1/info/258550), [store page](https://store.steampowered.com/app/252490/)

## Known limits

- Gameweaver's own RCON console speaks Source RCON and cannot talk to web RCON. Use a web RCON tool with a password you set yourself. Facepunch says the Linux console is not interactive like the Windows one
- The stop method is unknown, so Gameweaver sends its default signal. Nobody has checked that the world is saved then. LinuxGSM stops the server with `quit` and passes `server.saveinterval 300`; this profile does not set an interval, and how often the server saves by itself is not confirmed. To be safe, send `quit` over web RCON before you stop it
- The RCON password is an argument, so accounts on the host that may list processes can read it. Facepunch's web console is not served over HTTPS
- The port of the Rust+ companion app is not set, so two servers on one host may collide there
- No source names a setting that hides the server from the list, so the profile does not hide it. Anyone who finds it can join
- No source names a join password, so the profile has none
- The Linux program name is not in a Facepunch document
- That the query port answers the status query Gameweaver sends (A2S) is inferred. Without an answer the server is not shown as started
