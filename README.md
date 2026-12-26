<div align="center">

<img src="assets/bqtools.svg" alt="bqtools: Quake tools written in Blood" width="480">

[![Tests](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml)

</div>

https://github.com/user-attachments/assets/2c3d50bf-235f-4b53-b1b1-4cbece574320

bqtools is a set of tools for Quake, written in [Blood](https://github.com/anomalyco/blood): compilers for its game code and its levels, a virtual machine, a server that plays the levels, a client that shows them in a window and one for a terminal, and translators between QuakeC and Blood.

QuakeC is the small language in which Quake (1996) keeps its monsters, doors and weapons, apart from the engine. That's why the game has had so many mods.

- **[For modders](#for-modders):** compilers for QuakeC and for maps, and tests on every level.
- **[For players](#for-players):** ten waves of monsters, and levels to play in a window or a terminal.
- **[For Blood coders](#for-blood-coders):** a compiler, a virtual machine and a game server to read.

## Speed

![Compiling Quake's 16,100 lines of QuakeC: bqcc 8.0 ms, fteqcc 18.8, gmqcc 22.2, id's compiler 56.6](assets/compile.svg)

Since that was measured, bqcc has learned the rest of `fteqcc`'s language, and is [about a tenth slower](apps/bqcc/README.md#speed) for now.

![Running five QuakeC programs: bqcvm takes 3.6 to 6.6 ms, and gmqcc's VM 4.6 to 9.4](assets/run.svg)

Processor time on an Apple M4 Pro. `bqcc` ran with `--std=qcc`, which gives [the same bytes as id's compiler](apps/bqcc/README.md#how-close-it-is-to-qcc). The other two also optimize a little, and gmqcc's VM isn't meant to be fast.

The start of `e1m1` in a window, 1280 by 720 and [drawn in software](pkg/render/README.md), takes 4.4 ms on one core and 0.67 ms on all twelve.

## QuakeC, and the same in Blood

This makes a lamp flicker, in QuakeC:

```c
void() lamp_flicker =
{
	self.frame = 1 - self.frame;
	self.nextthink = time + 0.1 + random () * 0.4;
};
```

And [in Blood](examples/lamps/README.md), by `qc2b`:

```rust
priv fn lamp_flicker(mut w: World, me: qc.Entity) {
    w.ents[me].frame = 1.0 - w.ents[me].frame
    w.ents[me].nextthink = w.engine.time + 0.1 + w.engine.random() * 0.4
}
```

## Get started

You need [Blood](https://github.com/anomalyco/blood#get-started) 0.0.23, Clang 16 or later, and macOS 15 on Apple silicon, or Linux. Then:

```bash
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood build bqcc.main
blood build bqcvm.main
blood build bqserver.main
blood build qc2b.main
blood build b2qc.main
blood build bqbsp.main
blood build bqvis.main
blood build bqlight.main
blood build bqlevel.main
blood build bqpack.main
blood build bqwindow.main
```

On Linux, the last one takes [a few libraries more](apps/bqwindow/README.md#on-linux).

## For modders

**[A mod, from nothing](examples/hop/README.md)** goes through all of it: pictures, a map, its light, a little QuakeC, and an archive that a player can start.

| Job | Command |
|---|---|
| Compile QuakeC | `./bqcc examples/hello/progs.src -o hello.dat` |
| Run a function | `./bqcvm run hello.dat main` |
| Stop in it to look around | `./bqcvm debug hello.dat main` |
| Get QuakeC back from a program | `./bqcvm decompile hello.dat -o /tmp/hello` |
| Compile a mod in Blood | `./bqcc examples/horde/*.blood -o horde.dat` |
| Make a level of a map | `./bqbsp examples/horde/arena.map -o arena.bsp && ./bqvis arena.bsp && ./bqlight arena.bsp` |
| Play the mod there, by a script | `./bqserver play horde.dat arena.bsp examples/horde/arena.txt` |
| Play a level with friends | `./bqserver serve pak0.pak:maps/e1m1.bsp` |
| Look for faults on every level | `./bqserver check mod.dat pak1.pak` |
| Find where two builds differ in play | `./bqserver compare old.dat new.dat pak1.pak` |
| Pack a mod | `./bqpack make pak0.pak mymod` |
| Make a WAD of pictures | `./bqpack make castle.wad pictures` |
| Translate QuakeC to Blood | `./qc2b examples/lamps/progs.src -o /tmp/lamps` |
| And back | `./b2qc examples/lamps/*.blood -o lamps.qc` |

All but `check` and `compare` run just like that. Those two take the levels that come with Quake: `check` runs them without a player, and `compare` also with one. Running all 38 of both PAKs for ten minutes each takes an M4 Pro 1.4 seconds.

Quake's own game code, translated by `qc2b`, [plays the same](apps/qc2b/README.md#how-its-checked) on every level, if a few lines that id's compiler gets wrong are fixed first. `bqcc` compiles as `fteqcc` does, with [most of what that adds](apps/bqcc/README.md#what-it-takes-of-later-quakec) to QuakeC. [The games of the 2021 re-release](https://github.com/id-Software/quake-rerelease-qc) need no options. They play the same as when `fteqcc` compiles them, but for [one thing that it gets wrong](apps/bqcc/README.md#two-kinds-of-quakec). The experimental `b2qc` takes [part of Blood](apps/b2qc/README.md#what-a-game-can-use).

## For players

Nothing here replaces a Quake engine, and Quake's own files aren't included.

**[Horde](examples/horde/README.md)** is a mod for the engine you have: ten waves of monsters, alone or with friends. It needs the registered Quake.

```bash
./bqcc examples/horde/*.blood -o progs.dat
```

Put `progs.dat` in a folder, `horde`, beside `id1`, and start the engine with `-game horde +map dm4`.

**[bqwindow](apps/bqwindow/README.md)** plays Quake and [Hexen II](apps/bqwindow/README.md#hexen-ii) in a window, with mouse and keyboard or a gamepad, sound and music, menus, a console and saved games. It needs the files of Quake, or of a free game such as [LibreQuake](https://github.com/lavenderdotpet/LibreQuake), and finds them by itself:

```bash
./bqwindow
```

It also opens [levels of Quake II and Half-Life](apps/bqwindow/README.md#quake-ii-and-half-life), to look around in.

[A script](apps/bqwindow/README.md#an-app-to-double-click) makes an app of it, to double-click. On Linux that's an archive to unpack, with an entry for the desktop's menu.

**[bqweb](apps/bqweb/README.md)** does the same in a web page, for one player, with LibreQuake or with files that you drop on it. They stay on your computer. Nobody has put it online yet, but [a script](apps/bqweb/README.md) makes the page.

**[bqclient](apps/bqclient/README.md)** plays in a terminal, and has a map from above:

```bash
blood build bqclient.main
./bqclient e1m1
```

## For Blood coders

You don't need to know Quake. [The tour](TOUR.md) goes through the code, and has [notes on Blood 0.0.23](TOUR.md#notes-on-blood-0023).

### One source, three targets

[hello.blood](examples/hello/hello.blood) runs natively, as WebAssembly, and on Quake's virtual machine:

```bash
blood run hello.main

blood build hello.main --target wasm32-wasip1 -o hello.wasm
node --no-warnings examples/wasi.mjs hello.wasm

./bqcc examples/hello/hello.blood -o hello.dat
./bqcvm run hello.dat play
```

### Bounds checks that cost nothing

This is how [the VM](pkg/qcvm/machine/loop.blood) subtracts:

```rust
.SubF => globals.set_float(c, globals.float(a) - globals.float(b))
```

`a`, `b` and `c` come from the bytecode, so Blood checks each access. But they are 16-bit numbers, `globals` has room for all of those, and the compiler can tell. This is what's left on arm64:

```asm
ldr  s0, [x28, x9, lsl #2]
ldr  s1, [x28, x10, lsl #2]
fsub s0, s0, s1
str  s0, [x28, x8, lsl #2]
```

### Every level at once

[`bqserver check`](apps/bqserver/cli/check.blood) plays the levels on all cores, keeps the results in order, and silences the games:

```rust
let results = provide { qcvm.Console.Null } {
    std.tasks.par_map_dynamic(maps, 1) { map => check_level(program, file, map, seconds) }
}
```

### Bugs that shrink

[A test](pkg/qcvm/machine/expressions_tests.blood) makes up arithmetic, and the VM has to agree with Blood:

```rust
verify.compare(
    verify.TrialOptions { seed, trials: 200 },
    { mut t => draw_expression(mut t, 4) },
    // Compared as text, because NaN isn't equal to itself.
    { e => interpret(e) },
    { e => "${e.value()}" },
)
```

Swap `a` and `b` in the subtraction above, and the test shrinks the failure to `(0.25 - 0.0)`.

## What's here

This is one Blood workspace. The apps are commands to build and run, and the packages are what they share.

### Apps

| | |
|---|---|
| [bqcc](apps/bqcc/README.md) | Compiles QuakeC, as `fteqcc` or `qcc` does, or a game in Blood, and [helps an editor](apps/bqcc/README.md#in-an-editor) with it |
| [bqcvm](apps/bqcvm/README.md) | Runs bytecode, stops in it to look around, lists it, and turns it back into QuakeC |
| [bqserver](apps/bqserver/README.md) | Opens a game to others on a network, and plays levels without a screen to test and compare games |
| [bqwindow](apps/bqwindow/README.md) | Plays a level in a window |
| [bqclient](apps/bqclient/README.md) | Plays a level in a terminal |
| [bqweb](apps/bqweb/README.md) | Plays a level in a web page |
| [bqbsp](apps/bqbsp/README.md) | Makes a level of a `.map` from an editor, again each time you save if you like, and shows where it has a hole |
| [bqvis](apps/bqvis/README.md) | Works out what can be seen from where in a level, or checks what it says already |
| [bqlight](apps/bqlight/README.md) | Lights a level with its lamps, suns, sky and lava and what its walls throw back, or nearly as Quake's own were lit |
| [bqlevel](apps/bqlevel/README.md) | Says what's in a finished level, looks for mistakes, changes its entities, textures or format, and turns it back into a map |
| [bqpack](apps/bqpack/README.md) | Lists, unpacks and makes PAK, PK3 and WAD files, with textures from pictures |
| [qc2b](apps/qc2b/README.md) | Translates QuakeC to Blood |
| [b2qc](apps/b2qc/README.md) | Translates some of Blood to QuakeC |

### Packages

| | |
|---|---|
| [qcvm](pkg/qcvm/README.md) | The virtual machine |
| [qcserver](pkg/qcserver/README.md) | Levels, physics and players |
| [qcclient](pkg/qcclient/README.md) | A mod's own status bar, view and menu: runs what it has for the player's side |
| [play](pkg/play/README.md) | A game with somebody who plays it, for any screen |
| [engine](pkg/engine/README.md) | Runs a game from level to level, and saves it |
| [wander](pkg/wander/README.md) | A small game for looking around in levels of Quake II and Half-Life |
| [progs](pkg/progs/README.md) | Reads, checks and writes bytecode |
| [quakec](pkg/quakec/README.md) | Parses, checks and writes QuakeC |
| [recover](pkg/recover/README.md) | Turns bytecode back into QuakeC, and compares two programs |
| [qc](pkg/qc/README.md) | Stands in for Quake's engine in tests |
| [bsp](pkg/bsp/README.md) | Reads and writes whole levels |
| [nav](pkg/nav/README.md) | Reads the ways through a level that the re-release has for its bots, and finds the shortest |
| [mapfile](pkg/mapfile/README.md) | Reads and writes the `.map` files of editors |
| [wad](pkg/wad/README.md) | Finds textures and pictures in WAD files, and turns others into some for a new one |
| [pictures](pkg/pictures/README.md) | Reads the pictures that mods have in files of their own: TGA, PCX, PNG and JPEG |
| [mapc](pkg/mapc/README.md) | Turns a map into a level: its trees, portals and surfaces |
| [decompile](pkg/decompile/README.md) | Turns a level back into a map |
| [render](pkg/render/README.md) | Draws a level from the inside with all that's in it, in software, on every core |
| [strokes](pkg/strokes/README.md) | Says how to draw that with a graphics card, whichever it is |
| [card](pkg/card/README.md) | Draws it with the graphics card of a Mac |
| [reel](pkg/reel/README.md) | Turns it into steps for a card with OpenGL ES 3 or WebGL 2, and has the shaders |
| [gles](pkg/gles/README.md) | Takes those steps with the graphics card of a Linux system |
| [particles](pkg/particles/README.md) | Sparks, blood, smoke and splashes, and how they move |
| [models](pkg/models/README.md) | Reads what goes with a level: monsters, items, sprites and the palette |
| [vis](pkg/vis/README.md) | Works out what can be seen from where |
| [light](pkg/light/README.md) | Works out the light in a level, from its lamps, suns and glowing surfaces |
| [mouse](pkg/mouse/README.md) | Holds the pointer in a game's window, and says how far the mouse moves |
| [sound](pkg/sound/README.md) | Reads the sounds of a game, mixes what someone in a level hears, and turns music into the rate of the speakers |
| [vorbis](pkg/vorbis/README.md) | Reads the music of a game, a piece at a time |
| [mp3](pkg/mp3/README.md) | The same for music that comes as MP3 |
| [protocol](pkg/protocol/README.md) | What a server and its players tell each other, as bytes and as values |
| [net](pkg/net/README.md) | Connections between a server and its players |
| [serve](pkg/serve/README.md) | A game for players on other machines, in Quake's protocol and QuakeWorld's |
| [movement](pkg/movement/README.md) | How a QuakeWorld player walks, jumps and swims |
| [qw](pkg/qw/README.md) | QuakeWorld's messages, and a player's side of its connection |
| [browser](pkg/browser/README.md) | Finds games to join, at home and on the internet |
| [demo](pkg/demo/README.md) | Reads and writes recorded games |
| [speaker](pkg/speaker/README.md) | Plays sound that a program makes as it goes |
| [midi](pkg/midi/README.md) | Plays music that is written as notes, with the system's synthesiser |
| [gamepad](pkg/gamepad/README.md) | Reads the sticks, triggers and buttons of up to four gamepads, and shakes them |
| [grip](pkg/grip/README.md) | Plays with one: what its buttons and sticks do in a game |
| [keyboard](pkg/keyboard/README.md) | Says where each letter is on the player's keyboard |
| [console](pkg/console/README.md) | Commands, settings, key bindings and the prompt |
| [disk](pkg/disk/README.md) | Finds, reads and saves files, in a PAK or a ZIP or neither, and makes such archives |
| [shelf](pkg/shelf/README.md) | Finds Quake, its games and mods, and what their levels are called |
| [olden](pkg/olden/README.md) | Takes the options of older map tools for ours |
| [words](pkg/words/README.md) | Splits text into words and numbers, as the engines do |
| [sums](pkg/sums/README.md) | The sums by which the engines tell whether two files are the same |

[vendor/blood_syntax](vendor/blood_syntax/NOTICE.md) is a copy of Blood's own parser, for b2qc, [vendor/bloodmpeg](vendor/bloodmpeg/NOTICE.md) one of a Vorbis decoder, for vorbis, and [vendor/mp3dec](vendor/mp3dec/NOTICE.md) one of an MP3 decoder, for mp3. The two clients reach C through Blood's `ui` and `terminal` packages. There's no C of our own: [mouse](pkg/mouse/README.md), [gamepad](pkg/gamepad/README.md), [keyboard](pkg/keyboard/README.md), [speaker](pkg/speaker/README.md), [midi](pkg/midi/README.md), [card](pkg/card/README.md) and [gles](pkg/gles/README.md) call the system's functions from Blood, and no other package here uses a raw pointer.

### Examples

| | |
|---|---|
| [hello](examples/hello/README.md) | The smallest program, in QuakeC and in Blood |
| [lamps](examples/lamps/README.md) | A light switch, translated there and back |
| [tour](examples/tour/README.md) | The parts of Blood that run on Quake's VM |
| [slice](examples/slice/README.md) | A door and a dog from Quake, translated by hand |
| [horde](examples/horde/README.md) | A complete mod: ten waves of monsters, with a small level of its own |

### Bench

[bqbench](bench/README.md) times the compiler and the VM beside others, and tries random programs on all of them.

[ROADMAP.md](ROADMAP.md) says what comes next, [DIFFERENCES.md](DIFFERENCES.md) what other tools do in another way, and [CONTRIBUTING.md](CONTRIBUTING.md) how to help.

## Licence and thanks

[GPL](LICENSE), version 2 or later. [COPYRIGHT](COPYRIGHT) lists whose work this follows.

Thanks to id Software for releasing [Quake](https://github.com/id-Software/Quake) and [its tools](https://github.com/id-Software/Quake-Tools), to Raven Software for releasing Hexen II, and to those behind [Hammer of Thyrion](https://github.com/sezero/uhexen2), [FTEQW](https://github.com/fte-team/fteqw), [Ironwail](https://github.com/andrei-drexler/ironwail), [QuakeSpasm](https://github.com/sezero/quakespasm), FitzQuake, [gmqcc](https://github.com/graphitemaster/gmqcc), [QuakeC-releases](https://github.com/maddes-b/QuakeC-releases), [blood-qbsp](https://github.com/gsimone/blood-qbsp), [bloodmpeg](https://github.com/HarjjotSinghh/bloodmpeg) by Harjot Singh Rana, and [Blood](https://github.com/anomalyco/blood).

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax.
