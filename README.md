<h1 align="center">
  <img src="assets/bqtools.svg" alt="bqtools: Quake Tools written in Blood" width="640">
</h1>

<p align="center">
  <a href="../../actions/workflows/test.yml"><img src="../../actions/workflows/test.yml/badge.svg" alt="Tests"></a>
</p>

bqtools is a set of Quake tools written in [Blood](https://github.com/anomalyco/blood). They turn all of Quake's own game code into Blood, compile that for the Quake VM again, and it [plays the same](#quake-there-and-back) on all 38 levels. They are also programs to learn Blood from.

## What it looks like

A switch, as someone modding Quake in 1996 might have written it in QuakeC:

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

And what `qc2b` makes of it, unedited:

```blood
/// Lights every lamp that this switch is wired to.
priv fn switch_use(mut w: World, me: qc.Entity, _other: qc.Entity) {
    let lamp = w.find(qc.WORLD) { e => w.ents[e.i].targetname == w.ents[me.i].target }
    while lamp != qc.WORLD {
        if !w.ents[lamp.i].state {
            w.ents[lamp.i].state = true
            w.ents[lamp.i].think = .Some(lamp_flicker)
            w.ents[lamp.i].nextthink = w.engine.time + 1.0 + w.engine.random()
        }
        lamp = w.find(lamp) { e => w.ents[e.i].targetname == w.ents[me.i].target }
    }
    w.engine.sound(me, "switches/on.wav")
}
```

Nothing is global any more: the world is a parameter, and so is `self`. `state` was a `float`, and is a `bool` because the whole program only uses it as one. A game like this runs and is tested as ordinary Blood, and `bqcc` compiles it for the Quake VM.

## What's here

The tools are in `apps/`:

| Tool | What it does |
|---|---|
| [bqcc](apps/bqcc/README.md) | Compiles QuakeC to `progs.dat`, as id's compiler does. Takes games in Blood too |
| [bqcvm](apps/bqcvm/README.md) | A virtual machine for Quake's game code. [Take the tour](apps/bqcvm/TOUR.md) of its code |
| [qc2b](apps/qc2b/README.md) | Turns QuakeC into Blood: a whole game, such as Quake, as a package that runs on `qc` |
| [b2qc](apps/b2qc/README.md) | **Experimental.** Writes games written in a subset of Blood as QuakeC. The example slice of Quake runs in QuakeSpasm |
| [bqserver](apps/bqserver/README.md) | Enough of a Quake server around the VM to run id Software's levels, without a screen, as a test of the tools |

What they share is in `pkg/`:

| Library | What it does |
|---|---|
| [progs](pkg/progs/README.md) | The `progs.dat` format: reads, checks, lists and writes it |
| [quakec](pkg/quakec/README.md) | Reads, checks and writes QuakeC, for the compiler and the translators |
| [qc](pkg/qc/README.md) | The engine as a Blood game sees it, done in Blood so that games run without a VM |

[bqbench](bench/README.md), in `bench/`, times the compiler and the VM next to others, and looks for programs on which they differ.

And three games are in `examples/`: [hello](examples/hello/hello.blood), [tour](examples/tour/tour.blood), and [slice](examples/slice/README.md), a door and a dog translated from Quake's QuakeC by hand, to settle what `qc2b` should write.

## Quake, there and back

`qc2b` turns all of Quake's own game code into Blood, and `bqcc` compiles that to a program for the Quake VM again. `bqserver compare` then played it beside the original on all 38 levels, five minutes without a player and five with one that roams, fires every weapon, dies and starts over. After every frame it compared the sounds, the messages and what the engine knows of each entity. They were the same to the end, for versions 1.01 and 1.06 of the code.

The original was compiled with [a few places](apps/qc2b/README.md#how-its-checked) put right, where id's compiler loses something that the code asks for. The translation keeps it, and `qc2b` says where.

## Requirements

You need [Blood](https://github.com/anomalyco/blood) 0.0.21 and Clang 16 or later, but not Quake. Blood runs on macOS 15 or later on Apple silicon, and on Linux. It also runs on Windows, where this hasn't been tried. It changes quickly before version 1.0, so another version may not build this.

## Try it

From the repository's root, fetch the one package that the tests use from Blood's own. Blood won't build without it, and you only need to do this once:

```bash
blood pkg fetch
```

Then build the VM and run a small QuakeC program that is already compiled:

```bash
blood build bqcvm.main
./bqcvm run examples/hello/progs.dat main
```

```text
6 * 7 = 42
10! = 3628800
vlen('  6.0   8.0   0.0') = 10
returned 0.0 or '  0.0   0.0   0.0'
```

Next, compile the same program written in Blood, [hello.blood](examples/hello/hello.blood), and run that:

```bash
blood build bqcc.main
./bqcc examples/hello/hello.blood -o hello.dat
./bqcvm run hello.dat play
```

It prints the same four lines.

A game in Blood doesn't need the VM. The same file runs as an ordinary program with `blood run hello.main`, or as WebAssembly, which needs LLVM's `wasm-ld` to build and Node or another WASI runtime to run:

```bash
blood build hello.main --target wasm32-wasip1 -o hello.wasm
```

```bash
node --no-warnings examples/wasi.mjs hello.wasm
```

These print the first three lines. The fourth is the VM's own.

## What was Blood like to use?

Most of this was written with Blood 0.0.19, and moving it to 0.0.21 took no change to its code. Both are from before Blood's first stable version.

What went well:

- **Effects.** A function says what it can touch, so a test can play a whole game with no files and no console. A package says it too: `progs` has `caps: []`, and gets nothing.
- **Checked rules.** `requires`, `@budget` and property tests are part of the language. "The interpreter doesn't allocate" is a test here, not a hope.
- **Speed without tricks.** The fast interpreter has no unsafe code. Once its types said that an operand can't miss, the compiler left out the checks.
- **Quick answers.** Checking all of it takes about two seconds from nothing, and no time you'd notice after that.

What was harder:

- There are no guaranteed tail calls, which the fastest interpreters are built on.
- Some costs don't show in the code. To see why one kind of jump was slow took a disassembler.

## How it was made

Claude, Anthropic's AI model, wrote the code in Claude Code, with a person choosing what to build and how it should read. Neither was taken at their word: while the server was written, its results were compared with Ironwail's own C code, bit for bit, over hundreds of levels.

## Licence and thanks

GNU General Public License, version 2 or, at your option, any later version: see [LICENSE](LICENSE). [COPYRIGHT](COPYRIGHT) lists whose work this follows, and [CONTRIBUTING.md](CONTRIBUTING.md) says how to help.

Thanks to:

- **id Software**, who wrote Quake and released [its source](https://github.com/id-Software/Quake) and [its tools](https://github.com/id-Software/Quake-Tools) under the GPL.
- **[Ironwail](https://github.com/andrei-drexler/ironwail)**, whose physics, collision and builtins this follows, and the engines it grew from: [QuakeSpasm](https://github.com/sezero/quakespasm) and FitzQuake.
- **[gmqcc](https://github.com/graphitemaster/gmqcc)** and **[fteqcc](https://github.com/fte-team/fteqw)**, the QuakeC compilers behind the examples, comparisons and benchmarks.
- **[QuakeC-releases](https://github.com/maddes-b/QuakeC-releases)**, maddes-b's careful archive of the games' QuakeC.
- **[Blood](https://github.com/anomalyco/blood)**, and the people who make it.

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax. Quake's own levels and data aren't included, and aren't free.
