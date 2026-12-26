# bqcvm

`bqcvm`, short for Blood QCVM, looks into programs for the Quake VM, turns them back into QuakeC and runs their functions. The VM itself is a library, [qcvm](../../pkg/qcvm/README.md), which also says how fast it is and how it's checked.

You need [Blood](https://github.com/anomalyco/blood) 0.0.23 and Clang 16 or later, but not Quake. Blood runs on macOS 15 or later on Apple silicon, and on Linux. It changes quickly before version 1.0, so another version may not build this.

From the root of the repository:

```bash
blood build bqcvm.main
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
| `bqcvm info FILE` | Sizes, and which engine the program is for |
| `bqcvm dis FILE [FUNCTION]` | Lists the code |
| `bqcvm decompile FILE [-o FOLDER]` | Turns it [back into QuakeC](#back-into-quakec) |
| `bqcvm run FILE FUNCTION [ARG...]` | Calls one function, and shows what it returned in each way that makes sense: a program doesn't record the type. An argument is a number, a vector such as `"'1 2 3'"`, or text, as the parameter has it |
| `bqcvm run --trace FILE FUNCTION [ARG...]` | Does the same, and [shows each statement](#a-trace) before it runs |
| `bqcvm debug FILE FUNCTION [ARG...]` | Calls one function, and [stops in it](#stopping-to-look) to look around |

## Back into QuakeC

If a mod's source is lost, `decompile` writes it anew from the program, in the files that it had:

```text
$ ./bqcvm decompile examples/hello/progs.dat -o /tmp/hello
/tmp/hello: 2 functions in 1 file
Compiled again, 2 do the same, 2 of them with the same instructions
```

It compiles that again as `bqcc` would, compares the two, and names each function that isn't the same. In Quake 1.06 all 2,025 are. Without `-o`, the folder is in the current one and has the program's name. Files that are there already are left alone, and then it writes nothing.

Comments are gone, and so are the names of constants and frames. [recover](../../pkg/recover/README.md#what-it-cant-know) says what else can't be known, and which programs it was tried with.

## Stopping to look

`debug` stops at the function's start and asks what to do. This is [`examples/hello`](../../examples/hello/) again, compiled with `bqcc -g`:

```text
$ ./bqcvm debug progs.dat fact 3
fact (hello.qc:16)  if (n <= 1) return 1;
> break 18
stops at fact (hello.qc:18)
> c
fact (hello.qc:18)  return n * rest;
> locals
n = 2
rest = 1
> calls
  in fact (hello.qc:18)
  in fact (hello.qc:17)
> c
fact (hello.qc:18)  return n * rest;
> print rest
rest = 2
> c
returned 6.0 or '6.000000 0.000000 0.000000'
```

| Command | What it does |
|---|---|
| `break PLACE` | Stops at a function, at `FILE:LINE`, or at `LINE` of the file where the program is now. A line without code stands for the next one that has some |
| `watch NAME` | Stops when a global, a local, or a field such as `self.health` changes, and says where that was. A field stays that of the entity which `self` is now |
| `delete [NAME]` | Forgets all of those, or one, by what it was asked for as |
| `continue` | Goes on to the next stop |
| `step`, `next` | Go on to the next line. `step` goes into functions, and `next` over them |
| `finish` | Goes on until this function returns |
| `print NAME` | Shows a global, a local, a field, or all fields of an entity that aren't zero. An entity can be a number, as in `print 3` and `print 3.health` |
| `locals`, `calls` | Show the function's parameters and locals, and which functions are running |
| `help`, `quit` | List the commands, and leave |

The first letter is enough for all but `calls`, and an empty line does the last command again. It also stops where the program calls `break()`. After a fault it goes no further, but still shows what there was. It reads standard input, so `bqcvm debug progs.dat main < commands.txt` works too.

For lines it needs a `progs.lno` beside the program, which `bqcc -g` and `fteqcc` write. Without one it goes by statements. It shows the text of a line if the source is beside the program too, or in the folder that `--source` names. Only functions that need no level around them run here, as with `run`.

## A trace

`run --trace` shows each statement with what it reads at that moment, under the line that it's from:

```text
$ ./bqcvm run --trace progs.dat fact 2
fact (hello.qc:16)  if (n <= 1) return 1;
      1  LE         n=2.0, $40=1.0, $43
      2  IFNOT      $43=0.0, -> 4
fact (hello.qc:17)  rest = fact(n - 1);
      4  SUB_F      n=2.0, $40=1.0, $43
      5  STORE_V    $43=1.0, parm0
      6  CALL1      fact
fact (hello.qc:16)  if (n <= 1) return 1;
      1  LE         n=1.0, $40=1.0, $43
      2  IFNOT      $43=1.0, -> 4
      3  RETURN     $40=1.0
fact (hello.qc:17)  rest = fact(n - 1);
      7  STORE_F    return=1.0, rest
fact (hello.qc:18)  return n * rest;
      8  MUL_F      n=2.0, rest=1.0, $43
      9  RETURN     $43=2.0
returned 2.0 or '2.000000 0.000000 0.000000'
```

A program can do that itself for a part of its code, between `traceon()` and `traceoff()`, but that goes without the lines. Two more builtins print what a program has: `eprint(e)` an entity's fields, and `coredump()` those of all entities.

## When something goes wrong

If a function goes wrong, `run` says which ones were running. With a `progs.lno` beside the program, which `bqcc -g` and `fteqcc` write, it says at which line each was:

```text
bqcvm: program error: too deep
  at statement 6
  in deep (a.qc:9)
  in main (a.qc:20)
```

`FILE` is a `progs.dat` or a game's `.pak`. To run whole levels, use [bqserver](../bqserver/README.md).
