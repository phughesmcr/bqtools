# bqbench

Measures [bqcc](../apps/bqcc/README.md) and [bqcvm](../apps/bqcvm/README.md) against other people's compilers and VMs for QuakeC. You only need it if you change one of them.

```bash
blood build bqbench.main
```

| Command | What it does |
|---|---|
| `bqbench vm QCVM` | Times bqcvm and gmqcc's VM on five small programs |
| `bqbench fuzz GMQCC QCVM [--fteqcc PATH]` | Writes random programs, compiles each with bqcc, gmqcc and fteqcc if it's given, and runs the results on both VMs. All of them have to print the same |
| `bqbench compilers --bqcc PATH [--qcc PATH] [--gmqcc PATH] [--fteqcc PATH] PROGS_SRC` | Times compilers on a game. `qcc`, id's compiler, has to write the same file as bqcc |

`--runs N` says how often to time each, `--count N` how many programs to try and `--seed N` which to start from. When a program goes wrong, `fuzz` saves it as `seed-N.qc` in the current folder, says which line differs and stops with status 1.

## What it measures against

None of them comes with this repository. `vm` and `compilers` need macOS or Linux, which report the time that a program spent. [gmqcc](https://github.com/graphitemaster/gmqcc) builds both its compiler and its VM:

```bash
make CXXFLAGS="-O3 -std=c++14 -ffp-contract=off" gmqcc qcvm
```

`-ffp-contract=off` matters on Apple silicon. Without it Clang joins a multiplication and an addition into one step that rounds once, and gmqcc then works out some constants differently from any VM. On a Mac, add `LDFLAGS=`, as its linker doesn't know the options in gmqcc's makefile.

[fteqcc](https://github.com/fte-team/fteqw) needs zlib. From `engine/qclib` in its source:

```bash
make qcc CC=cc CFLAGS="-Wall -O3"
```

That writes `fteqcc.bin`. Without `CFLAGS` its makefile compiles with no optimization, and the compiler takes half as long again.

Id's `qcc` is in [the source](https://github.com/id-Software/Quake-Tools) of its tools. From `qcc` there:

```bash
cc -O3 -w -std=gnu89 -o qcc qcc.c pr_lex.c pr_comp.c cmdlib.c
```

It reads the `progs.src` in the current folder, so `bqbench` gives each compiler its own copy of the game. The game's folder is only read.

## How it measures

- It counts the processor time that a program takes, as the system reports it: in its own code, and in the system itself, such as for memory and files.
- Each time is the fastest of 25 runs. They take turns, so a busy moment slows them all. Run it in the foreground, as a Mac may put work in the background on its slower cores, where the results differ.
- It also times a program that does nothing, and subtracts that. What's left is the work, without the start.
- bqcvm runs in a process of its own like the others, but it's `bqbench` again, with bqcvm's code in it. The `bqcvm` program may be a little faster or slower.
- gmqcc and fteqcc run with `-std=qcc`, for the language that a game for `qcc` is written in, and otherwise as they are. gmqcc then leaves most of its optimizations off. fteqcc has the ones on that it calls safe for debuggers. `-O0` would turn those off, but it's several times slower then, as temporary values no longer share space.

Before it times a program on two VMs, it checks that both give the same answer.

## What the random programs leave out

They have arithmetic, vectors, entities, text, fields that hold functions, `if`, `while`, `do`, calls and recursion. They stay away from what is known to differ:

- **Calls inside expressions.** Id's compiler, and so bqcc, lets one call overwrite another's result. gmqcc doesn't.
- **Builtins that round.** gmqcc's VM works out `vlen` and `normalize` with less precision than bqcvm.
- **`remove`.** After it, gmqcc's VM gives the same entity to every `spawn`.
- **Division by most constants.** gmqcc multiplies by the inverse instead, so only powers of two come out the same.
- **`v * '1 1 1'`**, which gmqcc takes to be `v`, a vector.
- **A vector multiplied by a part of itself**, as in `u = v * u_x`. fteqcc has the product written straight to `u`, and Quake's VM, and so bqcvm, reads `u_x` again after it has changed.
- **Division by zero.** Quake's VM gives infinity, and gmqcc's gives zero.
- **`if` with a vector.** Id's compiler, and so bqcc, only looks at its `x`. gmqcc looks at all three parts.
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
| [play.blood](play.blood) | Makes one program run on both VMs, which number their builtins differently |
