# Trust and signing

For everyone who wants to know why a server accepts the catalog

A profile chooses the program, arguments, configuration files and, for some games, the download address. Whoever controls the catalog decides what runs on the hosts, under the account that runs the games

## What protects you

- The pipeline signs `index.json`, which lists every file with its size and SHA-256 hash. The catalog has its own minisign keys, not those of Gameweaver releases
- Gameweaver refuses a public copy whose signature or files do not match, and keeps the last good copy
- It ignores a copy older than one it already accepted
- Changes reach `stable` only through the pipeline of `main`, after a merge request

To check a copy by hand, see the [public keys](../keys/README.md)

## What it does not protect against

The signature shows that the files are the ones the project published. It does not show that they are right or safe. A bad change that was reviewed and merged is signed like any other and reaches servers by itself, at their next start

If that is more trust than you want to give, turn the catalog off or use your own copy: see [Game catalog](https://gitlab.wobig.tech/applications/gameweaver/-/blob/develop/docs/user/catalog.md#choose-where-the-catalog-comes-from). A custom source without a key is not signed at all

## Report a security problem

Do not open a public issue. Follow the [security policy](https://github.com/rwobig93/Gameweaver/blob/main/SECURITY.md) of Gameweaver
