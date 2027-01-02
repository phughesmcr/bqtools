[All pages](../README.md) / Reference

# bqcc: compile QuakeC

All options of bqcc, how it compiles as `fteqcc` or as id's `qcc`, and its warnings. It also compiles [a game written in Blood](../modding/in-blood.md). The language has [pages of its own](quakec.md).

## Commands and options

| Command | What it does |
|---|---|
| `bqcc` | Compiles `progs.src` in the current folder |
| `bqcc path/to/progs.src` | Compiles the files that it lists. Its first line says where the program goes |
| `bqcc path/to` | Compiles the `progs.src` in that folder, or else the game in its Blood files |
| `bqcc server csqc/csprogs.src` | Compiles several programs at once. If one is wrong, the others are still written |
| `bqcc a.qc b.qc` | Compiles these files, in order, to `progs.dat` |
| `bqcc a.blood b.blood` | Compiles the game in these Blood files, to `progs.dat`, and to `csprogs.dat` beside it if it has [something for the players' machines](../modding/in-blood.md#what-a-players-machine-shows) |
| `bqcc --emit=qc a.blood b.blood` | Writes the game in these Blood files [as QuakeC](blood-to-quakec.md), to `game.qc` |
| `bqcc --emit=blood progs.src -o FOLDER` | Writes QuakeC [as a game in Blood](translating.md) |
| `bqcc --emit=fgd progs.src -o mymod.fgd` | Writes what a level can have for [TrenchBroom](../mapping/trenchbroom.md#your-own-mods-classes), from the comments in QuakeC or in Blood. Without `-o` it's `game.fgd` |
| `bqcc lsp` | Tells [an editor](#in-an-editor) what's wrong, as you type. For a folder of that name, write `./lsp` |

| Option | |
|---|---|
| `-o FILE` | Puts the program, or what `--emit` writes, somewhere else. A `#pragma sourcefile` then changes nothing |
| `--std=qcc`, `--std=hcc` | Compiles as `qcc` does, or [HexenC](quakec-hexen-ii.md). The default is `--std=fteqcc` |
| `-F FLAG`, `-F no-FLAG` | Turns one of `fteqcc`'s flags on or off |
| `-T ENGINE` | [The engine](quakec-fteqw.md) that the program is for: `id`, which is any, `fte`, or [`hexen2`](quakec-hexen-ii.md) |
| `-D NAME`, `-D NAME=VALUE` | Defines a macro |
| `-I FOLDER` | Looks in this folder too for files that the source names |
| `-W CODE`, `-W no-CODE`, `-W error-CODE` | Gives [a warning](#warnings), or doesn't, or refuses the program for it |
| `-O1`, `-O2`, `-O3` | Makes the program [faster and smaller](#a-faster-program). It plays the same |
| `-g` | For debugging. Writes `progs.lno`, which has the line of each statement, for [bqcvm](bqcvm.md) and FTEQW. The program also stops at [an index past the end](quakec.md#an-index-past-the-end) of an array. Without `-g`, bqcc deletes a `progs.lno` from before that would now name the wrong lines |
| `--engines` | Compiles, and then says [which engines have all that the mod calls](bqcvm.md#which-engines-have-it), with the line of each call |
| `--json` | Says [what's wrong as JSON](#for-other-programs), on standard output |

If you come from `fteqcc`, [this](../modding/from-fteqcc.md) says what to change in a script. A game that runs can also [take each change at once](../modding/live.md), without a program on the disk.

## In an editor

`bqcc lsp` speaks the [Language Server Protocol](https://microsoft.github.io/language-server-protocol/). In an editor that knows it, you get:

- mistakes and warnings in every file of the program, as you type
- a name's type, value and comment, and where it's defined and used. In its file, every place with it lights up
- what a call takes, while you type it
- another name for a variable, a field or a function, in all files of every program that has the file
- the names of a file and of the whole program
- completion

bqcc looks for the `progs.src` that lists your file: in its folder, in the folders above, and in the folder that's open. If there are several, it checks them all. To choose, name the programs: `bqcc lsp src/progs.src`. The options of `bqcc` work here too, as in `bqcc lsp --std=hcc`. It writes no files. It can't format or debug.

Renaming leaves out comments, strings and what an `#ifdef` leaves out. Maps call a spawn function by its name, so those that use it need the new one too. bqcc says why if it can't rename: the program has a mistake, no `progs.src` lists the file, the new name is taken, a macro stands for the old one, or it's a member of a class.

[bqcc in an editor](editors.md) sets up Neovim, Helix and VS Code.

## For other programs

With `--json`, each mistake and warning is a line on standard output:

```json
{"severity":"error","file":"src/ai.qc","line":4,"column":8,"message":"`=` doesn't take `float` and `string`"}
```

`file` is the path from the current folder. Lines and columns start from 1, and columns count bytes. A warning also has its `code`. What a `#message` says has the severity `note`. A mistake that's in no file has only `severity` and `message`. The exit code is the same as without `--json`.

With `--engines` too, there's also a line for each engine, which has `engine` and no `severity`:

```json
{"engine":"Ironwail","has_all":false,"lacks":[{"name":"fopen","number":110,"place":{"function":"main","file":"src/save.qc","line":12}}]}
```

`refuses` says why the engine doesn't load the program, and then there's nothing else. `optional` has what the mod asks about first, with its `question`, and `ignores` what the engine takes though nothing happens. `leaves_out` is `["client"]` if the engine never runs the player's side. If it runs nothing of the program, `has_all` is `false`. What's empty isn't there. An engine that lacks something doesn't change the exit code.

## A faster program

Without `-O`, the program has its code as the source says it. Each level does what those before it do, and more:

| | What it does |
|---|---|
| `-O1` | Leaves out the names that no engine looks up. Works out what's known before the program runs, and has a value go straight to where it's for, instead of by a copy. Leaves out code that nothing reaches, jumps to jumps, and values that nobody wants. Locals that aren't needed at the same time share a place. The code keeps its order |
| `-O2` | Moves and merges code. The second side of `&&` and `||` waits for the first if it calls nothing, a value that's there already isn't worked out or loaded again, and a short end that several ways lead to is there for each of them |
| `-O3` | Has a loop test at its end, for one jump less each time around. The program is a little larger again |

What that gains in [Copper](http://www.lunaran.com/copper/) 1.30, compiled for `id`, with every monster of a level awake:

| | No `-O` | `-O1` | `-O2` | `-O3` |
|---|---:|---:|---:|---:|
| Statements in a frame of e1m3 | 4,288 | 3,659 | 3,224 | 3,223 |
| e2m6 | 5,555 | 4,740 | 4,184 | 4,184 |
| e3m5 | 3,444 | 2,958 | 2,574 | 2,574 |
| e4m3 | 6,713 | 5,736 | 4,931 | 4,930 |
| Statements in the file | 45,894 | 42,847 | 42,057 | 42,385 |
| Words of globals | 12,271 | 6,568 | 6,579 | 6,579 |
| Size of the file in bytes | 710,472 | 542,880 | 536,604 | 539,228 |

A whole frame of these levels takes 4 to 6% less time with `-O1`, and 6 to 8% less with `-O2`, as most of it is the server's own work and not the program's. In [our benches](../../bench/README.md) of the interpreter alone, sums, vectors, pointers and calls take 13 to 21% less with `-O1`, and code that only loads and stores fields as long as before. The levels ran on an x86-64 processor under Linux.

`-O2` is a good choice for a mod. `-O3` only gains where a program counts and adds in long loops, up to 10% of the statements in our own benches, and Copper has few of those.

What stays as it is:

- The program runs on the same engines, and never takes more statements than without `-O`, so none calls a loop a runaway that wasn't one.
- What an engine, a level or the console can look up is there: all functions, all globals, the names of all but constants and locals, and all fields. A `var` or an `autocvar_` may change, so it counts as unknown.
- What QuakeC leaves to the engine: whether minus zero and what's no number are true, what a call changes, and what a field of a removed entity has.

What it costs:

- `-g` works with each level, and each statement has the line that it's from. But locals have no names in the debugger. A line can be left without code, and a breakpoint on it then stands for the next one that has some.
- What `bqcvm decompile` turns [back into QuakeC](bqcvm.md#back-into-quakec) does the same, but it's harder to read: locals have no names, and from `-O2` on there are more `goto`s.

With `--std=qcc`, `-O` only leaves out names, as code for that dialect may rely on what `qcc` leaves behind.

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

These flags change what the code means. `--std=qcc` starts with all of them off:

| Flag | Default | What it does |
|---|---|---|
| `ifvector` | on | `if (v)` is true for a vector when any part of it isn't zero, and not only its `x` |
| `vectorlogic` | on | `&&` and `\|\|` take a vector the same way |
| `ifstring` | off | `if (s)` is false for text that's empty, and not only for a string that was never set |
| `iffloat` | off | `if (x)` is false for -0, as it always is in a program for FTEQW |
| `lo` | off | `&&` and `\|\|` leave out their right side when the left one settles the answer |
| `subscope` | off | A local belongs to the block that it's declared in. Otherwise it's there from then on |
| `cpriority` | off | [Operators bind as in C](quakec.md#how-operators-bind): `!a == b` is `(!a) == b`, and `a \|\| b ? c : d` is `(a \|\| b) ? c : d` |
| `autoproto` | on | A global can be used before it's declared, unless it's an array. `fteqcc` has this off |
| `lax` | off | A value of one type does where another is wanted, as in `string s = 3;`, [with a warning](quakec.md#mistakes-that-fteqcc-lets-through) |

`#pragma flag enable NAME` and `#pragma flag disable NAME` do the same from that line on.

`fteqcc` has many more flags. `bqcc` takes one that asks for what it does in any case, such as `assumevar`. If one changes nothing, as `wasm` does, it gets the warning `Q120`. One that asks for what `bqcc` lacks, such as `assumeint`, is always refused.

## Warnings

A warning is for code that's allowed but seldom meant: ``ai.qc:425:14: warning: this compares, and changes nothing: what assigns is `=` [Q205]``. The codes are `fteqcc`'s, but for one:

| Code | Default | |
|---|---|---|
| `Q100` | on | What a `#warning` says |
| `Q101`, `Q105` | on | A call with too many arguments, or too few. Most of these are errors |
| `Q120` | on | An unknown `#pragma`, one that can't be read, or what only does something in `fteqcc`, such as `framerate` or `-F wasm` |
| `Q201` | on | `if (a = 1)`. `while (e = find(e, ...))` is fine |
| `Q203` | on | A `return;` without a value in a function that returns something |
| `Q204` | on | A value that's returned from a function that returns nothing. With `--std=qcc`, any that isn't of the function's type: otherwise that's an error |
| `Q205` | on | `self.speed == 1000;`, `a + 1;`, and `a = b && c;`, which is `(a = b) && c`. So does `if (a);`, with the `;` right behind it |
| `Q206` | on | A function that can end without the value that it says it returns |
| `Q207` | on | A global that gets another first value, or a body that takes the place of an engine's function |
| `Q208` | on | The globals and fields before `end_sys_fields` fit no known engine. An engine refuses such a program |
| `Q302` | off | A local that nothing uses |
| `F129` | on | A function of the engine's that's declared again [with another type](quakec.md#mistakes-that-fteqcc-lets-through) |
| `F302` | off | A local that may be read before anything sets it |
| `F210` | off | A sound or a model that's used by its name, and never precached by it |
| `F303` | on | An `#if` without an `#endif`, or a macro that's given one argument too many |
| `F304` | on | A `!` that's for more than what's right behind it, as in `!a == b` |
| `F306` | off | A parameter with the name of a field: `self.speed` isn't the field in that function |
| `F312` | on | A number in base 16 that a `float` can't hold, such as `0x1000001`. With an `i` at the end it's whole, in a program for FTEQW |
| `F314` | on | A function or a field that's put where one of another type goes, `[x]` for a vector, and what only [`lax`](quakec.md#mistakes-that-fteqcc-lets-through) takes |
| `F315` | on | A macro that's defined again as something else |
| `F318` | on | A frame that its file names twice |
| `F323` | off | Code that's never reached, but for a `return` or a `break` |
| `F324` | on | A `sprintf` that doesn't get what its text asks for |
| `F326` | on | The use of what's `__deprecated` |
| `F332` | on | A division by a zero that's written in the source |
| `duplicate-case` | on | A `case` for a value that an earlier one is for already. This code is our own |
| `octal` | on | A number that starts with 0, such as `010`, which is eight for `fteqcc` and ten here. There's no warning with `--std=qcc` |

`-W all` turns every warning on and `-W none` turns them off. `-W error` refuses a program that has any. A later option overrides an earlier one. In the source, `#pragma warning enable CODE`, `disable CODE` and `error CODE` count from that line on, in later files too.

## How close it is to qcc

With `--std=qcc`, bqcc writes the same bytes as `qcc` for versions 1.01 and 1.06 of Quake's own code, and for Mission Pack 1. [A few constructs differ](quakec-and-qcc.md), and none of these games uses them.

## Many cores

It uses every core, and the program is the same on any number of them. `BLOOD_THREADS=1` keeps it to one. [How fast it is](speed.md) has a page of its own.
