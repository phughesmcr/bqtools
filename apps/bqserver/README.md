# bqserver

Runs Quake's levels without a screen. It does two things: it hosts a game for others, and it tests a mod by playing its levels.

```bash
blood build bqserver.main --lto full
./bqserver serve id1/pak0.pak:maps/e1m1.bsp     # hosts a game
./bqserver check mod.dat id1/pak1.pak           # looks for faults on every level
```

- [Run a server](../../docs/playing/server.md): configs, passwords, lists of levels, and rcon commands from elsewhere
- [Test a mod without a screen](../../docs/modding/testing.md): scripts, and whether two programs play the same
- [All commands and options](../../docs/reference/bqserver.md)

[netserver](../../pkg/netserver/README.md) lets the players in, and [qcserver](../../pkg/qcserver/README.md) plays the game. [hosting.blood](serve/hosting.blood) has the loop around them.
