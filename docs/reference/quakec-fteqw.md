[All pages](../README.md) / Reference

# QuakeC for FTEQW

What bqcc compiles with `-T fte`. Only FTEQW and bqtools' own programs run it.

FTEQW added instructions, some for whole numbers and some for places in memory. `#pragma target fte`, or `-T fte`, makes a program that uses them. No other engine runs it, and nor does the re-release. The program is about a tenth smaller, and no faster on [our VM](../../pkg/qcvm/README.md).

```c
#pragma target fte

int total;
void(float *health, int by) heal = { *health += by; total += by; };
void() think = { heal(&self.health, 5i); };
```

| | |
|---|---|
| `int`, `__uint` | Whole numbers of 32 bits, with every operator. `7 / i` is a `float`, as 7 is one, and `7i / i` is an `int`. `7u` is a `__uint` |
| `__int64`, `__uint64` | The same of 64 bits: `7l` and `7ul`, or `7ll` and `7ull` |
| `__double` | A number of 64 bits with a fraction: `0.1d`. It's also what a `float` and a whole number of 64 bits make, where `fteqcc` has a `float`, which can't hold them |
| `&x` | Where a variable, a field, a member or an element is. A field has a place only once `spawn` has made its entity |
| `*p`, `p[i]`, `p->member` | What's there. `p + 1` is the place after it, and `p - q` how many lie between two |
| `void *` | A place for anything, which counts in bytes |
| `s[i]` | A character of a string, by its number. Only one that the engine made can be changed |
| `f(list)` | Passes the place of an array's first element, for `void(float *all) f` or `void f(float all[])` |

An index past the end of an array stops such a program, and the message says so. A number is a `float` unless a letter such as `i` or `u` follows it, and a `float` is only exact to 24 bits: `16777217` becomes `16777216`, and `16777217i` stays.

## Programs too big for other engines

Id's format has 16 bits for the number of a global, and for how far a jump goes. With `-T fte`, a program can have more than 65,536 globals, and a function more than 32,767 statements. If it does, bqcc writes FTEQW's format with 32 bits for each. A program that fits stays in the smaller one.

- bqtools runs such a program too. DarkPlaces loads one with many globals, but not with a jump that's too long. [`--engines`](bqcvm.md#which-engines-have-it) says which engines load yours.
- 2,097,152 globals are the most, as with `fteqcc` unless a program asks it for more. So an array whose length is wrong by a few digits is a mistake, and doesn't fill your memory.
- The fields of an entity still have room for 65,535 words.
- `-O` leaves a function of more than 32,767 statements as it is.

`fteqcc` changes to that format by itself, whatever the target is. bqcc says that the program is too big, and you add `-T fte`.

## The engine's own functions

FTEQW writes a header with all of its builtins for you: `pr_dumpplatform` in its console puts `fteextensions.qc` into the folder that `pr_sourcedir` names. bqcc compiles it, with and without `-T fte`, for a server's program, a `csprogs.dat` and a menu. bqtools has no such command. [qcvm](../../pkg/qcvm/README.md#what-it-covers) says which builtins it knows.

## Beside `fteqcc`

`fteqcc` has a target for each version of FTEQW that added something, such as `fte_5768`. Those all mean `fte` here. `dp` and `qss` mean `id`, which those engines run too.

`fteqcc` takes a `__uint` over 2147483647 for a negative number where it's made a `float`, and gets `%`, division and `if` wrong for some 64-bit numbers. `bqcc` doesn't.
