<div align="center">

<img src="assets/bqtools.svg" alt="bqtools" width="640">

**Tools for Quake's game code, written in Blood.**

[Speed](#speed) · [Get started](#get-started) · [QuakeC to Blood](#from-quakec-to-blood) · [Blood to QuakeC](#from-blood-to-quakec) · [The Blood in it](#the-blood-in-it) · [Code tour](TOUR.md)

[![Tests](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml)

</div>

Quake (1996) comes in two parts. The engine, written in C, draws the levels, moves things around and plays the sounds. The game itself is a separate program: what a monster does when it sees you, how a door opens, how much a rocket hurts.

That program is written in QuakeC, a small language that id Software made for Quake. It compiles to bytecode, and a virtual machine in the engine runs it. So players could change the game without touching the engine, and many mods came of it.

bqtools is a set of tools for that program, written in [Blood](https://github.com/anomalyco/blood):

- a **compiler** from QuakeC to bytecode
- a **virtual machine** that runs the bytecode
- a **server** that plays Quake's levels without a screen, to test the other tools
- a **translator** that turns QuakeC into Blood. It can translate the whole of Quake's game code, and the result [plays the same as the original](#does-the-translation-play-the-same)

You don't need Quake, or to know anything about it, to build this and read the code.

## Speed

Compiling all of Quake's game code takes `bqcc` 6.4 ms. Id's own compiler takes 54 ms to write exactly the same bytes, [the ones that Quake shipped with](apps/bqcc/README.md#how-close-it-is-to-qcc):

<p align="center"><img src="assets/compile.svg" alt="Time to compile Quake's 17,700 lines of QuakeC: bqcc 6.4 ms, fteqcc 19.0 ms, gmqcc 22.0 ms, id's own compiler 54.0 ms" width="840"></p>

`bqcvm` runs up to 1.4 billion instructions a second. Over five small programs, it takes 0.78 of the time that gmqcc's VM does, which is C++:

<p align="center"><img src="assets/run.svg" alt="Time to run five QuakeC programs, on bqcvm and on gmqcc's VM: arithmetic 3.6 and 5.4 ms, calls 6.8 and 9.3, vectors 6.4 and 6.8, entities 4.2 and 4.7, monsters 5.5 and 7.8" width="840"></p>

The rest has nothing to compare with:

| Job | Time |
|---|---|
| Translate Quake's 17,700 lines to Blood | **0.09 s** |
| Play Quake's 38 levels for ten minutes each, 6 hours 20 minutes of game | **2.1 s** |
| `blood check` on this repository, in a new clone | **1.6 s** |
| `blood check` again, when nothing changed | **0.01 s** |

All of this is on an Apple M4 Pro with 12 cores. The times in the charts are processor time, without starting up. [fteqcc](https://github.com/fte-team/fteqw) and [gmqcc](https://github.com/graphitemaster/gmqcc) also optimize a little, and gmqcc's VM is there to test its compiler, not to be fast. The levels run with no player in them, on all the cores. [bqcc](apps/bqcc/README.md#speed) and [qcvm](pkg/qcvm/README.md#speed) have the details, and [bqbench](bench/README.md) runs the comparisons again if you have the other tools.

## Get started

[Install Blood](https://github.com/anomalyco/blood#get-started), then:

```sh
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood pkg fetch
blood run bqcvm.main -- run examples/hello/progs.dat main
```

That runs a small QuakeC program, already compiled, on the virtual machine:

```text
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
returned 0.0 or '0.000000 0.000000 0.000000'
```

The last line is the VM saying what the function returned. Bytecode doesn't record the type, so it shows a number and a vector.

[hello.blood](examples/hello/hello.blood) is the same program in Blood. You can compile it for Quake's VM, run it as a normal program, or build it for WebAssembly:

```sh
blood run bqcc.main -- examples/hello/hello.blood -o hello.dat
blood run bqcvm.main -- run hello.dat play
```

```sh
blood run hello.main
```

```sh
blood build hello.main --target wasm32-wasip1 -o hello.wasm
node --no-warnings examples/wasi.mjs hello.wasm
```

WebAssembly needs `wasm-ld`. The project pins Blood 0.0.22, and `blood` downloads that version if you have another. CI runs on macOS and Linux. Windows is untried.

## From QuakeC to Blood

Everything in a Quake level is an *entity*: players, monsters, doors, lamps. They all have the same fields. To do something later, an entity puts a function in its `think` field and a time in `nextthink`, and the engine calls it then.

This QuakeC is a light switch. `self` is a global variable, which the engine sets to the entity whose turn it is. `find` returns the next entity with a given name, or `world`, which counts as false, when there are no more:

```c
// Lights every lamp that this switch is wired to.
void() switch_use =
{
	local entity lamp;

	lamp = find (world, targetname, self.target);
	while (lamp)
	{
		if (!lamp.state)
		{
			lamp.state = TRUE;
			lamp.think = lamp_flicker;
			lamp.nextthink = time + 1 + random ();
		}
		lamp = find (lamp, targetname, self.target);
	}
	sound (self, CHAN_VOICE, "switches/on.wav", 1, ATTN_NORM);
};
```

`qc2b` writes this, comment included:

```rust
/// Lights every lamp that this switch is wired to.
priv fn switch_use(mut w: World, me: qc.Entity, _other: qc.Entity) {
    let lamp = w.find(qc.WORLD) { e => w.ents[e].targetname == w.ents[me].target }
    while lamp != qc.WORLD {
        if !w.ents[lamp].state {
            w.ents[lamp].state = true
            w.ents[lamp].think = .Some(lamp_flicker)
            w.ents[lamp].nextthink = w.engine.time + 1.0 + w.engine.random()
        }
        lamp = w.find(lamp) { e => w.ents[e].targetname == w.ents[me].target }
    }
    w.engine.sound(me, "switches/on.wav")
}
```

- `self` isn't a global any more. The entity and the world are parameters, and `mut` says that the function changes the world.
- QuakeC has no booleans, so `state` was a `float`. The translator saw that the program only uses it as true or false, and made it a `bool`.
- `think` is an `Option` of a function, where QuakeC has a function that may be missing.
- `find` took the name of a field. Now it takes a closure.

What comes out is an ordinary Blood package. It can run without Quake, so it can have [tests](examples/lamps/lamps_tests.blood). This one wires a switch to two lamps out of three, and lets 1.6 seconds go by:

```rust
priv fn add_lamp(mut w: World, name: str) -> qc.Entity {
    let lamp = w.spawn()
    w.ents[lamp].targetname = name.clone()
    lamp
}

test "a switch lights the lamps it's wired to, and no others" {
    let w = World.new()
    let near = add_lamp(mut w, "hall")
    let far = add_lamp(mut w, "hall")
    let cellar = add_lamp(mut w, "cellar")
    let switch = w.spawn()
    w.ents[switch].target = "hall"

    switch_use(mut w, switch, qc.WORLD)
    for _ in 0..32 { w.frame(0.05) }

    assert w.ents[near].state
    assert w.ents[far].state
    assert !w.ents[cellar].state
    assert w.ents[near].frame == 1.0
    assert w.ents[cellar].frame == 0.0
    assert w.engine.events == ["sound ${switch.i} switches/on.wav"]
}
```

To translate it yourself:

```sh
blood run qc2b.main -- examples/lamps/progs.src -o /tmp/lamps
```

## From Blood to QuakeC

`b2qc` goes the other way. Give it the Blood above, and it writes this:

```c
void() switch_use =
{
	local entity lamp;
	lamp = find(world, targetname, self.target);
	while (lamp != world)
	{
		if (!lamp.state)
		{
			lamp.state = 1;
			lamp.think = lamp_flicker;
			lamp.nextthink = time + 1 + random();
		}
		lamp = find(lamp, targetname, self.target);
	}
	sound(self, CHAN_VOICE, "switches/on.wav", 1, ATTN_NORM);
};
```

The world and the entity are globals again, and `state` is a `float`. Comments don't come along.

Now the round trip: give that QuakeC to `qc2b`, and the functions for the switch and its lamps come out as the same Blood they started as, less the comments, which [a test](apps/qc2b/round_trip_tests.blood) checks. `state` is even a `bool` again, as the translator works that out from the QuakeC. `Edict` and `World` come back too, in one file with the functions, but with the fields of `Edict` in another order.

To try it, there and back:

```sh
blood run b2qc.main -- examples/lamps/*.blood -o /tmp/lamps.qc
blood run qc2b.main -- /tmp/lamps.qc -o /tmp/lamps-again
```

You can also write a game in Blood to begin with. `bqcc` takes it as it is, and goes through `b2qc` on the way to bytecode. `b2qc` is experimental: it takes [part of the language](apps/b2qc/README.md#what-a-game-can-use), and refuses the rest with a message that says where.

## The Blood in it

### Bounds checks that cost nothing

This is how the VM subtracts two numbers. `a`, `b` and `c` come from the bytecode, and say where in memory to read and write:

```rust
.SubF => globals.set_float(c, globals.float(a) - globals.float(b))
```

Blood checks all three accesses. But they are 16-bit numbers, and `globals` always has room for any of those, so the compiler can tell that none of them can miss. It drops the checks, and this is all that's left of the line on arm64:

```asm
ldr   s0, [x19, x10, lsl #2]
ldr   s1, [x19, x11, lsl #2]
fsub  s0, s0, s1
str   s0, [x19, x9, lsl #2]
```

[The whole loop](pkg/qcvm/machine/loop.blood) is about 90 lines. Nothing in it, or anywhere else in this project, calls C or uses a raw pointer.

### A test that fails if anything allocates

`@budget` stops a function at its first heap allocation. [This test](pkg/qcvm/machine/run_tests.blood) works out 10! on the VM with a budget of zero:

```rust
@budget(max_heap_allocs: 0)
priv fn run_without_allocating(mut vm: Vm, fact: u32) needs { Console } fails { Fault } {
    vm.globals.set_float(progs.parm(0), 10.0)
    vm.call(fact)?
}

test "a program that is warm runs without allocating" {
    provide { Console.Null } {
        let vm = vm_with(progs.factorial_program())?
        let fact = vm.function("fact")
        // The first call makes room on the call stack, and the stack keeps it.
        vm.globals.set_float(progs.parm(0), 10.0)
        vm.call(fact)?
        run_without_allocating(mut vm, fact)?
        assert vm.globals.float(progs.RETURN) == 3628800.0
    }
}
```

### Tests that never touch the disk

A Blood function lists what it uses after `needs`, and a test can provide something else. [This one](apps/bqcvm/cli/commands_tests.blood) runs a whole `bqcvm` command with its files in memory, and reads what it printed:

```rust
test "run calls a function with numbers from the command line" {
    provide { std.sys.MemFs, std.sys.Stdio.Capture, qcvm.Console.Stdout } {
        std.sys.Fs.write("/fact.dat", progs.factorial_program().finish())?
        enter("run /fact.dat fact 5")?
        assert std.sys.Stdio.Capture.stdout_text()?.starts_with("returned 120.0")
    }
}
```

### Every level at once

Levels don't depend on each other, so [`bqserver check`](apps/bqserver/cli/check.blood) plays them in parallel. Each has a VM of its own, and the results come back in order. This is all the code for that, and it also turns off what the games print:

```rust
// What the programs print would come out all mixed up.
let results = provide { qcvm.Console.Null } {
    std.tasks.par_map_dynamic(maps, 1) { map => check_level(program, file, map, seconds) }
}
```

### Bugs that shrink

[This test](pkg/qcvm/machine/expressions_tests.blood) makes up a random calculation, runs it on the VM, and works it out again in plain Blood. The answers have to match:

```rust
test "expressions come out as they do in Blood" (seed: u64) {
    provide { Console.Null } {
        verify.compare(
            verify.TrialOptions { seed, trials: 200 },
            { mut t => draw_expression(mut t, 4) },
            // Compared as text, because NaN isn't equal to itself.
            { e => interpret(e) },
            { e => "${e.value()}" },
        )
    }
}
```

To see it catch something, swap `a` and `b` in the subtraction above. The test fails, and Blood looks for a simpler calculation that still goes wrong until it gets to `(0.25 - 0.0)`.

### And more

- [One enum](apps/bqcvm/cli/commands.blood) is the whole command line: `@derive(cli.Command)` writes the parser and the help.
- [`random`](pkg/qcvm/builtins/random.blood) promises a number between 0 and 1 with `ensures`, and Blood checks it.
- [Damaged files](pkg/progs/load_tests.blood) never crash the loader. A fuzz test makes them up.
- [`progs`](pkg/progs/package.blood) and [`quakec`](pkg/quakec/package.blood), which read bytecode and QuakeC, have `caps: []`. They can't open a file, use the network or print unless their caller hands them the means, and then `needs` has to say so in the function's signature.

[The tour](TOUR.md) goes through the VM and the server from the outside in, and says what to look for in each file.

## Does the translation play the same?

To find out, `bqcc` compiles the translated game back to bytecode. Then `bqserver compare` plays it beside the original, and after every frame compares each sound, each message and what the engine knows of every entity.

It plays each of Quake's 38 levels for five minutes with nobody there, and for five more with a player who roams, fires every weapon, dies and starts over. The two games are the same to the end, for both versions of the code that I tried, 1.01 and 1.06.

I [changed a few lines](apps/qc2b/README.md#how-its-checked) of the originals first, where id's compiler does something that the translation doesn't copy. For one, it makes `random () + random ()` twice the second number.

If you own Quake, you can compare any two builds of its game code:

```sh
blood build bqserver.main
./bqserver compare original.dat translated.dat pak0.pak
```

## What's here

| Tool | What it does |
|---|---|
| [bqcc](apps/bqcc/README.md) | The compiler. It takes QuakeC, or a game in Blood |
| [bqcvm](apps/bqcvm/README.md) | Runs a program's functions on the VM, and lists their instructions |
| [bqserver](apps/bqserver/README.md) | Plays Quake's levels without a screen, and compares two builds of a game |
| [qc2b](apps/qc2b/README.md) | Translates QuakeC to Blood |
| [b2qc](apps/b2qc/README.md) | Translates some of Blood to QuakeC. Experimental |
| [bqbench](bench/README.md) | Times the compiler and the VM beside others, and tries random programs on them all |

| Library | What it does |
|---|---|
| [qcvm](pkg/qcvm/README.md) | The virtual machine |
| [qcserver](pkg/qcserver/README.md) | Quake's levels, physics and players around it |
| [progs](pkg/progs/README.md) | Reads, checks and writes bytecode files, which Quake calls `progs.dat` |
| [quakec](pkg/quakec/README.md) | Parses, checks and writes QuakeC |
| [qc](pkg/qc/README.md) | Stands in for the engine, so that a game in Blood can run without one |
| [disk](pkg/disk/) | Reads files, in a PAK or not, and saves them |
| [blood_syntax](vendor/blood_syntax/NOTICE.md) | Blood's own parser, copied from its compiler for b2qc |

| Example | What it is |
|---|---|
| [hello](examples/hello/hello.blood) | The smallest program, in QuakeC and in Blood |
| [lamps](examples/lamps/lamps.blood) | The switch above |
| [tour](examples/tour/tour.blood) | The parts of Blood that can run on Quake's VM |
| [slice](examples/slice/README.md) | A door and a dog from Quake, translated by hand |
| [horde](examples/horde/README.md) | A complete mod to play in Quake: ten waves of monsters |

## Notes on Blood 0.0.22

For anyone writing something similar:

- **A function that stores itself in a field passes `blood check` but doesn't build.** The build stops with `bad_callback`. QuakeC does this often: a function called `pump_think` sets `self.think = pump_think` to run again. `qc2b` writes a second function that calls the first, and stores that.
- **Functions can't be compared.** Quake asks whether `self.touch == Demon_JumpTouch`. The translation keeps a `bool` beside the field.
- **Tail calls aren't guaranteed**, so the interpreter is a loop around a `match`.
- **Where a jump reads its target matters.** When the loop read it before the test, the compiler picked the next instruction without a branch, and the processor couldn't guess ahead. [Now it reads it after](pkg/qcvm/machine/loop.blood).

## How it was made

Claude wrote the code, in Claude Code. I decided what to build and how it should read.

[CONTRIBUTING.md](CONTRIBUTING.md) says how to help. A clearer way to write something in Blood is as welcome as a bug fix.

## Licence and thanks

GPL, version 2 or later: see [LICENSE](LICENSE). [COPYRIGHT](COPYRIGHT) lists whose work this follows.

Thanks to:

- **id Software**, who wrote Quake and released [its source](https://github.com/id-Software/Quake) and [its tools](https://github.com/id-Software/Quake-Tools) under the GPL.
- **[FTEQW](https://github.com/fte-team/fteqw)**, the engine whose physics, collision and builtins this follows.
- **[Ironwail](https://github.com/andrei-drexler/ironwail)**, which it followed first, and the engines that one grew from: [QuakeSpasm](https://github.com/sezero/quakespasm) and FitzQuake.
- **[gmqcc](https://github.com/graphitemaster/gmqcc)** and FTEQW's **fteqcc**, the QuakeC compilers behind the examples, comparisons and benchmarks.
- **[QuakeC-releases](https://github.com/maddes-b/QuakeC-releases)**, maddes-b's careful archive of the games' QuakeC.
- **[Blood](https://github.com/anomalyco/blood)**, and the people who make it.

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax. Quake's own levels and data aren't included, and aren't free.
