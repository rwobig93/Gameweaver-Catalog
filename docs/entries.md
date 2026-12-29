# Write an entry

For people who add or change a game. The fields themselves are described in [Game definitions](https://gitlab.wobig.tech/applications/gameweaver/-/blob/develop/docs/dev/game-definitions.md) of Gameweaver

## Files

Each game has a folder below `games/`. Its name is the slug: lower-case letters, digits and hyphens

| File | Content |
| --- | --- |
| `game.json` | The entry. `id` and `game.slug` are the folder name |
| `README.md` | Needs the sections **Sources** and **Known limits** |

Other files, links, pictures and Windows line ends are refused. For help while you type, let your editor use `schemas/game.schema.json` for `game.json`

## Add a game

1. Copy the folder of a similar game and rename it
2. Fill in `game.json`. Leave out `steam_app_id` and `steam_server_app_id` for a game that is not on Steam
3. Write the README and link every source. Say which values are a guess
4. Leave `tested` as an empty list, unless you ran exactly this entry
5. Add the game to the table in the [README](../README.md#status)
6. Put the file in the right form, then run the checks

```bash
node scripts/ci/lint-json.mjs --write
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

After you ran an entry, add a line to `tested`:

```json
{
  "game_version": "0.221.12",
  "os": "linux",
  "date": "2027-01-15"
}
```

## Refresh the Steam list

```bash
node scripts/update-steam-servers.mjs
```

It takes about 20 minutes. Read what it prints and review the change of `steam/servers.json`. Doubtful cases are settled by hand in `steam/overrides.json`
