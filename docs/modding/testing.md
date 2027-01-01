[All pages](../README.md) / Modding

# Test a mod without a screen

How to look for faults on every level, play one by a script, check that a mod does what it should, or see whether two builds play the same. None of it opens a window.

| To | Use |
|---|---|
| look for faults on all levels at once | [`bqserver check`](#look-for-faults-on-every-level) |
| fail a build if the mod doesn't do what it should | [`bqagent --script`](#check-that-it-does-what-it-should) |
| read all that the program prints, on one level or on several in a row | [`bqserver play`](#play-a-level-by-a-script) |
| find out whether a change has changed the game | [`bqserver compare`](#do-two-programs-play-the-same) |

[bqserver](../reference/bqserver.md) and [bqagent](../reference/bqagent.md) have pages with all of their commands.

## Look for faults on every level

```bash
./bqserver check mymod/progs.dat id1/pak1.pak
```

This plays every level in the PAK, each for 90 seconds of the game, on all cores. The 29 levels of `pak1.pak` took half a second here. It names what went wrong in each, and ends with exit status 1 if anything did. This mod has no dogs, and its shotgun calls a function that isn't there:

```text
e1m1                2188 thinks, 614 faults
  no spawn function for monster_dog
  613 x called a function that doesn't exist
```

Each level has a player who roams, fires every weapon and starts over after dying. In `SECONDS`, which come after the PAK, less than 80 leave out some weapons. It looks for these faults:

- **The program goes wrong**, as with that call, or a loop that doesn't end.
- **A thing in the level has no spawn function.** The engine leaves it out, and only says so on the console. Each name is there once.
- **The level can't start.**

The player follows no plan, so what takes a key, a secret or a boss may never happen. All levels are played on hard, so things that are only there on easy aren't looked at. For what has to happen there are the next two ways. A file in `maps` without a place to start, such as a mod's model of glass, runs without a player.

## Check that it does what it should

```bash
./bqagent e1m1 --basedir ~/quake --program mymod/progs.dat --script test.txt
```

`expect` checks something, and `wait` lets the game go on until it's so, or fails after so many ticks. There are 72 ticks in a second:

```text
expect weapon == Shotgun
wait 900 until said Wave 1
wait 7200 +attack until said Wave cleared
expect killed == 8
```

The first line that fails ends the script with exit status 4, and a fault in the program with 3. The last line of the output says where and why:

```text
bqagent: test.txt:3: wanted "Wave cleared" to be said within 7200 ticks, but the last that was said is "hurt by 7, from 24 right"
```

The same script gives the same game every time, on Linux and on a Mac. [All of the script for horde](../reference/bqagent.md#scripts) is in the reference. It runs in [our own workflow](../../.github/actions/try-on-linux/action.yml) after each push, and needs no files of Quake's, as [the level](../../examples/horde/arena.map) is ours too.

`expect drawn TEXT` checks what the mod's `csprogs.dat` draws, as in [a status line of your own](first-csprogs.md#6-test-it).

`bqserver play` has no checks. In turn it prints all that the program does, byte for byte, and can go through several levels with times in seconds.

## Play a level by a script

```bash
./bqserver play mymod/progs.dat id1/pak0.pak:maps/e1m1.bsp script.txt
```

A script has a step on each line, with the time in seconds first:

```text
skill 2
0.2 impulse 9
0.5 forward 400
1 turn 0 90
2 fire 1
6 changelevel e1m2
12 quit
```

- **The controls** are `forward`, `side`, `up`, `look PITCH YAW`, `turn PITCH YAW`, `fire`, `jump` and `impulse`. `fire 0` lets go.
- **Any other word** is a command for the console. One that nobody knows is printed, as you may have misspelled it.
- **Lines without a time** come first, and run before the first level. That's the place for rules, such as `horde 1`, and for `maxplayers`.
- **Saved games** need `--saves DIR`. Then `3 save NAME` and `9 load NAME` work, also with [saves of other engines](../../pkg/qcserver/README.md#saved-games). What the program writes goes into `DIR/data`.

Each run comes to the same: for programs it's always midnight on the first day of 1970. A pipe or a file gets every byte that the program printed. On a terminal, Quake's own letters show as plain ones, and what would tell the terminal what to do is left out.

## Do two programs play the same?

`compare` plays a level with two programs side by side, and compares them after every frame. The first difference ends the level. Here both are version 1.01 of id's game, but in `b.dat` an ogre's grenade does 41 damage instead of 40. There are no ogres on e1m1:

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

Each level runs for `SECONDS`, 300 by default, without a player, and again with one. That player follows `SCRIPT`. Without a script it roams, fires every weapon, dies and starts over. The exit status is 0 only if all levels are the same.

`--reload SECONDS` saves the game of `B` that often, and goes on from the save. With the same program twice, that shows whether a saved game goes on as it would have.

It compares what an engine can see: sounds, prints, messages and other events in order, faults, the next level, the counts of monsters and secrets, and the engine's fields of every entity.

The programs may differ in everything else, such as their own globals and fields. These differences don't show:

- Code that doesn't run isn't compared. In id's game the roaming player reaches about 9 functions in 10, over all levels.
- The order of the lines on the console within one frame isn't compared.
- A field of the game's own only counts once it changes something else.
- If a function's name is in only one of the programs, it's enough that both have set one there.

## Go on

- [Have GitHub run these tests](testing-on-github.md) each time you push.
- [Stop in a function](../reference/bqcvm.md#stop-in-a-function) with the debugger.
- [Which engines have it](../reference/bqcvm.md#which-engines-have-it): what other engines lack of what your mod calls.
- [Find what's wrong with a level](../mapping/looking.md).
