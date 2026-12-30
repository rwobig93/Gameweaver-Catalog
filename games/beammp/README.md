# BeamMP

Default profile of the [BeamMP](https://beammp.com/) server for BeamNG.drive, for Windows hosts

Nobody has run this profile yet. It is written from the sources below, so expect mistakes and please [report them](../../CONTRIBUTING.md#report-a-problem)

## Before the first start

1. Make an AuthKey in the [Keymaster](https://keymaster.beammp.com/) and enter it for the server
2. Install the Visual C++ Redistributable on the host

## Defaults

- Private: the server is not in the public list, players join with its address
- 8 players, 1 car each, map `gridmap_v2`, guests allowed
- Port 30814 over TCP and UDP
- Settings are given as environment variables, which win over `ServerConfig.toml`
- Downloads are compared with the SHA-256 GitHub publishes
- `Resources` (mods and plugins) and `ServerConfig.toml` are in the backups

## Sources

- Setup, ports and AuthKey: [create a server](https://docs.beammp.com/server/create-a-server/)
- Environment variables: [server manual](https://docs.beammp.com/server/manual/)
- Defaults: [Settings.cpp](https://github.com/BeamMP/BeamMP-Server/blob/v3.9.3/src/Settings.cpp), [TConfig.cpp](https://github.com/BeamMP/BeamMP-Server/blob/v3.9.3/src/TConfig.cpp)
- Releases: [latest release](https://github.com/BeamMP/BeamMP-Server/releases/latest)

## Known limits

- Linux is not covered: there is one program per distribution
- The server writes its settings to `ServerConfig.toml`, the AuthKey included, so backups hold the key
- There is no join password
- Only IPv4 is supported
- No stop command is used, so the server gets the default stop signal
