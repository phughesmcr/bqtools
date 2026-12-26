# bqbench

Measures [bqcc](../apps/bqcc/README.md) and [bqcvm](../apps/bqcvm/README.md) against other people's compilers and VMs for QuakeC. You only need it if you change one of them.

```bash
blood build bqbench.main
```

| Command | What it does |
|---|---|
| `bqbench vm QCVM [--rust-qcvm PATH]` | Times bqcvm and gmqcc's VM on five small programs, and the Rust crate `qcvm` if it's given |
| `bqbench fuzz GMQCC QCVM [--fteqcc PATH]` | Writes random programs, compiles each with bqcc, gmqcc and fteqcc if it's given, and runs the results on both VMs. All of them have to print the same |
| `bqbench compilers --bqcc PATH [--qcc PATH] [--gmqcc PATH] [--fteqcc PATH] PROGS_SRC` | Times compilers on a game. `qcc`, id's compiler, has to write the same file as bqcc |

`--runs N` says how often to time each, `--count N` how many programs to try and `--seed N` which to start from. When a program goes wrong, `fuzz` saves it as `seed-N.qc` in the current folder, says which line differs and stops with status 1.

`vm` and `compilers` print their tables in Markdown.

To see what a change does to the speed, `blood bench` needs none of the other programs. It times the five programs on the VM, compiles them with bqcc, translates a game with [qc2b](../apps/qc2b/README.md), asks a server what a player sees, reads and writes a big level, draws a hall with sharp and with smooth textures and light on one core, and draws the terminal client's map, all in one process:

```bash
blood bench --save before
```

Then make the change, and compare:

```bash
blood bench --compare before
```

The game that `qc2b` gets is made of 50 kinds of monsters that find and hurt each other. Working out what each one's fields can hold once took 25 seconds for a real game, and nothing here showed it. That's what this is for.

## What it measures against

None of them comes with this repository, though it has the few lines of Rust that run the crate `qcvm`. `vm` and `compilers` need macOS or Linux, which report the time that a program spent. [gmqcc](https://github.com/graphitemaster/gmqcc) builds both its compiler and its VM:

```bash
make CXXFLAGS="-O3 -std=c++14 -ffp-contract=off" gmqcc qcvm
```

`-ffp-contract=off` matters on Apple silicon. Without it Clang joins a multiplication and an addition into one step that rounds once, and gmqcc then works out some constants differently from any VM. On a Mac, add `LDFLAGS=`, as its linker doesn't know the options in gmqcc's makefile.

The Rust crate [qcvm](https://crates.io/crates/qcvm) is no relation of gmqcc's VM or of [this repository's](../pkg/qcvm/README.md), though all three have the same name. [rust-qcvm](rust-qcvm/src/main.rs) is a small program around it, with the builtins and entities that it leaves to its user:

```bash
cargo build --release --manifest-path bench/rust-qcvm/Cargo.toml
```

That writes `bench/rust-qcvm/target/release/rust-qcvm`. It uses version 0.7.0. Version 0.3.0 can't be timed, as it never finishes loading a program: `StringTable::new` loops for ever.

[fteqcc](https://github.com/fte-team/fteqw) needs zlib. From `engine/qclib` in its source:

```bash
make qcc CC=cc CFLAGS="-Wall -O3 -ffp-contract=off"
```

That writes `fteqcc.bin`. Without `-O3` its makefile compiles with no optimization, and the compiler takes half as long again. `-ffp-contract=off` is there for the same reason as with gmqcc.

Id's `qcc` is in [the source](https://github.com/id-Software/Quake-Tools) of its tools. From `qcc` there:

```bash
cc -O3 -w -std=gnu89 -o qcc qcc.c pr_lex.c pr_comp.c cmdlib.c
```

It reads the `progs.src` in the current folder, so `bqbench` gives each compiler its own copy of the game. The game's folder is only read.

## How it measures

- It counts the processor time that a program takes, as the system reports it: in its own code, and in the system itself, such as for memory and files.
- Each time is the fastest of 25 runs. They take turns, so a busy moment slows them all. Run it in the foreground, as a Mac may put work in the background on its slower cores, where the results differ.
- bqcc uses every core by itself, which takes less time to wait for and more processor time. To compare one core with one core, set `BLOOD_THREADS=1`.
- It also times a program that does nothing, and subtracts that. What's left is the work, without the start.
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

## The files

| File | |
|---|---|
| [main.blood](main.blood), [commands.blood](commands.blood) | The command line |
| [vm.blood](vm.blood), [programs.blood](programs.blood) | `bqbench vm`, and what it runs |
| [fuzz.blood](fuzz.blood), [random_program.blood](random_program.blood) | `bqbench fuzz`, and what writes its programs |
| [compilers.blood](compilers.blood) | `bqbench compilers` |
| [timing.blood](timing.blood) | Runs other programs and measures them |
| [benches_tests.blood](benches_tests.blood) | What `blood bench` times |
| [views.blood](views.blood) | Makes the level on which `blood bench` times `Server.view` |
| [levels.blood](levels.blood) | Makes the level that `blood bench` reads and writes |
| [halls.blood](halls.blood) | Makes the level that `blood bench` draws |
| [zoo.blood](zoo.blood) | Writes the game that `blood bench` translates |
| [play.blood](play.blood) | Makes one program run on every VM, though they number their builtins differently |
| [rust-qcvm](rust-qcvm/src/main.rs) | Runs a program on the Rust crate `qcvm`. It's in Rust, and `blood` leaves it alone |
