# Review an entry

For people who review a merge request

Entries reach servers without an admin looking at them, and an entry decides which program runs on a host and which files it downloads. Review it like code

## Checklist

- Every program, argument, environment variable, port, path and address is explained by a source in the README of the game
- Download addresses and `allowed_download_hosts` belong to the vendor
- Nothing accepts a license for the user
- `tested` names only what somebody ran with exactly this entry
- Renamed or removed keys are recorded under `changes`, and changed save or backup paths raise `paths_revision`
- What is a guess or does not work is listed under **Known limits**
- The pipeline is green. Read the log of a job with a warning: a `compat` job that says `MISSING` did not check anything

## What the pipeline checks

| Check | What it refuses |
| --- | --- |
| Files | Files outside the [layout](entries.md#files), links, pictures, Windows line ends, hidden characters, a game without **Sources** or **Known limits** |
| Format | JSON that is not in the standard form, broken Markdown or YAML, British spelling |
| Gameweaver | Entries Gameweaver does not accept, and changes that would break servers that use the published catalog. The comparison starts with the first publish |
| Commits | Subjects that are not Conventional Commits |
| Secrets | Anything that looks like a secret |

Each week the pipeline also asks whether the Steam app ids, version checks and links still answer. The jobs are listed in [pipeline and publishing](pipeline.md#jobs)

The pipeline cannot tell whether a game server works. Only a [test](testing.md) can
