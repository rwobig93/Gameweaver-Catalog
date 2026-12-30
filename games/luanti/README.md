# Luanti

Default profile of the [Luanti](https://www.luanti.org/) server (formerly Minetest), for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Luanti needs a game, and the download holds none. Get one from [ContentDB](https://content.luanti.org/) and unpack it into the folder `games` of the server. With more than one game, turn on the option that chooses it

## Stop

The Windows server ignores the stop signal of Gameweaver (`CTRL_BREAK`), so it is ended after the waiting time. To stop cleanly, use `/shutdown` in the game as admin first

An ended server keeps its world: by default Luanti saves map, players and mod data every 5.3 seconds in SQLite transactions, and replaces its other world files as a whole. The changes of the last seconds can be lost, and mods that save only at shutdown lose that data

## Defaults

- 15 players, UDP port 30000, world `world` in the folder `worlds`
- Not listed publicly
- A password set here is the one new players enter. Players set up earlier keep their own
- Downloads are compared with the SHA-256 GitHub publishes
- `worlds` and `mods` are in the backups

## Sources

- Options: [manual page](https://github.com/luanti-org/luanti/blob/5.18.1/doc/luanti.6)
- Folders: [readme](https://github.com/luanti-org/luanti/blob/5.18.1/README.md)
- Settings and defaults: [minetest.conf.example](https://github.com/luanti-org/luanti/blob/5.18.1/minetest.conf.example)
- Game choice: [main.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/main.cpp)
- Stop signal: [porting.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/porting.cpp)
- Saving: [server.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/server.cpp), [filesys.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/filesys.cpp), [database-sqlite3.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/database/database-sqlite3.cpp), [defaultsettings.cpp](https://github.com/luanti-org/luanti/blob/5.18.1/src/defaultsettings.cpp)
- Folder of the zip: [Scoop manifest](https://github.com/ScoopInstaller/Games/blob/master/bucket/luanti.json)

## Known limits

- Linux is not covered: there is no Linux download
- To name an admin, set `name` in `minetest.conf`. The first player who registers that name gets all rights, so register it yourself at once
- Without a password anybody who finds the server can join
