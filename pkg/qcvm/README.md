# qcvm

A virtual machine for Quake's game code, as a library. It loads a `progs.dat` and runs its functions. [bqcvm](../../apps/bqcvm/README.md) is a command around it, and [qcserver](../qcserver/README.md) a server on top of it, which can run whole levels.

To learn Blood from it, [take the tour](../../docs/developing/tour.md).

## Using it

A call runs until the function returns. A builtin that needs more than the VM stops it instead, and the host answers:

```text
let vm = qcvm.Vm.new(progs.Program.from_bytes(bytes)?)
vm.start(function)?
while vm.resume()? is .Some(builtin) {
    match builtin {
        .World(call) => { .. }      // the host's own
        _ => vm.builtin(builtin)?   // maths, text, entities
    }
}
```

`vm.step()` in the place of `vm.resume()` runs a single statement, and `vm.here()` says which is next. `vm.call(function)` is the loop for a program that needs no host. The caller provides an `Outside` for what programs print.

## What it covers

- All opcodes of the original format (version 6), and those that Hexen II and FTEQW added: whole numbers, 64-bit ones, pointers, arrays, `switch` and more. Programs in FTEQW's 32-bit format run too. A program can have as many globals as there's memory for, up to 267 million.
- Every builtin that Quake offers to server code, and most of what [FTEQW](https://github.com/fte-team/fteqw), DarkPlaces, QuakeSpasm-Spiked and the re-release added to them: text, buffers, tables, JSON, files, and entities and their fields. [Tables](table/table.blood) list them all, by subject. The ones that need a level or a model are in [qcserver](../qcserver/README.md), and those that draw, play sounds or read messages in [qcclient](../qcclient/README.md).
- The programs of Hexen II and its mission pack, and those of menus, `menu.dat`. Some builtins have other numbers there: [Hexen II's](table/hexen.blood) and [the menus'](table/menu.blood).
- [The names](table/extensions.blood) by which a program asks with `checkextension` what it can use.
- Memory that a program asks for with `memalloc`, 64 MB of it in all. A host reads a `struct` that a program points at with `vm.read_words(pointer, count)`.
- [Limits](machine/limits.blood) on how much a program may do and hold, for a host that runs what strangers wrote. They count work and not time, so the same program always stops at the same place.
- The state of a program that runs, as plain data. `vm.state()` takes it, and `vm.restore(state)` goes on from it to the same result. Everything in it goes by name, so it also fits a program that was changed since, and `restore` says what that has no place for. As in FTEQW, blocks of `memalloc` and JSON that the program has read aren't in it, nor are the files that it has open.
- Another program for a VM that runs, with `vm.adopt(program)`. [qcserver](../qcserver/README.md#another-program-while-it-runs) says what goes along.

## What programs ask for in vain

FTEQW has 785 names for its builtins, and 729 of them do something. All are known here:

| | |
|---|---|
| Work | 576. 39 of those are [second names](table/names.blood) for others, such as `tq_strlen` for `strlen` |
| Are [absent](table/absent.blood) | 137, which this engine has no use for, or not yet. Each has its reason there |
| Are [barred](table/barred.blood) | 16, with which a program could do harm, such as sending to any address, downloading or databases |

A program that asks for one of the last two hears that it didn't work, and goes on. Of the 108 programs in the games and mods that we have, at least 97 ask for none that is absent, or only for `logfrag`, which notes down who killed whom. The others are:

| Program | Asks in vain for |
|---|---|
| Nuclide and FreeCS | Bodies that fall by physics, brushes and terrain to edit, ways through a level, consoles on the page, and shaders, skins and fonts. Nuclide's menu also asks for lists of packages |
| The re-release's `mg3` | Boxes in the view, for authors of levels |
| `csqctest`, FTEQW's example | A browser on the page, terrain to edit, and news of single models |
| Top-Down Quake | One shader |

## Speed

Five small QuakeC programs on this VM (as `bqcvm`), on the one that comes with [gmqcc](https://github.com/graphitemaster/gmqcc), in C++, and on the crate [qcvm](https://crates.io/crates/qcvm) 0.7.0, in Rust, which is no relation. The crate can interpret a program or compile it with its JIT:

| | bqcvm | gmqcc | Rust | Rust, JIT |
|---|---:|---:|---:|---:|
| Arithmetic | 4.1 ms | 5.3 | 58.9 | 5.6 |
| Calls | 8.1 ms | 9.5 | 82.0 | 19.4 |
| Vectors | 6.1 ms | 6.4 | 111.9 | 9.5 |
| Entities | 4.0 ms | 4.4 | 64.1 | 20.7 |
| Monsters | 7.1 ms | 8.3 | 99.6 | 39.2 |
| bqcvm's share of the time, geometric mean | | **0.87** | **0.07** | **0.37** |

These are processor times from the performance cores of an Apple M4 Pro, without the time to start up. They're from 27 December 2026, with our side built with `--lto full`. The JIT's include compiling the program, which takes 1 to 6 ms. Neither of the others is made for speed: gmqcc's VM is there to test its compiler, and the crate to be easy to build into an engine. [`bqbench vm`](../../bench/README.md) measures the five again, and [machine/loop.blood](machine/loop.blood) says where this VM gets its speed.

Whole numbers, which programs of version 7 count with, are as fast as floats: the same sums take 4.3 ms with them and 4.2 without, on a PC with Linux. Before 0.1.5 they went through the slow part of the VM.

How much of a level's time goes to the interpreter depends on the mod. In the busy levels that we measured it was between a twentieth and a half. The rest goes to moving things, finding what's near them, and what the program asks of the engine.

## Differences

What a program asks for gets the same answer as in FTEQW, but for these:

| | Here | In FTEQW |
|---|---|---|
| A pointer | Counts bytes in the program's own memory: its fields, its globals and its text. Each use is checked, so a program can't reach the engine's memory, whatever it does | Reaches anything that the engine keeps for its programs |
| `memcpy`, `memcmp` and `memfill8` with an offset | Start that far on | Check the place that far on, and then use the start |
| `base64encode` with an offset | Starts that far on, as its description there says | Starts at the pointer |
| `base64decode` of text that isn't base64 | Returns no block, and a size of 0 | Takes each wrong letter for a zero |
| `fread`, up to the end of the file | Only needs room for what there is | Needs room for all that was asked for |
| The room that a function asks for with `PUSH` | Starts as zeros, so a run always gives the same result | Holds what was there before |
| A letter counted from one of the engine's strings | Is a new string with the rest | Is another string, or none |
| A file that a program closes | Takes the old one's place once all of it is written | Is written over the old one, so an interruption leaves half of it |
| Buffers and tables | Are part of a saved game, all of them | Are too, but for buffers that the program marks |
| `strncmp` | Returns -1, 0 or 1 | Returns how far apart the letters are, so a program can only go by the sign |
| `!=` on two strings | Is 1 if they differ | Is what C's `strcmp` says, which can be negative |
| `strdecolorize` | Keeps what follows `^^`, which is how the text shows, and how long `strlennocol` says it is | Doesn't |
| `fcopy` | Copies the first file to the second | Opens the first for both, and writes over what it should read |

[`bqbench fuzz`](../../bench/README.md) runs random programs here and on gmqcc's VM, and looks for differences.
