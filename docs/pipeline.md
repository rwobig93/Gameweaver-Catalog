# Pipeline and publishing

For maintainers

## Jobs

| Job | Merge request | `main` | Weekly schedule | What it does |
| --- | --- | --- | --- | --- |
| `lint:structure`, `lint:format`, `lint:ci-config` | yes | yes | yes | Files, JSON, Markdown, YAML, the table of games, US English, pinned images, and which jobs may hold secrets |
| `lint:commits` | yes | | | Commit subjects and the title |
| `test:scripts` | yes | yes | yes | The scripts, with stubs and throwaway keys |
| `compat:release`, `compat:develop` | yes | yes | yes | Checks the entries with Gameweaver |
| `secret_detection`, `security:gate` | yes | yes | yes | Looks for secrets in the commits |
| `publish:index` | | yes | yes | Makes the index of all files |
| `publish:stable` | | yes | yes | Signs the index and adds a commit to `stable` |
| `mirror:github` | | yes | yes | Pushes `main` and `stable` to GitHub |
| `upstream:games`, `upstream:links` | | | yes | Asks Steam, the vendors and the linked pages whether they still answer |

## Which Gameweaver checks the catalog

The `compat` jobs download `gw-server` from the public package registry of Gameweaver, without a token:

- `compat:release` takes the newest release. It verifies the signature of the release manifest with `keys/gameweaver-release.pub`, then the SHA-256 of the download
- `compat:develop` takes the newest build of the `develop` branch. These builds are not signed, so only their SHA-256 list is compared. They are deleted after 7 days

The release decides and `develop` only warns of what is coming. As long as no release has the `catalog` commands, it is the other way round. A job that could not check says `MISSING` and shows a warning. When neither could check, the pipeline fails

## Publishing

`publish:index` runs the downloaded program and holds no secret. `publish:stable` holds the signing key and does not run the program: it compares the index with the files of the commit, sets the sequence to the last one plus 1, signs, verifies the signature with `keys/catalog-signing.pub`, and pushes one commit on top of `stable`. It never forces a push

When `main` has moved on, the job publishes nothing and passes, because the pipeline of the newer commit publishes. A job can be retried at any time

Without the signing key, `publish:stable` fails and leaves `stable` as it is. The unsigned index stays in the artifacts of `publish:index` for 4 weeks

The weekly run signs the same files again with a new date. Servers warn when their copy is older than 30 days

## Credentials

| What | Used by | Where |
| --- | --- | --- |
| `GW_CATALOG_MINISIGN_SECRET_KEY`, `GW_CATALOG_MINISIGN_PASSWORD` | `publish:stable` | CI/CD variables, environment `production` |
| `WT_GITHUB_MIRROR_TOKEN` | `mirror:github` | CI/CD variable, environment `github` |
| Job token | `publish:stable`, to push to `stable` | Made by GitLab for each job |

The secret key variable holds the second line of the key file. All three variables are protected, masked and hidden, with **Expand variable reference** off

The job token acts as the person who started the pipeline. Only Maintainers may push to `stable`, so a Maintainer merges into `main` and owns the schedule. If someone else merged, a Maintainer runs `publish:stable` again

To compare the settings of the project with what the pipeline needs, sign in with `glab` and run:

```bash
bash scripts/setup-gitlab-project.sh
```

It only reads. With `--apply` it changes what differs, except the variables

## Mirror

`main` and `stable` are pushed to GitHub without force, and no tags. The job fails when GitHub has a commit that GitLab lacks: find out who pushed it, then reset the branch on GitHub by hand. When GitHub is ahead with commits of GitLab, a newer pipeline was faster and nothing happens

A folder `.github/workflows` is refused, because a workflow would run on GitHub with access to the mirror. If the token expired, set a new one in the variable and run the job again

## Issues

Issues are opened in the [Gameweaver repository](https://github.com/rwobig93/Gameweaver/issues/new/choose) only, so there is one place to look. `.github/ISSUE_TEMPLATE/config.yml` turns blank issues off on the GitHub copy of the catalog and links there. It is the only file the layout allows in that folder

## Repair stable

`publish:stable` stops when `stable` has no readable `index.json`. Somebody pushed to it by hand. Add a commit that brings back `index.json` and `index.json.minisig2` of the last publish, then run the job again. Do not delete the branch: the sequence would start at 1, and servers refuse a lower number than they know

## Change the signing key

1. Put the public half of the next key in `keys/catalog-signing.pub`. Gameweaver servers already trust it
2. Set the two variables to the new key right before you merge
3. Make a new next key, and add its public half here and in Gameweaver

`publish:stable` checks each signature with the key in the commit, so a mix-up publishes nothing

## Images

Every job runs on an image of our own registry, pinned by digest in `.gitlab/image-pins.env`. To move the pipeline image to another version:

```bash
bash scripts/ci/pin-images.sh update PIPELINE_IMAGE_DIGEST=registry.gitlab.wobig.tech/public-registry/pipeline-web:1.4.0
```

The secret scanner comes from GitLab, which rebuilds a version and deletes the build before it. So the registry of this project holds a copy, and nothing updates it by itself. To take a newer one, sign in with `docker login registry.gitlab.wobig.tech` as somebody who may push, then:

```bash
bash scripts/ci/pin-images.sh copy registry.gitlab.com/security-products/secrets:7.44.1
```

The [versions](https://gitlab.com/gitlab-org/security-products/analyzers/secrets/-/releases) are listed on GitLab. Keep the older copies while a branch still uses them
