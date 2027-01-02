[All pages](../README.md) / Reference

# The QuakeC that bqcc takes

bqcc compiles id's QuakeC and most of what came later. This page has what every engine runs. More is on these:

- [Macros and files](quakec-macros.md): directives, and what's defined from the start
- [Classes and properties](quakec-classes.md)
- [QuakeC for FTEQW](quakec-fteqw.md): whole numbers with every operator, and pointers
- [HexenC](quakec-hexen-ii.md), for Hexen II
- [Where `qcc` differs](quakec-and-qcc.md), id's own compiler

## What it takes of later QuakeC

These work with `--std=qcc` too:

| | |
|---|---|
| `float x = f();` in a function | A local needs no `local`, and starts with any value |
| `float ALL = AXE \| SHOTGUN;` | Outside one, a first value can be worked out from numbers that are known. `floor`, `ceil`, `rint`, `fabs`, `sqrt`, `sin`, `cos`, `log`, `pow`, `mod`, `bitshift`, `min` and `max` can be in it, where they're the engine's |
| `random(5)`, `random(1, 6)` | From 0 to 5, and from 1 to 6, if the program declares `random` as the engine's |
| `void f(float x) { … }` | The same as `void(float x) f = { … };` |
| `enum Colour { RED, GREEN = 4 };` | Constants. `Colour` is another name for `float`, and `Colour::RED` for `RED` |
| `enum Colour : int { RED }` | Whole numbers in a program for FTEQW. In any other, `Colour` is a `float` still |
| `enum Sound : string { HIT = "hit.wav" }` | Strings, or vectors with `: vector`. Each needs its value |
| `enumflags { A, B, C };` | Constants of a bit each: 1, 2 and 4 |
| `enum class Shape { ROUND };` | The same, but the name is `Shape::ROUND` |
| `vector v = {1, 2, 3};` | A list of what its parts start with. `{0}` is all of them |
| `+=`, `-=`, `*=`, `/=`, `&=`, `\|=`, `^=`, `&~=` | `f().x += 1` calls `f` once. `(+)` is another way to write `\|=`, and `(-)` to write `&~=` |
| `++` and `--`, on either side | |
| `%`, `^`, `~`, `-x`, `v / 2` | `~` reaches as far as `!` does: `~a & b` is `~(a & b)` |
| `a ? b : c` | It [binds](#how-operators-bind) like `=`, so `a && b ? c : d` is `a && (b ? c : d)` |
| `v[i]`, `v.x` | Part `i` of a vector, from 0 to 2, and the same as `v_x` |
| `self->health` | The same as `self.health` |
| `float *p = &self.health; *p = 5;` | Any engine can set a field through a pointer. Only [FTEQW](quakec-fteqw.md) can read one that way, or point at anything else |
| `float list[4]`, `list[i]` | For a global, a local, a field or a part of a `struct`, though with `--std=qcc` not for a local. The first element is `list[0]`, and an index past either end gives the element there, or stops a program that's compiled [with `-g`](#an-index-past-the-end). With more than 8192 elements, or with `--std=qcc`, the index has to be known when the program is compiled |
| `float grid[3][2]`, `grid[i][j]` | Three arrays of two. `grid[][2] = {{1, 2}, {3, 4}}` is as long as its list |
| `string names[] = {"a", "b"};` | As long as its list. `names.length` is 2 |
| `typedef .float field_t;` | Another name for a type, which can be an array: `typedef float pair[2];`. A function with a body can't be declared with one |
| `{.frame = 2}` | A list can say which member of a `struct` each value is for. The others start at zero |
| `struct pose { string model; float frame; };` | A type for anything but what a function returns. `p = poses[i]` copies all of it. `typedef struct { … } pose;` is the same, and `typedef struct pose pose_t;` can come before it |
| `union { float number; string text; }` | One place for either. It takes as many words as the largest |
| `.union { … };`, or a `struct { … };` in another | With no name of its own, its members are those of what it's in |
| `sizeof(pose)`, `sizeof(x)` | How many bytes it takes, which is 4 for a `float` |
| `void(entity e, float loud = 1) f` | `f(self)` is `f(self, 1)` |
| `void(string s, ...count) f = { … };` | How many arguments the `...` took, up to 8 with the others. `va_arg(i, float)` in it is number `i` of them, from 0 on, and `...(i, float)` is the same. `float...` takes any arguments too |
| `void(vector v, optional float size) f` | `f(v)` passes one argument, and an engine can tell. What a function with a body finds in one that was left out is anything |
| `f(self,, 2)` | The second argument is its default |
| `void(vector, float size) f = #321;` | A parameter needs no name, unless the function has a body |
| `[x, y, z]`, `[x, y]` | A vector, whose parts can be worked out. What's left out is 0, and `[x]` gets a warning. `'320 24'` works too |
| `0xFF`, `'A'`, `'\n'` | Numbers. One that starts with 0, such as `010`, is ten, where `fteqcc` takes it for eight. `bqcc` [warns](bqcc.md#warnings) about it |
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
| `class Door : Mover { … };` | [An entity's own fields and functions](quakec-classes.md#classes) |
| `accessor id : float { … };` | Another name for a type, with [properties](quakec-classes.md#properties) if it says so |
| `autocvar(speed, 320)` | A global `autocvar_speed`, which FTEQW and DarkPlaces keep the same as the setting `speed`. It's 320 until then. A string after that can say what it's for |
| `used_sound("a.wav")`, `used_model("a.mdl")` | The string itself. With `F210` on, there's a warning if nothing precaches it |
| `_("Hello")` | A string that an engine can translate. Its global is called `dotranslate_1`, or by the next number that's free |
| `float A = 1;`, twice | The second one changes nothing, if the value is the same. An array can be there twice too |
| `nosave` | Saved games leave it out |
| `.float t_length = length;` | Another name for the field `length`, which a level can use as well. It has to come before anything that uses it |
| `..float which;` | A field that holds a field: `self.(self.which)` |
| `health == armor_type` | Whether two fields are the same one, as in `if (field == health)`. If their types differ, there's a warning |
| `.__variant field` | A parameter that takes any field, and `__variant x` one that takes any value but a `struct`. A function can only pass it on. One that returns a `__variant` gives whatever is wanted where it's called |
| `void(__inout float a, __out float b) f` | `f(x, y)` changes `x` and `y`, which can be anything that's assigned to. `b` starts as 0, where `fteqcc` has what was there before |
| More than 8 parameters | For the program's own functions, up to 64, but not with `--std=qcc`. One of the engine's can have them too if nothing uses it |
| `float;`, `void();` | Nothing |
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

A function that nothing uses needs no body, except with `--std=qcc`.

None of these words is reserved: each is a name wherever it couldn't mean anything else, and Quake's own `break ()` is still a call. Each can have `__` before it, as in `__static`, for a program that uses the word itself as a macro.

## How operators bind

QuakeC's operators don't bind as C's do. From the tightest to the loosest:

| | By default | With `-F cpriority` |
|---|---|---|
| 1 | | `!`, `~` |
| 2 | `*`, `/`, `%`, `><`, `<<`, `>>`, `&`, `^`, `\|` | `*`, `/`, `%`, `><` |
| 3 | `+`, `-` | `+`, `-` |
| 4 | `==`, `!=`, `<`, `>`, `<=`, `>=`, and what a `!` or a `~` is for ends here | `<<`, `>>` |
| 5 | `=`, `+=` and the like, `? :` | `<`, `>`, `<=`, `>=` |
| 6 | `&&`, `\|\|` | `==`, `!=` |
| 7 to 11 | | `&`, then `^`, `\|`, `&&`, and `\|\|` |
| 12 | | `? :` |
| 13 | | `=`, `+=` and the like |

So these mean something else with it:

| | By default | With `-F cpriority` |
|---|---|---|
| `!a & b` | `!(a & b)` | `(!a) & b` |
| `!a == b` | `!(a == b)` | `(!a) == b` |
| `a & b == c` | `(a & b) == c` | `a & (b == c)` |
| `a \|\| b && c` | `(a \|\| b) && c` | `a \|\| (b && c)` |
| `a \|\| b ? c : d` | `a \|\| (b ? c : d)` | `(a \|\| b) ? c : d` |
| `a = b && c` | `(a = b) && c` | `a = (b && c)` |

`!a && b` is `(!a) && b` in both, and `a ? b : c || d` is `a ? b : (c || d)`. `#pragma flag enable cpriority` has the rest of the program read that way, in the files that follow too, up to a `disable`.

## Whole numbers

An engine's function can give an `int`, such as `getstati`, or take one. `bqcc` keeps it in a variable, passes it on, and tests it in an `if`. Where a `float` is wanted, it calls the program's own `float(int) itof`, as `fteqcc` does, and refuses the program if there's none. That's for an argument, a `return`, an assignment, a local's first value and `(float)i`.

The other way takes a call, such as `ftoi(x)`, but for a number that's known, as in `i = 5`. id's instructions can tell whether two are equal, for `==`, `!=`, `!`, `&&`, `||` and `switch`, and no more. `(float)i + 1` works, and `i + 1` is refused if the program isn't for FTEQW. A saved game leaves out an `int`, as it has no way to write one.

## Mistakes that fteqcc lets through

`fteqcc` compiles much that's probably a mistake: `string s = 3;`, a number where a vector is wanted, more arguments than a function has parameters, or a variable that's given a second value. Some large mods need it. With `-F lax` or `#pragma flag enable lax`, `bqcc` takes these too, and says where each one is. A number for a vector is then all three of its parts, as in `v = time`, and `v - 2` takes 2 from each. What a call passes too much is worked out all the same. An engine's function gets it too, up to 8 arguments. FTEQW's `fteextensions.qc` has a `#pragma warning error Q101`, and after that such a call is refused here.

Of two values, the last one counts: `float speed = 1; float speed = 2;` is 2 in the whole program, and a `const` is the second one from there on. So is an engine's function with two numbers. `fteqcc` needs a `#pragma noref 1` for this. It also mixes the two: `speed + 1` is 3 there, and `x = speed` is 1.

These it takes without the flag, with a warning, as `fteqcc` does:

- A body for `anglemod` or `crossproduct`, when the program has declared it as the engine's. The body counts.
- Another type for `droptofloor`, `callfunction` or `trailparticles`, or for any function in a file whose name ends in `extensions.qc`. The function keeps its first type.

## A body after another

```c
void() PlayerPreThink = { … };
__accumulate void() PlayerPreThink = { … };
```

Each part has its own names for the parameters, and its own locals. A `return` ends only the part that it's in. In `fteqcc` it ends the function, so that what one mod returns early from leaves out what the next adds. The function returns what the last part does that says so.

## An index past the end

A program for FTEQW stops at an index that its array has no element for. One for `id` goes on, with the first element or the last, unless it's compiled with `-g`. Then it stops too, in any engine, and says where:

```text
custom/randomizer.qc:1334: shuffledNumbers has 9 elements, and none at 9
```

The program needs its own `error` and `ftos` for that message. Without an `error`, it stops with less to read.

## Characters in a string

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

## What a saved game keeps

A saved game has the globals that the program changes. A global that has a value and is only read isn't one of them. `fteqcc` saves that too if it has `var` before it, so once a mod's `var float DAMAGE = 10;` has become 20, an older saved game brings the 10 back. With `bqcc` it's what the program says. What a program changes only by its name, with `externset`, isn't saved either.
