[All pages](../README.md) / Modding

# Change the code while the game runs

Save a change to a game's code, in QuakeC or in Blood, and the running game uses the new code without restarting the level. It works in bqplay, bqserver and bqagent.

A console setting such as `sv_gravity` changes a number that the game already reads. This changes what the game does: you can add a function, give a weapon a different attack, or rewrite how a monster thinks. The players, the monsters and everything else in the level stay as they are.

## Try it

This plays [horde](../../examples/horde/README.md), a mod in Blood. It needs [the repository](../building.md), but no game files, as the first line makes the few that horde has:

```bash
sh examples/horde/make.sh
./bqplay horde/maps/start.bsp --live examples/horde
```

Then open [weapons.blood](../../examples/horde/weapons.blood) in your editor, and find this line in `use_gun`:

```rust
    fire(mut w, me, gun)
```

Change it to this and save. Every gun now fires rockets, the shotgun in your hands included:

```rust
    fire(mut w, me, .RocketLauncher)
```

A level that has no game's files around it works too: its monsters are red boxes with a light front then, its items yellow ones, and there's no sound. If you have Quake, put the folder `horde` beside its `id1`, and play on one of its levels:

```bash
./bqplay -game horde --live examples/horde +map e1m1
```

## With your own mod

```bash
./bqplay -game mymod --live mymod/src/progs.src +map start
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
- **The mod's effects are live too**, and `live` without any code watches them alone: [change an explosion while you play](effects.md).
- **Nothing is written.** When you're done, compile the program with [bqcc](../reference/bqcc.md).
- **Those who play from other machines** get the game's new code too, but not the `csprogs.dat`.

## On a server

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp --live mod/progs.src
mod/weapons.qc:1308:23: error: expected a value, found `;`
progs.dat: compiled in 9.6 ms, moved in 5.0, in the game 56.7 after the save
```

With `--live`, or `live FILE` while it runs, everyone plays on with the new code each time that you save a file of it. The times are in milliseconds. `live off` ends that, and all of the above goes for a server too.

## For an agent

An agent that writes a mod can try it in [bqagent](../reference/bqagent.md#with-code-that-changes), without a screen. The answer to its next command says whether the code compiles, and then what it does:

```text
> step 36 +attack
tick 108, arena: health 100, armour 0, Shotgun 48, at 672 -320 24, facing 180
code: 1 mistake, so the game goes on with the old code
  horde/weapons.blood:238:21: error: unknown name `RocketLauncher`
```

## How it works

[live](../../pkg/live/README.md) compiles in a task of its own, so no frame waits for it. Only bqagent waits, as its time stands still between commands. [Another program while it runs](../../pkg/qcserver/README.md#another-program-while-it-runs) says what becomes of each thing in the level.
