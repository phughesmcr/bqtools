[All pages](../README.md) / Reference

# Translate QuakeC to Blood

How to translate a game in QuakeC to one in Blood, what to look at afterwards, and what comes out different. [How each thing goes](quakec-to-blood.md) has a page of its own.

## Commands

```bash
blood build bqcc.main
./bqcc --emit=blood examples/lamps/progs.src -o examples/mylamps
```

| Command | What it does |
|---|---|
| `bqcc --emit=blood progs.src -o DIR` | Translates the files that it lists, to a package named after the folder |
| `bqcc --emit=blood a.qc b.qc -o DIR` | Translates these files, in order |
| `bqcc --emit=blood --std qcc progs.src -o DIR` | Reads the source as id's own compiler does |
| `bqcc --emit=blood --std hcc progs.src -o DIR` | Reads it as [Hexen II's](quakec-hexen-ii.md) does |
| `bqcc --emit=blood -F lo -F no-ifvector -D DEBUG …` | Turns `fteqcc`'s flags on or off, and defines macros |
| `bqcc --emit=blood -I FOLDER …` | Looks in this folder too for files that the source names |

The default is to read QuakeC as [`fteqcc`](https://www.fteqcc.org) does. Say `--std qcc` for a game that was built with id's compiler: the two don't agree on what a function keeps from one call to the next.

The folder gets a `.blood` file for each `.qc` file, and a `package.blood`. **Files of those names that are already there are overwritten.**

To check and test the game, the folder has to be in a workspace that has [qc](../../pkg/qc/README.md), `qcvm` and `progs`. This repository takes in every folder in `examples/`. The game then runs without a VM. For other engines, bqcc compiles it to a `progs.dat`.

bqcc prints what you should look at, with its place in the QuakeC. If there's something that it can't translate, it says where and writes nothing. With `--json` it says both [as JSON](bqcc.md). It refuses `-O`, `-T`, `-W` and `-g`, which are about programs for the VM.

## What it tells you

- **`self` or `other` left changed.** Where a function doesn't put `self` back and its caller goes on to use it, the translation goes on with the one from before. If only the engine calls it nobody can tell, and nothing is said.
- **`other` that nobody set**, as in `PlayerPostThink`, or in a function in a field such as `th_die` whose callers have no `other` of their own. The translation has the world.
- **A `case` that runs on into the next one**, which may have been meant to have a `break`.
- **A local that may be read before it's set.** QuakeC has there what was left by whatever ran before. The translation starts it at nothing.
- **An argument that's left out**, which gets nothing. In QuakeC it's whatever the last call had there.
- **Text that may be set to `""`**, where an `if` asks for it. That counts as set in QuakeC. The translation asks whether there's any text.
- **A name that a level may ask for, and that had to change.** That's a function that starts with a capital and that nothing calls, a field with capitals in it, or a second name for a field.
- **A function that takes a field, and that nothing calls.** There's no telling which field, so it's left out.

With `--std qcc` it also tells you what id's compiler loses:

- **An earlier result.** It keeps one at a time, so `random () + random ()` is twice the second, and `f (a, g (b))` passes `b` for `a`. The translation does what was meant.
- **Parameters that recursion changes.** Id's compiler saves a function's parameters only if it has a `local`. In any other, a call that leads back to the same function changes them. The translation keeps them.
- **What's half worked out when a function ends up calling itself.** Id's compiler never saves that, `local` or not: in `self.health = f ()`, if `f` leads back to the same line, both results go to the entity that the last one was for. The translation gives each its own.
- **A global that its literals change with.** Id's compiler has one place for `float count = 3;` and each `3` below it, so `count = 10` makes those 10 as well. In the translation a 3 is a 3.

## What comes out different

These work, but not always as in QuakeC:

- **A function that a level names in a field**, as in `"think" "SUB_UseTargets"`, gets a new name, and the level doesn't find it. Rename it by hand.
- **A field that a level sets to `""`** counts as set in QuakeC, and as not set here.
- **`self.flags - FL_ONGROUND` without the flag** gives a nonsense number in QuakeC, and stops Blood: a `u32` can't go below zero. `self.flags / 4` is a whole number here.
- **`-0`** counts as true in an `if` in QuakeC, and as false here.
- **`%`** is exact here. `fteqcc` works it out from a rounded division.
- **`!(a > b)`** becomes `a <= b`, which differs if either isn't a number.
- **The clock** can be a hair later after a `touch` that does nothing. An engine sets it back before each `touch`.
- **A comparison of a field with a function** can be wrong for an entity that got its function from an entity of another kind.
- **Macros, `nosave` and a comment after the last definition** are lost. The game's own constants, such as `STATE_TOP`, stay numbers.
- **A function with 8 parameters that uses `self`** has 9 in Blood, which bqcc doesn't take back.

## What it refuses

Its message says what to write instead, for what real programs have most:

- Classes, an `accessor` with properties, a `union`, `int` and `__variant`
- Arrays in a function, on an entity or in a `struct`
- A `struct` on an entity with a function in it
- `__inout` and `__out` in a function that's called by way of a variable or a field, in one that takes a field too, and for a parameter that's a function itself
- `__inout` and `__out` for a place that a call or an assignment finds, such as `who ().health` or `list[n++]`
- `$flush` after a `$frame` line
- A field worked out as the game runs, or held in a variable
- Two function fields compared, a function field set from a variable and then compared, and a function copied between `think` and `use`, `touch` or `blocked`. The field that's set from a variable is only named once nothing else is refused, as it takes longest to find
- A function variable that starts with a function in it
- A number that one of the engine's enums has no name for
- A function of the game's own that reads what's passed for `...`
- A call that gives one of the engine's functions something else than that takes, such as text where it wants a number
- What later engines added, but for `checkextension`, `particleeffectnum`, `pointparticles` with all four values, and what the re-release's games call
- A function with more than 10,000 statements once each `switch` is written out
