# bqcc

A QuakeC compiler. It compiles as [`fteqcc`](https://www.fteqcc.org) does, which the 2021 re-release and many mods are written for, or byte for byte as id's own compiler, `qcc`. It also takes a game written in Blood, which [b2qc](../b2qc/README.md) writes as QuakeC first.

```bash
blood build bqcc.main
```

| Command | What it does |
|---|---|
| `bqcc` | Compiles `progs.src` in the current folder |
| `bqcc path/to/progs.src`, `bqcc path/to` | Compiles what it lists, to where it says |
| `bqcc server csqc/csprogs.src` | Compiles several programs at once. If one is wrong, the others are still written |
| `bqcc a.qc b.qc` | Compiles these files, in order, to `progs.dat` |
| `bqcc a.blood b.blood` | Compiles the game that these files make up, to `progs.dat` |
| `bqcc lsp` | Tells [an editor](#in-an-editor) what's wrong, as you type. A folder with that name is `./lsp` |

| Option | |
|---|---|
| `-o FILE` | Puts the program somewhere else. With this, a `#pragma sourcefile` changes nothing |
| `--std=qcc`, `--std=hcc` | Compiles as `qcc` does, or [HexenC](#hexen-ii). Without it, it's `--std=fteqcc` |
| `-F FLAG`, `-F no-FLAG` | Turns one of `fteqcc`'s flags on or off |
| `-T ENGINE` | [The engine](#what-only-fteqw-runs) that the program is for: `id`, which is any, `fte`, or [`hexen2`](#hexen-ii) |
| `-D NAME`, `-D NAME=VALUE` | Defines a macro |
| `-I FOLDER` | Looks in this folder too for files that the source names |
| `-W CODE`, `-W no-CODE`, `-W error-CODE` | Gives [a warning](#warnings), or doesn't, or refuses the program for it |
| `-O1`, `-O2`, `-O3` | Leaves out the names that no engine looks up: of locals, constants without a name, functions and fields, which have tables of their own. All three mean the same. Version 1.06 of Quake goes from 392,524 bytes to 318,332, and plays the same |
| `-g` | For finding mistakes. Writes `progs.lno` beside `progs.dat`, which says which line each statement comes from. FTEQW reads it, and so does [`bqcvm run`](../bqcvm/README.md). The program also stops at [an index past the end](#an-index-past-the-end) of an array |
| `--json` | Says [what's wrong as JSON](#for-other-programs), on standard output |

A script that calls `fteqcc` needs little change. `-src FOLDER` and `-srcfile FILE` are just `bqcc FOLDER` and `bqcc FILE`, and `-std=` has two dashes. `-O` takes a number, and not the name of one optimisation.

()=>`## In an editor

\`bqcc lsp\` speaks the [Language Server Protocol](https://microsoft.github.io/language-server-protocol/), which most editors know. It shows:

- Mistakes and warnings, in every file of the program, while you type. After a mistake it goes on with the next statement, so there can be several
- What a name is, with its type, its value and the comment above or behind its declaration
- Where a name is defined, or declared if the cursor is on the definition. On an \`#include\` or a line of \`progs.src\` that's the file
- Everywhere that a name is used
- The names of a file, and of the whole program
- What could go on from what you've typed: after a dot the fields, and otherwise the function's own names first

It finds the \`progs.src\` that lists a file in the file's folder, in those above it, or anywhere in the folder that's open. If several do, it checks them all. For a file that's in none, it only says what can't be read. Name the programs to have it look for none: \`bqcc lsp src/progs.src\`. The other options are those of \`bqcc\`, as in \`bqcc lsp --std=hcc\` or \`bqcc lsp -T fte -W all\`. It writes no files.

After each change it checks the whole program again. For the 57,000 lines of [Alkaline](https://github.com/fabiolimamp/alkaline) that takes about 50 ms, on a busy Apple M4 Pro. It doesn't rename or format, and has no debugger.

These set it up, with \`bqcc\` in your \`PATH\`. We haven't tried them in the editors themselves: the tests only speak the protocol.

**Neovim** 0.11 or later, in \`init.lua\`. It takes \`.qc\` for C, and this keeps the colours:

\`\`\`lua
vim.filetype.add({ extension = { qc = "quakec", qh = "quakec", hc = "quakec" } })
vim.api.nvim_create_autocmd("FileType", { pattern = "quakec", command = "setlocal syntax=c commentstring=//%s" })
vim.lsp.config("bqcc", { cmd = { "bqcc", "lsp" }, filetypes = { "quakec" }, root_markers = { ".git", "progs.src" } })
vim.lsp.enable("bqcc")
\`\`\`

**Helix**, in \`languages.toml\`:

\`\`\`toml
[language-server.bqcc]
command = "bqcc"
args = ["lsp"]

[[language]]
name = "quakec"
scope = "source.quakec"
file-types = ["qc", "qh", "hc"]
comment-tokens = "//"
indent = { tab-width = 4, unit = "\\t" }
grammar = "c"
language-servers = ["bqcc"]
\`\`\`

**VS Code** needs an extension to start it. Make a folder with these two files, run \`npm install\` in it, and give it to *Developer: Install Extension from Location…*:

\`\`\`json
{
  "name": "bqcc", "publisher": "local", "version": "0.0.1", "main": "extension.js",
  "engines": { "vscode": "^1.82.0" },
  "contributes": { "languages": [{ "id": "quakec", "aliases": ["QuakeC"], "extensions": [".qc", ".qh", ".hc"], "filenames": ["progs.src"] }] },
  "dependencies": { "vscode-languageclient": "^9.0.1" }
}
\`\`\`

\`\`\`js
const { LanguageClient } = require("vscode-languageclient/node");
let client;
exports.activate = () => {
  client = new LanguageClient("bqcc", { command: "bqcc", args: ["lsp"] }, { documentSelector: ["quakec"] });
  return client.start();
};
exports.deactivate = () => client?.stop();
\`\`\`

The first is \`package.json\`, and the second \`extension.js\`.

### For other programs

With \`--json\`, each mistake and warning is a line of its own on standard output:

\`\`\`json
{"severity":"error","file":"src/ai.qc","line":4,"column":8,"message":"\`=\` doesn't take \`float\` and \`string\`"}
\`\`\`

\`file\` is the path from the current folder. Lines and columns start from 1, and a column counts bytes. A warning has its \`code\` too, and what's wrong with no file in particular has only a \`severity\` and a \`message\`. The exit code is the same as without \`--json\`.

Without it, people read `src/ai.qc:4:8: error: …` or `warning: …` on standard error, in the form that terminals and editors make links of.

## Two kinds of QuakeC
`
| | `--std=fteqcc` | `--std=qcc` |
|---|---|---|
| `f() - g()` | Is what it says | Is always zero: the second call overwrites the first one's result |
| `f(1, g(2))` | Is what it says | Passes 2 twice, for the same reason |
| A function that calls itself | Keeps its parameters, locals and temporaries | Keeps its parameters and locals if it has a `local` statement |
| `self.enemy = f()` | Sets the field of what `self` is after the call | Of what it was before |
| `local float x = 1;` | Sets `x` each time | Makes a constant |
| `$frame` names | Are known in later files too | Are known in their own file |
| A local with a global's name | Is a variable of its own | Is the global |
| `float count = 3;`, then `count = 10;` | Changes `count` | Makes a 10 of each later `3` too |
| `&&` and `\|\|` | Take numbers, vectors, strings, entities and functions | Take numbers |
| `f(1)`, where `f` takes more, without defaults | The others are zero | Is refused |

A program compiled as `fteqcc` does is smaller too, as each function uses the same few words again for its temporaries. A game in Blood does the same in both.

The first five of these flags change what counts as true. `--std=qcc` starts with all of them off:

| Flag | At first | What it does |
|---|---|---|
| `ifvector` | on | `if (v)` is true for a vector when any part of it isn't zero, and not only its `x` |
| `vectorlogic` | on | `&&` and `\|\|` take a vector the same way |
| `ifstring` | off | `if (s)` is false for text that's empty, and not only for a string that was never set |
| `iffloat` | off | `if (x)` is false for -0, as it always is in a program for FTEQW |
| `lo` | off | `&&` and `\|\|` leave out their right side when the left one settles the answer |
| `subscope` | off | A local belongs to the block that it's declared in. Otherwise it's there from then on |
| `autoproto` | on | A global can be used before it's declared, unless it's an array. In `fteqcc` this is off at first |
| `lax` | off | A value of one type does where another is wanted, as in `string s = 3;`, [with a warning](#mistakes-that-fteqcc-lets-through) |

`#pragma flag enable NAME` and `#pragma flag disable NAME` do the same from that line on. Any other flag is refused by name.

To check that it means the same as `fteqcc`, both compiled version 1.06 of Quake's own QuakeC and Mission Pack 1, and [`bqserver compare`](../bqserver/README.md) played each level for two minutes with both programs. All 38 levels of Quake and 18 of the pack go the same. In `qcc`'s program, some shots hurt less or more, as `random() + random()` there is twice the second number.

The QuakeC of the 2021 re-release compiles with no options: Quake's own, both mission packs, *Capture the Flag*, *Dimension of the Machine* (`mg1`) and `mg3`. All their levels go the same for a minute with `fteqcc`'s program and with `bqcc`'s, alone, with a player who wanders and shoots, and with one who follows a script. For that, the `fteqcc` that we built needed the names that `mg3` has as defaults to be written out. It passes nothing for a parameter whose default is a name such as `FALSE`, so `impulse 9` gives no keys. In the `mg3` that comes with the game it does.

[Copper](http://www.lunaran.com/copper/) 1.30 compiles with no options too. All 38 levels of Quake go the same for a minute with `bqcc`'s program, with `fteqcc`'s and with the one that Copper comes with, alone and with a player.

Its `csprogs.src`, the part that draws the status bar and the scores in the player's own engine, has the same `crc` and the same functions in all three, but for what those that find an array's elements are called. A field that they name is at the same place in each. None of our engines runs such a program yet, so its drawing was run on a small VM made for this, with stand-ins for the engine's functions. From 3000 random states of a game, `bqcc`'s program and `fteqcc`'s made the same calls to the engine, with the same arguments, for six frames each, and so did the one that Copper comes with from 1000. Calls of `mod` are left out of that, as `fteqcc` makes one for each `%`. `bqcc`'s file is larger, 94,968 bytes to 69,542, as it keeps the names and values that nothing uses.

## Warnings

What's allowed, and seldom meant, gets a warning such as ``ai.qc:425:14: warning: this compares, and changes nothing: what assigns is `=` [Q205]``. The codes are `fteqcc`'s:

| Code | At first | |
|---|---|---|
| `Q100` | on | What a `#warning` says |
| `Q101`, `Q105` | on | A call with too many arguments, or too few. Most often it's an error |
| `Q120` | on | A `#pragma` that nobody knows, or that does something only in `fteqcc`, such as `forcecrc` |
| `Q201` | on | `if (a = 1)`. `while (e = find(e, ...))` is fine, as nobody knows what comes of it |
| `Q204` | on | A value that's returned from a function that returns nothing. With `--std=qcc`, any that isn't of the function's type: otherwise that's an error |
| `Q205` | on | `self.speed == 1000;`, `a + 1;`, and `a = b && c;`, which is `(a = b) && c`. So does `if (a);`, with the `;` right behind it |
| `Q206` | on | A function that can end without the value that it says it returns |
| `Q207` | on | A global that gets another first value |
| `Q208` | on | What comes before `end_sys_fields` isn't what any engine that we know keeps there. Engines go by that, and refuse such a program |
| `Q302` | off | A local that nothing uses |
| `F210` | off | A sound or a model that's used by its name, and never precached by it |
| `F303` | on | An `#if` without an `#endif`, or a macro that's given one argument too many |
| `F314` | on | What only [`lax`](#mistakes-that-fteqcc-lets-through) takes |
| `F323` | off | What's never reached, but for a `return` or a `break` |
| `F324` | on | A `sprintf` that doesn't get what its text asks for |
| `F326` | on | The use of what's `__deprecated` |
| `F332` | on | A division by a zero that's written there |
| `octal` | on | A number that starts with 0, such as `010`, which is eight for `fteqcc` and ten here. With `--std=qcc` nobody wonders |

`-W all` turns on every one and `-W none` turns them all off. `-W error` refuses the program for any that's on. Later options change what earlier ones say. In the source, `#pragma warning enable CODE`, `disable CODE` and `error CODE` count from that line on, in later files too. A pragma can name several, and a code that's `fteqcc`'s and means nothing here changes nothing.

They found mistakes in most of the mods that we compile. In Copper's `ai.qc`, `enemy_range == range(self.enemy);` was to assign, and so was `self.speed == 1000;` in id's own `misc.qc`. `fteqcc` has more kinds, such as `F322` for `if (s)` with a string, which most who write it mean.

## Macros and files

Both kinds take the directives that the re-release and Copper are written with:

| | |
|---|---|
| `#define NAME`, `#define NAME VALUE`, `#undef NAME` | What's defined in one file counts in those after it |
| `#define TWICE(x) ((x) * 2)` | A macro with arguments, as in C: without a `(` after it, `TWICE` is just a name |
| `#x`, `a##b`, `...` | In what a macro stands for, as in C too: the text of an argument, two words joined to one, and any arguments at all, which are then `__VA_ARGS__`. `__VA_COUNT__` is how many of those there are |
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
| `#pragma warning disable Q205` | Says [which warnings](#warnings) to give from there on |
| `#pragma DONT_COMPILE_THIS_FILE` | Leaves out the rest of the file |
| `#copyright`, and any other `#pragma` but `flag` | Change nothing. A `#pragma` that should gets [a warning](#warnings) |

A `\` at the end of a line joins the next one to it. In a path, it's the same as a `/`.

These stand for something from the start:

| | |
|---|---|
| `__FILE__`, `__LINE__`, `__LINESTR__` | The file and the line that they're used in, the last one as text |
| `__FUNC__`, `__func__` | The name of the function, as text |
| `__DATE__`, `__TIME__` | When the program was compiled, such as `"Fri 04 Jul 1997"` and `"12:00"`. It's the time of Greenwich |
| `__QCCVER__` | `"bqcc 0.1.0"` |
| `__NULL__` | None of any type |
| `FTEQCC`, `__FTEQCC__` | Nothing, but they're defined for an `#ifdef`, as the source that asks for `fteqcc` works here too |

Any other directive is refused. A `progs.src` that starts with one is source itself, and any other is a list, as `qcc` has it. Something wrong in what a macro stands for is reported where the macro is used.

### What an `#if` can ask

It takes whole numbers, macros that stand for one, `defined(NAME)`, `!`, brackets, comparisons, `&&` and `||`. A name that isn't defined is 0.

As in `fteqcc`, and unlike in C, `&&` doesn't come before `||`, and they group to the right: `#if A && B || C` is `A && (B || C)`. Brackets make it clear. Where `fteqcc` leaves out what it can't read at the end of the line, `bqcc` refuses it.

### An engine's function after one with a body

```c
float(float x) floor = { … };
#pragma noref 1
float(float x) floor = #37;
```

Every call of `floor` is one of the engine's here, those above the `#pragma` too. Without that line the body stays, and the `#37` changes nothing. `fteqcc` does the same, and warns about the second case. It also uses `noref` to leave out what nothing uses, which `bqcc` always keeps.

## What it takes of later QuakeC

Both kinds take this too, as `fteqcc` does:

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
| `0xFF`, `'A'`, `'\n'` | Numbers. One that starts with 0, such as `010`, is ten, where `fteqcc` takes it for eight, with [a warning](#warnings) |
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

What it does otherwise than `fteqcc`:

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

`fteqcc` compiles much that can't be meant, or not surely: `string s = 3;`, a vector where a number is wanted, a ninth argument to `...`, or a constant that changes. Some large mods have grown to need it. With `-F lax` or `#pragma flag enable lax`, `bqcc` takes these too, and says where each one is. A number for a vector is then all three of its parts, as in `v = 0`.

### Whole numbers

An engine's function can give an `int`, such as `getstati`, or take one. `bqcc` keeps it in a variable, passes it on, and tests it in an `if`. Where a `float` is wanted, it calls the program's own `float(int) itof`, as `fteqcc` does, and refuses the program if there's none. That's for an argument, a `return`, an assignment, a local's first value and `(float)i`.

The other way takes a call, such as `ftoi(x)`, but for a number that's known, as in `i = 5`. id's instructions can tell whether two are equal, for `==`, `!=`, `!`, `&&`, `||` and `switch`, and no more. `(float)i + 1` works, and `i + 1` is refused if the program isn't for FTEQW. A saved game leaves out an `int`, as it has no way to write one.

## What only FTEQW runs

FTEQW added instructions, some for whole numbers and some for places in memory. `#pragma target fte`, or `-T fte`, makes a program that uses them. No other engine runs it, and nor does the re-release. Such a program is about a tenth smaller too, as a call can pass two arguments without copying them. It's no faster on [our VM](../../pkg/qcvm/README.md): five small programs ran within 8% of the time that they take without it.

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

An index past the end of an array stops the program here, and says so. A number is a `float` unless an `i` or a `u` follows it, and one of those has 24 bits: `16777217` is `16777216`, and `16777217i` is what it says.

`fteqcc` has a target for each version of FTEQW that added something, such as `fte_5768`. Those all mean `fte` here. `dp` and `qss`, whose engines have a few of the instructions, mean `id`, and those engines run that too.

To check it, random programs were compiled by both and run by FTEQW's own VM: 300 of them, with sums, pointers, unions and arrays of `struct`s in fields and locals. `fteqcc` took 293, and 286 of them came out the same. In the others, it takes a `__uint` over 2147483647 for a negative number where it's made a `float`, or the two VMs round a number differently when they print it. Numbers of 64 bits were checked another way, as `fteqcc` gets `%`, division and `if` wrong for some of them: random sums come to the same worked out by `bqcc` as they do when the program runs.

### Hexen II

`bqcc --std=hcc` compiles HexenC, which Hexen II's own compiler takes, for that game's engine. In QuakeC with `fteqcc`'s flags, `#pragma target hexen2` or `-T hexen2` makes a program for it. Quake's engines don't run one: its calls have the numbers of Quake's, and pass their first two arguments themselves.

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

All of Hexen II's own code [in uHexen2](https://github.com/sezero/uhexen2) compiles: the game, its second half, the mission pack, HexenWorld and *Siege*. Each program has the `crc` and the fields that `fteqcc` gives it. For the game, each of the 1531 functions that both programs have was called on our VM, with an engine that stops at the first thing that needs a server. All but 14 did the same. Eleven of those differ only in what follows a `float` that's returned, which nothing reads, two in an index past the end of an array, and one in how often it asks for an entity that isn't there.

What it does otherwise:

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

That's from [quake1randomizer](https://github.com/Shiigu/quake1randomizer), which `fteqcc` stops as well, but with no more than "bounds check failed". The message is for the program's own `error` and `ftos`. Without an `error`, the program calls a function that doesn't exist, which stops it with less to read. Without `-g` nothing is checked, and a mod that has gone on until now still does.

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

A saved game has the globals that the program changes. A global that has a value and is only read isn't one of them. `fteqcc` saves that too if it has `var` before it, so once a mod's `var float DAMAGE = 10;` has become 20, an older saved game brings the 10 back. With `bqcc` it's what the program says. What a program changes only by its name, with `externset`, isn't saved either. We found that in [Nuclide](https://github.com/VeraVisions/Nuclide) alone, for the clocks that it sets anew in each frame.

## How close it is to qcc

With `--std=qcc`, it writes the same file for versions 1.01 and 1.06 of Quake's own QuakeC as `qcc` does, byte for byte. It does for Mission Pack 1 too, which needs a `qcc` with larger tables. Version 1.06 even comes out as the `progs.dat` that id shipped, once a typo is back that [this copy of the source](https://github.com/maddes-b/QuakeC-releases) corrects: Quake says "chagnelevel trigger doesn't have map".

These are the differences we know of, and none of those games runs into them.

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

## Speed

Compiling version 1.06 of Quake's QuakeC, in processor time, without what each compiler takes to start:

| | |
|---|---|
| bqcc | 8.0 ms |
| [fteqcc](https://github.com/fte-team/fteqw) | 18.8 ms |
| [gmqcc](https://github.com/graphitemaster/gmqcc) | 22.2 ms |
| `qcc` | 56.6 ms |

These are from an Apple M4 Pro, with the other three built with `-O3`. They don't do the same work: fteqcc and gmqcc optimize a little, and their programs are smaller. [`bqbench compilers`](../../bench/README.md) measures them again.

The time for bqcc is from before it took all of `fteqcc`'s language. Since then it's about a tenth slower on one core, side by side on a busy computer. The table waits for a quiet one.

Those times are on one core. By itself `bqcc` uses more: all files are split into words and parsed at once, and one core writes the code for what another has checked so far. Macros go from file to file, so each file is read as if there were none, and what a macro or an `#if` changes is put right in order after that. On twelve cores you wait a quarter to two fifths less, though between them they spend up to half as much processor time again. The program is the same on any number of cores. `BLOOD_THREADS=1` keeps it to one.

## What it doesn't take yet

- Blood and QuakeC in one program. A game in Blood declares the builtins that it calls, which other files would too.
- What `fteqcc` does with whole numbers for engines that have none, by calling functions such as `AddInt`. Use `-T fte`.
- `#message`, `#datafile`, `#pragma defaultstatic`, and the options `-E`, `-K` and `-v`. We found no mod that uses the directives, but FTEQW's own test of its csqc, which has the pragma.
- `asm { … }`, `alloca` and `entnum`, and `randomv` in a program for `id`.
- Directives in what a macro stands for, `#merge`, `#package`, `[[attributes]]` and `(*f)(x)`. No mod that we have uses them but one, QEEntmod, which has a directive in a macro.

## The files

| File | |
|---|---|
| [blood.blood](blood.blood) | Gets a game in Blood from [b2qc](../b2qc/README.md) |
| [compile.blood](compile.blood) | Turns the syntax tree from [quakec](../../pkg/quakec/README.md) into a program |
| [compile/statement.blood](compile/statement.blood), [compile/expression.blood](compile/expression.blood) | Do that for statements and expressions |
| [compile/target.blood](compile/target.blood), [compile/assign.blood](compile/assign.blood) | Do that for what has a place in memory, and for what changes it |
| [compile/class.blood](compile/class.blood) | Makes something of a class, and finds its functions |
| [compile/array.blood](compile/array.blood) | Adds the functions that find an array's elements |
| [compile/number.blood](compile/number.blood), [compile/shift.blood](compile/shift.blood) | Do that for whole numbers and pointers, and for `<<` and `>>` |
| [locals.blood](locals.blood) | Where a function keeps its own values |
| [opcode.blood](opcode.blood) | Which opcode does what, for each type |
| [crc.blood](crc.blood) | The checksum that tells an engine which globals and fields a program has |
| [build.blood](build.blood) | Reads the programs that a command names, and compiles each on a core of its own |
| [message.blood](message.blood) | Says what's wrong, to people or as JSON |
| [main.blood](main.blood) | The command |
| [lsp/server.blood](lsp/server.blood) | Speaks with an editor, and finds the programs of the files that are open |
| [lsp/program.blood](lsp/program.blood), [lsp/answers.blood](lsp/answers.blood) | Checks a program for it, and says what the names in it are |
| [lsp/text.blood](lsp/text.blood) | Turns an editor's lines and columns into ours, and finds words and comments |
| [lsp/wire.blood](lsp/wire.blood), [lsp/protocol.blood](lsp/protocol.blood) | The messages, and what's in them |
