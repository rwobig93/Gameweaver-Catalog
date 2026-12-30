# Mindustry

Default profile of the Mindustry dedicated server, from the [GitHub releases](https://github.com/Anuken/Mindustry/releases) of its developer. No Steam needed. Needs Java 17 or newer on the host

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Defaults

- A random survival map. Turn on **Choose the map and mode** and set the values **Map** and **Mode** to pick one
- The server name is **Server name** under **Game options**, not the name of the server in Gameweaver
- Autosave is on
- Port 6567, TCP and UDP, by default
- The server has no join password. Use the whitelist in the console if only some players may join
- Backups hold the folder `config` (settings, saves, maps and logs)

## Sources

- Release files and their sha256 digests: [latest release](https://github.com/Anuken/Mindustry/releases/latest)
- Ports, console use and Ctrl+C: [Servers](https://mindustrygame.github.io/wiki/servers/) in the Mindustry wiki
- Commands on the command line, `config`, `host`, `save` and `exit`: [ServerControl.java](https://github.com/Anuken/Mindustry/blob/v160.9/server/src/mindustry/server/ServerControl.java)
- Autosave count and spacing: [Administration.java](https://github.com/Anuken/Mindustry/blob/v160.9/core/src/mindustry/net/Administration.java)
- Data folder `config`: [ServerLauncher.java](https://github.com/Anuken/Mindustry/blob/v160.9/server/src/mindustry/server/ServerLauncher.java)
- Java 17: [README](https://github.com/Anuken/Mindustry/blob/v160.9/README.md)

## Known limits

- **A restart begins a new game.** Before Gameweaver stops the server, it writes `save gameweaver`. To go on, type `stop` and then `load gameweaver` in the console after the start. `saves` lists the saves
- **Each stop writes the save `gameweaver` again.** If you stop a new game without loading it first, the earlier one is gone. Type `save <name>` with a name of your own for a game you want to keep
- **Old autosaves do not last.** The server keeps 10 autosaves by default, one every 5 minutes, and counts those of all games. About 50 minutes into a new game, the autosaves of the game before are gone
- The server is stopped by writing `exit` to its console. The source code does not save the running game then, so Gameweaver saves first. Whether the server reads these commands from Gameweaver is not checked
- The server name is not taken from Gameweaver, because a comma in it would run further console commands, and those can run scripts
- `Maze` is taken from the list of built-in maps in the source code; how the map is spelled in the game is not confirmed
- Commands in the `startCommands` setting run after the ones of this profile
- Gameweaver also lists the Steam server app 1183370 of Mindustry. This entry does not use it
- A player limit is not set up
