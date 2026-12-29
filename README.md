# Gameweaver catalog

The game catalog of [Gameweaver](https://github.com/rwobig93/Gameweaver), a self-hosted manager for game servers. It holds one entry per game: which files the server has, how it starts and stops, which ports it needs and which settings you can change

Gameweaver will load the catalog itself, so there is nothing to install here. The version of Gameweaver that does this is not released yet

## Status

**No profile in this catalog has been tested yet.** Each one is written from public documents, which its README lists. The field `tested` of an entry stays empty until somebody has run it and recorded the game version, the system and the day

| Game | Folder |
| --- | --- |
| Minecraft Java Edition | [games/minecraft-java](games/minecraft-java/README.md) |
| Valheim | [games/valheim](games/valheim/README.md) |

## What is in here

| Path | Content |
| --- | --- |
| `games/<name>/game.json` | The entry of one game |
| `games/<name>/README.md` | Where its defaults come from, and what does not work |
| `steam/servers.json` | List of the dedicated servers on Steam |
| `schemas/` | JSON Schemas, made by Gameweaver, for checks in your editor |
| `keys/` | Public keys that verify the published catalog |
| `docs/` | How to [write an entry](docs/entries.md), how the [pipeline](docs/pipeline.md) works, and [third-party notices](docs/third-party.md) |

## Branches

- `main` is the reviewed source
- `stable` is what Gameweaver servers read: the files of `main` plus an index of every file and a signature of that index. The pipeline writes it, and a server refuses a copy whose signature or files do not match

The source is on [GitLab](https://gitlab.wobig.tech/applications/gameweaver-catalog). [GitHub](https://github.com/rwobig93/Gameweaver-Catalog) has a copy of both branches

## Help

Found a mistake, or is your game missing? See [CONTRIBUTING.md](CONTRIBUTING.md)

## License

[MIT](LICENSE). Game names belong to their owners, and the repository holds no artwork of any game
