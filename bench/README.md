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
| `bqbench fuzz GMQCC QCVM [--fteqcc PATH]` | Writes random programs, compiles each with bqcc, gmqcc and fteqcc if it's given, and runs the results on both VMs. All of them have to print the same |
| `bqbench compilers --bqcc PATH [--qcc PATH] [--gmqcc PATH] [--fteqcc PATH] PROGS_SRC` | Times compilers on a game. `qcc`, id's compiler, has to write the same file as bqcc |
| `bqbench games DIR` | Plays every level of the games in a Quake folder, and checks that nothing goes wrong. See [below](#trying-the-engine-on-real-games) |
| `bqbench mutate COPY PACKAGE [--user PACKAGE]` | Changes a package in small ways, and says which changes no test notices. See [below](#what-the-tests-dont-notice) |
| `bqbench tables docs/reference/engines-quakec.md` | Writes the tables of [compat](../pkg/compat/README.md) into the page that shows them. Run it after a change to one of them |

`--runs N` says how often to time each, `--count N` how many programs to try and `--seed N` which to start from. When a program goes wrong, `fuzz` saves it as `seed-N.qc` in the current folder, says which line differs and stops with status 1.

`vm` and `compilers` print their tables in Markdown.

To see what a change does to the speed, `blood bench` needs none of the other programs. It has no `--lto`, so its times are those of an ordinary build, and only good to compare with each other. It times the VM, bqcc, [qc2b](../pkg/qc2b/README.md), a server, the reading and writing of a level, the drawing of a view and of a map, and the lists of what casts shadows:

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

`--save` writes down a fingerprint of the game after each thing that the player does. `--compare` says for each level when they first differ. Use the same seed for both. `--script FILE` then writes what the player did in one level, for [bqagent](../apps/bqagent/README.md).

### Joining other people's servers

If you have [FTEQW](https://github.com/fte-team/fteqw)'s server or [mvdsv](https://github.com/QW-Group/mvdsv), it can join those too:

```bash
./bqbench games ~/quake --fteqw ./fteqw-sv --mvdsv ./mvdsv --qwprogs qwprogs.dat
```

It starts each on this computer only, in a temporary folder with a copy of `id1`, and stops it at the end. FTEQW is joined once with QuakeWorld's protocol and once with Quake's. Every packet is held back for 50 ms, as on the way to a server far off. The player has to get in and move, and at least 85% of the places where the server puts them have to be within 2 units of where our side had foretold. `-k servers` leaves the levels out.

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

They have arithmetic, vectors, entities, text, fields that hold functions, `if`, `while`, `do`, calls and recursion. They stay away from what is known to differ:

- **Calls inside expressions.** Id's compiler lets one call overwrite another's result, and the rest don't.
- **Builtins that round.** gmqcc's VM works out `vlen` and `normalize` with less precision than bqcvm.
- **`remove`.** After it, gmqcc's VM gives the same entity to every `spawn`.
- **Division by most constants.** gmqcc multiplies by the inverse instead, so only powers of two come out the same.
- **`v * '1 1 1'`**, which gmqcc takes to be `v`, a vector.
- **Division by zero.** Quake's VM gives infinity, and gmqcc's gives zero.
- **`if` with a vector.** Id's compiler only looks at its `x`, and so does fteqcc with `-std=qcc`. gmqcc and bqcc look at all three parts.
- **Negative zero.** Quake's jumps count it as true, and gmqcc's VM counts it as false.

So a run without differences says nothing about these.
