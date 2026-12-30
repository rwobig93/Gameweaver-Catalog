# Write an entry

For people who add or change a game. The fields themselves are described in [Game definitions](https://gitlab.wobig.tech/applications/gameweaver/-/blob/develop/docs/dev/game-definitions.md) of Gameweaver

## Files

Each game has a folder below `games/`. Its name is the slug: lower-case letters, digits and hyphens

| File | Content |
| --- | --- |
| `game.json` | The entry. `id` and `game.slug` are the folder name |
| `README.md` | Needs the sections **Sources** and **Known limits** |

Other files, links, pictures and Windows line ends are refused. For help while you type, let your editor use `schemas/game.schema.json` for `game.json`

## An entry by example

[games/valheim/game.json](../games/valheim/game.json) is a complete entry:

| Part | In the Valheim entry |
| --- | --- |
| `id`, `game` | The folder name, the name, description, systems and store address |
| `steam_app_id`, `steam_server_app_id` | The game and its dedicated server, which Steam installs |
| `definition.resources` | The world folder and the admin, banned and permitted lists |
| `definition.launch` | One start step for Windows and one for Linux. `{{gw.game_port}}` and `{{gw.password}}` are filled in per server |
| `options` of a step | **Crossplay** and **Hide from the server list**, both off |
| `definition.stop`, `readiness`, `query` | How to stop it, when it counts as started and how to ask for its status |
| `definition.ports` | The game port, and the query port one above it |

A game that is not on Steam also needs to say where its files come from. [games/minecraft-java/game.json](../games/minecraft-java/game.json) shows `version_check` and `eula`

## Newer fields

Each example is part of an entry in this repository, except the one for `steam_branch`. The version is the oldest Woven (the Gameweaver service on a game host) that runs an entry with the field

### Values the game cannot start without

`values` needs Woven 0.3.0. Abiotic Factor gets a random join password and 6 players unless somebody sets others:

```json
"values": {
  "password": { "required": true, "generate": true },
  "max_players": { "default": 6, "help": "1 to 24. The developer does not recommend more than 6" }
}
```

- `required`: the server does not start while the value is empty
- `generate`: a new server gets a random password unless its creator sets one. For passwords only
- `default`: the player or memory limit while nobody sets one. Not together with `required`
- `help` and `url`: shown next to the field, to say what the value is and where to get it

### Tokens of the game's company

`{{gw.game_token}}` needs Woven 0.3.0. It holds a token that the user gets from the company behind the game, and its value needs `help` and `url`. From Counter-Strike 2:

```json
"values": {
  "game_token": {
    "help": "Steam game server login token for app id 730. Make one for each server",
    "url": "https://steamcommunity.com/dev/managegameservers"
  }
}
```

### Values the user chooses

`variables` work with any Woven. They hold values of one game, such as the world, and `{{gw.var.<name>}}` puts them into a file, argument, option or environment variable. Abiotic Factor passes `-WorldSaveName={{gw.var.world}}` and declares:

```json
"variables": {
  "world": {
    "label": "World name",
    "default": "Cascade",
    "help": "Folder of the world below AbioticFactor/Saved/SaveGames/Server/Worlds"
  }
}
```

### Leave out an empty value

`omit_when_empty` needs Woven 0.3.0. It leaves out a setting or a launch option while its password, token or limit is empty, so the game does not get an empty argument. From Abiotic Factor:

```json
{
  "key": "admin-password",
  "args": ["-AdminPassword={{gw.admin_password}}"],
  "enabled": true,
  "friendly_name": "Admin password in the game",
  "omit_when_empty": true
}
```

Settings in files can have it in INI and JSON files only

### Stop with Ctrl+C

`stop.signal` set to `sigint` needs Woven 0.3.0. It is for games that save only on Ctrl+C, and Windows servers get the same stop as without it. From American Truck Simulator:

```json
"stop": { "method": "signal", "graceful_timeout_secs": 60, "signal": "sigint" }
```

### Start in another folder

`working_dir` needs Woven 0.3.0. It is for a program that looks for its files from its own folder. `executable` and the resources stay relative to the install folder. From American Truck Simulator:

```json
{
  "key": "server-linux",
  "os": "linux",
  "executable": "bin/linux_x64/amtrucks_server",
  "working_dir": "bin/linux_x64"
}
```

### Keep the user profile in the server folder

`profile_folder` needs Woven 0.3.0. It is for games that save in the profile of their user. American Truck Simulator sets it for Windows, and its Windows paths begin with that folder:

```json
"profile_folder": { "windows": "profile" }
```

Try the game before you rely on it, because not every program follows the folder

### Install another Steam branch

`steam_branch` works with any Woven. It is for a Steam server that is not on the default branch, and only a branch without a password works. No entry uses it yet:

```json
"steam_branch": { "windows": "evrima", "linux": "evrima" }
```

### Take one folder of an archive

`archive_folder` needs Woven 0.3.0. It names the folder of the archive that holds the server files, and `*` stands for the only folder at its place. From Terraria:

```json
"archive_folder": { "windows": "*/Windows", "linux": "*/Linux" }
```

### Run a .NET program

`"interpreter": "dotnet"` needs Woven 0.3.0. It runs a `.dll` with the .NET of the host. From tModLoader:

```json
{ "key": "server", "executable": "tModLoader.dll", "interpreter": "dotnet" }
```

### Build the download address

A version check that builds the address works with any Woven. Factorio downloads a tar.xz archive, which needs Woven 0.3.0, and checks it against the list of hashes in `hash_file`:

```json
"config": {
  "url": "https://factorio.com/api/latest-releases",
  "version_selector": "$.stable.headless",
  "download_url_template": "https://factorio.com/get-download/{version}/headless/linux64",
  "file_name_template": "factorio-headless_linux_{version}.tar.xz",
  "hash_file": { "url_template": "https://factorio.com/download/sha256sums/" }
}
```

`os_names` gives each system its own file, and `{os}` in the address stands for the name. From Minecraft Bedrock:

```json
"os_names": { "windows": "win", "linux": "linux" },
"download_url_template": "https://www.minecraft.net/bedrockdedicatedserver/bin-{os}/bedrock-server-{version}.zip"
```

### Pick an XML element by an attribute

A selector such as `[@name='ServerPort']` needs Woven 0.3.0. It picks one of many equal elements. From 7 Days to Die:

```json
{ "path": "ServerSettings/property[@name='ServerPort']/@value", "value": "{{gw.game_port}}" }
```

### Ask for a value only the user knows

A variable with `required` instead of a `default` works with any Woven. The create wizard asks for it, and the server does not start without it. From ASTRONEER:

```json
"public_ip": {
  "label": "Public IP address",
  "required": true,
  "help": "The public IPv4 address of your host. Players connect to it"
}
```

### A value that may stay empty

`optional` works only in a launch option with `omit_when_empty`. This entry field needs Woven 0.3.0, as every option that is left out does. From Garry's Mod, with the variable `workshop_collection` declared as `"optional": true`:

```json
{
  "key": "workshop-collection",
  "args": ["+host_workshop_collection", "{{gw.var.workshop_collection}}"],
  "enabled": true,
  "friendly_name": "Load a Workshop collection",
  "omit_when_empty": true
}
```

### Leave a line of a file out

In a `raw` file that is written whole, `omit_when_empty` removes the line. It needs Woven 0.3.0. From Unturned:

```json
{ "path": "line:7", "value": "GSLT {{gw.game_token}}", "omit_when_empty": true }
```

### Limit the text of a name or password

`rule` needs Woven 0.3.0, as every part of `values` does. It holds the limit the game documents. From Voyagers of Nera:

```json
"server_name": { "rule": { "max_length": 30, "letters_digits_and": "" } }
```

### Ask for a license

`eula` works with any Woven and needs no file of the game to name the answer. From Return to Moria:

```json
"eula": { "url": "https://store.steampowered.com/eula/3349480_eula_0", "placeholder": "eula_accepted" }
```

### Make a file before the first start

`first_start` needs Woven 0.3.0. The step runs while the file is missing. With `unless` it does not run when a file in that folder matches the pattern, so a save the user uploads is kept in use. Adding `first_start`, naming another file, or changing or removing `unless` raises `paths_revision`. From Factorio:

```json
{
  "key": "create-world",
  "os": "linux",
  "executable": "bin/x64/factorio",
  "args": ["--create", "saves/world.zip"],
  "first_start": { "creates": "saves/world.zip", "unless": "saves/*.zip" }
}
```

### Stop with more than one command

`before` and `wait_secs` need Woven 0.3.0. From Avorion:

```json
"stop": { "method": "stdin", "before": ["/save"], "wait_secs": 5, "command": "/stop", "graceful_timeout_secs": 120 }
```

### Stop each process of a server

A step other than the primary one can have its own `stop`, and `backup.quiesce.steps` names the steps that get the save commands. Both need Woven 0.3.0. From Don't Starve Together:

```json
{ "key": "caves-linux", "stop": { "method": "stdin", "command": "c_shutdown()" } }
```

```json
"quiesce": {
  "before": ["c_save()"],
  "wait_secs": 15,
  "steps": ["caves-windows", "master-windows", "caves-linux", "master-linux"]
}
```

### Provide the Steam client library

`"steam_client": true` needs Woven 0.3.0. It is for a Steam server that loads `steamclient.so` from the home folder on Linux, as s&box and VEIN do. It changes nothing on Windows

## Choose and source the defaults

- Take values from the documents of the game's maker first. Use community projects and wikis to compare, or where the maker says nothing
- A page that refuses automated access counts as not opened
- Link each source under **Sources** in the README of the game
- Say under **Known limits** which values are a guess and what does not work
- Keep features that change who can join or how the game plays as `options` that are off

## Add a game

1. Copy the folder of a similar game and rename it
2. Fill in `game.json`. Leave out `steam_app_id` and `steam_server_app_id` for a game that is not on Steam
3. Write the README and link every source. Say which values are a guess
4. Leave `tested` as an empty list, unless you ran exactly this entry
5. Run `node scripts/update-games-table.mjs`, which writes the table of games in the [README](../README.md#games)
6. Put the file in the right form, then run the checks

```bash
node scripts/ci/lint-json.mjs --write
node scripts/update-games-table.mjs
bash scripts/check.sh
```

## Rules for entries

- Addresses are `https`
- No `extra_args`: use `options` that people can turn on
- `auto_fetch` only where the vendor publishes a hash of the download
- Never accept a license for the user: use `eula`
- No key twice in one object. JSON allows it and the last one wins, which a reviewer easily misses
- A server that cannot be hidden from a public list gets a join password that is `required` and `generate`
- Never ship a credential of somebody else, even one that circulates publicly
- A setting of a file that holds `{{gw.install_dir}}` is refused. Use a relative path, an argument or `profile_folder`

## Changing an entry

Servers keep their own settings by the keys of the entry, so a key never disappears without a note:

- **Renamed or removed**: record it under `changes`, and keep the records of earlier versions
- **Other save or backup paths**: raise `paths_revision` by one. Such an update waits for an admin. The same goes for another `archive_folder`, `profile_folder`, `steam_branch` or `working_dir`
- **A published default map, world name or save folder never changes**
- **The entry starts to set an argument** that an admin may have added by hand: name it in the README of the game
- **A game is never removed**, and its Steam server app id never changes

The pipeline compares each change with the published catalog and refuses what breaks these rules

## Record a test

See [record a test](testing.md#record-a-test)

## Refresh the Steam list

```bash
node scripts/update-steam-servers.mjs
```

It takes about 20 minutes. Read what it prints and review the change of `steam/servers.json`. Doubtful cases are settled by hand in `steam/overrides.json`
