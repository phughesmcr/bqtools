# bqbench

Measures [bqcc](../apps/bqcc/README.md) and [bqcvm](../apps/bqcvm/README.md) against other people's compilers and VMs for QuakeC, tries the engine on real games, and says what the tests of a package don't notice. You only need it if you change something here.

```bash
blood build bqbench.main --lto full
blood build bqcc.main --lto full
```

The programs to download for a Mac and for Linux on ARM are built with `--lto full` too, and so was all that we timed for the figures in these docs. Those for x86-64 are built with `--lto thin`, which on a Ryzen was as fast to within a few hundredths in most of what `blood bench` times.

| Command | What it does |
|---|---|
| `bqbench vm QCVM [--rust-qcvm PATH]` | Times bqcvm and gmqcc's VM on five small programs, and the Rust crate `qcvm` if it's given |
| `bqbench fuzz GMQCC QCVM [--fteqcc PATH]` | Writes random programs, compiles each with bqcc as `--std=qcc` and as it does by itself, with gmqcc, and with fteqcc if it's given, and runs the results on both VMs. All of them have to print the same |
| `bqbench compilers --bqcc PATH [--qcc PATH] [--gmqcc PATH] [--fteqcc PATH] PROGS_SRC` | Times compilers on a game. `qcc`, id's compiler, has to write the same file as bqcc |
| `bqbench games DIR` | Plays every level of the games in a Quake folder, and checks that nothing goes wrong. See [below](#trying-the-engine-on-real-games) |
| `bqbench crowd MAP` | Fills a server with players on bad lines, and says what they cost it. See [below](#a-crowd-on-bad-lines) |
| `bqbench guns MAP` | Has players shoot on bad lines, and compares what they hear of their guns with what the server fired. See [below](#guns-on-bad-lines) |
| `bqbench mutate COPY PACKAGE [--user PACKAGE]` | Changes a package in small ways, and says which changes no test notices. See [below](#what-the-tests-dont-notice) |
| `bqbench tables docs/reference/engines-quakec.md` | Writes the tables of [compat](../pkg/compat/README.md) into the page that shows them. Run it after a change to one of them |

`--runs N` says how often to time each, `--count N` how many programs to try and `--seed N` which to start from. When a program goes wrong, `fuzz` saves it as `seed-N.qc` in the current folder, says which line differs and stops with status 1.

`vm` and `compilers` print their tables in Markdown.

To see what a change does to the speed, `blood bench` needs none of the other programs. It has no `--lto`, so its times are those of an ordinary build, and only good to compare with each other. It times the VM, bqcc without `--std`, [qc2b](../pkg/qc2b/README.md), a server, the reading and writing of a level, the drawing of a view and of a map, and the lists of what casts shadows:

```bash
blood bench --save before
```

Then make the change, and compare:

```bash
blood bench --compare before
```

## Trying the engine on real games

The tests of the packages use levels that they make themselves, so they need no game. If you have Quake, `bqbench games` tries the engine on that, and on all the mods beside it:

```bash
./bqbench games ~/quake
./bqbench games ~/quake -k id1/e1 --limit 60
```

`-k TEXT` takes only the levels and files that have the text in their name. `--limit N` begins nothing new after so many seconds. The games take turns, so a short run has something of each. `bqbench games --help` lists the other options.

In each level it takes a walk: it runs, turns, shoots, jumps and changes weapons, for 30 seconds of the game or as many as `--seconds N` says. `--seed N` gives another walk. A level fails if

- it doesn't load,
- the game's program ends with a fault, or the engine does,
- the same walk gives another game the second time, or
- the game goes on in another way after it was saved and loaded.

It reads the models in `maps`, reads each recording to its end, and turns each game's program into QuakeC and back, which has to give the same. `--quakec PROGS_SRC` does that with a game's source as well.

Each failure is shown in full when it happens, and each game gets a line when it's done. What a game's program does wrong by itself, such as asking for a string that isn't there, counts as a warning. The exit status is 1 if anything failed. Nothing in the folder is changed.

### Comparing two versions, or two computers

```bash
./bqbench games ~/quake --save before.txt
./bqbench games ~/quake --compare before.txt
```

`--save` writes down a fingerprint of the game after each thing that the player does. `--compare` says for each level when they first differ. Use the same `--seed` and `--seconds` for both. The exit status is 1 if any level differs, or if only one of the two runs has it, as can happen with `--limit`. Levels that `-k` leaves out of this run don't count. `--script FILE` then writes what the player did in one level, for [bqagent](../apps/bqagent/README.md).

### Joining other people's servers

If you have [FTEQW](https://github.com/fte-team/fteqw)'s server or [mvdsv](https://github.com/QW-Group/mvdsv), it can join those too:

```bash
./bqbench games ~/quake --fteqw ./fteqw-sv --mvdsv ./mvdsv --qwprogs qwprogs.dat
```

It starts each on this computer only, in a temporary folder with a copy of `id1`, and stops it at the end. FTEQW is joined once with QuakeWorld's protocol and once with Quake's. Every packet is held back for 50 ms, as on the way to a server far off. The player has to get in and move, and at least 85% of the places where the server puts them have to be within 2 units of where our side had foretold. `-k servers` leaves the levels out.

## A crowd on bad lines

`bqbench crowd` has 16 players roam, jump and fire on a server for an hour. Half of them join by QuakeWorld's protocol and half by Quake's. Of the packets, 5% get lost each way, and the others take 50 ms. The level starts over every ten minutes, so everybody also has to load one on such a line.

```bash
./bqbench crowd maps/lqdm5.bsp
```

In LQDM5 of LibreQuake everybody stayed for the hour, and each player got and sent this much on average:

| Protocol | Gets | | Sends | |
|---|---|---|---|---|
| QuakeWorld | 15,537 bytes/s | 42 packets/s | 2,127 bytes/s | 71 packets/s |
| Quake | 35,605 bytes/s | 74 packets/s | 1,985 bytes/s | 74 packets/s |

On a Ryzen 9 9900X with nothing else to do, the server needed 2.1% of a core's time in a run of 15 minutes. A frame took 0.27 ms, one in a hundred over 0.51 ms, and the longest 5.1 ms. The memory was 25 MB after a minute and 35 MB after the hour. It grew when the level started over, and not in between.

- **The server and the players are in one program.** Each has a socket, and the packets go through the system, but only on this computer. Each player's end loses packets and holds them back, in both directions.
- **The hour isn't one on the wall.** The clock goes on by a frame as soon as all are done with the last, so it takes some minutes.
- **The times are the server's alone.** It reads what came in, runs the game, and sends what there is to see, 72 times a second. The memory is that of the server and all 16 players.
- **The bytes are what's in the packets.** UDP and IP put 28 more before each. A player of QuakeWorld's protocol gets as much as their `rate` says, and by default that's 20,000 bytes a second. Quake's protocol has no such setting.
- **The same `--seed` gives much the same game**, and not the very same. Three runs of 200 seconds differed by up to 8% in the bytes that a player gets.

If somebody can't stay, it says so and ends with status 1. `--players`, `--seconds`, `--loss` and `--delay` change what it tries.

## Guns on bad lines

`bqbench guns` has players run, turn, change weapons and shoot at each other. Each of them is the whole of bqplay but for the window, the speakers and the network. It notes each shot that the server fired and each that the player heard, and when. Packets take 75 ms one way, and 5% get lost each way.

```bash
./bqbench guns id1/PAK0.PAK:maps/e1m1.bsp --players 2 --seconds 240
```

This is from `--seed 1` to `8` of each, with two players. Quake's level is `e1m1`, and the mods are played together:

| Game | Shots | With the key | Late | Twice | Missing | Never fired |
|---|---|---|---|---|---|---|
| Quake, together | 10,664 | 99.86% | 0.13% | 0 | 0.01% | 0.83% |
| Quake, against each other | 9,669 | 99.42% | 0.52% | 0 | 0.06% | 0.46% |
| Alkaline 1.2, `start` | 6,455 | 95.00% | 4.85% | 0 | 0.15% | 0.09% |
| Alkaline 1.2, `alk_caustic` | 7,718 | 89.31% | 9.91% | 2 | 0.78% | 0.71% |
| Arcane Dimensions, `start` | 3,452 | 99.30% | 0.20% | 0 | 0.49% | 1.36% |
| Arcane Dimensions, `ad_tfuma` | 10,772 | 99.18% | 0.33% | 0 | 0.48% | 0.98% |
| Quake, together, with `cl_predict_weapons 0` | 10,583 | 0% | 94.82% | 0 | 5.18% | 0 |

- **"Late" are those that the player heard only once the server said so**, as all are without this.
- **"Never fired" are shots that the player heard and that weren't any**: they had just been killed, had other ammunition than their machine knew, or hit somebody with the axe where it took them to hit the wall.
- **Without it, a shot is missing if the packet with it got lost.** With it, the player has heard it long before.
- **It costs each player about 440 bytes a second more to send**, and up to 150 more to get. Their machine works 0.01 ms longer for a picture on a Ryzen 9 9900X.

`--loss`, `--row`, `--delay`, `--sway` and `--deathmatch` change the game, and `--command` is what each player types first. It only measures, so its exit status is 0 whatever the players heard.

## What its tests do

`blood test bench` makes up programs too, and needs no other tools. [One test](transpiled_tests.blood) turns games in Blood into QuakeC, [another](translated_tests.blood) turns QuakeC into Blood, and [a third](round_trip_tests.blood) compiles QuakeC and turns that back into source. Before and after, a program has to print the same.

## What the tests don't notice

`bqbench mutate` makes one small change after another to a package of Blood, any package in any workspace, and runs the tests after each. `<` becomes `<=`, a number is one less, a condition turns round, or a statement goes. It names each change with which all tests still pass:

```bash
git worktree add ../copy
bqbench mutate ../copy pkg/words --user pkg/quakec --count 50 --seed 1
```

It prints, for example:

```
pkg/bsp/portals.blood:78:33: `1` became `(1 - 1)`
```

Then read each: the code may do the same as before, it may not matter, or a test is missing. `--user` names a package that uses this one, whose tests may notice too. The same `--seed` tries the same changes.

It writes into the copy, and puts each file back afterwards, unless it's stopped halfway. A changed program may do anything that the tests can, such as delete the wrong file or use up all memory, so have it run where that does no harm if your tests use more than a file system in memory.

## What it measures against

None of them comes with this repository. `vm` and `compilers` need macOS or Linux, which report the time that a program spent. [gmqcc](https://github.com/graphitemaster/gmqcc) builds both its compiler and its VM:

```bash
make CXXFLAGS="-O3 -std=c++14 -ffp-contract=off" gmqcc qcvm
```

`-ffp-contract=off` matters on Apple silicon. Without it Clang joins a multiplication and an addition into one step that rounds once, and gmqcc then works out some constants differently from any VM. On a Mac, add `LDFLAGS=`, as its linker doesn't know the options in gmqcc's makefile.

The Rust crate [qcvm](https://crates.io/crates/qcvm) is no relation of gmqcc's VM or of [this repository's](../pkg/qcvm/README.md), though all three have the same name. [rust-qcvm](rust-qcvm/src/main.rs) is a small program around it, with the builtins and entities that it leaves to its user:

```bash
cargo build --release --manifest-path bench/rust-qcvm/Cargo.toml
```

That writes `bench/rust-qcvm/target/release/rust-qcvm`. It uses version 0.7.0.

[fteqcc](https://github.com/fte-team/fteqw) needs zlib. From `engine/qclib` in its source:

```bash
make qcc CC="cc -flto" CFLAGS="-Wall -O3 -ffp-contract=off"
```

That writes `fteqcc.bin`. Without `-O3` its makefile compiles with no optimization. `-flto` does for it what `--lto full` does for bqcc, and saves it a sixth of the time. gmqcc's compiler gains a hundredth from that, its VM gets slower and id's compiler doesn't gain, so they go without. `-ffp-contract=off` is there for the same reason as with gmqcc.

Id's `qcc` is in [the source](https://github.com/id-Software/Quake-Tools) of its tools. From `qcc` there:

```bash
cc -O3 -w -std=gnu89 -o qcc qcc.c pr_lex.c pr_comp.c cmdlib.c
```

It reads the `progs.src` in the current folder, so `bqbench` gives each compiler its own copy of the game. The game's folder is only read.

## How it measures

- It counts the processor time that a program takes, as the system reports it, in its own code and in the system.
- Each time is the fastest of 25 runs. They take turns, so a busy moment slows them all. Run it in the foreground, as a Mac may put work in the background on its slower cores, where the results differ.
- bqcc uses every core by itself, which takes less time to wait for and more processor time. To compare one core with one core, set `BLOOD_THREADS=1`.
- It also times a program that does nothing, and subtracts that.
- bqcvm runs in a process of its own like the others, but it's `bqbench` again, with bqcvm's code in it. The `bqcvm` program may be a little faster or slower.
- The Rust crate is timed twice: as an interpreter, which is what it does by default, and with its JIT, which compiles the program to machine code first. The JIT's times include that, which is 1 to 6 ms here. `rust-qcvm` lets it look each builtin up only once, and leaves its cache for entities off, as that makes these programs slower.
- All three run with `--std=qcc`, or `-std=qcc`, for the language that a game for `qcc` is written in, and otherwise as they are. gmqcc then leaves most of its optimizations off. fteqcc has the ones on that it calls safe for debuggers. `-O0` would turn those off, but it's several times slower then, as temporary values no longer share space.

Before it times a program, it checks that every VM gives the same answer.

## What the random programs leave out

They have arithmetic, vectors, entities, text, fields that hold functions, `if`, `while`, `do`, calls and recursion, in what means the same in every dialect. So gmqcc compiles them with `-std=gmqcc`, fteqcc with `-std=qcc`, and bqcc both ways. They stay away from what is known to differ:

- **Calls inside expressions.** Id's compiler lets one call overwrite another's result, and the rest don't.
- **Builtins that round.** gmqcc's VM works out `vlen` and `normalize` with less precision than bqcvm.
- **`remove`.** After it, gmqcc's VM gives the same entity to every `spawn`.
- **Division by most constants.** gmqcc multiplies by the inverse instead, so only powers of two come out the same.
- **`v * '1 1 1'`**, which gmqcc takes to be `v`, a vector.
- **Division by zero.** Quake's VM gives infinity, and gmqcc's gives zero.
- **`if` with a vector.** Id's compiler only looks at its `x`, and so do bqcc with `--std=qcc` and fteqcc with `-std=qcc`. gmqcc looks at all three parts, and so does bqcc by itself.
- **Negative zero.** Quake's jumps count it as true, and gmqcc's VM counts it as false.

So a run without differences says nothing about these.
