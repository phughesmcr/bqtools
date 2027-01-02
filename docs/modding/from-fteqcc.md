[All pages](../README.md) / Modding

# Move from fteqcc

How to compile with bqcc a mod that's written for `fteqcc`: what stays the same, what to change in a script, and what bqcc doesn't take.

## What stays the same

bqcc compiles as `fteqcc` does unless you ask for something else. So a mod's `progs.src`, its `#pragma` lines, the codes of `-W` and [most flags](#if-a-mod-doesnt-compile) of `-F` stay as they are. `bqcc -g` writes the `.lno` file for debuggers.

Quake's own code, both mission packs, *Capture the Flag*, *Dimension of the Machine*, `mg3` and [Copper](http://www.lunaran.com/copper/) 1.30 compile without options. In play they do the same as when `fteqcc` compiles them, but for one thing: `fteqcc` passes nothing for a parameter whose default is a name such as `FALSE`. bqcc passes the value.

## What to change in a script

| `fteqcc` | Here |
|---|---|
| `fteqcc -src FOLDER` | `bqcc FOLDER` |
| `fteqcc -srcfile FILE` | `bqcc FILE` |
| `-std=qcc` | `--std=qcc` |
| `-Olo` and other names of optimisations | `-O1` to `-O3`, which [do more](../reference/bqcc.md#a-faster-program) than `fteqcc`'s. The program plays the same without them |
| `-l`, `-x`, `-p`, `-0` and `-9`, for archives | [bqpack](../reference/bqpack.md#if-you-know-another-tool) |

[All options](../reference/bqcc.md) are on a page of their own.

## If a mod doesn't compile

- **"doesn't take" one type and another.** `fteqcc` lets some mistakes through, and large mods rely on it. `-F lax` [takes those too](../reference/quakec.md#mistakes-that-fteqcc-lets-through), and says where each one is.
- **Pointers, or sums with whole numbers.** These need `-T fte`, and [only FTEQW runs the program](../reference/quakec-fteqw.md).
- **"more than 65536 globals"**, or a function with too many statements. `fteqcc` changes to FTEQW's format by itself then. Here you say `-T fte`, and [the program can be larger](../reference/quakec-fteqw.md#programs-too-big-for-other-engines).
- **Too many warnings.** `-W no-Q205` turns one off, by [its code](../reference/bqcc.md#warnings).

It doesn't take these:

- Blood and QuakeC in one program.
- Whole numbers done by calls such as `AddInt`, for engines that have none. Use `-T fte`.
- `asm { … }`, `alloca` and `entnum`, and `randomv` in a program for `id`.
- `#datafile`, `#merge`, `#package`, `#pragma defaultstatic`, `[[attributes]]`, `(*f)(x)`, and directives in what a macro stands for.
- `self.spot_x`, where `spot` is a parameter or a variable of the type `.vector`. `self.spot[0]` works.
- A number and a vector as the two sides of a `?:`, and `vector v = {1, 2};`.
- `u8""` and `Q""` strings, `_length`, `<=>`, `[2] = 5` in a list of values, names with letters beyond ASCII, and the types `long`, `short` and `char`. `__int64` is there.
- The options `-E`, `-K` and `-v`.
- These flags of `-F`, as the program would be another one: `acc`, `asm`, `assumedouble`, `assumeint`, `attributes`, `auto`, `brokenarray`, `caseinsens`, `char`, `double`, `hashonly`, `ILP32`, `long`, `macroinstrings`, `nullemptystr`, `parms`, `qccx`, `register`, `rootconstructor`, `short`, `ssp`, `using`, `utf8` and `volatile`.
- Flags that change what `fteqcc` prints, checks or writes beside the program, such as `verbose`, `typeexplicit`, `msvcstyle` and `dumpfields`. They do nothing here, and get a warning. So a script's `-Fwasm` can stay.

These it doesn't do:

- Warn of a local that hides a global of the same type. Here `F306` is for a parameter that hides a field.
- Give the warnings `F310`, `F319` and `Q209`.
- Write a `.cfg` of the autocvars, a `.pot` of the strings in `_("")`, or tags for vi.

## What differs in the language

- A global can be used before it's declared, as [`autoproto`](../reference/bqcc.md#two-kinds-of-quakec) is on.
- A number that starts with 0, such as `010`, is ten and not eight. There's a warning.
- An assignment to a `const` is a mistake, and not a warning.
- A parameter that's an `__out` starts as 0.
- [Classes](../reference/quakec-classes.md#classes), [functions with several bodies](../reference/quakec.md#a-body-after-another) and [saved games](../reference/quakec.md#what-a-saved-game-keeps) differ in details.

And here `fteqcc` makes something else of a program than it says:

- `x | 0` drops the fraction of `x`. `fteqcc` leaves the `| 0` out, unless it's run with `-O0`, and the fraction stays. `x & -1` works in both.
- `v[i]` is the part of a vector that `i` says. In a program for all engines, `fteqcc` always takes the first one if `i` is a variable.
- `x (-) y` and `x &~= y` clear the bits of `y` in the variable `x`. In a program for FTEQW, `fteqcc` clears all the others. `x &~ y` works in both.

[answers](../../pkg/answers/README.md) has the QuakeC that we compared.

## Check that nothing changed

This plays every level of a PAK with both programs, once alone and once with a player who roams and shoots, and says where they first differ:

```bash
./bqserver compare old.dat new.dat id1/pak1.pak
```

[Test a mod without a screen](testing.md#do-two-programs-play-the-same) says what it sees, and what it doesn't.

Then try what's here and not there: [the game goes on with each change](live.md), and [your editor shows mistakes](../reference/editors.md) as you type.
