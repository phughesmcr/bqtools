# bqserver

Enough of a Quake server, around [bqcvm](../bqcvm/README.md), to run id Software's levels: monsters, physics, doors, weapons and a player. It draws nothing and plays no sound. What a player would see or hear comes out as events.

It's here as a test of the tools: a game that was compiled or translated should play the same as the original. It isn't a server to play on, and it has no saved games, cheats, translations or network.

```bash
blood build bqserver.main
```

| Command | What it does |
|---|---|
| `bqserver map FILE MAP [SECONDS]` | Runs a level without a player |
| `bqserver play FILE MAP [SCRIPT]` | Runs a level with a player that follows a script |
| `bqserver check FILE PAK [SECONDS]` | Runs every level in a PAK, several at once, and says which ones had faults |
| `bqserver compare A B MAP\|PAK [SECONDS [SCRIPT]]` | Says whether two programs play the same, and if not, where they first differ |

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

Lines without a time come first, as they run before the first level. A control with the wrong numbers stops the command, which says which line it is. Any other word is a command for the console, and one that nobody knows is printed, as a `play` or `compare` in which nothing moves may only have a misspelled script.

There is room for one player, or up to 16 after `maxplayers`, which has to come before the first level.

## Do two programs play the same?

`compare` plays a level with program `A` and with program `B` side by side, and compares them after every frame. The first difference ends the level. Here both are version 1.01 of id's game, but in `b.dat` an ogre's grenade does 41 damage instead of 40. There are no ogres on e1m1:

```text
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m1.bsp
e1m1                the same alone (185 events); the same with a player (2498 events)
$ bqserver compare a.dat b.dat pak0.pak:maps/e1m2.bsp
e1m2                the same alone (841 events); different with a player after 13.70 seconds, at time 5.80 on e1m2
  an event
    A  damage 27, saved 0, to entity 1 from '1728.2168 1439.9375 183.4332'
    B  damage 28, saved 0, to entity 1 from '1728.2168 1439.9375 183.4332'
bqserver: 0 of 1 levels play the same
```

Each level runs for `SECONDS` (300 by default) without a player, and again with one. That player follows `SCRIPT` to its end. Without a script it roams for `SECONDS`, fires every weapon, dies and starts over: see [cli/tour.blood](cli/tour.blood). The exit status is 0 if all levels are the same, and 1 if not. A level that neither program can start counts as not the same.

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

## As a library

```text
let server = Server.new(progs.Program.from_bytes(program)?)
let player = server.join("ranger", 0)?
let _ = server.enter_level("e1m1", Level.from_bytes(bsp)?)?
loop {
    server.set_input(player, Input { forward: 400.0 })?
    let failures = server.frame(0.05)?          // one server frame
    for event in server.take_events() { .. }    // sounds, text, particles, messages
    if server.request is .Some(request) { .. }  // load that level, and call `enter_level` again
}
```

[cli/session.blood](cli/session.blood) and [cli/play.blood](cli/play.blood) are a small host: about 150 lines, besides the code that finds files and reads scripts.

## Differences from Ironwail that can matter

- `random()` has a fixed seed, so runs repeat exactly.
- A fault in one entity's code is recorded and the level goes on. Ironwail ends the game.
- Unknown console variables are created when set.
- Client code (`csprogs.dat`) doesn't run, and builtins that only FTE or DarkPlaces have are faults, except `globalstat` and `particleeffectnum`, which do nothing.
- The `pause` command goes to the host.
