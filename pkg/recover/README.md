# recover

Turns a compiled program back into QuakeC, and finds out whether two programs do the same. [`bqcvm decompile`](../../apps/bqcvm/README.md#back-into-quakec) is a command around it.

People look into old mods this way whose source is lost. It's meant to be read, and also to be compiled again: `bqcc` makes a program of it that does what the first one did.

```text
let source = recover.decompile(program) { number => qcvm.usual_name(program, number) }
for file in source.files { .. }                               // progs.src, and what it lists
let again = bqcc.compile(source.parse()?, source.dialect())?
let found = recover.compare(source, program, Program.from_bytes(again)?)
found.different                                               // which functions, and why
recover.result_kind(program, f)                               // only what function `f` returns
```

## What comes back

- The files, by the names that the functions have, in `progs.src`. A path in a program can't leave the folder.
- Globals, fields and functions with their names and types: `.void(entity attacker) th_pain`, `float list[4]`, functions that give functions.
- `if`, `else`, `while`, `do`, `for` where a `continue` needs it, `switch`, `break` and `continue`. A `goto` is left where the jumps fit none of these.
- State functions: `void() dog_run1 = [16, dog_run2]`.
- Parameters and locals by their names, if the compiler left those in. Id's always does.
- The engine's functions. One without a name gets [its usual one](../qcvm/table/table.blood), by its number.
- What Hexen II's compiler and FTEQW's have instructions for: arrays, `switch`, `random`, whole numbers and more. The first line of the source says how to compile it.

## What it can't know

- **Comments, macros and the names of constants.** `DAMAGE_AIM` is 2, and `MOVETYPE_STEP` is 4.
- **Names of frames.** `$run1` is the number of a frame.
- **Names that the compiler took out.** Then a parameter is `arg1`, a local `var1`, something that's worked out once and used later `held1`, a function `function_12` and a global `global_80`.
- **A name that QuakeC can't have.** One with odd letters, or that's a word of QuakeC, is changed a little, and so is the second of two that are the same. `compare` says if a level could look for it.
- **How it was written** where the program is the same: `a ? b : c` comes back as an `if`, `x += 1` as `x = x + 1`, and an `if` in an `if` could have been one with `&&`.
- **Whether a zero had a minus**, if the compiler keeps one constant for both.
- **What's a `class`.** The functions of one come back as they are to the VM, with odd names, and that can be read but not compiled again.
- **The type of a small number** that only goes somewhere where anything can. `5.6e-45` could be the start of a text. It goes by what's there in the program's text.

Some functions stay empty, with a comment that says why: those that take the address of a global or of a field, go through pointers of FTEQW's that aren't to entities, use what the last call left behind, or are damaged. In programs for id's VM that's rare: 3 of the 16,439 functions of the re-release's games are like this, and none of Quake's own.

## How it's checked

A test makes random programs and random `if`s, loops and `switch`es, for id's VM, Hexen II's and FTEQW's. Each is compiled, turned back, compiled again and run, and both have to print the same. Another damages programs, and whatever comes of that has to be some source and not a crash.

These were turned back and compiled again. `compare` walks through each function of both at once, and looks at what others can notice: calls and their arguments, fields, globals, results and which way each jump goes.

| | Functions | Do the same | With the same instructions |
|---|---:|---:|---:|
| Quake 1.06 | 2,025 | 2,025 | 2,024 |
| Its two mission packs | 5,946 | 5,946 | 5,944 |
| The seven games of the 2021 re-release | 16,439 | 16,436 | 7,980 |
| Hexen II's demo | 1,531 | 1,531 | 626 |
| Arcane Dimensions | 9,792 | 9,788 | 4,849 |
| Alkaline 1.2 | 5,692 | 5,690 | 2,695 |
| Quoth | 4,277 | 4,277 | 1,974 |
| Copper | 2,727 | 2,727 | 1,099 |
| LibreQuake | 2,084 | 2,084 | 996 |

`fteqcc` and Hexen II's compiler leave out steps in ways of their own, so the instructions differ more often there. The four of Arcane Dimensions pass on what a call happened to leave behind, a fault of the compiler that made them, and only that differs.

Since `compare` could have the same mistake as what it checks, the programs also played. [`bqserver compare`](../../apps/bqserver/README.md) ran both for a minute on each level of Quake, its mission packs, four of the re-release's games, Arcane Dimensions, Quoth, Copper on Quake's levels and LibreQuake, alone and with a player. They did the same, but for one level of the re-release that uses one of the empty functions. Alkaline doesn't play the same, as its `worldspawn` can't be turned back.

## Differences

From the decompiler in `fteqcc`, whose code was read and not run:

- **It checks itself.** The program that comes out is compared with the first, and each function that isn't the same is named. `fteqcc` writes what it takes the jumps for, and says nothing if that's wrong.
- **It finds a `switch` or a `break`** in a row of comparisons and jumps. `fteqcc` knows a `switch` by FTEQW's instructions for it, and takes each other jump forwards for an `else`.
- **What it can't write is a comment** in a source that compiles, and not `[OP_...]` in the middle of one that doesn't.
- **It doesn't write over files.** Somebody may have the real source in that folder.

## The files

| File | |
|---|---|
| [decompile.blood](decompile.blood) | Puts it all together: which file everything goes in, and in what order |
| [layout.blood](layout.blood) | What each global is: a variable, a constant, a local or something for a moment |
| [link.blood](link.blood) | Which statement uses what another one worked out |
| [lift.blood](lift.blood) | Makes expressions of instructions, in blocks with a jump at the end |
| [switches.blood](switches.blood), [flow.blood](flow.blood) | Make `switch`, `if` and loops of the jumps |
| [types.blood](types.blood) | Finds out the types from what's done with everything |
| [names.blood](names.blood) | Names what has none |
| [writer.blood](writer.blood), [operators.blood](operators.blood) | Write it as QuakeC, for [quakec](../quakec/README.md) to print |
| [compare.blood](compare.blood) | Whether two programs do the same, and what comes out if they don't |
| [walk.blood](walk.blood) | Goes through a function of both at once |
| [sides.blood](sides.blood) | What each of the two has where |
| [values.blood](values.blood) | Whether two values are the same, by how they're made |
| [events.blood](events.blood) | Follows one side to the next thing that others can notice |
