# bqcc

A QuakeC compiler. It takes id's language and writes `progs.dat` the way id's compiler, `qcc`, does. It also takes a game written in Blood, which [b2qc](../b2qc/README.md) writes as QuakeC first.

```bash
blood build bqcc.main
```

| Command | What it does |
|---|---|
| `bqcc` | Compiles `progs.src` in the current folder |
| `bqcc path/to/progs.src` | Compiles what it lists, to where it says |
| `bqcc a.qc b.qc` | Compiles these files, in order, to `progs.dat` |
| `bqcc a.blood b.blood` | Compiles the game that these files make up, to `progs.dat` |

`-o FILE` puts the program somewhere else.

## How close it is to qcc

For versions 1.01 and 1.06 of Quake's own QuakeC, it writes the same file as `qcc`, byte for byte.

It differs from `qcc` on purpose in three ways, which those don't run into:

- A call copies each argument as three words, even a float, and `qcc` can end the globals before the third. `bqcc` adds the missing words, because [bqcvm](../bqcvm/README.md) refuses a program that reads past the end.
- It refuses a parameter with a global's name, which `qcc` quietly reads as the global. It also refuses a ninth parameter, which a program has no place for, and the builtin `#0`, which `qcc` makes a function that does nothing.
- It takes a few things that `qcc` refuses: an empty block, a field or a call right after a call, and `a -1`.

It keeps `qcc`'s quirks too. For one, a function keeps its parameters safe from recursion only if it has a `local` statement.

## Speed

Compiling version 1.06 of Quake's QuakeC, with each compiler's own work timed and nothing else:

| | |
|---|---|
| bqcc | 7.0 ms |
| [gmqcc](https://github.com/graphitemaster/gmqcc) | 21.0 ms |
| `qcc` | 54.4 ms |

These are from an Apple M4 Pro, with the other two built with `-O3`. They don't do the same work: gmqcc optimizes a little, and its program is smaller. [`rivals compilers`](../rivals/README.md) measures them again.

## What it doesn't take yet

- Blood and QuakeC in one program. A game in Blood declares the builtins that it calls, which other files would too.
- The extensions of later compilers, such as `fteqcc`: a preprocessor, `+=`, locals without `local`, `switch`, and builtins known by name (`#0:name`). The QuakeC of the 2021 re-release needs them.

## The files

| File | |
|---|---|
| [blood.blood](blood.blood) | Gets a game in Blood from [b2qc](../b2qc/README.md) |
| [compile.blood](compile.blood) | Turns the syntax tree from [quakec](../../pkg/quakec/README.md) into a program |
| [opcode.blood](opcode.blood) | Which opcode does what, for each type |
| [crc.blood](crc.blood) | The checksum that tells an engine which globals and fields a program has |
| [main.blood](main.blood) | The command |
