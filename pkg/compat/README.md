# compat

Says which engines have what a QuakeC program calls. It knows five: FTEQW, Quakespasm-Spiked, Ironwail, DarkPlaces and bqtools. [`bqcvm engines`](../../docs/reference/bqcvm.md#which-engines-have-it) and `bqcc --engines` are commands around it.

```text
let found = compat.survey(program)
found.verdicts[0].has_all()      // whether the first engine has all that it calls
found.verdicts[0].lacks          // what it lacks, and where the program first calls that
found.verdicts[0].optional       // what the program asks about first, and the question
found.to_text()                  // the report
```

## The tables

[builtins.blood](builtins.blood) and [extensions.blood](extensions.blood) say what each engine has, as read from its source. [The page about QuakeC in five engines](../../docs/reference/engines-quakec.md#builtins) shows them. After a change to one, write it again, or a test fails:

```bash
bqbench tables docs/reference/engines-quakec.md
```

Other tests hold bqtools' column against the virtual machine itself.

## How it finds out

It follows the program from the functions that an engine calls, each side of the game by itself. A program for the server and the player in one file has both. On the way it keeps what each variable holds: a number that's known, the answer to a question, or anything.

A call is optional if it only runs after some answer. For each engine whose answer is known, as with `checkextension`, the way that this engine takes is followed instead. So what's behind a yes counts as called.

A function that nothing in the program mentions counts as called if a thing on a map could have its name. Those that begin with `example_` don't, as DarkPlaces' `dpextensions.qc` has some that nobody calls.

## What it doesn't know

- Fields, globals, commands and settings that an engine lacks. Only builtins and instructions count.
- Whether a builtin that's there does the same as in another engine.
- A function whose name is put together while the program runs. Then every function that nothing else calls counts.
- Whether a setting is the engine's or the mod's own. Those that Quake doesn't have count as a question, and each engine is taken to answer 0, or what the program's `autocvar_` variable starts with.
