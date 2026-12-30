# Starbound

Default profile of the Starbound dedicated server (Steam app 211820)

**You need a Steam account that owns Starbound.** Steam does not give the server to an anonymous login

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

Store the Steam account in Gameweaver and choose it for the server, then install. This is done through the API and is described under Steam games and Steam accounts in the Gameweaver guide

## Defaults

- Players join with the account name `player` and the server password, which is made for you. Joining without an account is off
- Set an admin password to get the account `admin` with admin rights
- 8 players, port 21025 (TCP) by default
- RCON is off
- Backups hold `storage/universe` and `storage/starbound_server.config`

## Sources

- Programs and their folders: [app info of 211820](https://api.steamcmd.net/v1/info/211820)
- Settings, defaults, port and Ctrl+C: [Linux server setup](https://starbounder.org/Guide:LinuxServerSetup) in the Starbounder wiki
- `storage` folder, account and `SIGINT`: [LinuxGSM defaults](https://github.com/GameServerManagers/LinuxGSM/blob/master/lgsm/config-default/config-lgsm/sbserver/_default.cfg)
- World folder: [Fatality Servers guide](https://fatalityservers.com/kb/starbound-server-setup-guide/)
- [store page](https://store.steampowered.com/app/211820/)

## Known limits

- No document of Chucklefish about the dedicated server was found
- What the server does when the settings file only holds the values of this profile, as on a first start, is unknown. The Starbounder wiki says a file with syntax errors is renamed and replaced by defaults
- Accounts you add to `serverUsers` stay in the file
- The Starbounder setup page for multiplayer names the file `starbound.config`; this profile follows the other sources (`starbound_server.config`)
- `SIGINT` comes from the Starbounder wiki and LinuxGSM. On Windows Gameweaver sends Ctrl+Break, which nobody has checked
- Workshop mods are not managed
