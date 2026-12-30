# Contributing

For everyone who wants to report a problem with a game, ask for one, or add one

Some games are [left out](docs/left-out.md) for now, and help with them is welcome

## Report a problem

[Open an issue on GitHub](https://github.com/rwobig93/Gameweaver/issues/new/choose) in the main Gameweaver repository. Name the game and its version, your system and its version, and what went wrong. Reports that a profile works help as well, because none is tested yet: see [how to test](docs/testing.md)

Report a security problem privately, as described in the [security policy](https://github.com/rwobig93/Gameweaver/blob/main/SECURITY.md) of Gameweaver

## Change or add a game

Changes go through merge requests in the [GitLab project](https://gitlab.wobig.tech/applications/gameweaver-catalog), which needs an account there. Pull requests on GitHub are not merged, because GitHub only has a copy

1. Make a branch from `main`
2. Change or add the game as described in [docs/entries.md](docs/entries.md)
3. Run `node scripts/update-games-table.mjs`, which writes the table of games in the README
4. Run the checks, and [try the entry](docs/testing.md#try-your-own-change) if you can
5. Commit and open a merge request into `main`

Entries reach servers without an admin looking at them, and an entry decides which program runs on a host. So say in the merge request where each value comes from, and keep one game per merge request. See [review an entry](docs/review.md)

## Run the checks

You need Bash, Git and Node 24 or newer. On Windows, use Git Bash

```bash
bash scripts/check.sh
```

With a Gameweaver server program that has the `catalog` commands, give its path as well. It checks what the values mean:

```bash
bash scripts/check.sh /path/to/gw-server
```

## Commits

Every commit subject follows [Conventional Commits](https://www.conventionalcommits.org/), with the name of the game as the scope:

```text
feat(valheim): add an option for the save interval
fix(minecraft-java): wait longer for the first start
docs: explain how to record a test
```

The project merges fast-forward only and never squashes, so rebase your branch on `main` before it is merged
