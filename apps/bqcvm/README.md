# bqcvm

`bqcvm`, short for Blood QCVM, is a virtual machine for Quake's game code, written in [Blood](https://github.com/anomalyco/blood). It loads a `progs.dat` and runs its functions. Whatever a program asks of the engine that needs a level or players is up to a host, such as [bqserver](../bqserver/README.md).

It's also meant as a program to learn Blood from: real work, in small files that say why they are the way they are. **[Take the tour](TOUR.md).**

## Try it

You need [Blood](https://github.com/anomalyco/blood) 0.0.22 and Clang 16 or later, but not Quake. Blood runs on macOS 15 or later on Apple silicon, and on Linux. It changes quickly before version 1.0, so another version may not build this.

From the root of the repository:

```bash
blood build bqcvm.main && blood test bqcvm
```

[`examples/hello`](../../examples/hello/) is a small QuakeC program with its compiled `progs.dat`:

```text
$ ./bqcvm run examples/hello/progs.dat main
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
returned 0.0 or '0.000000 0.000000 0.000000'
$ ./bqcvm dis examples/hello/progs.dat fact
fact: hello.qc, 1 parameter, 2 local words
      1  LE         n, $42=1.0, $43
      2  IFNOT      $43, -> 4
      3  RETURN     $42=1.0
      4  SUB_F      n, $42=1.0, $44
      5  STORE_V    $44, parm0
      6  CALL1      fact
      7  STORE_F    return, rest
      8  MUL_F      n, rest, $45
      9  RETURN     $45
     10  DONE       $0
```

| Command | What it does |
|---|---|
| `bqcvm info FILE` | Sizes and checksum |
| `bqcvm dis FILE [FUNCTION]` | Lists the code |
| `bqcvm run FILE FUNCTION [ARG...]` | Calls one function, and shows what it returned in each way that makes sense: a program doesn't record the type |

`FILE` is a `progs.dat` or a game's `.pak`. To run whole levels, use [bqserver](../bqserver/README.md).

## The Blood in it

| Feature | A good place to see it |
|---|---|
| Effects: `needs` lists everything a function can touch | [cli/commands.blood](cli/commands.blood) |
| Services and layers: `main` provides the real system, tests an imaginary one | [machine/console.blood](machine/console.blood), [cli/commands_tests.blood](cli/commands_tests.blood) |
| Parallel work: every level at once, with the results in order | [bqserver/cli/check.blood](../bqserver/cli/check.blood) |
| Typed errors: `fails`, `?` and `catch` | [cli/open.blood](cli/open.blood) |
| Enums and exhaustive `match` | [bqserver/physics/turn.blood](../bqserver/physics/turn.blood), [bqserver/game/outbox.blood](../bqserver/game/outbox.blood) |
| Recursive enums and your own `Show` | [machine/expressions_tests.blood](machine/expressions_tests.blood) |
| Generics, traits, and enums that derive their own names | [machine/definitions.blood](machine/definitions.blood) |
| Value types and borrowing | [math/vec3.blood](math/vec3.blood), [machine/memory.blood](machine/memory.blood) |
| Constant tables | [progs/op.blood](../../pkg/progs/op.blood) |
| Contracts: `requires` and `ensures` | [machine/calls.blood](machine/calls.blood), [builtins/random.blood](builtins/random.blood) |
| Safe code that is fast: sizes that let the compiler drop bounds checks, and `defer` | [machine/loop.blood](machine/loop.blood) |
| Budgets: a test that fails if the interpreter allocates | [machine/run_tests.blood](machine/run_tests.blood) |
| Fuzzing: damaged files never crash it | [progs/load_tests.blood](../../pkg/progs/load_tests.blood), [bqserver/world/level_tests.blood](../bqserver/world/level_tests.blood) |
| Property tests: random programs against Blood's own answers | [machine/expressions_tests.blood](machine/expressions_tests.blood) |

## As a library

A call runs until the function returns. A builtin that needs more than the VM stops it instead, and the host answers:

```text
let vm = Vm.new(progs.Program.from_bytes(bytes)?)
vm.start(function)?
while vm.resume()? is .Some(builtin) {
    match builtin {
        .SetOrigin => { .. }        // the host's own
        _ => vm.builtin(builtin)?   // maths, text, entities
    }
}
```

`vm.call(function)` is that loop for a program that needs no host. The caller provides a `Console` for what programs print.

## What it covers

- All opcodes of the original format (version 6).
- Every builtin that Quake offers to server code, and the commonest that later engines added, such as `strcat` and `sprintf`. They work as in [FTEQW](https://github.com/fte-team/fteqw), and [one table](builtins/table.blood) lists them all. The ones that need a level are in [bqserver](../bqserver/README.md).

## Speed

Five small QuakeC programs made up for this, on this VM and on the one that comes with [gmqcc](https://github.com/graphitemaster/gmqcc), which is C++ built with `-O3`:

| | bqcvm | gmqcc | bqcvm / gmqcc |
|---|---|---|---|
| Arithmetic | 3.6 ms | 5.4 ms | 0.67 |
| Calls | 6.8 ms | 9.3 ms | 0.73 |
| Vectors | 6.4 ms | 6.8 ms | 0.94 |
| Entities | 4.2 ms | 4.7 ms | 0.90 |
| Monsters | 5.5 ms | 7.8 ms | 0.70 |
| Geometric mean | | | **0.78** |

The same programs, in a later run, on [qcvm](https://crates.io/crates/qcvm) 0.7.0, a VM in Rust. It can interpret a program, as the others do, or compile it to machine code with its JIT:

| | qcvm | bqcvm / qcvm | its JIT | bqcvm / JIT |
|---|---|---|---|---|
| Arithmetic | 63.0 ms | 0.08 | 6.5 ms | 0.73 |
| Calls | 84.7 ms | 0.08 | 19.5 ms | 0.35 |
| Vectors | 122.7 ms | 0.05 | 9.4 ms | 0.69 |
| Entities | 70.2 ms | 0.07 | 22.0 ms | 0.21 |
| Monsters | 106.4 ms | 0.05 | 40.6 ms | 0.14 |
| Geometric mean | | **0.07** | | **0.35** |

qcvm is made to be easy to build into an engine, and its README says that it isn't made to be fast. It checks the type of each value as it runs, and asks the engine for each field of an entity. The JIT's times include compiling the program, which takes 1 to 6 ms.

Real game code gains less over gmqcc's VM. The AI of 36 of Quake's own monsters, with the engine's part done in QuakeC, took **0.85** of gmqcc's time. That was measured by hand, and isn't part of `bqbench`.

These are processor times from the performance cores of an Apple M4 Pro, without the time to start up. On its efficiency cores bqcvm and gmqcc's VM are closer. [`bqbench vm`](../../bench/README.md) measures the five again, and says how. Expect them to move, as the speed also depends on where a build happens to place the code in memory. gmqcc's VM is there to test its compiler, not to win races. [machine/loop.blood](machine/loop.blood) says where this one gets its speed.

In a real level the interpreter is a small part of the work, and most of the time goes to collision. `bqserver check` plays a minute of all 29 levels in Quake's second PAK in a fifth of a second on that machine's 12 cores, which is 1.6 seconds of processor time.

## How it's checked

`blood test` needs nothing else, except that the first run fetches `verify`, Blood's own package for property tests. The tests write their own programs and levels, so they are also the shortest examples of how each part is used. (`blood lint` reads `verify` too, and all its advice is about that.)

[`bqbench fuzz`](../../bench/README.md) runs random programs here and on gmqcc's VM, from two or three compilers, and looks for differences.
