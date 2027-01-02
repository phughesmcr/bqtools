[All pages](../README.md) / Reference

# Macros and files in QuakeC

The directives that bqcc takes in [QuakeC](quakec.md), what an `#if` can ask, and which macros there are from the start.

These work with `--std=qcc` too:

| | |
|---|---|
| `#define NAME`, `#define NAME VALUE`, `#undef NAME` | What's defined in one file counts in those after it |
| `#define TWICE(x) ((x) * 2)` | A macro with arguments, as in C: without a `(` after it, `TWICE` is just a name |
| `#x`, `a##b`, `...` | In what a macro stands for, as in C: the text of an argument, two words joined to one, and any number of arguments, which are then `__VA_ARGS__`. `__VA_COUNT__` is how many there are |
| `#append NAME VALUE` | Adds to what `NAME` stands for |
| `#ifdef`, `#ifndef`, `#else`, `#endif`, `#elifdef`, `#elifndef` | |
| `#if`, `#elif` | [A condition](#what-an-if-can-ask) |
| `#error text`, `#warning text`, `#message text` | Says the text, and the first stops there. What `#message` says isn't a warning |
| `#include "other.qc"` | Between definitions. The path starts from the folder of the file that it's in. If there's no such file, it's looked for in the folders of `-I` and `#pragma includedir`, in order |
| `#includelist` … `#endlist` | The same, for a list of files |
| `#output "progs.dat"`, `#pragma PROGS_DAT "progs.dat"` | Where the program goes, from the folder of the file that says so |
| `#pragma sourcefile csprogs.src` | Compiles this program too, by itself. It can name several. A `progs.src` that declares nothing makes no program of its own |
| `#pragma includedir "lib"` | Adds a folder in which to look for files, from there too |
| `#pragma target fte` | Says [which engine](quakec-fteqw.md) the program is for, before its first definition |
| `#pragma once` | The file counts only the first time that it's read |
| `#pragma noref 1`, `#pragma noref 0` | Between these, [an engine's function](#an-engines-function-after-one-with-a-body) takes the place of one with a body, but not with `--std=qcc` |
| `#pragma warning disable Q205` | Says [which warnings](bqcc.md#warnings) to give from there on |
| `#eof`, `#pragma DONT_COMPILE_THIS_FILE` | Leaves out the rest of the file |
| `#pragma file(ai.qc)`, `#pragma line(50)` | Say where the lines after them are from, if another program wrote the file. Messages, `__FILE__` and `__LINE__` go by that |
| `#copyright`, and any other `#pragma` but `flag` | Change nothing. `bqcc` [warns](bqcc.md#warnings) about a `#pragma` that should do something |

A `\` at the end of a line joins the next one to it. A string goes on too, and has the end of the line in it. In a path, it's the same as a `/`.

These stand for something from the start:

| | |
|---|---|
| `__FILE__`, `__LINE__`, `__LINESTR__` | The file and the line that they're used in, the last one as text |
| `__FUNC__`, `__func__` | The name of the function, as text |
| `__DATE__`, `__TIME__` | When the program was compiled, such as `"Fri 04 Jul 1997"` and `"12:00"`. The time is UTC |
| `__QCCVER__` | `"bqcc "` and its version |
| `__NULL__` | `0`, which is none of any type, but only a number with `--std=qcc` |
| `FTEQCC`, `__FTEQCC__` | Nothing, but they're defined for an `#ifdef`, as the source that asks for `fteqcc` works here too |

Any other directive is refused. A `progs.src` that starts with a directive is source itself. Any other is a list of files, as in `qcc`. Something wrong in what a macro stands for is reported where the macro is used.

## What an `#if` can ask

An `#if` takes whole numbers, macros that stand for one, `defined(NAME)`, `!`, brackets, comparisons, `&&` and `||`. A name that isn't defined is 0.

As in `fteqcc`, and unlike in C, `&&` doesn't come before `||`, and they group to the right: `#if A && B || C` is `A && (B || C)`. Brackets make it clear. Where `fteqcc` leaves out what it can't read at the end of the line, `bqcc` refuses it.

## An engine's function after one with a body

```c
float(float x) floor = { … };
#pragma noref 1
float(float x) floor = #37;
```

Here every call of `floor` goes to the engine's, also above the `#pragma`. Without that line the body stays, and the `#37` changes nothing. `fteqcc` does the same, but also uses `noref` to leave out what nothing uses. `bqcc` always keeps it.
