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

For versions 1.01 and 1.06 of Quake's own QuakeC, it writes the same file as `qcc`, byte for byte. It does for Mission Pack 1 too, which needs a `qcc` with larger tables. Version 1.06 even comes out as the `progs.dat` that id shipped, once a typo is back that [this copy of the source](https://github.com/maddes-b/QuakeC-releases) corrects: Quake says "chagnelevel trigger doesn't have map".

These are the differences we know of, and none of those games runs into them.

What both take, but `bqcc` compiles differently:

- A call copies each argument as three words, even a float, and `qcc` can end the globals before the third. `bqcc` adds the missing words, because [the VM](../../pkg/qcvm/README.md) refuses a program that reads past the end.
- After a field that's only read, as in `self.h; a = b;` or `self.h && a = b;`, `qcc` can lose the assignment. `bqcc` doesn't.
- With a call on each side of an operator, `qcc` takes both to have the second one's type. So in `if (f() * v())`, with a float and a vector, it multiplies two vectors. `bqcc` goes by the type that each has.
- A string with a value outside a function, such as `string s = "one";`, works. `qcc` gives it an address where there's no text.

What `qcc` takes and `bqcc` refuses:

- A parameter with a global's name, which `qcc` reads as the global, or two parameters with one name.
- A variable with the name of a vector's part, as in `float org_x; vector org;`. `qcc` gives such a vector too few words.
- An assignment to something that isn't a variable or a field, such as `a + b = 2;` or `1 = 2;`.
- A variable as another's first value, as in `float x = y;`. `qcc` uses the last constant it read.
- The builtin `#0`, which `qcc` makes a function that does nothing, and `#-1`, which it makes one that starts at the program's first statement.
- A `$frame` line inside a function or a declaration.
- A string compared with a number, where both come from calls, as in `s() == f()`.
- A thousand operators in a row, or anything else that nests that deep.
- A byte above 127 outside a string or a comment, which `qcc` skips like a space.
- The name `IMMEDIATE`, which `qcc` gives its own constants.

What `bqcc` takes and `qcc` refuses:

- An empty block, a field or a call right after a call, and `a -1`.
- `dprint(")")`, where `qcc` takes the string for the bracket itself.
- The part of a vector field, such as `origin_x`, as an argument that has to be a `.float`, or declared again as one.
- A product of a float and a vector that both come from calls, assigned to a vector, as in `a = f() * v();`.
- `void(float x, void(float a) then) f`, where `qcc` calls the first parameter `a`, and doesn't know `x`.
- A path in `progs.src` with a bracket, a brace, a colon or a single quote, where `qcc` ends it.

It keeps `qcc`'s quirks too. For one, a function keeps its parameters safe from recursion only if it has a `local` statement.

## Speed

Compiling version 1.06 of Quake's QuakeC, in processor time, without what each compiler takes to start:

| | |
|---|---|
| bqcc | 6.4 ms |
| [fteqcc](https://github.com/fte-team/fteqw) | 19.0 ms |
| [gmqcc](https://github.com/graphitemaster/gmqcc) | 22.0 ms |
| `qcc` | 54.0 ms |

These are from an Apple M4 Pro, with the other three built with `-O3`. They don't do the same work: fteqcc and gmqcc optimize a little, and their programs are smaller. [`bqbench compilers`](../../bench/README.md) measures them again.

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
