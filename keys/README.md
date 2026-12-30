# Public keys

Only public halves are in this folder. All are [minisign](https://jedisct1.github.io/minisign/) 2 keys (SLH-DSA)

| File | Key ID | Use |
| --- | --- | --- |
| `catalog-signing.pub` | `C214C934C3FEDC6F` | Verifies `index.json` on the branch `stable` |
| `catalog-signing-next.pub` | `E780EB4187C6DF6E` | Takes over when the key above is replaced. Its secret half is never in the pipeline |
| `gameweaver-release.pub` | `072DE7A6B20128EC` | Verifies the Gameweaver release that checks the catalog. Copy from the [Gameweaver repository](https://gitlab.wobig.tech/applications/gameweaver/-/tree/main/keys) |
| `gameweaver-release-next.pub` | `3C662A97DF500F03` | The next key of Gameweaver releases |

To check the published catalog by hand, get minisign 2 and a copy of the branch `stable`, then run:

```bash
minisign -V -m index.json -x index.json.minisig2 -p keys/catalog-signing.pub
```

It prints `Signature and comment signature verified` and the sequence of the catalog
