# Euro Truck Simulator 2

Default profile of the Euro Truck Simulator 2 convoy server (Steam app 1948160, no account needed)

**The server needs two files from your own game.** Without them it does not start

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. In your game, set `uset g_console "1"` in `config.cfg`
2. Load a map, open the console with `~` and run `export_server_packages`
3. Upload `server_packages.sii` and `server_packages.dat` to the home folder of the server
   - Windows: `profile/Documents/Euro Truck Simulator 2`
   - Linux: `.local/share/Euro Truck Simulator 2`

The files carry the map, DLC and mod setup of your game. Export them again when that changes

## Defaults

- 8 players, nobody is moderator. A join password is made for you unless you set one, because this profile cannot hide the server from the server list
- TCP and UDP on the game port (27015) and the next port. The virtual ports 100 and 101 need no forwarding
- A Steam game server token is optional. Without it the search ID changes

## Sources

- Download, files, settings, ports, token and Ctrl+C: [Dedicated Server](https://modding.scssoft.com/wiki/Documentation/Tools/Dedicated_Server) of SCS Software
- Programs and the Linux working folder: [app info of 1948160](https://api.steamcmd.net/v1/info/1948160)
- Linux library path `linux64`: the start script of [a public container image](https://github.com/zicstardust/truck-simulator-dedicated-server/blob/main/src/run.sh)
- Frame of `server_config.sii`: a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/ets2/server_config.sii)

## Known limits

- SCS names a script `server_launch.sh` for Linux without saying exactly where it is. This profile starts the program itself and takes the Steam library from `linux64`, which SCS does not document
- `server_config.sii` belongs to Gameweaver. Its other lines, such as more moderators, are removed
- SCS limits the session name and the password to 63 characters. Gameweaver refuses longer ones when you set them
- The server is not asked for its status, and it cannot be hidden from the session browser
- For LAN games the query port must be from 27015 to 27020
