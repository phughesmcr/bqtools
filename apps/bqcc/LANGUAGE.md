# The QuakeC that bqcc takes

[bqcc](README.md) compiles id's QuakeC and most of what came later. This page has the details:

- [Macros and files](#macros-and-files)
- [What it takes of later QuakeC](#what-it-takes-of-later-quakec), with [classes](#classes), [properties](#properties) and [whole numbers](#whole-numbers)
- [What only FTEQW runs](#what-only-fteqw-runs)
- [Hexen II](#hexen-ii)
- [A body after another](#a-body-after-another), [an index past the end](#an-index-past-the-end), [characters in a string](#characters-in-a-string) and [saved games](#what-a-saved-game-keeps)
- [Where qcc differs](#where-qcc-differs)

## Macros and files

These work with `--std=qcc` too:

| | |
|---|---|
| `#define NAME`, `#define NAME VALUE`, `#undef NAME` | What's defined in one file counts in those after it |
| `#define TWICE(x) ((x) * 2)` | A macro with arguments, as in C: without a `(` after it, `TWICE` is just a name |
| `#x`, `a##b`, `...` | In what a macro stands for, as in C: the text of an argument, two words joined to one, and any number of arguments, which are then `__VA_ARGS__`. `__VA_COUNT__` is how many there are |
| `#append NAME VALUE` | Adds to what `NAME` stands for |
| `#ifdef`, `#ifndef`, `#else`, `#endif`, `#elifdef`, `#elifndef` | |
| `#if`, `#elif` | [A condition](#what-an-if-can-ask) |
| `#error text`, `#warning text` | Says the text, and the first stops there |
| `#include "other.qc"` | Between definitions. The path starts from the folder of the file that it's in. If there's no such file, it's looked for in the folders of `-I` and `#pragma includedir`, in order |
| `#includelist` … `#endlist` | The same, for a list of files |
| `#output "progs.dat"`, `#pragma PROGS_DAT "progs.dat"` | Where the program goes, from the folder of the file that says so |
| `#pragma sourcefile csprogs.src` | Compiles this program too, by itself. It can name several. A `progs.src` that declares nothing makes no program of its own |
| `#pragma includedir "lib"` | Adds a folder in which to look for files, from there too |
| `#pragma target fte` | Says [which engine](#what-only-fteqw-runs) the program is for, before its first definition |
| `#pragma once` | The file counts only the first time that it's read |
| `#pragma noref 1`, `#pragma noref 0` | Between these, [an engine's function](#an-engines-function-after-one-with-a-body) takes the place of one with a body |
| `#pragma warning disable Q205` | Says [which warnings](README.md#warnings) to give from there on |
| `#pragma DONT_COMPILE_THIS_FILE` | Leaves out the rest of the file |
| `#copyright`, and any other `#pragma` but `flag` | Change nothing. `bqcc` [warns](README.md#warnings) about a `#pragma` that should do something |

A `\` at the end of a line joins the next one to it. In a path, it's the same as a `/`.

These stand for something from the start:

| | |
|---|---|
| `__FILE__`, `__LINE__`, `__LINESTR__` | The file and the line that they're used in, the last one as text |
| `__FUNC__`, `__func__` | The name of the function, as text |
| `__DATE__`, `__TIME__` | When the program was compiled, such as `"Fri 04 Jul 1997"` and `"12:00"`. The time is UTC |
| `__QCCVER__` | `"bqcc 0.1.0"` |
| `__NULL__` | None of any type |
| `FTEQCC`, `__FTEQCC__` | Nothing, but they're defined for an `#ifdef`, as the source that asks for `fteqcc` works here too |

Any other directive is refused. A `progs.src` that starts with a directive is source itself. Any other is a list of files, as in `qcc`. Something wrong in what a macro stands for is reported where the macro is used.

### What an `#if` can ask

An `#if` takes whole numbers, macros that stand for one, `defined(NAME)`, `!`, brackets, comparisons, `&&` and `||`. A name that isn't defined is 0.

As in `fteqcc`, and unlike in C, `&&` doesn't come before `||`, and they group to the right: `#if A && B || C` is `A && (B || C)`. Brackets make it clear. Where `fteqcc` leaves out what it can't read at the end of the line, `bqcc` refuses it.

### An engine's function after one with a body

```c
float(float x) floor = { … };
#pragma noref 1
float(float x) floor = #37;
```

Here every call of `floor` goes to the engine's, also above the `#pragma`. Without that line the body stays, and the `#37` changes nothing. `fteqcc` does the same, but also uses `noref` to leave out what nothing uses. `bqcc` always keeps it.

## What it takes of later QuakeC

These work with `--std=qcc` too:

| | |
|---|---|
| `float x = f();` in a function | A local needs no `local`, and starts with any value |
| `float ALL = AXE \| SHOTGUN;` | Outside one, a first value can be worked out from numbers that are known. `floor`, `ceil`, `rint`, `fabs`, `sqrt`, `sin`, `cos`, `log`, `pow`, `min` and `max` can be in it, where they're the engine's |
| `random(5)`, `random(1, 6)` | From 0 to 5, and from 1 to 6, if the program declares `random` as the engine's |
| `void f(float x) { … }` | The same as `void(float x) f = { … };` |
| `enum Colour { RED, GREEN = 4 };` | Constants. `Colour` is another name for `float`, and `Colour::RED` for `RED` |
| `enum Colour : int { RED }` | Whole numbers in a program for FTEQW. In any other, `Colour` is a `float` still |
| `enum Sound : string { HIT = "hit.wav" }` | Strings, or vectors with `: vector`. Each needs its value |
| `enumflags { A, B, C };` | Constants of a bit each: 1, 2 and 4 |
| `enum class Shape { ROUND };` | The same, but the name is `Shape::ROUND` |
| `vector v = {1, 2, 3};` | A list of what its parts start with |
| `+=`, `-=`, `*=`, `/=`, `&=`, `\|=`, `^=`, `&~=` | `f().x += 1` calls `f` once. `(+)` is another way to write `\|=`, and `(-)` to write `&~=` |
| `++` and `--`, on either side | |
| `%`, `^`, `~`, `-x`, `v / 2` | `~` reaches as far as `!` does: `~a & b` is `~(a & b)` |
| `a ? b : c` | It binds like `=`, so `a && b ? c : d` is `a && (b ? c : d)` |
| `v[i]`, `v.x` | Part `i` of a vector, from 0 to 2, and the same as `v_x` |
| `self->health` | The same as `self.health` |
| `float *p = &self.health; *p = 5;` | Any engine can set a field through a pointer. Only [FTEQW](#what-only-fteqw-runs) can read one that way, or point at anything else |
| `float list[4]`, `list[i]` | For a global, a local, a field or a part of a `struct`. The first element is `list[0]`, and an index past either end gives the element there, or stops a program that's compiled [with `-g`](#an-index-past-the-end). With more than 8192 elements, or with `--std=qcc`, the index has to be known when the program is compiled |
| `float grid[3][2]`, `grid[i][j]` | Three arrays of two. `grid[][2] = {{1, 2}, {3, 4}}` is as long as its list |
| `string names[] = {"a", "b"};` | As long as its list. `names.length` is 2 |
| `typedef .float field_t;` | Another name for a type, which can be an array: `typedef float pair[2];`. A function with a body can't be declared with one |
| `{.frame = 2}` | A list can say which member of a `struct` each value is for. The others start at zero |
| `struct pose { string model; float frame; };` | A type for anything but what a function returns. `p = poses[i]` copies all of it. `typedef struct { … } pose;` is the same |
| `union { float number; string text; }` | One place for either. It takes as many words as the largest |
| `.union { … };`, or a `struct { … };` in another | With no name of its own, its members are those of what it's in |
| `sizeof(pose)`, `sizeof(x)` | How many bytes it takes, which is 4 for a `float` |
| `void(entity e, float loud = 1) f` | `f(self)` is `f(self, 1)` |
| `void(string s, ...count) f = { … };` | How many arguments the `...` took, up to 8 with the others. `va_arg(i, float)` in it is number `i` of them, from 0 on, and `...(i, float)` is the same. `float...` takes any arguments too |
| `void(vector v, optional float size) f` | `f(v)` passes one argument, and an engine can tell. What a function with a body finds in one that was left out is anything |
| `f(self,, 2)` | The second argument is its default |
| `void(vector, float size) f = #321;` | A parameter needs no name, unless the function has a body |
| `[x, y, z]`, `[x, y]` | A vector, whose parts can be worked out. The third is 0 if it's left out. `'320 24'` works too |
| `0xFF`, `'A'`, `'\n'` | Numbers. One that starts with 0, such as `010`, is ten, where `fteqcc` takes it for eight. `bqcc` [warns](README.md#warnings) about it |
| `int` | [A whole number](#whole-numbers) that comes from the engine |
| `(entity)0`, `(float)x` | A zero can be made anything. Otherwise a cast only goes between types that could be assigned to each other |
| `void() f = g;` in a function | A local can hold a function |
| `for (float i = 0; i < 9; i++)` | `i` ends with the loop, and so does what's declared in its body |
| `a ?: b` | `a` if it isn't zero, and `b` if it is. `a` is evaluated once |
| `a, b` | Does `a`, and then gives `b`. In brackets or a condition, or in a `for`, as in `for (i = 0, j = 9; i < j; i++, j--)` |
| `a << b`, `a >> b` | Bits, moved by whole numbers. `-5 >> 1` is `-3`, as it is with a whole number in C |
| `v >< w` | The vector that's square to both |
| `v & w`, `v \| w`, `v ^ w`, `v &= w` | Each part of one with that of the other |
| `if not (x)` | Runs when `x` is 0. As `if (!(x))`, but `!` is also true for a text that's empty, and `if not` only for one that's not there, as `fgets` gives at the end of a file |
| `goto end;`, `end:` | A label can be `:end` too |
| `return = x;` | What a `return;` gives from then on, and the end of the function |
| `(void(float x)) { … }` | A function with no name, as a value |
| `switch`, `break`, `continue` | A `case` can have any value, and is compared in turn. `default` can come anywhere, even in an `if` or a loop that's in the `switch`, and `case 1..5:` is for all numbers from 1 to 5. A `switch` or a condition on a `struct` or an array is refused, where `fteqcc` only warns |
| A declaration without its `;`, at the end of a line | |
| `const` | Nothing can assign to it, where `fteqcc` only warns |
| `class Door : Mover { … };` | [An entity's own fields and functions](#classes) |
| `accessor id : float { … };` | Another name for a type, with [properties](#properties) if it says so |
| `autocvar(speed, 320)` | A global `autocvar_speed`, which FTEQW and DarkPlaces keep the same as the setting `speed`. It's 320 until then. A string after that can say what it's for |
| `used_sound("a.wav")`, `used_model("a.mdl")` | The string itself. With `F210` on, there's a warning if nothing precaches it |
| `_("Hello")` | A string that an engine can translate. Its global is called `dotranslate_1`, or by the next number that's free |
| `float A = 1;`, twice | The second one changes nothing, if the value is the same |
| `nosave` | Saved games leave it out |
| `.float t_length = length;` | Another name for the field `length`, which a level can use as well. It has to come before anything that uses it |
| `.__variant field` | A parameter that takes any field, and `__variant x` one that takes any value but a `struct`. A function can only pass it on. One that returns a `__variant` gives whatever is wanted where it's called |
| `void(__inout float a, __out float b) f` | `f(x, y)` changes `x` and `y`, which can be anything that's assigned to. `b` is 0 at first, where `fteqcc` has what was there before |
| More than 8 parameters | For the program's own functions, up to 64 |
| `0` | None, for a string, an entity, a field or a function |
| `"one" "two"` | One string. So is `R"(C:\new)"`, whose `\` are as they are |
| `"\bGold\b key"` | `\b` or `\s` starts bronze letters, and ends them. A string can also have [these characters](#characters-in-a-string) |
| `$framevalue 8`, `$flush` | The frames that later `$frame` lines name count from 8, or from zero again |
| `$framesave x`, `$framerestore x` | They count from where they were at the `$framesave`, for a model that has other frames in the same places |
| `var` | A function or a field declared with it is a variable, which holds none until something is assigned to it. Otherwise it changes nothing |
| `static` | Outside a function, a name that only its own file knows, with those that this includes. In one, a variable that keeps its value from call to call |
| `extern` | Something else has the function, so it needs no body |
| `__weak` | Another body can take the place of this one, whichever comes first |
| `__wrap` | The function calls what it was before by the name `prior` |
| `__accumulate` | [The body follows](#a-body-after-another) those that the function has |
| `__deprecated("use f")` | What uses the name gets a warning |
| `strip` | The body or the first value is left out |
| `inline`, `shared`, `noref`, `nonstatic`, `__used` | Change nothing |
| `__using (NAME) { … }` | The block. In `fteqcc`, a deprecated name gets no warning in it, and here it does |

A function that nothing uses needs no body, but with `--std=qcc`.

None of these words is reserved: each is a name wherever it couldn't mean anything else, and Quake's own `break ()` is still a call. Each can have `__` before it, as in `__static`, for a program that uses the word itself as a macro.

### Classes

```c
class Mover {
    float speed;
    void() Mover = { speed = 100; };
    virtual void(vector to) go = { … };
};
class Door : Mover {
    virtual void(vector to) go;
};
void(vector to) Door::go = { this.speed *= 2; super::go(to); };

void() func_door = { Door d = spawn(self, Door, speed: 50); d.go('0 0 64'); };
```

Something of a class is an entity, which `class Mover : entity` can say too, with fields that only its class and those after it know. Its functions find it as `this`, and as `self`, which is what it was again when they return. `spawn(Door)` makes a new one and `spawn(e, Door)` makes `e` one. Then it sets the fields that have a name and a `:`, sets `classname`, and runs what's named like each class, from `Door` up to `Mover`. A level's entity with the `classname` `Door` is one as well: `bqcc` adds a `spawnfunc_Door` if there's none.

A `virtual` function is that of the entity's own class, and any other that of the variable's. `static` is for a variable or a function that belongs to the class and to no entity, as in `Door::count`.

`fteqcc` differs here:

- A local comes before a field of its name, as in C++. In `fteqcc` the field does.
- Fields of classes that have nothing to do with each other have places of their own in an entity. In `fteqcc` they share theirs, so an entity that's made another class finds the old one's values, and a wrong cast spoils others.
- A class can't be defined twice.
- A type that a function gives back needs no brackets: `Door next();`. But `Door();` in the class `Door` is what a new one runs.

### Properties

```c
accessor buffer : float {
    get float length = buf_getsize;
    get string[float i] = bufstr_get;
    set string[float i] = { bufstr_set(this, i, value); };
    inline get string last = { return this[this.length - 1]; };
};
void(buffer b) show = { if (b.length) print(b[0], b.last); };
```

`b.length` calls `buf_getsize(b)`, and `b[0]` calls `bufstr_get(b, 0)`. A body has the names `this`, and `value` for what's set. With `set&` it can change `this`, as in `inline set& float low = { this = this - this % 256 + value; };`. In `bqcc` a property can have properties of its own, such as `b[0].length`, 32 deep. `b.length += 1` is refused: write both halves.

### Mistakes that fteqcc lets through

`fteqcc` compiles much that's probably a mistake: `string s = 3;`, a vector where a number is wanted, a ninth argument to `...`, or a constant that changes. Some large mods need it. With `-F lax` or `#pragma flag enable lax`, `bqcc` takes these too, and says where each one is. A number for a vector is then all three of its parts, as in `v = 0`.

### Whole numbers

An engine's function can give an `int`, such as `getstati`, or take one. `bqcc` keeps it in a variable, passes it on, and tests it in an `if`. Where a `float` is wanted, it calls the program's own `float(int) itof`, as `fteqcc` does, and refuses the program if there's none. That's for an argument, a `return`, an assignment, a local's first value and `(float)i`.

The other way takes a call, such as `ftoi(x)`, but for a number that's known, as in `i = 5`. id's instructions can tell whether two are equal, for `==`, `!=`, `!`, `&&`, `||` and `switch`, and no more. `(float)i + 1` works, and `i + 1` is refused if the program isn't for FTEQW. A saved game leaves out an `int`, as it has no way to write one.

## What only FTEQW runs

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

An index past the end of an array stops such a program, and the message says so. A number is a `float` unless an `i` or a `u` follows it, and a `float` is only exact to 24 bits: `16777217` becomes `16777216`, and `16777217i` stays.

`fteqcc` has a target for each version of FTEQW that added something, such as `fte_5768`. Those all mean `fte` here. `dp` and `qss` mean `id`, which those engines run too.

`fteqcc` takes a `__uint` over 2147483647 for a negative number where it's made a `float`, and gets `%`, division and `if` wrong for some 64-bit numbers. `bqcc` doesn't.

## Hexen II

`bqcc --std=hcc` compiles HexenC, the language of Hexen II's own compiler, for that game's engine. In QuakeC with `fteqcc`'s flags, `#pragma target hexen2` or `-T hexen2` makes a program for it. Quake's engines don't run one: its calls have the numbers of Quake's, and pass their first two arguments themselves.

| | |
|---|---|
| `random()`, `random(5)`, `random(1, 6)` | A number, without a function that the program declares. `randomv` gives a vector, and takes vectors |
| `thinktime door : 0.1;` | `door` thinks in 0.1 seconds |
| `void() walk = [++ $walk1 .. $walk8] { … };` | Shows the next of these frames each time, round and round, and has itself called again. From a higher number to a lower one, they go back. With `[++(w) …]` they're those of the player's weapon |
| `loop { … }`, `until (x) …`, `do … until (x);` | `while (1)`, and `while` with `!(x)` |
| `__state [$run1, run];`, `__state [++ 1 .. 8];` | What a function does that has it before its body, but from here |
| `exit;` | A `return;` |
| `void setorigin(entity e, vector to) : 2;` | The engine's function 2, as with `= #2` |
| `[$run1 run]` | A state without its comma |

`random` and `[++ 1 .. 8]` need `-T fte` or `-T hexen2`, and are refused for `id`. The others work for any engine, where `thinktime` sets the entity's `nextthink`. Each of these words can have `__` before it, as in `__loop`. `--std=hcc` differs from `-T hexen2` in two ways, as Hexen II's own compiler did. `ifvector` and `vectorlogic` are off, so a vector counts by its `x`. And `self.enemy = f()` sets the field of what `self` is before the call, as with `--std=qcc`.

These things differ from the other compilers:

- `fteqcc` counts a `$framesave` line as a frame, so the ones after it are one too high. `bqcc` counts as Hexen II's compiler does.
- That compiler leaves out calls of `precache_file`. `bqcc` keeps them, and they do no harm.
- It can't assign to an element of an array, and `bqcc` can.
- `case 1, 2:` is refused, as in `fteqcc`. None of the game's code has it.

### A body after another

```c
void() PlayerPreThink = { … };
__accumulate void() PlayerPreThink = { … };
```

Each part has its own names for the parameters, and its own locals. A `return` ends only the part that it's in. In `fteqcc` it ends the function, so that what one mod returns early from leaves out what the next adds. The function returns what the last part does that says so.

### An index past the end

A program for FTEQW stops at an index that its array has no element for. One for `id` goes on, with the first element or the last, unless it's compiled with `-g`. Then it stops too, in any engine, and says where:

```text
custom/randomizer.qc:1334: shuffledNumbers has 9 elements, and none at 9
```

The program needs its own `error` and `ftos` for that message. Without an `error`, it stops with less to read.

### Characters in a string

| | |
|---|---|
| `\n` `\r` `\t` `\a` `\v` `\f` `\"` `\'` `\\` `\?` `\#` | As in C, and a `#` |
| `\0` to `\9` | The golden digits |
| `\[` `\]` | Golden brackets |
| `\.` | A dot in the middle of the line, which can be bronze |
| `\<` `\-` `\>` | The left end of a line, its middle and its right end |
| `\(` `\=` `\)` `\+` | The same for a slider, and its knob |
| `\x1c` `\{28}` `\{x1c}` | A character by its number, from 1 to 255 |
| `\u20ac` `\U0001f600` | A character of Unicode, as UTF-8 |

### What a saved game keeps

A saved game has the globals that the program changes. A global that has a value and is only read isn't one of them. `fteqcc` saves that too if it has `var` before it, so once a mod's `var float DAMAGE = 10;` has become 20, an older saved game brings the 10 back. With `bqcc` it's what the program says. What a program changes only by its name, with `externset`, isn't saved either.

## Where qcc differs

These are the differences we know of between `qcc` and `bqcc --std=qcc`. Quake's own QuakeC and Mission Pack 1 run into none of them.

What both take, but `bqcc` compiles differently:

- A call copies each argument as three words, even a float, and `qcc` can end the globals before the third. `bqcc` adds the missing words, because [the VM](../../pkg/qcvm/README.md) refuses a program that reads past the end.
- After a field that's only read, as in `self.h; a = b;` or `self.h && a = b;`, `qcc` can lose the assignment. `bqcc` doesn't.
- With a call on each side of an operator, `qcc` takes both to have the second one's type. So in `if (f() * v())`, with a float and a vector, it multiplies two vectors. `bqcc` goes by the type that each has.
- A string with a value outside a function, such as `string s = "one";`, works. `qcc` gives it an address where there's no text.

What `qcc` takes and `bqcc` refuses:

- A parameter with a global's name, which `qcc` reads as the global, or two parameters with one name.
- A variable with the name of a vector's part, as in `float org_x; vector org;`. `qcc` gives such a vector too few words.
- An assignment to something that isn't a variable or a field, such as `a + b = 2;` or `1 = 2;`.
- The builtin `#-1`, which `qcc` makes a function that starts at the program's first statement.
- A `$frame` line inside a function or a declaration.
- A string compared with a number, where both come from calls, as in `s() == f()`.
- A thousand operators in a row, or anything else that nests that deep.
- A byte above 127 outside a string or a comment, which `qcc` skips like a space.
- `a--1`, which it reads as `a - -1`.
- A frame's name with a bracket or a sign such as `&` in it, as in `f($run1)`, where `qcc` looks for a frame called `run1)`. `bqcc` ends the name there.
- The name `IMMEDIATE`, which `qcc` gives its own constants.

What `bqcc` takes and `qcc` refuses, besides [what came later](#what-it-takes-of-later-quakec):

- An empty block, a field or a call right after a call, and `a -1`.
- Some of what `fteqcc` added: directives, `.5`, `1.0f`, all escapes in a string but `\n` and `\"`, a `;` too many, `void(string s, ...) f`, and `#0:name` for a builtin that's known by its name. A plain `#0` is known by the name that it's declared with, where `qcc` makes a function that does nothing.
- `dprint(")")`, where `qcc` takes the string for the bracket itself.
- The part of a vector field, such as `origin_x`, as an argument that has to be a `.float`, or declared again as one.
- A product of a float and a vector that both come from calls, assigned to a vector, as in `a = f() * v();`.
- `void(float x, void(float a) then) f`, where `qcc` calls the first parameter `a`, and doesn't know `x`.
- A path in `progs.src` with a bracket, a brace, a colon or a single quote, where `qcc` ends it.
