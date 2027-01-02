[All pages](../README.md) / Reference

# What a game in Blood can use

Which parts of Blood a game can use to run on Quake's virtual machine, and what differs there. [A mod in Blood](../modding/in-blood.md) is the guide.

[bqcc](bqcc.md) compiles a game in Blood by way of QuakeC, which it also writes for you:

| Command | What it does |
|---|---|
| `bqcc FILE...` | Compiles the game in these Blood files to `progs.dat` |
| `bqcc --emit=qc FILE...` | Writes its QuakeC to `game.qc`, to read or to give to another compiler |
| `bqcc --emit=qc FILE... -o OUT` | Writes it to another file |

If the game has a struct for [what a player's machine has](../modding/in-blood.md#what-a-players-machine-shows), there are two programs. The second goes beside the first, as `csprogs.dat`, or `csprogs.qc` with `--emit=qc`.

## What a game can use

| Blood | QuakeC |
|---|---|
| `f32`, `bool`, `str`, `qc.Vec3`, `qc.Entity` | `float`, `float`, `string`, `vector`, `entity` |
| `u32`, with `+ - * & \| ^`, `& ~` and comparisons | `float`, for flags and counts |
| `i32`, for the bits of what may be below zero | `float` |
| `x % y` | `x - y * (x / y \| 0)` |
| `std.num.min(a, b)` and `max` | An `if` |
| `x.to_u32()`, `x.to_i32()`, `n.to_f32()` | `x \| 0`, or just `x` beside a `&` or `\|`, and `n` |
| Enums without values, the game's and `qc`'s | `float` constants |
| `"\u{e0c1}"` | The byte 0xC1, a gold letter. The characters from U+E080 to U+E0FF are the bytes from 128 up |
| `e.solid.number()`, `qc.Solid.from_number(x)` | `e.solid`, `x`. The same goes for the engine's other enums, but for `Channel` and `Attenuation` |
| `qc.Channel.Custom(6.0)`, `qc.Attenuation.Custom(x)` | `6`, `x`. QuakeC has only the number, so a pattern can't ask for one |
| Structs, and arrays such as `[f32; 4]` | `struct`, and `float a[4]` |
| A struct on an entity, `w.ents[e].loadout.shells` | `.Loadout loadout;`, and `e.loadout.shells` |
| `fn refill(mut loadout: Loadout, mut left: f32)` | `void(__inout Loadout loadout, __inout float left) refill` |
| `fn full() -> Loadout` | `void(__out Loadout result) full`, as a function can't return a struct |
| `w.counts[i.to_u64()]`, `w.counts.len()` | `counts[i]`, `4` |
| `w.counts[std.num.min(i.to_u64(), w.counts.len() - 1)]` | `counts[i]`, which stays in the array by itself |
| `fn f(n: f32 = 1.0)`, `f()` | `f(1)` |
| `fn Gun.name(gun: Gun) -> str` on an enum or a struct of the game's, `gun.name()` | `string(float gun) gun_name`, `gun_name(gun)` |
| `w.ents[e].health` | `e.health` |
| `w.kills`, `w.engine.time` | `kills`, `time` |
| `Option<fn(mut World, qc.Entity)>`, and with a second `qc.Entity` | A `void()` function, or none |
| `Option<fn(mut World, qc.Entity, f32)>`, or with other parameters | A `void(float)` function, or none |
| `fn(mut World, qc.Entity, qc.Entity) -> bool` | A `float(entity)` function |
| `.None`, `.Some(f)`, `if x is .Some(f)` | An empty function, the function, `if (x)` |
| `w.find(from) { e => w.ents[e].targetname == name }` | `find(from, targetname, name)` |
| `w.engine.bprint_localized(s, [a, b])` | `ex_bprint(s, a, b)`, if the list is written out |
| `const`, `let`, assignment, `+=` and friends | |
| `if`, `match`, `while`, `loop`, `break`, `continue`, `return` | |
| `for i in 0..n`, `for i in 1..=n` | A `while` that counts |
| `for kind in Kind.values()` | A `while` from the enum's first constant to its last |

The engine is all of [`qc`](../../pkg/qc/engine.blood): what its `Engine` and [`Game`](../../pkg/qc/game.blood) do, its functions, constants and enums, and the engine's globals. An entity can have any of the engine's fields.

Functions can have up to 8 parameters besides the world, and can recurse. A struct counts as one for every three words in it, and so does one that's returned. One that can go in a field has an entity in `self`, and maybe one in `other`, and those don't count. A game can be any number of files, in one namespace, and they can use each other in any order.

All the files in a game's folder can be given, as `examples/slice/*.blood`, although some of what's in them is only for running as Blood. bqcc leaves that out:

- files named `package.blood` or `*_tests.blood`, and `test` blocks
- every `impl` and `@derive`, such as `@derive(qc.Game)`
- functions on the world, such as `World.new`, and on the struct that it keeps for each entity
- functions with a `needs`, such as `main`

Anything else is refused, with a message that points at it, and so is a call of something left out. bqcc checks only what it needs, so run `blood check` too.

## Shared fields

| Blood | QuakeC |
|---|---|
| `@qc.Shared(to: .Owner)` above a field of an entity | The field in both programs, and what sends it to that player |
| `@qc.Shared(to: .Everyone)` above a field of an entity or the world | The same, for all players |
| `@derive(qc.Stage) struct Stage { engine: qc.Client, world: World.Shared, ents: .. }` | Nothing by itself. Without it, there's no second program |
| `fn draw_hud(mut stage: Stage, page: qc.Vec3)` | A function that `CSQC_UpdateView` calls, after the engine's own view and status bar |
| `stage.ents[e].shells`, `stage.world.wave` | `e.shells`, `wave` |
| `stage.engine.time`, `stage.engine.frametime` | `time`, `frametime` |
| `stage.engine.player` | The entity of whoever plays there |
| `stage.nextent(e)` | The next entity that the server has told of |
| `stage.engine.drawstring(at, text, size, color, alpha: 0.5)` | `drawstring(at, text, size, color, 0.5, 0)` |
| `stage.engine.drawfill(at, size, color)` | `drawfill(at, size, color, 1, 0)` |

- **What can be shared** is numbers, `bool`, `str`, `qc.Vec3`, `qc.Entity`, enums without values, and structs of these. A function or an array can't.
- **Whole numbers and enums go whole, and an `f32` in full.** No number is rounded on the way, as the engine's own coordinates are.
- **A struct goes as a whole** when any part of it has changed.
- **23 fields of a kind**: the engine has no room for more with one audience, and bqcc refuses the next. A struct counts as one. It warns if all fields for one audience come to more than 200 bytes for a single thing, since they can all change at once.
- **What's sent is as the server's frame ends.** What a field was in between, nobody hears of.
- **Each entity that has something to tell gets another** that does so, which nobody sees or touches. There's one for each audience, and they count towards the engine's limit. On the server, `nextent` comes by them too. An engine that runs no programs for players makes none.
- **The engine needs** `SendEntity` on the server, and `CSQC_Ent_Update` and `CSQC_UpdateView` at the player. That's ours and FTEQW. We haven't tried others.
- **Another `csprogs.dat` in its place** has to take what the server sends. In FTEQW, a player whose program has no `CSQC_Ent_Update` gets thrown out of the game.
- **It can't come back.** `--emit=blood` has no Blood for the code that sends. Leave out the file that has the `Stage`, and the rest goes to QuakeC and back.

## Limits

- **Id's QuakeC has no local that holds a function.** One that's used straight away is kept in a global. One that's used in a loop, or after the game has called something else, gets a `local`, which `bqcc` and `fteqcc` take. A function can't return one.
- **A `u32` is a `float`**, which is exact up to 2^24. A bigger number that a `float` would round is refused, but sums can still get there, and what `to_u32()` makes of 2^31 or more is below zero.
- **Text made while the game runs is temporary** in Quake, so don't keep it for later there. Our VM keeps it for as long as the program holds it.
- **In Quake a builtin that puts text together stops at 1023 bytes.** That goes for joined strings, and for one `dprint`. Our VM doesn't stop there, and nor does a native run.
- **The VM's limits apply.** Calls go 1024 deep at most, the locals and temporaries of the calls in progress share 1,048,576 words, and a call from the host is stopped as a runaway after 100 million statements.
- Expressions nest 500 deep at most, counting each term of a long chain.
- Write numbers in decimal, without a suffix: not `0x10` or `5u32`.
- **Structs, arrays and `mut`** are `fteqcc`'s QuakeC. `bqcc` takes them, and id's own compiler doesn't.
- **An array has a length**, so there's no `Vec`. It can be a `const` or in the world, but not a local, on an entity, a parameter or a result. A struct can be any of these, but can't hold an array or a function.
- **What's on an entity can't go to a `mut` parameter**, as Blood's arenas refuse that. Change a copy, and store it. What's in the world can, and so can a local.
- **`..` isn't taken**, neither in a struct nor after a call's options. Write each of them.
- **An index past the end** gives QuakeC the last element, and stops the program natively.
- **`for` goes through a range or an enum's `values()`**, and nothing else. `~` only goes after `&`.
- **`%` is worked out from a rounded division**, so it can be off by a hair when the numbers aren't whole.
- **A `u32` can go below zero in QuakeC.** Natively, `to_u32()` makes 0 of a negative number, and taking 3 from 2 stops the program.
- **`qc.Attenuation.Custom(1.0)` is `qc.Attenuation.Normal`** in QuakeC, where both are 1. Natively the two differ.
- **`std.num.min(x, 1.0)` of what isn't a number** is 1 natively, and stays what it is in QuakeC.
- Joining strings uses `strcat`, an extension that modern engines have.
