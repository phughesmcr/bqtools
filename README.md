<div align="center">

<img src="assets/bqtools.svg" alt="bqtools: Quake tools written in Blood" width="480">

[![Tests](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml)

</div>

https://github.com/user-attachments/assets/2c3d50bf-235f-4b53-b1b1-4cbece574320

bqtools has tools for making Quake mods and levels, and an engine to play them in. All of it is written in [Blood](https://github.com/anomalyco/blood). Save a file of your mod, and the game that's running goes on with it: [try that](#live-code), without any game files.

| | What's here | Start with |
|---|---|---|
| **[For modders](#for-modders)** | Compilers for QuakeC and for maps, a debugger, and a server that tests every level | [A mod, from nothing](examples/hop/README.md) |
| **[For players](#for-players)** | Quake and Hexen II in a window, a web page or a terminal | [How to play](PLAYING.md) |
| **[For Blood coders](#for-blood-coders)** | A compiler, a virtual machine, a renderer and a game server to read | [The tour](TOUR.md) |

The repository is one Blood workspace:

- **[Apps](#apps)** are the programs that you build and run.
- **[Packages](#packages)** are the libraries that the apps share.
- **[Examples](#examples)** are small games and mods, in QuakeC and in Blood.
- **[Bench](bench/README.md)** times the compiler and the virtual machine beside others. You only need it to change them.

## Get started

You need [Blood](https://github.com/anomalyco/blood#get-started) 0.0.24, Clang 16 or later, and macOS 15 on Apple silicon, or Linux. A newer Blood refuses to build this, so name the version:

```bash
curl -fsSLO https://github.com/anomalyco/blood/raw/HEAD/tools/install/install.sh
sh install.sh --version 0.0.24
```

If you have a newer one, `blood toolchain install 0.0.24` puts this one beside it. `export BLOOD_TOOLCHAIN=0.0.24` then chooses it, in the terminal that you're in.

There are no finished programs to download yet, so build them:

```bash
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood pkg fetch
blood build bqcc.main
blood build bqcvm.main
./bqcc examples/hello/progs.src -o hello.dat
./bqcvm run hello.dat main
```

This compiles a little QuakeC, the language of Quake's game code, and runs it:

```text
6 * 7 = 42
10! = 3628800
vlen('6.000000 8.000000 0.000000') = 10
```

These are the other tools. The three that you play with are built [further down](#for-players):

```bash
for app in bqserver bqbsp bqvis bqlight bqlevel bqpack qc2b b2qc; do blood build $app.main; done
```

## Live code

Save a file of a game's code, in QuakeC or in Blood, and the game goes on with it, on the same level and from the same moment. This plays [horde](examples/horde/README.md), a mod in Blood, as a map in the terminal:

```bash
blood build bqclient.main
./bqcc examples/horde/*.blood -o progs.dat
./bqbsp examples/horde/arena.map -o arena.bsp
./bqclient arena.bsp --live examples/horde
```

In another window, change "The next wave comes in" in [waves.blood](examples/horde/waves.blood) and save it. It shows before each wave. `Q` quits. If you have Quake, `./bqwindow e1m1 --live examples/horde` [plays it in a window](#for-players). [The manual](PLAYING.md#for-those-who-write-mods) has the rest.

## For modders

**[A mod, from nothing](examples/hop/README.md)** goes from pictures and a map to an archive that a player can start.

Once the tools are built, these commands work with what the clone has:

| Job | Command |
|---|---|
| Compile QuakeC | `./bqcc examples/hello/progs.src -o hello.dat` |
| Run a function | `./bqcvm run hello.dat main` |
| [Stop in it](apps/bqcvm/README.md#stopping-to-look) and look around | `./bqcvm debug hello.dat main` |
| Get QuakeC back from a program | `./bqcvm decompile hello.dat -o /tmp/hello` |
| Compile a mod in Blood | `./bqcc examples/horde/*.blood -o progs.dat` |
| Make a level from a map | `./bqbsp examples/horde/arena.map -o arena.bsp && ./bqvis arena.bsp && ./bqlight arena.bsp` |
| Play the mod there, by a script | `./bqserver play progs.dat arena.bsp examples/horde/arena.txt` |
| Translate QuakeC to Blood | `./qc2b examples/lamps/progs.src -o /tmp/lamps` |
| And back | `./b2qc examples/lamps/*.blood -o lamps.qc` |

These need Quake's files, or your own:

| Job | Command |
|---|---|
| Play your mod, and go on with [each change to its code](PLAYING.md#for-those-who-write-mods) | `./bqwindow -game mymod --live mymod/src/progs.src` |
| Host a game | `./bqserver serve id1/pak0.pak:maps/e1m1.bsp` |
| Look for faults on every level | `./bqserver check mod.dat id1/pak1.pak` |
| Find where two builds differ in play | `./bqserver compare old.dat new.dat id1/pak1.pak` |
| Pack a mod | `./bqpack make pak0.pak mymod` |
| Make a WAD from pictures | `./bqpack make castle.wad pictures --game-folder id1` |

`bqcc` compiles as `fteqcc` does, and takes [the code of the 2021 re-release](https://github.com/id-Software/quake-rerelease-qc) without options. `bqcc lsp` shows mistakes [in your editor](apps/bqcc/README.md#in-an-editor) as you type.

## For players

**[bqwindow](apps/bqwindow/README.md)** plays Quake and [Hexen II](PLAYING.md#hexen-ii) in a window, with menus, saved games, music, gamepads and games with others:

```bash
blood build bqwindow.main
./bqwindow
```

On Linux, the build takes [a few libraries more](apps/bqwindow/README.md#on-linux).

Quake's own files aren't included. bqwindow finds them where Steam, GOG or Epic put them, or in `~/.quake`. If you don't have Quake, get [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases), which is free. Unpack its `lite.zip`, and name the folder that has `id1` in it:

```bash
./bqwindow -basedir lite
```

**[PLAYING.md](PLAYING.md)** is the manual: the keys, the menu, the settings and games with others.

- **[An app to double-click](apps/bqwindow/README.md#an-app-to-double-click)** takes one more command.
- **[bqweb](apps/bqweb/README.md)** is the same game in a web page, for one player. You make the page yourself.
- **[bqclient](apps/bqclient/README.md)** plays in a terminal, and can show the level as a map from above. Build it with `blood build bqclient.main`.
- **[Horde](examples/horde/README.md)** is a mod for the engine that you have: ten waves of monsters. It needs the registered Quake.

## For Blood coders

You don't need to know Quake. [The tour](TOUR.md) says where to see each part of the language at work, and has [notes on Blood 0.0.24](TOUR.md#notes-on-blood-0024).

One source runs natively, as WebAssembly and on Quake's virtual machine. This is [hello.blood](examples/hello/hello.blood):

```bash
blood run hello.main

blood build hello.main --target wasm32-wasip1 -o hello.wasm
node --no-warnings examples/wasi.mjs hello.wasm

./bqcc examples/hello/hello.blood -o hello.dat
./bqcvm run hello.dat play
```

### Bounds checks that cost nothing

This is how [the virtual machine](pkg/qcvm/machine/loop.blood) subtracts:

```rust
.SubF => globals.set_float(c, globals.float(a) - globals.float(b))
```

`a`, `b` and `c` come from the bytecode, so Blood checks each access. They are 16-bit numbers and `globals` has room for all of those, so the compiler can leave the checks out. On arm64 this is left:

```asm
ldr  s0, [x22, x20, lsl #2]
ldr  s1, [x22, x10, lsl #2]
fsub s0, s0, s1
str  s0, [x22, x9, lsl #2]
```

### Bugs that shrink

[A test](pkg/qcvm/machine/expressions_tests.blood) makes up arithmetic, and the virtual machine has to agree with Blood. Swap `a` and `b` in the line above and run `blood test -k "expressions come"`. The test fails, and shrinks the failure to `(0.25 - 0.0)`.

## What's here

### Apps

| | |
|---|---|
| [bqcc](apps/bqcc/README.md) | Compiles QuakeC, or a game in Blood, and helps an editor with QuakeC |
| [bqcvm](apps/bqcvm/README.md) | Runs, debugs and lists compiled QuakeC, and turns it back into source |
| [bqserver](apps/bqserver/README.md) | Hosts a game on a network, and plays levels without a screen to test a mod |
| [bqbsp](apps/bqbsp/README.md) | Makes a level from an editor's `.map` |
| [bqvis](apps/bqvis/README.md) | Works out what can be seen from where in a level |
| [bqlight](apps/bqlight/README.md) | Lights a level |
| [bqlevel](apps/bqlevel/README.md) | Looks into a finished level, checks it, changes parts of it, and turns it back into a map |
| [bqpack](apps/bqpack/README.md) | Lists, unpacks and makes PAK, PK3 and WAD files |
| [qc2b](apps/qc2b/README.md) | Translates QuakeC to Blood |
| [b2qc](apps/b2qc/README.md) | Translates a game in Blood to QuakeC. It takes [part of the language](apps/b2qc/README.md#what-a-game-can-use) |
| [bqwindow](apps/bqwindow/README.md) | Plays Quake and Hexen II in a window |
| [bqweb](apps/bqweb/README.md) | Plays them in a web page |
| [bqclient](apps/bqclient/README.md) | Plays them in a terminal |

### Packages

| QuakeC | |
|---|---|
| [quakec](pkg/quakec/README.md) | Parses, checks and writes QuakeC |
| [progs](pkg/progs/README.md) | Reads, checks and writes compiled programs |
| [qcvm](pkg/qcvm/README.md) | Runs them: the virtual machine |
| [recover](pkg/recover/README.md) | Turns a program back into QuakeC, and compares two programs |
| [qc](pkg/qc/README.md) | Stands in for the engine when a game in Blood is tested |

| Levels | |
|---|---|
| [mapfile](pkg/mapfile/README.md) | Reads and writes the `.map` files of editors |
| [mapc](pkg/mapc/README.md) | Turns a map into a level |
| [vis](pkg/vis/README.md) | Works out what can be seen from where |
| [light](pkg/light/README.md) | Works out the light |
| [bsp](pkg/bsp/README.md) | Reads and writes levels |
| [decompile](pkg/decompile/README.md) | Turns a level back into a map |
| [nav](pkg/nav/README.md) | Finds ways through a level, by the re-release's files for its bots |
| [olden](pkg/olden/README.md) | Lets the map tools take the options of older ones |

| The game | |
|---|---|
| [qcserver](pkg/qcserver/README.md) | Runs a level: physics, monsters and players |
| [engine](pkg/engine/README.md) | Takes a game from level to level, and saves it |
| [play](pkg/play/README.md) | Adds a player to it, for any screen |
| [qcclient](pkg/qcclient/README.md) | Runs a mod's own status bar, view and menu |
| [live](pkg/live/README.md) | Compiles a game's code after each change, for a game that goes on with it |
| [console](pkg/console/README.md) | Commands, settings and key bindings |
| [wander](pkg/wander/README.md) | A small game for looking around in levels of Quake II and Half-Life |

| Picture | |
|---|---|
| [render](pkg/render/README.md) | Draws a level in software, on every core |
| [strokes](pkg/strokes/README.md) | Prepares the same picture for any graphics card |
| [card](pkg/card/README.md) | Draws with the graphics card of a Mac, with Metal |
| [reel](pkg/reel/README.md) | Has the steps and the shaders for OpenGL ES 3 and WebGL 2 |
| [gles](pkg/gles/README.md) | Draws with a graphics card on Linux, with OpenGL ES 3 |
| [models](pkg/models/README.md) | Reads monsters, items, sprites and the palette |
| [particles](pkg/particles/README.md) | Moves sparks, blood, smoke and splashes |

| Sound | |
|---|---|
| [sound](pkg/sound/README.md) | Mixes what a player hears |
| [vorbis](pkg/vorbis/README.md), [mp3](pkg/mp3/README.md) | Read music from Ogg Vorbis and MP3 files |
| [midi](pkg/midi/README.md) | Plays MIDI music with a Mac's synthesiser |
| [speaker](pkg/speaker/README.md) | Sends sound to the speakers |

| Network | |
|---|---|
| [protocol](pkg/protocol/README.md) | The messages of Quake's servers and players |
| [qw](pkg/qw/README.md) | The messages of QuakeWorld, and a player's side of the connection |
| [net](pkg/net/README.md) | Connections for Quake's protocol |
| [serve](pkg/serve/README.md) | Opens a game to players on other machines, in both protocols |
| [movement](pkg/movement/README.md) | Moves a QuakeWorld player, the same way on both sides |
| [browser](pkg/browser/README.md) | Finds games to join |
| [demo](pkg/demo/README.md) | Reads and writes recorded games |

| Input | |
|---|---|
| [mouse](pkg/mouse/README.md) | Holds the pointer in the window, and measures how far the mouse moves |
| [keyboard](pkg/keyboard/README.md) | Says where each letter is on the player's keyboard |
| [gamepad](pkg/gamepad/README.md) | Reads gamepads, and shakes them |
| [grip](pkg/grip/README.md) | What a gamepad's buttons and sticks do in a game |

| Files | |
|---|---|
| [disk](pkg/disk/README.md) | Finds, reads and saves a game's files, also in PAK and ZIP archives |
| [shelf](pkg/shelf/README.md) | Finds the Quake, the mods and the levels on a computer |
| [tool](pkg/tool/README.md) | What our tools for the command line share |
| [wad](pkg/wad/README.md) | Reads and writes WAD files |
| [pictures](pkg/pictures/README.md) | Reads TGA, PCX, PNG and JPEG |
| [words](pkg/words/README.md) | Splits text into words and numbers, as the engines do |
| [sums](pkg/sums/README.md) | The checksums by which engines compare files |
| [loader](pkg/loader/README.md) | Finds the system's libraries for the packages that call them |
| [slot](pkg/slot/README.md) | Changes what lies in an `Option`, without a copy of it |

There's no C of our own. The packages for devices and graphics cards call the system from Blood, and no other package here uses a raw pointer. [vendor/](vendor) has copies of three libraries by others: [Blood's parser](vendor/blood_syntax/NOTICE.md), a [Vorbis](vendor/bloodmpeg/NOTICE.md) and an [MP3](vendor/mp3dec/NOTICE.md) decoder.

### Examples

| | |
|---|---|
| [hop](examples/hop/README.md) | A small mod with all the parts of a large one, step by step |
| [hello](examples/hello/README.md) | The smallest program, in QuakeC and in Blood |
| [lamps](examples/lamps/README.md) | A light switch, translated there and back |
| [tour](examples/tour/README.md) | The parts of Blood that run on Quake's virtual machine |
| [slice](examples/slice/README.md) | A door and a dog from Quake, translated by hand |
| [horde](examples/horde/README.md) | A complete mod in Blood: ten waves of monsters |

## Speed

![Compiling Quake's 16,100 lines of QuakeC: bqcc 8.0 ms, fteqcc 18.8, gmqcc 22.2, id's compiler 56.6](assets/compile.svg)

![Running five QuakeC programs: bqcvm takes 3.6 to 6.6 ms, and gmqcc's VM 4.6 to 9.4](assets/run.svg)

These are milliseconds of processor time on an Apple M4 Pro, measured on 24 December 2026. bqcc has learnt more of the language since, and is [about a tenth slower](apps/bqcc/README.md#speed). It ran with `--std=qcc`, which gives the same bytes as id's compiler. The other two compilers also optimise a little, and gmqcc's VM isn't meant to be fast.

`bqserver check` plays the levels of a PAK on all cores. Running all 38 of both PAKs for ten minutes each takes an M4 Pro 1.4 seconds.

## More to read

- [PLAYING.md](PLAYING.md): how to play.
- [ROADMAP.md](ROADMAP.md): what comes next.
- [DIFFERENCES.md](DIFFERENCES.md): what these tools do differently from others, on purpose.
- [CONTRIBUTING.md](CONTRIBUTING.md): how to help.

## Licence and thanks

[GPL](LICENSE), version 2 or later. [COPYRIGHT](COPYRIGHT) lists whose work this follows.

Thanks to id Software for releasing [Quake](https://github.com/id-Software/Quake) and [its tools](https://github.com/id-Software/Quake-Tools), to Raven Software for releasing Hexen II, and to those behind [Hammer of Thyrion](https://github.com/sezero/uhexen2), [FTEQW](https://github.com/fte-team/fteqw), [Ironwail](https://github.com/andrei-drexler/ironwail), [QuakeSpasm](https://github.com/sezero/quakespasm), FitzQuake, [gmqcc](https://github.com/graphitemaster/gmqcc), [QuakeC-releases](https://github.com/maddes-b/QuakeC-releases), [blood-qbsp](https://github.com/gsimone/blood-qbsp), [bloodmpeg](https://github.com/HarjjotSinghh/bloodmpeg) by Harjot Singh Rana, and [Blood](https://github.com/anomalyco/blood).

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax.
