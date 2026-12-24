# rivals

Measures [bqcc](../bqcc/README.md) and [bqcvm](../bqcvm/README.md) against other people's compilers and VMs for QuakeC. You only need it if you change one of them.

```bash
blood build rivals.main
```

| Command | What it does |
|---|---|
| `rivals vm QCVM` | Times bqcvm and gmqcc's VM on five small programs |
| `rivals fuzz GMQCC QCVM` | Writes random programs, compiles each with bqcc and with gmqcc, and runs both results on both VMs. All four have to print the same |
| `rivals compilers [--qcc PATH] [--gmqcc PATH] PROGS_SRC` | Times compilers on a game. `qcc`, id's compiler, has to write the same file as bqcc |

`--runs N` says how often to time each, `--count N` how many programs to try and `--seed N` which to start from. When a program goes wrong, `fuzz` saves it as `seed-N.qc` in the current folder, says which line differs and stops with status 1.

## The rivals

None of them comes with this repository. `vm` and `compilers` need macOS or Linux, which report the time that a program spent. [gmqcc](https://github.com/graphitemaster/gmqcc) builds both its compiler and its VM:

```bash
make CXXFLAGS="-O3 -std=c++14 -ffp-contract=off" gmqcc qcvm
```

`-ffp-contract=off` matters on Apple silicon. Without it Clang joins a multiplication and an addition into one step that rounds once, and gmqcc then works out some constants differently from any VM. On a Mac, add `LDFLAGS=`, as its linker doesn't know the options in gmqcc's makefile.

Id's `qcc` is in the source that id released with its QuakeC. It reads the `progs.src` in the current folder, so `rivals` gives each compiler its own copy of the game. The game's folder is only read.

## How it measures

- It counts the processor time that a program spends in its own code, as the system reports it. Time in the system itself, such as reading files, isn't in it.
- Each time is the fastest of 25 runs. The rivals take turns, so a busy moment slows them all.
- It also times a program that does nothing, and subtracts that. What's left is the work, without the start.
- bqcc and bqcvm run in a process of their own like the others, but it's `rivals` again, with their code in it. The `bqcc` and `bqcvm` programs may be a little faster or slower.
- gmqcc runs with its default options, which leave most of its optimizations off.

Before it times a program on two VMs, it checks that both give the same answer.

## What the random programs leave out

They have arithmetic, vectors, entities, text, `if`, `while`, calls and recursion. They stay away from what is known to differ:

- **Calls inside expressions.** Id's compiler, and so bqcc, lets one call overwrite another's result. gmqcc doesn't.
- **Builtins that round.** gmqcc's VM works out `vlen` and `normalize` with less precision than bqcvm.
- **`remove`.** After it, gmqcc's VM gives the same entity to every `spawn`.
- **Division by most constants.** gmqcc multiplies by the inverse instead, so only powers of two come out the same.
- **`v * '1 1 1'`**, which gmqcc takes to be `v`, a vector.
- **Negative zero.** Quake's jumps count it as true, and gmqcc's VM counts it as false.

So a run without differences says nothing about these.

## The files

| File | |
|---|---|
| [main.blood](main.blood), [commands.blood](commands.blood) | The command line |
| [vm.blood](vm.blood), [programs.blood](programs.blood) | `rivals vm`, and what it runs |
| [fuzz.blood](fuzz.blood), [random_program.blood](random_program.blood) | `rivals fuzz`, and what writes its programs |
| [compilers.blood](compilers.blood) | `rivals compilers` |
| [timing.blood](timing.blood) | Runs other programs and measures them |
| [play.blood](play.blood) | Makes one program run on both VMs, which number their builtins differently |
