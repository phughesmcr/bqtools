# bqcvm

`bqcvm`, short for Blood QCVM, looks into programs for the Quake VM and runs their functions. The VM itself is a library, [qcvm](../../pkg/qcvm/README.md), which also says how fast it is and how it's checked.

You need [Blood](https://github.com/anomalyco/blood) 0.0.22 and Clang 16 or later, but not Quake. Blood runs on macOS 15 or later on Apple silicon, and on Linux. It changes quickly before version 1.0, so another version may not build this.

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
| `bqcvm info FILE` | Sizes and checksum |
| `bqcvm dis FILE [FUNCTION]` | Lists the code |
| `bqcvm run FILE FUNCTION [ARG...]` | Calls one function, and shows what it returned in each way that makes sense: a program doesn't record the type |

If a function goes wrong, `run` says which ones were running. With a `progs.lno` beside the program, which `bqcc -g` and `fteqcc` write, it says at which line each was:

```text
bqcvm: program error: too deep
  at statement 6
  in deep (a.qc:9)
  in main (a.qc:20)
```

`FILE` is a `progs.dat` or a game's `.pak`. To run whole levels, use [bqserver](../bqserver/README.md).
