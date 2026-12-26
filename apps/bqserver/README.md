# bqserver

Runs id Software's levels without a screen: monsters, physics, doors, weapons and a player. The game itself is a library, [qcserver](../../pkg/qcserver/README.md), which says how it differs from FTEQW. Another, [engine](../../pkg/engine/README.md), finds its files and takes it from level to level. This is the command around them, which follows a script and prints what came of it.

It's here as a test of the tools: a game that was compiled or translated should play the same as the original. It isn't a server to play on.

```bash
blood build bqserver.main
```

| Command | What it does |
|---|---|
| `bqserver map FILE MAP [SECONDS]` | Runs a level without a player |
| `bqserver play FILE MAP [SCRIPT] [--saves DIR]` | Runs a level with a player that follows a script |
| `bqserver check FILE PAK [SECONDS]` | Runs every level in a PAK, several at once, and says which ones had faults |
| `bqserver compare A B MAP\|PAK [SECONDS [SCRIPT]] [--reload SECONDS]` | Says whether two programs play the same, and if not, where they first differ |
| `bqserver demo DEMO\|PAK` | Says what's in recorded games, and whether all of it can be read |

`FILE`, `A` and `B` are a `progs.dat` or a game's `.pak`, and `MAP` is a `.bsp` or `pak0.pak:maps/e1m1.bsp`. A script has a step on each line, with the time in seconds first:

```text
skill 2
0.2 impulse 9
0.5 forward 400
1 turn 0 90
2 fire 1
6 changelevel e1m2
12 quit
```

Lines without a time come first, as they run before the first level. That is the place for rules, such as `horde 1` for the horde mode of the rerelease's programs. A control with the wrong numbers stops the command, which says which line it is. Any other word is a command for the console, and one that nobody knows is printed, as a `play` or `compare` in which nothing moves may only have a misspelled script.

With `--saves DIR`, a script can also have `3 save NAME` and `9 load NAME`, for saved games in that folder. A save that another engine made works too: see [qcserver](../../pkg/qcserver/README.md#saved-games). A `save` that comes from the program itself isn't followed.

`play` prints what the game tells the player, with the words of the rerelease's English file if the game has that. `compare` leaves them out, as it's about what the programs send.

`map`, `play` and `check` exit with status 1 if the program had faults.

There is room for one player, or up to 16 after `maxplayers`, which has to come before the first level.

## Do two programs play the same?

`compare` plays a level with program `A` and with program `B` side by side, and compares them after every frame. The first difference ends the level. Here both are version 1.01 of id's game, but in `b.dat` an ogre's grenade does 41 damage instead of 40. There are no ogres on e1m1:

```text
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m1.bsp
e1m1                the same alone (185 events); the same with a player (3540 events)
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m2.bsp
e1m2                the same alone (820 events); different with a player after 5.15 seconds, at time 6.35 on e1m2
  entity 216 (monster_army), health
    A  5.0
    B  4.0
bqserver: 0 of 1 levels play the same
```

Each level runs for `SECONDS` (300 by default) without a player, and again with one. That player follows `SCRIPT` to its end. Without a script it roams for `SECONDS`, fires every weapon, dies and starts over: see [cli/tour.blood](cli/tour.blood). The exit status is 0 if all levels are the same, and 1 if not. A level that neither program can start counts as not the same.

`--reload SECONDS` saves the game of `B` that often, and goes on from the save in a new game. With the same program twice, that shows whether a saved game goes on as it would have.

It compares what an engine can see:

- sounds, prints, messages, particles and other events, in order
- faults, and what the program prints on the console
- the level that the game wants next, and its counts of monsters and secrets
- the engine's fields of every entity: strings by their text, and functions by name if both programs have those names

The programs may differ in everything else, such as the order of their definitions, their own globals and fields, and functions that only one of them has. A few differences don't show:

- Code that doesn't run isn't compared. In id's game the roaming player reaches about 9 functions in 10, over all levels.
- The order of the lines that a program prints on the console in one frame isn't compared, as `eprint` lists fields in the order that the program defines them.
- A field of the game's own only counts once it changes something else.
- When a function has a name that the other program doesn't know, it's enough that both have set one.
