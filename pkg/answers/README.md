# answers

What other programs make of our own QuakeC and maps, and tests that ours make the same of them.

Most of our tests know what's right from us, so a mistake about Quake can be in the code and in its test. The text files here come from programs that others wrote:

| | Version | What it did |
|---|---|---|
| [FTEQW](https://github.com/fte-team/fteqw) | `f09ac7c`, the dedicated server | Ran the programs, moved the players, sent the packets |
| [Quake](https://github.com/id-Software/Quake) | `bf4ac42`, id's own dedicated server | Moved a player by Quake's physics |
| fteqcc | From the same source | Compiled the QuakeC |
| [ericw-tools](https://github.com/ericwa/ericw-tools) | 2.0.0-alpha11 | Built the levels: `qbsp`, `vis` and `light -extra` |

It works the same way almost everywhere. A program in QuakeC prints a line for each thing it finds out. Those lines are in the repository as fteqcc, ericw-tools, FTEQW and id's server gave them. The tests build the same program and the same map with our tools, run them in our server, and want the same lines. No test starts another program, or needs files from a game.

| | Question | Answer | Lines |
|---|---|---|---|
| QuakeC | `quakec/corners.qc`, compiled for all engines and for FTEQW | `corners.txt` | 207 |
| | `quakec/whole.qc`: whole numbers, 64 bits, pointers, `sprintf` | `whole.txt` | 100 |
| Levels | `level/level.qc` in `course.map`: what's solid, where boxes stop, who sees whom, how large models are, what the entities say | `course.txt` | 210 |
| | `level/around.qc` in the levels of [hop](../../examples/hop/README.md) and [horde](../../examples/horde/README.md): where a player stops, all around each entity | `hop.txt`, `arena.txt` | 746 |
| | `level/brightness.qc`: how bright the floors are, within 2 of 255 | `brightness.txt` | 58 |
| Players | `moves/moves.qc`: walls, stairs, slopes, water, a lift, a pad, jumps, rocket jumps, a grenade, within 0.03 units | `moves.txt` | 318 |
| | `moves/steps.qc`: steps by QuakeWorld's physics, within 0.01 units | `steps.txt` | 148 |
| Network | `wire/wire.qc`: what a program did in each turn | `wire.txt` | 45 |

For the network, two players and the server took down one game while it ran, in three protocols. These are recordings, under a name of their own as they come from no game:

- `wire/nq.wire` is a `.dem` in Quake's protocol, 5 KB.
- `wire/qw.wire` is a `.qwd` in QuakeWorld's, 7 KB.
- `wire/game.wire` is an `.mvd`, 4 KB, by FTEQW's `mvdrecord`.

The tests read each with [netclient](../netclient/README.md), and look for what `wire.txt` says: places, speeds, health, sounds, messages, names and frags.

## Where they differ

- **Three lines of `corners.txt`** aren't ours. `quakec_tests.blood` has them, and why. fteqcc is wrong in two, and in the third FTEQW's answer is right but could be another number.
- **In an `.mvd`, FTEQW puts players between two frames**, so the tests only want them on the way from one turn to the next.
- **FTEQW's dedicated server knows no light.** Our server read what ericw-tools' `light` wrote.
- **A trace can end up to a 32nd of a unit sooner** at a wall than in id's engine. So 10 of the 318 lines of `moves.txt` differ from ours by 0.02 units.
- **id's server has no `print` and no `sprintf`**, so ours to ask has both, and takes its player's controls from a file. It isn't in the repository.
- **A jump out of the water** sets `teleport_time`, and FTEQW may round it to just after the present, so the player never does it again. `steps.qc` clears it.

## Make them again

After a change to a program or map here, ask again. `moves.txt` isn't among it, as that takes id's server:

```bash
ERICW=FOLDER sh pkg/answers/make/levels.sh LEVELS
FTEQCC=PROGRAM FTEQW=PROGRAM sh pkg/answers/make/answers.sh LEVELS
```

`LEVELS` is a folder for what the first one builds and the second one reads. `bqbsp`, `bqpack` and `bqserver` have to be on the `PATH`. The second takes about three minutes, listens on 127.0.0.1 only, and needs Python 3 for the two players. All texts come out the same each time. The recordings don't, as the players join at another moment, and `wire.txt` goes with them.

Then look at the difference before you keep it: `git diff pkg/answers`.
