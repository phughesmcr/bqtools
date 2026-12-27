[All pages](../README.md) / Modding

# Change the code while the game runs

Save a file of a game's code, in QuakeC or in Blood, and the game goes on with it, on the same level and from the same moment. It works in bqwindow, bqclient and bqserver.

## Try it

This plays [horde](../../examples/horde/README.md), a mod in Blood. It needs [the repository](../building.md), but no game files, as the first line makes the few that horde has:

```bash
sh examples/horde/make.sh
./bqwindow horde/maps/start.bsp --live examples/horde
```

In another window, change "The next wave comes in" in [waves.blood](../../examples/horde/waves.blood) and save it. It shows before each wave.

`bqclient` takes the same words, and plays in the terminal. A level that has no game's files around it works too: its monsters are red boxes with a light front then, its items yellow ones, and there's no sound. If you have Quake, put the folder `horde` beside its `id1`, and play on one of its levels:

```bash
./bqwindow -game horde --live examples/horde +map e1m1
```

## With your own mod

```bash
./bqwindow -game mymod --live mymod/src/progs.src +map start
```

The console says how long it took: `progs.dat: compiled in 5.7 ms, moved in 2.1, shown 38.3 after the save`. If there's a mistake, it shows in a corner until it's gone, and the game goes on as it was. The compiler's warnings are in the console: all of them at first, and after a change only those that a file has more often than before.

| Command | |
|---|---|
| `live` | Start with the `progs.src` in the folder that you're in, or in the game's folder, or in its `src`, `qc` or `source` |
| `live FILE` | Start with this one. It takes [what `bqcc` takes](../reference/bqcc.md): several files, a folder with a game in Blood, and options such as `-O2` |
| `live off` | Leave the game as it is now |

- **The level goes on where it was**, and [each thing in it](../../pkg/qcserver/README.md#another-program-while-it-runs) with what it was doing. What a spawn function sets counts from the next level on, or after `restart`.
- **A `csprogs.dat` or a `menu.dat` works the same way.** If a new `csprogs.dat` draws the view and the old one didn't, or the other way round, it starts anew.
- **A level's own file** needs no game, as in the example. Without `--live`, it takes the `progs.dat` beside it, or the one that `--program` names.
- **Nothing is written.** When you're done, compile the program with [bqcc](../reference/bqcc.md).
- **Those who play from other machines** get the game's new code too, but not the `csprogs.dat`.

## On a server

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp --live mod/progs.src
mod/weapons.qc:1308:23: error: expected a value, found `;`
progs.dat: compiled in 9.6 ms, moved in 5.0, in the game 56.7 after the save
```

With `--live`, or `live FILE` while it runs, everyone plays on with the new code each time that you save a file of it. The times are in milliseconds. `live off` ends that, and all of the above goes for a server too.

## How it works

[live](../../pkg/live/README.md) compiles in a task of its own, so no frame waits for it. [Another program while it runs](../../pkg/qcserver/README.md#another-program-while-it-runs) says what becomes of each thing in the level.
