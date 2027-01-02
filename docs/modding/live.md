[All pages](../README.md) / Modding

# Change a game while it runs

Save a map in [TrenchBroom](https://trenchbroom.github.io), or a file of a game's code, and the running game goes on with it. The level doesn't restart: the players, the monsters and everything else stay as they are. It works in bqplay, bqserver and bqagent.

## A level

Start the game with the map, and not with a level made from it:

```bash
./bqplay -basedir ~/quake --live mymap.map
```

The game makes the level and puts you into it. Then change something in TrenchBroom and save. A moment later you stand in the new level, at the same spot. [Your first level](../mapping/first-level.md#5-change-something) tries this with a map that comes with the tools, and without Quake.

- **It comes in two steps.** The first has the light that comes straight from the lamps. The finished one follows, with the light that walls throw back. If you save again before that, it begins with the newest map.
- **It's quick.** On a Ryzen 9 9900X a level like `e1m1` shows a tenth of a second after the save, and is finished a tenth later. A map of 7 MB takes 1.2 seconds and then half a second, and one of 21 MB takes nine and then seven.
- **What you haven't touched stays as it is.** A monster is where it has walked to, a door that's open stays open, and what you've shot is dead. What's new starts as in a new level, and so does a thing whose keys or whose brushes you've changed.
- **Who would be in a wall is moved out of it**, to the nearest place with room. If there's none, the console says so, and `noclip` helps.
- **A mistake changes nothing.** If the level has a hole, or a brush makes no sense, the game goes on in the last one that was whole. What's wrong is in a corner with its line until it's mended, and a line of dots leads through the hole.
- **Nothing is written.** When you're done, make the level with [the three tools](../mapping/first-level.md#2-the-three-tools).
- **On another level**, the newest version waits. `map mymap` goes there.
- **The world's own keys**, such as the sky and the fog, count at once. What the game's program does with them as a level begins, such as the music, needs a `restart`.

The code and a level can be live at once: say `--live` for the one, and `live FILE` in the console for the other.

## The code

A console setting such as `sv_gravity` changes a number that the game already reads. New code changes what the game does: you can add a function, give a weapon a different attack, or rewrite how a monster thinks. It can be in QuakeC or in Blood.

This plays [horde](../../examples/horde/README.md), a mod in Blood. It needs [the repository](../building.md), but no game files, as the first line makes the few that horde has:

```bash
sh examples/horde/make.sh
./bqplay horde/maps/start.bsp --live examples/horde
```

Then open [weapons.blood](../../examples/horde/weapons.blood) in your editor, and find this line in `use_gun`:

```rust
    fire(mut w, me, loadout.gun)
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
| `live FILE.map` | Start with this level |
| `live FILE` | Start with this code. It takes [what `bqcc` takes](../reference/bqcc.md): several files, a folder with a game in Blood, and options such as `-O2` |
| `live off` | Leave the game as it is now |

- **The level goes on where it was**, and [each thing in it](../../pkg/qcserver/README.md#another-program-while-it-runs) with what it was doing.
- **What a spawn function sets counts at once** for what the level has placed. Give the ogre 400 health and not 200, and each ogre that lives has 400, also a wounded one. What the change doesn't touch stays. What a monster sets a moment later, in a function that its `think` calls, counts from the next level on, and so does what the player starts with.
- **A `csprogs.dat` or a `menu.dat` works the same way.** If a new `csprogs.dat` draws the view and the old one didn't, or the other way round, it starts anew.
- **A level's own file** needs no game, as in the example. Without `--live`, it takes the `progs.dat` beside it, or the one that `--program` names.
- **The mod's effects are live too**, and `live` without any code watches them alone: [change an explosion while you play](effects.md).
- **Nothing is written.** When you're done, compile the program with [bqcc](../reference/bqcc.md).

## With others

Only the host of a game can change it: the player who has opened it to others, or whoever runs the server. `live` says so to anybody who has joined. What you had live before you joined waits until you're back.

- **`live` is off** until the host says it, and `live off` ends it. Only what's typed in the host's own console or on the command line counts, and not a script of a game. A server refuses it over `rcon`, as it names files on the server's disk.
- **The others play on with the new code** at once.
- **They get a new level** once it's finished, with `cl_downloads 1` at their machine and [`sv_downloads 1`](../playing/hosting.md) at the host's. Their `bqplay` fetches it, and they come in again at a start. Without the two they're out of the game, as their copy is another.
- **They load a new `csprogs.dat`** if they have set `cl_download_csprogs 1`, and the host `sv_downloads 1`. Everybody's machine loads the level once more for that. Whoever hasn't set it keeps their own, and the console says so.

## On a server

```text
$ bqserver serve id1/pak0.pak:maps/e1m1.bsp --live mod/progs.src
mod/weapons.qc:1308:23: error: expected a value, found `;`
progs.dat: compiled in 9.6 ms, moved in 5.0, in the game 56.7 after the save
```

With `--live`, or `live FILE` while it runs, everyone plays on with the new code each time that you save a file of it. With a `.map`, everyone gets the new level once it's finished, [as above](#with-others). The times are in milliseconds. `live off` ends that, and all of the above goes for a server too.

## For an agent

An agent that makes a level or writes a mod can try it in [bqagent](../reference/bqagent.md#with-code-that-changes), without a screen. The answer to its next command says whether the code compiles, and then what it does:

```text
> step 36 +attack
tick 108, arena: health 100, armour 0, Shotgun 48, at 672 -320 24, facing 180
code: 1 mistake, so the game goes on as it was
  horde/weapons.blood:238:21: error: unknown name `RocketLauncher`
```

## How it works

[live](../../pkg/live/README.md) compiles and makes levels in a task of its own, so no frame waits for it. Only bqagent waits, as its time stands still between commands. [Another level while it runs](../../pkg/qcserver/README.md#another-version-of-the-level) says how the game tells what has changed. [Another program while it runs](../../pkg/qcserver/README.md#another-program-while-it-runs) says what becomes of each thing in the level.
