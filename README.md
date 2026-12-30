# Gameweaver catalog

The game catalog of Gameweaver, a self-hosted manager for game servers ([GitHub](https://github.com/rwobig93/Gameweaver), [GitLab](https://gitlab.wobig.tech/applications/gameweaver)). It holds one entry per game: which files the server has, how it starts and stops, which ports it needs and which settings you can change

## Status

- **The catalog has not been published yet.** Until it is, Gameweaver uses the game definitions that come with it
- The version of Gameweaver that follows this catalog is not released yet
- **No profile in this catalog has been tested on a real server.** Each one is written from public documents, which its README lists, so expect mistakes. See [what Untested means and how to test](docs/testing.md)

## Games

<!-- games:start -->

| Game | Folder | Tested on a real server | Host systems |
| --- | --- | --- | --- |
| Minecraft Java Edition | [games/minecraft-java](games/minecraft-java/README.md) | No | Linux, Windows |
| Valheim | [games/valheim](games/valheim/README.md) | No | Linux, Windows |

<!-- games:end -->

## How your server uses it

There is nothing to install here. Gameweaver downloads the catalog itself once a day, checks its signature and offers the games under **Games** > **Add from catalog**. You can choose another source, use your own copy or turn it off: see [Game catalog](https://gitlab.wobig.tech/applications/gameweaver/-/blob/develop/docs/user/catalog.md) in the Gameweaver guide

## Add a game in five steps

You need an account on [GitLab](https://gitlab.wobig.tech/applications/gameweaver-catalog). Without one, [ask for the game](https://github.com/rwobig93/Gameweaver/issues/new/choose)

1. Make a branch from `main` and copy the folder of a similar game to `games/<name>`
2. Fill in `game.json`, and list your sources and the known limits in `README.md`: see [write an entry](docs/entries.md)
3. Run `node scripts/update-games-table.mjs`, which adds the game to the [table above](#games)
4. Run `bash scripts/check.sh`, and [try the entry](docs/testing.md#try-your-own-change) if you can
5. Commit and open a merge request into `main`: see [CONTRIBUTING.md](CONTRIBUTING.md)

## What is in here

| Path | Content |
| --- | --- |
| `games/<name>/game.json` | The entry of one game |
| `games/<name>/README.md` | Where its defaults come from, and what does not work |
| `steam/servers.json` | List of the dedicated servers on Steam |
| `schemas/` | JSON Schemas, made by Gameweaver, for checks in your editor |
| `keys/` | [Public keys](keys/README.md) that verify the published catalog |
| `docs/` | How to [write an entry](docs/entries.md), [test it](docs/testing.md) and [review it](docs/review.md), [trust and signing](docs/trust.md), the [pipeline](docs/pipeline.md) and [third-party notices](docs/third-party.md) |

## Branches

- `main` is the reviewed source
- `stable` is what Gameweaver servers read: the files of `main` plus an index of every file and a signature of that index. The pipeline writes it, and a server refuses a copy whose signature or files do not match

The source is on [GitLab](https://gitlab.wobig.tech/applications/gameweaver-catalog). [GitHub](https://github.com/rwobig93/Gameweaver-Catalog) gets a copy of both branches

## Help

Found a mistake, or is your game missing? See [CONTRIBUTING.md](CONTRIBUTING.md)

## License

[MIT](LICENSE). Game names belong to their owners, and the repository holds no artwork of any game
