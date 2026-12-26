# qcvm

A virtual machine for Quake's game code, as a library. It loads a `progs.dat` and runs its functions. [bqcvm](../../apps/bqcvm/README.md) is a command around it, and [qcserver](../qcserver/README.md) a server on top of it, which can run whole levels.

It's also meant to learn Blood from: real work, in small files that say why they are the way they are. **[Take the tour](../../TOUR.md).**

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

`vm.step()` in the place of `vm.resume()` runs a single statement, and `vm.here()` says which is next: `bqcvm debug` is made of that. `vm.call(function)` is the loop for a program that needs no host. The caller provides a `Console` for what programs print.

## What it covers

- All opcodes of the original format (version 6), and those that Hexen 2 and FTEQW added: whole numbers, 64-bit ones, pointers, arrays, `switch` and more.
- Every builtin that Quake offers to server code, and most of what [FTEQW](https://github.com/fte-team/fteqw), DarkPlaces, QuakeSpasm-Spiked and the rerelease added to them: text, buffers, tables, JSON, files, and entities and their fields. [Tables](table/table.blood) list them all, by subject. The ones that need a level are in [qcserver](../qcserver/README.md).
- Hexen II's programs, and those of its mission pack Portal of Praevus. They have [other numbers](table/hexen.blood) for some builtins, and some of their own.
- The programs of menus, `menu.dat`. The same builtins have [other numbers](table/menu.blood) there.
- [The names](table/extensions.blood) by which a program asks with `checkextension` what it can use. A test looks up every builtin, field and global that a name stands for, so none promises what isn't there.
- Memory that a program asks for with `memalloc`, 64 MB of it in all, and its other functions. `fread` and `fwrite` bring it bytes of a file and back, `base64encode` and `base64decode` text, and `find_list` a list of entities, which goes by itself once nothing points into it. A host reads a `struct` that a program points at with `vm.read_words(pointer, count)`.
- [Limits](machine/limits.blood) on how much a program may do and hold, for a host that runs what strangers wrote. It counts work and not time, so the same program always stops at the same place.
- The state of a program that runs, as plain data. `vm.state()` takes it, and `vm.restore(state)` goes on from it to the same result. Everything in it goes by name, so it also fits a program that was changed since, and `restore` says what that has no place for. As in FTEQW, blocks of `memalloc` aren't in it.

What draws, plays sounds or reads messages on a player's machine is in [qcclient](../qcclient/README.md). What needs a model, such as its frames and bones, is in qcserver as well.

## What programs ask for in vain

FTEQW has 785 names for its builtins, and 729 of them do something in one of its three kinds of program. All are known here:

| | |
|---|---|
| Work | 557. 39 of those are [second names](table/names.blood) for others, such as `tq_strlen` for `strlen` |
| Are [absent](table/absent.blood) | 156, which this engine has no use for, or not yet. Each has its reason there |
| Are [barred](table/barred.blood) | 16, with which a program could do harm, such as sending to any address, downloading or databases |

A program that asks for one of the last two hears that it didn't work, and goes on. Of the 108 programs in the games and mods that we have, at least 97 ask for none that is absent, or only for `logfrag`, which notes down who killed whom. The others are:

| Program | Asks in vain for |
|---|---|
| Nuclide and FreeCS | Bodies that fall by physics, brushes and land to edit, ways through a level, consoles on the page, and shaders, skins and fonts. Nuclide's menu also asks for lists of servers and of packages |
| The rerelease's `mg3` | Boxes in the view, for whoever makes a level |
| `csqctest`, FTEQW's example | A browser on the page, land to edit, and news of single models |
| Top-Down Quake | One shader |

## Speed

Five small QuakeC programs made up for this, on this VM (as `bqcvm`) and on the one that comes with [gmqcc](https://github.com/graphitemaster/gmqcc), which is C++ built with `-O3`:

| | bqcvm | gmqcc | bqcvm / gmqcc |
|---|---|---|---|
| Arithmetic | 3.6 ms | 5.4 ms | 0.66 |
| Calls | 6.6 ms | 9.4 ms | 0.70 |
| Vectors | 6.4 ms | 6.6 ms | 0.97 |
| Entities | 4.3 ms | 4.6 ms | 0.94 |
| Monsters | 5.5 ms | 7.7 ms | 0.71 |
| Geometric mean | | | **0.79** |

The same programs on a VM in Rust, the crate [qcvm](https://crates.io/crates/qcvm) 0.7.0. It has the same name as this package, but is no relation, and the table calls it `rust-qcvm`. It can interpret a program, as the others do, or compile it to machine code with its JIT:

| | rust-qcvm | bqcvm / rust-qcvm | its JIT | bqcvm / its JIT |
|---|---|---|---|---|
| Arithmetic | 61.9 ms | 0.06 | 5.9 ms | 0.61 |
| Calls | 84.5 ms | 0.08 | 19.2 ms | 0.34 |
| Vectors | 122.5 ms | 0.05 | 9.5 ms | 0.67 |
| Entities | 69.8 ms | 0.06 | 21.6 ms | 0.20 |
| Monsters | 105.1 ms | 0.05 | 39.7 ms | 0.14 |
| Geometric mean | | **0.06** | | **0.33** |

The crate is made to be easy to build into an engine, and its README says that it isn't made to be fast. It checks the type of each value as it runs, and asks the engine for each field of an entity. The JIT's times include compiling the program, which takes 1 to 6 ms.

Real game code gains less over gmqcc's VM. The AI of 36 of Quake's own monsters, with the engine's part done in QuakeC, took **0.85** of gmqcc's time. That was measured by hand, and isn't part of `bqbench`.

These are processor times from the performance cores of an Apple M4 Pro, without the time to start up. On its efficiency cores bqcvm and gmqcc's VM are closer. [`bqbench vm`](../../bench/README.md) measures the five again, and says how. Expect them to move, as the speed also depends on where a build happens to place the code in memory. gmqcc's VM is there to test its compiler, not to win races. [machine/loop.blood](machine/loop.blood) says where this one gets its speed.

In a real level the interpreter is a small part of the work, and most of the time goes to collision. `bqserver check` plays a minute of all 29 levels in Quake's second PAK in 0.15 seconds on that machine's 12 cores, which is 1.3 seconds of processor time.

## Differences

What a program asks for gets the same answer as in FTEQW, but for these. To compare, a program put 136 questions to both, in a level, with those of qcserver among them.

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
| `strdecolorize` | Keeps what follows `^^`, which is how the text shows, and how long `strlennocol` says it is | Doesn't |
| `fcopy` | Copies the first file to the second | Opens the first for both, and writes over what it should read |

## How it's checked

`blood test` needs nothing else, except that the first run fetches `verify`, Blood's own package for property tests. The tests write their own programs and levels, so they are also the shortest examples of how each part is used. (`blood lint` reads `verify` too, and all its advice is about that.)

[`bqbench fuzz`](../../bench/README.md) runs random programs here and on gmqcc's VM, from two or three compilers, and looks for differences. The added opcodes were compared by hand with FTEQW's own VM, which it can build as a program of its own: 5000 random operations, and a program that uses pointers, arrays and `switch`, gave the same results.

## The Blood in it

| Feature | A good place to see it |
|---|---|
| Effects: `needs` lists everything a function can touch | [bqcvm/cli/commands.blood](../../apps/bqcvm/cli/commands.blood) |
| Services and layers: `main` provides the real system, tests an imaginary one | [machine/console.blood](machine/console.blood), [bqcvm/cli/commands_tests.blood](../../apps/bqcvm/cli/commands_tests.blood) |
| Parallel work: every level at once, with the results in order | [bqserver/cli/check.blood](../../apps/bqserver/cli/check.blood) |
| Typed errors: `fails`, `?` and `catch` | [bqcvm/cli/open.blood](../../apps/bqcvm/cli/open.blood) |
| Enums and exhaustive `match` | [qcserver/physics/turn.blood](../qcserver/physics/turn.blood), [qcserver/game/outbox.blood](../qcserver/game/outbox.blood) |
| Recursive enums and your own `Show` | [machine/expressions_tests.blood](machine/expressions_tests.blood) |
| Generics, traits, and enums that derive their own names | [machine/definitions.blood](machine/definitions.blood) |
| Value types and borrowing | [math/vec3.blood](math/vec3.blood), [machine/memory.blood](machine/memory.blood) |
| Constant tables | [progs/op.blood](../progs/op.blood) |
| Contracts: `requires` and `ensures` | [machine/calls.blood](machine/calls.blood), [builtins/random.blood](builtins/random.blood) |
| Safe code that is fast: sizes that let the compiler drop bounds checks, and `defer` | [machine/loop.blood](machine/loop.blood) |
| Budgets: a test that fails if the interpreter allocates | [machine/run_tests.blood](machine/run_tests.blood) |
| Fuzzing: damaged files never crash it | [progs/load_tests.blood](../progs/load_tests.blood), [qcserver/world/level_tests.blood](../qcserver/world/level_tests.blood) |
| Property tests: random programs against Blood's own answers | [machine/expressions_tests.blood](machine/expressions_tests.blood) |
