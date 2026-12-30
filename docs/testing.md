# Test a profile

For people who run game servers and want to check an entry

## What Untested means

The field `tested` of an entry is empty until somebody has run it and recorded the game version, the system and the day. Gameweaver marks such a game **Untested**: a program name, port or setting may be wrong. No entry of this catalog has a test recorded yet

## Test a published entry

Follow [test a game](https://gitlab.wobig.tech/applications/gameweaver/-/blob/develop/docs/user/catalog.md#test-a-game) in the Gameweaver guide, then [report the result](../CONTRIBUTING.md#report-a-problem)

## Try your own change

Gameweaver can read a copy of this repository in place of the public catalog. Use a test Gameweaver if you have one: while your copy is set, it replaces the public catalog, and games that follow the catalog take its entries at their next server start

1. Fork [the repository on GitHub](https://github.com/rwobig93/Gameweaver-Catalog). The fork is possible once the catalog has been published
2. Change the entry on a branch of your fork and push it
3. In Gameweaver, open **Admin > Settings** and set **Game catalog source** to **Custom**. Only an Admin can do this
4. Set **Custom catalog address** to `https://github.com/<your name>/Gameweaver-Catalog` and **Custom catalog branch** to your branch
5. Leave **Custom catalog public key** empty, choose **Use without a signature**, **Confirm**, then **Save changes**
6. Choose **Sync now**. A game that cannot be used is listed with the reason
7. Open **Games**, choose **Add from catalog**, add your game and create a server
8. After another push, choose **Sync now** again, then restart the server
9. When you are done, set **Game catalog source** back to **GitHub** or **GitLab**

Whoever can push to the address you set decides what your hosts run, so use only your own copy. A GitLab repository or a `.tar.gz` archive over `https` works too. **Import** in Gameweaver does not read a `game.json`

A change you only push to your fork does not reach the public catalog. For that, see [change or add a game](../CONTRIBUTING.md#change-or-add-a-game)

## Record a test

Add a line to `tested` only when you ran exactly this entry. `os` is `linux` or `windows`, and a game version is listed once per system:

```json
{
  "game_version": "0.221.12",
  "os": "linux",
  "date": "2027-01-15"
}
```

The values above are an example, not a real test. Then run `node scripts/update-games-table.mjs`, so the table of games in the [README](../README.md#games) shows it
