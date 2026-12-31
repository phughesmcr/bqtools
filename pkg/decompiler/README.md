# decompiler

Turns a compiled program back into QuakeC, and finds out whether two programs do the same. [`bqcvm decompile`](../../docs/reference/bqcvm.md#back-into-quakec) is a command around it.

```text
let source = decompiler.decompile(program) { number => qcvm.usual_name(program, number) }
for file in source.files { .. }                               // progs.src, and what it lists
let again = qcc.compile(source.parse()?, source.dialect())?
let found = decompiler.compare(source, program, Program.from_bytes(again)?)
found.different                                               // which functions, and why
decompiler.result_kind(program, f)                               // only what function `f` returns
```

## What comes back

- The files, by the names that the functions have, and a `progs.src` that lists them.
- Globals, fields and functions with their names and types: `.void(entity attacker) th_pain`, `float list[4]`, functions that return functions.
- `if`, `else`, `while`, `do`, `for` where a `continue` needs it, `switch`, `break` and `continue`. Where the jumps fit none of these, a `goto` stays.
- State functions: `void() dog_run1 = [16, dog_run2]`.
- Parameters and locals by their names, if the compiler left those in. Id's always does.
- The engine's functions. One without a name gets [its usual one](../qcvm/table/table.blood), by its number.
- What Hexen II's compiler and FTEQW's have instructions for, such as arrays, `switch`, `random`, whole numbers and pointers. A `struct` comes back as its words, and an array of them as one array with casts. The first line of the source says how to compile it.

## What it can't know

- **Comments, macros and the names of constants and frames.** `DAMAGE_AIM` is 2, and `$run1` is a number.
- **Names that the compiler took out.** A parameter is then `arg1`, a local `var1`, a value that is kept for later `held1`, a function `function_12` and a global `global_80`.
- **Names that QuakeC can't have**, or that are there twice. They are changed a little, and `compare` says if a level could look for one.
- **How it was written** where the program is the same: `a ? b : c` comes back as an `if`, and `x += 1` as `x = x + 1`.
- **Whether a zero had a minus**, if the compiler keeps one constant for both.
- **What's a `class`.** Its functions come back with odd names. They can be read, but not compiled again.
- **The type of a small number** in a place that takes any type. `5.6e-45` could be the start of a text, so it goes by the program's text.

Some functions stay empty, with a comment that says why: those that take the address of a variable of their own, return a `struct`, use more of what the last call left behind than its result, or are damaged.

What [`bqcc -O`](../../docs/reference/bqcc.md#a-faster-program) made comes back too, but it's less like what somebody wrote. The names of locals are gone, and each value that shared a place with others has a variable of its own. From `-O2` on there are more `goto`s, as the compiler has moved code. An `if` can have nothing but an `else`: a jump takes minus zero for true, `!` takes it for false, and the source keeps the two apart.

## How well it works

These programs were turned back and compiled again. `compare` looks at what others can notice of a function: calls and their arguments, fields, globals, results, and which way each jump goes.

| | Functions | Do the same |
|---|---:|---:|
| Quake 1.06 and its two mission packs | 7,971 | 7,971 |
| The seven games of the 2021 re-release | 16,439 | 16,436 |
| Hexen II's demo | 1,531 | 1,531 |
| Arcane Dimensions | 9,792 | 9,788 |
| Alkaline 1.2 | 5,692 | 5,690 |
| Quoth, Copper and LibreQuake | 9,088 | 9,088 |
| Brutalist Jam 3 | 3,775 | 3,771 |
| FortressOne's three programs, of version 7 | 2,477 | 2,387 |
| Nazi Zombies: Portable | 2,063 | 2,044 |

We also compiled Copper, id's QuakeC for QuakeWorld, and FTEQW's `csqctest` and `basemod` at `-O1`, `-O2` and `-O3`. That's 7,407 functions at each level. All came back with their code, and all do the same.

`compare` would rather name a function too many than one too few. Of FortressOne's 90, 69 have no code, and `compare` names the other 21. We read three of those: `BroadcastHitFlag` and `ClientKill` do the same, and `clearString` has lost what it puts into its array.

Alkaline's `worldspawn` is among those that can't be turned back, so its levels don't play the same.

## Differences

From the decompiler in `fteqcc`:

- **It checks itself.** It compares the result with the first program, and names each function that isn't the same. It also says if an engine would refuse the result for its checksum.
- **It finds a `switch` or a `break`** in a row of comparisons and jumps. `fteqcc` knows a `switch` only by FTEQW's instructions for it.
- **What it can't write is a comment** in a source that compiles, and not `[OP_...]` in the middle of one that doesn't.
- **It doesn't write over files.** The real source may be in that folder.
