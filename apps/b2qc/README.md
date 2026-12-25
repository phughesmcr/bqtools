# b2qc

Write a game for a QuakeC VM in [Blood](https://github.com/anomalyco/blood). `b2qc` writes it as QuakeC, which [bqcc](../bqcc/README.md) compiles to a `progs.dat` and [the VM](../../pkg/qcvm/README.md) runs.

The same files also build and run as ordinary Blood, so a game can be tested without compiling it.

## Try it

From the repository's root:

```bash
blood build b2qc.main
```

```bash
./b2qc examples/hello/*.blood -o hello.qc
```

`bqcc` takes the Blood itself, and does that step on the way:

```bash
blood build bqcc.main
```

```bash
blood build bqcvm.main
```

```bash
./bqcc examples/hello/*.blood -o hello.dat
```

```bash
./bqcvm run hello.dat play
```

```text
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
returned 0.0 or '0.000000 0.000000 0.000000'
```

And natively, with no VM at all:

```bash
blood run hello.main
```

## A game

[hello.blood](../../examples/hello/hello.blood):

```blood
namespace hello

priv fn fact(n: f32) -> f32 {
    if n <= 1.0 { 1.0 } else { n * fact(n - 1.0) }
}

pub fn play(mut engine: qc.Engine) {
    engine.dprint("6 * 7 = ${qc.ftos(6.0 * 7.0)}\n")
    engine.dprint("10! = ${qc.ftos(fact(10.0))}\n")
    let v = qc.vec3(3.0, 4.0, 0.0).scale(2.0)
    engine.dprint("vlen(${qc.vtos(v)}) = ${qc.ftos(qc.vlen(v))}\n")
}
```

And what `b2qc` writes for it:

```c
// Written by b2qc. Change the Blood, not this.

float(vector v) vlen = #12;
void(...) dprint = #25;
string(float f) ftos = #26;
string(vector v) vtos = #27;

float(float n) fact =
{
	local float saved;
	if (n <= 1)
		return 1;
	else
		return n * fact(n - 1);
};

void() play =
{
	local string t1, t2, t3, t4;
	local vector v;
	t1 = ftos(6 * 7);
	dprint("6 * 7 = ", t1, "\n");
	t2 = ftos(fact(10));
	dprint("10! = ", t2, "\n");
	v = '3 4 0' * 2;
	t3 = vtos(v);
	t4 = ftos(vlen(v));
	dprint("vlen(", t3, ") = ", t4, "\n");
};
```

The `local float saved` isn't a mistake. A QuakeC function keeps its parameters safe from its own recursion only if it has a `local`.

A game takes the engine as a parameter, where QuakeC has it everywhere. In QuakeC, `engine.dprint` and functions such as `qc.ftos` are the engine's builtins. Under `blood run` and `blood test`, [`qc`](../../pkg/qc/engine.blood) does the engine's part in Blood.

[tour.blood](../../examples/tour/tour.blood) goes through the language, and [the slice of Quake](../../examples/slice/README.md) is a game with entities.

## A game with entities

A game declares what it keeps, in two structs of its own:

```blood
pub struct Edict {
    classname: str
    think: Option<fn(mut World, qc.Entity)>
    nextthink: f32
    frame: f32
    speed: f32
}

pub struct World {
    engine: qc.Engine
    ents: std.arena.Arena<qc.Entity, Edict>
    kills: f32
}
```

The world is the struct with a `qc.Engine` in it, and its entities are what its `ents` is an `Arena` of. The names of both are the game's to choose.

To run as Blood too, each field needs a default, and the world needs `@derive(qc.Game)`, as [the slice's](../../examples/slice/defs.blood) has. That lets `qc` at the fields that the engine works on, names any that are missing, and writes `World.new` and `World.animate`. `b2qc` leaves it out.

- **A field with an engine field's name is the engine's.** `classname` is, and `speed` becomes `.float speed;`. QuakeC's `use` is `use_it`, as `use` is a word of Blood's. A field of the engine's with another type is refused.
- **A game's globals are fields of the world**, `w.kills`. The engine's are its own, `w.engine.time`, and a world that has a `time` as well is refused.
- **What's on an entity starts at zero**, as in QuakeC, so a default there can only be that. A field of the world can start as any constant.

A function takes the world, then QuakeC's `self`, then its `other`:

```blood
fn stand1(mut w: World, me: qc.Entity) {
    w.animate(me, 0.0, stand2)
    if w.engine.random() < 0.2 { w.engine.sound(me, "dog/idle.wav", attenuation: .Idle) }
}
```

```c
void() stand1 = [0, stand2]
{
	if (random() < 0.2)
		sound(self, CHAN_VOICE, "dog/idle.wav", 1, ATTN_IDLE);
};
```

- **Its entity comes in `self`** if one of the game's function types is right for it, so it can be a `think`, and be called by name too. A second one comes in `other`, as for a `touch`, if it takes nothing else and returns nothing. Any other function has them as parameters.
- **`w.animate(me, frame, next)`** is QuakeC's `[frame, next]`, and is written that way when it comes first. `w.hold(me, frame)` leaves `think` as it is, for a frame that leads back to itself.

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
| `qc.Channel.Custom(6.0)`, `qc.Attenuation.Custom(x)` | `6`, `x`. QuakeC has only the number, so a pattern can't ask for one |
| Structs, and arrays such as `[f32; 4]` | `typedef struct`, and `float a[4]` |
| `w.counts[i.to_u64()]`, `w.counts.len()` | `counts[i]`, `4` |
| `w.counts[std.num.min(i.to_u64(), w.counts.len() - 1)]` | `counts[i]`, which stays in the array by itself |
| `fn f(n: f32 = 1.0)`, `f()` | `f(1)` |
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

The engine is all of [`qc`](../../pkg/qc/engine.blood): what its `Engine` and [`Game`](../../pkg/qc/game.blood) do, its functions, constants and enums, and the engine's globals. An entity can have any of the engine's fields.

Functions can have up to 8 parameters besides the world, and can recurse. One that can go in a field has an entity in `self`, and maybe one in `other`, and those don't count. A game can be any number of files, in one namespace, and they can use each other in any order.

All the files in a game's folder can be given, as `examples/slice/*.blood`, although some of what's in them is only for running as Blood. `b2qc` leaves that out:

- files named `package.blood` or `*_tests.blood`, and `test` blocks
- every `impl` and `@derive`, such as `@derive(qc.Game)`
- functions of a type, such as `World.new`
- functions with a `needs`, such as `main`

Anything else is refused with a message that points at it, not approximated, and so is a call of something left out. `b2qc` checks only what it needs in order to transpile, so run `blood check` for everything else, such as ownership and effects.

## In Quake

A game with a `worldspawn` is one for a Quake engine. Its program declares all of the engine's globals and fields, as id does, and has the functions that an engine asks for, empty where the game has none.

- **A spawn function** is named for the `classname` in the map, and takes the world and the entity.
- **The engine calls** `start_frame`, `player_pre_think`, `player_post_think`, `client_kill`, `client_connect`, `put_client_in_server`, `client_disconnect`, `set_new_parms` and `set_change_parms`.
- **Any field** can be set by the map, the engine's and the game's own.
- **Precache** every model and sound as the level starts, including those that the engine plays itself.

[The slice of Quake](../../examples/slice/README.md#in-quake) runs this way in QuakeSpasm.

## Limits

- **Id's QuakeC has no local that holds a function.** One that's used straight away is kept in a global. One that's used in a loop, or after the game has called something else, gets a `local`, which `bqcc` and `fteqcc` take. A function can't return one.
- **A `u32` is a `float`**, which is exact up to 2^24. A bigger number that a `float` would round is refused, but sums can still get there, and `to_u32()` stops at 2^31 - 1.
- **Text made while the game runs is temporary**, as in Quake. The VM keeps the last 1024 such strings, so one held while 1024 more are made is overwritten.
- **A builtin that puts text together stops at 1023 bytes**, as in Quake. That goes for joined strings, and for one `dprint`. Natively there's no such limit.
- **The VM's limits apply.** Calls go 1024 deep at most, the locals and temporaries of the calls in progress share 16,384 words, and a call from the host is stopped as a runaway after 16,777,216 statements.
- Expressions nest 1000 deep at most, counting each term of a long chain.
- Numbers are written in decimal, without a suffix: not `0x10` or `5u32`.
- **Structs and arrays** are `fteqcc`'s QuakeC. `bqcc` takes them, and id's own compiler doesn't.
- **An array has a length**, so there's no `Vec`. It can be a `const` or in the world, but not a local. Neither an array nor a struct can be on an entity, a parameter or a result, and a struct can't hold an array or a function.
- **An index past the end** gives QuakeC the last element, and stops the program natively.
- **`for` goes through a range**, and nothing else. `~` only goes after `&`.
- **`%` is worked out from a rounded division**, so it can be off by a hair when the numbers aren't whole.
- **A `u32` can go below zero in QuakeC.** Natively, `to_u32()` makes 0 of a negative number, and taking 3 from 2 stops the program.
- **`qc.Attenuation.Custom(1.0)` is `qc.Attenuation.Normal`** in QuakeC, where both are 1. Natively the two differ.
- **`std.num.min(x, 1.0)` of what isn't a number** is 1 natively, and stays what it is in QuakeC.
- Joining strings uses `strcat`, an extension that modern engines have.

## How it works

| File | |
|---|---|
| [main.blood](main.blood), [transpile.blood](transpile.blood) | The command, and all the steps |
| [blood_syntax](../../vendor/blood_syntax/NOTICE.md) | Blood's own parser, copied from the compiler |
| [game.blood](game.blood) | Reads the files and collects what they declare |
| [world.blood](world.blood) | The world, and what's on an entity |
| [types.blood](types.blood) | The types |
| [names.blood](names.blood) | What QuakeC calls everything |
| [engine.blood](engine.blood) | What `qc` gives a game |
| [system.blood](system.blood) | What an engine gives QuakeC: its builtins, fields and globals |
| [lower/function.blood](lower/function.blood) | One function: its parameters, and what it's written as |
| [lower.blood](lower.blood) | Turns expressions into QuakeC statements, checking types |
| [lower/arithmetic.blood](lower/arithmetic.blood) | Literals and operators |
| [lower/control.blood](lower/control.blood) | Branches and loops |
| [lower/call.blood](lower/call.blood) | Calls and strings |
| [lower/list.blood](lower/list.blood) | Structs and arrays, and what a global starts as |
| [lower/operation.blood](lower/operation.blood) | What the world and its engine do |
| [lower/value.blood](lower/value.blood) | Enums, function values and `match` |
| [lower/entity.blood](lower/entity.blood) | Entities, globals and assignment |
| [emit.blood](emit.blood) | Keeps the order that Blood works things out in |
| [order.blood](order.blood) | Which functions lead to which |
| [program.blood](program.blood) | Puts the file together |
| [diagnostic.blood](diagnostic.blood) | What's wrong, and where |

[quakec](../../pkg/quakec/README.md) holds the syntax tree and prints it.

## How it's checked

```bash
blood test b2qc bqcc
```

- `hello` and `tour` run natively, and transpiled and compiled, and have to print the same.
- The slice of Quake does the same under a small engine, and every entity has to end each step the same.
- [A game about the order that things happen in](../bqcc/order_tests.blood) does it too: arguments, patterns, vectors and loops whose parts change what the others read.
- 500 random programs have to return the same number compiled as when worked out directly.
- What `b2qc` knows of the engine is compared with the source of `qc`, so nothing can be in one and not in the other. Every operation, enum, constant, global and field is transpiled.
