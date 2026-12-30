# American Truck Simulator

Default profile of the American Truck Simulator convoy server (Steam app 2239530, no account needed)

**The server needs two files from your own game.** Without them it does not start

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. In your game, set `uset g_console "1"` in `config.cfg`
2. Load a map, open the console with `~` and run `export_server_packages`
3. Upload `server_packages.sii` and `server_packages.dat` to the home folder of the server
   - Windows: `profile/Documents/American Truck Simulator`
   - Linux: `.local/share/American Truck Simulator`

## Defaults

- 8 players, nobody is moderator. A join password is made for you unless you set one, because this profile cannot hide the server from the server list
- TCP and UDP on the game port (27015) and the next port. The virtual ports 100 and 101 need no forwarding
- A Steam game server token is optional. Without it the search ID changes
- Export the two files again when the maps, DLC or mods of your game change

## Sources

- Download, files, settings, ports, token and Ctrl+C: [Dedicated Server](https://modding.scssoft.com/wiki/Documentation/Tools/Dedicated_Server) of SCS Software
- Programs and the Linux working folder: [app info of 2239530](https://api.steamcmd.net/v1/info/2239530)
- Linux library path `linux64`: the start script of [a public container image](https://github.com/zicstardust/truck-simulator-dedicated-server/blob/main/src/run.sh)
- Frame of `server_config.sii`: a sample in [LinuxGSM Game-Server-Configs](https://github.com/GameServerManagers/Game-Server-Configs/blob/main/ats/server_config.sii)

## Known limits

- SCS names a script `server_launch.sh` for Linux without saying exactly where it is. This profile starts the program itself and takes the Steam library from `linux64`, which SCS does not document
- The values for traffic and time zones come from samples. The page of SCS lists example values of Euro Truck Simulator 2, and the sample has 30 spawned AI vehicles instead of 50
- `server_config.sii` belongs to Gameweaver. Its other lines, such as more moderators, are removed
- SCS limits the session name and the password to 63 characters. Gameweaver refuses longer ones when you set them
- The server is not asked for its status, and it cannot be hidden from the session browser
- For LAN games the query port must be from 27015 to 27020
