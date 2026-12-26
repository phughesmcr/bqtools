# bqcc

A QuakeC compiler. It compiles as [`fteqcc`](https://www.fteqcc.org) does, which the 2021 re-release and many mods are written for, or byte for byte as id's own compiler, `qcc`. It also compiles a game written in Blood, by way of [b2qc](../b2qc/README.md).

```bash
blood build bqcc.main
./bqcc examples/hello/progs.src -o hello.dat
```

| Command | What it does |
|---|---|
| `bqcc` | Compiles `progs.src` in the current folder |
| `bqcc path/to/progs.src` | Compiles the files that it lists. Its first line says where the program goes |
| `bqcc path/to` | Compiles the `progs.src` in that folder, or else the game in its Blood files |
| `bqcc server csqc/csprogs.src` | Compiles several programs at once. If one is wrong, the others are still written |
| `bqcc a.qc b.qc` | Compiles these files, in order, to `progs.dat` |
| `bqcc a.blood b.blood` | Compiles the game in these Blood files, to `progs.dat` |
| `bqcc lsp` | Tells [an editor](#in-an-editor) what's wrong, as you type. For a folder of that name, write `./lsp` |

| Option | |
|---|---|
| `-o FILE` | Puts the program somewhere else. A `#pragma sourcefile` then changes nothing |
| `--std=qcc`, `--std=hcc` | Compiles as `qcc` does, or [HexenC](#hexen-ii). The default is `--std=fteqcc` |
| `-F FLAG`, `-F no-FLAG` | Turns one of `fteqcc`'s flags on or off |
| `-T ENGINE` | [The engine](LANGUAGE.md#what-only-fteqw-runs) that the program is for: `id`, which is any, `fte`, or [`hexen2`](#hexen-ii) |
| `-D NAME`, `-D NAME=VALUE` | Defines a macro |
| `-I FOLDER` | Looks in this folder too for files that the source names |
| `-W CODE`, `-W no-CODE`, `-W error-CODE` | Gives [a warning](#warnings), or doesn't, or refuses the program for it |
| `-O1`, `-O2`, `-O3` | Leaves out the names that no engine looks up, so the file is smaller. All three mean the same, and the program plays the same |
| `-g` | For debugging. Writes `progs.lno`, which has the line of each statement, for [bqcvm](../bqcvm/README.md) and FTEQW. The program also stops at [an index past the end](LANGUAGE.md#an-index-past-the-end) of an array |
| `--json` | Says [what's wrong as JSON](#for-other-programs), on standard output |

A script that calls `fteqcc` needs little change: `-src FOLDER` and `-srcfile FILE` are just `bqcc FOLDER` and `bqcc FILE`, and `-std=` has two dashes. `-O` takes a number, not the name of an optimisation.

[LANGUAGE.md](LANGUAGE.md) lists the QuakeC that bqcc takes, and how it differs from `fteqcc` and `qcc`.

A game that runs can also [take each change at once](../../PLAYING.md#for-those-who-write-mods), without a program on the disk. For that, `bqcc.Recipe` compiles in the process of an app.

## In an editor

`bqcc lsp` speaks the [Language Server Protocol](https://microsoft.github.io/language-server-protocol/). In an editor that knows it, you get:

- mistakes and warnings in every file of the program, as you type
- a name's type, value and comment, and where it's defined and used
- the names of a file and of the whole program
- completion

bqcc looks for the `progs.src` that lists your file: in its folder, in the folders above, and in the folder that's open. If there are several, it checks them all. To choose, name the programs: `bqcc lsp src/progs.src`. The options of `bqcc` work here too, as in `bqcc lsp --std=hcc`. It writes no files. It can't rename, format or debug.

[EDITORS.md](EDITORS.md) sets up Neovim, Helix and VS Code.

### For other programs

With `--json`, each mistake and warning is a line on standard output:

```json
{"severity":"error","file":"src/ai.qc","line":4,"column":8,"message":"`=` doesn't take `float` and `string`"}
```

`file` is the path from the current folder. Lines and columns start from 1, and columns count bytes. A warning also has its `code`. A mistake that's in no file has only `severity` and `message`. The exit code is the same as without `--json`.

## Two kinds of QuakeC

`--std=fteqcc` is the default. `--std=qcc` is for old code that relies on how id's compiler did things:

| | `--std=fteqcc` | `--std=qcc` |
|---|---|---|
| `f() - g()` | Is what it says | Is always zero: the second call overwrites the first one's result |
| `f(1, g(2))` | Is what it says | Passes 2 twice, for the same reason |
| A function that calls itself | Keeps its parameters, locals and temporaries | Keeps its parameters and locals if it has a `local` statement |
| `self.enemy = f()` | Sets the field of what `self` is after the call | Of what it was before |
| `local float x = 1;` | Sets `x` each time | Makes a constant |
| `$frame` names | Are known in later files too | Are known in their own file |
| A local with a global's name | Is a variable of its own | Is the global |
| `float count = 3;`, then `count = 10;` | Changes `count` | Makes a 10 of each later `3` too |
| `&&` and `\|\|` | Take numbers, vectors, strings, entities and functions | Take numbers |
| `f(1)`, where `f` takes more, without defaults | The others are zero | Is refused |

These flags change what the code means. `--std=qcc` starts with the first five off:

| Flag | Default | What it does |
|---|---|---|
| `ifvector` | on | `if (v)` is true for a vector when any part of it isn't zero, and not only its `x` |
| `vectorlogic` | on | `&&` and `\|\|` take a vector the same way |
| `ifstring` | off | `if (s)` is false for text that's empty, and not only for a string that was never set |
| `iffloat` | off | `if (x)` is false for -0, as it always is in a program for FTEQW |
| `lo` | off | `&&` and `\|\|` leave out their right side when the left one settles the answer |
| `subscope` | off | A local belongs to the block that it's declared in. Otherwise it's there from then on |
| `autoproto` | on | A global can be used before it's declared, unless it's an array. `fteqcc` has this off |
| `lax` | off | A value of one type does where another is wanted, as in `string s = 3;`, [with a warning](LANGUAGE.md#mistakes-that-fteqcc-lets-through) |

`#pragma flag enable NAME` and `#pragma flag disable NAME` do the same from that line on.

Quake's own code, both mission packs, *Capture the Flag*, *Dimension of the Machine*, `mg3` and [Copper](http://www.lunaran.com/copper/) 1.30 compile without options. In play they do the same as when `fteqcc` compiles them, but for one thing: `fteqcc` passes nothing for a parameter whose default is a name such as `FALSE`. bqcc passes the value.

## Warnings

A warning is for code that's allowed but seldom meant: ``ai.qc:425:14: warning: this compares, and changes nothing: what assigns is `=` [Q205]``. The codes are `fteqcc`'s:

| Code | Default | |
|---|---|---|
| `Q100` | on | What a `#warning` says |
| `Q101`, `Q105` | on | A call with too many arguments, or too few. Most of these are errors |
| `Q120` | on | An unknown `#pragma`, or one that only does something in `fteqcc`, such as `forcecrc` |
| `Q201` | on | `if (a = 1)`. `while (e = find(e, ...))` is fine |
| `Q204` | on | A value that's returned from a function that returns nothing. With `--std=qcc`, any that isn't of the function's type: otherwise that's an error |
| `Q205` | on | `self.speed == 1000;`, `a + 1;`, and `a = b && c;`, which is `(a = b) && c`. So does `if (a);`, with the `;` right behind it |
| `Q206` | on | A function that can end without the value that it says it returns |
| `Q207` | on | A global that gets another first value |
| `Q208` | on | The globals and fields before `end_sys_fields` fit no known engine. An engine refuses such a program |
| `Q302` | off | A local that nothing uses |
| `F210` | off | A sound or a model that's used by its name, and never precached by it |
| `F303` | on | An `#if` without an `#endif`, or a macro that's given one argument too many |
| `F314` | on | What only [`lax`](LANGUAGE.md#mistakes-that-fteqcc-lets-through) takes |
| `F323` | off | Code that's never reached, but for a `return` or a `break` |
| `F324` | on | A `sprintf` that doesn't get what its text asks for |
| `F326` | on | The use of what's `__deprecated` |
| `F332` | on | A division by a zero that's written in the source |
| `octal` | on | A number that starts with 0, such as `010`, which is eight for `fteqcc` and ten here. There's no warning with `--std=qcc` |

`-W all` turns every warning on and `-W none` turns them off. `-W error` refuses a program that has any. A later option overrides an earlier one. In the source, `#pragma warning enable CODE`, `disable CODE` and `error CODE` count from that line on, in later files too.

## What it takes of later QuakeC

bqcc takes most of what `fteqcc` added: `enum`, `struct`, arrays, `switch`, default parameters, classes and the preprocessor. Pointers, and sums with whole numbers of 32 or 64 bits, need `-T fte`, and then only FTEQW runs the program. [LANGUAGE.md](LANGUAGE.md#what-it-takes-of-later-quakec) has the details.

It doesn't take:

- Blood and QuakeC in one program.
- Whole numbers done by calls such as `AddInt`, for engines that have none. Use `-T fte`.
- `asm { … }`, `alloca` and `entnum`, and `randomv` in a program for `id`.
- `#message`, `#datafile`, `#merge`, `#package`, `#pragma defaultstatic`, `[[attributes]]`, `(*f)(x)`, and directives in what a macro stands for.
- The options `-E`, `-K` and `-v`.

## Hexen II

`bqcc --std=hcc` compiles HexenC for Hexen II's engine. All of the game's code [in uHexen2](https://github.com/sezero/uhexen2) compiles. [LANGUAGE.md](LANGUAGE.md#hexen-ii) has what HexenC adds.

## How close it is to qcc

With `--std=qcc`, bqcc writes the same bytes as `qcc` for versions 1.01 and 1.06 of Quake's own code, and for Mission Pack 1. [A few constructs differ](LANGUAGE.md#where-qcc-differs), and none of these games uses them.

## Speed

bqcc took 8.0 ms of processor time for the 16,100 lines of Quake 1.06 on an M4 Pro, on 24 December 2026. [The main README](../../README.md#speed) has other compilers beside it. Since then bqcc has learnt the rest of `fteqcc`'s language, and is about a tenth slower.

It uses every core, and the program is the same on any number of them. `BLOOD_THREADS=1` keeps it to one.
