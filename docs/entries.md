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

## Choose and source the defaults

- Take values from the documents of the game's maker first. Use community projects and wikis to compare, or where the maker says nothing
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

## Changing an entry

Servers keep their own settings by the keys of the entry, so a key never disappears without a note:

- **Renamed or removed**: record it under `changes`, and keep the records of earlier versions
- **Other save or backup paths**: raise `paths_revision` by one. Such an update waits for an admin
- **A game is never removed**, and its Steam server app id never changes

The pipeline compares each change with the published catalog and refuses what breaks these rules

## Record a test

See [record a test](testing.md#record-a-test)

## Refresh the Steam list

```bash
node scripts/update-steam-servers.mjs
```

It takes about 20 minutes. Read what it prints and review the change of `steam/servers.json`. Doubtful cases are settled by hand in `steam/overrides.json`
