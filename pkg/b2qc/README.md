# b2qc

Turns a game written in [Blood](https://github.com/anomalyco/blood) into QuakeC, so that Quake engines can run it. [bqcc](../../apps/bqcc/README.md) compiles games in Blood with it, and writes the QuakeC itself for `--emit=qc`. The package only works on text, and never touches a file:

```blood
let made = b2qc.transpile([b2qc.Source { path: "game.blood", text }])?
```

`made.server` is the QuakeC of the `progs.dat`. `made.players` is that of the `csprogs.dat`, if the game [has one](../../docs/modding/in-blood.md#what-a-players-machine-shows).

- [A mod in Blood](../../docs/modding/in-blood.md): how a game is written, with examples
- [What a game can use](../../docs/reference/blood-to-quakec.md): the parts of Blood that work, and the limits
