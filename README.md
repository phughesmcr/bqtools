<div align="center">

<img src="assets/bqtools.svg" alt="bqtools: Quake tools written in Blood" width="480">

[![Tests](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml)
[![Mac](https://github.com/phughesmcr/bqtools/actions/workflows/mac.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/mac.yml)

</div>

https://github.com/user-attachments/assets/7d4e99b6-66a9-4b48-b7f8-4ecdfee1784e

**Quake's whole kitchen sink, written in [Blood](https://github.com/anomalyco/blood).** bqtools plays Quake and Hexen II, and has the tools to make mods and levels for them. It reads and writes the files that other engines and tools use.

**[Play it in your browser](https://phughesmcr.github.io/bqtools/)**, or download the game and the tools from the [releases page](https://github.com/phughesmcr/bqtools/releases).

| You want to | |
|---|---|
| [Play](#play) | The game in a window, a web page or a terminal |
| [Make a mod](#make-a-mod) | A QuakeC compiler, a debugger and live coding |
| [Make a level](#make-a-level) | The tools that turn an editor's map into a finished, lit level |
| [Read the code](#read-the-code) | A compiler, a virtual machine, a renderer and a game server in Blood |

**[All pages](docs/README.md)** are in `docs/`: guides, and every option, key and setting.

## Get it

Take the programs for macOS or Linux from the [releases page](https://github.com/phughesmcr/bqtools/releases), or [build them](docs/building.md) with Blood 0.0.26:

```bash
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood pkg fetch
for app in bqwindow bqterm bqcc bqcvm bqserver bqbsp bqvis bqlight bqlevel bqpack; do blood build $app.main --lto full; done
```

[Get the programs](docs/install.md) says which archive has what.

## Live QuakeC

Save a change to a mod's code, and the running game uses it without restarting the level. A setting can only change a number that the game reads, but this can change anything that the game does. This plays [horde](examples/horde/README.md), a mod in Blood. It needs the clone, but no game files, as the first line makes the few that horde has:

```bash
sh examples/horde/make.sh
./bqwindow horde/maps/start.bsp --live examples/horde
```

Then change `fire(mut w, me, gun)` to `fire(mut w, me, .RocketLauncher)` in `examples/horde/weapons.blood` and save it. Every gun now fires rockets, the one in your hands included. [Live code](docs/modding/live.md) says how to do that with your own mod, in QuakeC or in Blood.

## Play

**bqwindow** has menus, saved games, music, gamepads, the mission packs and mods, and multiplayer. You can join Quake and QuakeWorld servers, or play split screen with up to four players.

Quake's own files aren't included. bqwindow finds them where Steam, GOG or Epic put them. If you don't have Quake, the first page offers Horde, a small game of ours. [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases) is a complete free game: unpack its `lite.zip`, and name the folder that has `id1` in it.

```bash
./bqwindow                   # your Quake
./bqwindow -basedir lite     # LibreQuake
```

→ [Start playing](docs/playing/start.md)

## Make a mod

**bqcc** compiles QuakeC as `fteqcc` does, and takes [the code of the 2021 re-release](https://github.com/id-Software/quake-rerelease-qc) without options. It also shows errors in your editor as you type. **bqcvm** stops in a function and shows its variables, or turns a program back into QuakeC. **bqserver** hosts your mod, or plays every level by itself and names the faults:

```bash
./bqcc mymod/progs.src -o progs.dat           # QuakeC
./bqcc examples/horde/*.blood -o progs.dat    # or a game in Blood
./bqserver check progs.dat id1/pak0.pak
```

→ [Make your first mod](docs/modding/first-mod.md) goes from pictures and a map to an archive for players. [Move from fteqcc](docs/modding/from-fteqcc.md) is for mods that you have.

## Make a level

**bqbsp**, **bqvis** and **bqlight** take the place of `qbsp`, `vis` and `light`. They work in TrenchBroom, and know the options and the keys of ericw-tools:

```bash
./bqbsp examples/horde/arena.map -o arena.bsp
./bqvis arena.bsp
./bqlight arena.bsp --extra
./bqwindow arena.bsp --live examples/horde
```

The last line plays it. It needs no Quake, as `--live` compiles the game's code. The walls are chequered, since the map has no textures beside it: [the guide](docs/mapping/first-level.md) makes those too. **bqlevel** looks for mistakes in a finished level, and **bqpack** makes WADs from pictures.

→ [Make your first level](docs/mapping/first-level.md), and [If you know ericw-tools](docs/mapping/from-ericw-tools.md)

## Read the code

This is one Blood workspace: the programs are in [apps/](apps/), and the libraries that they share in [pkg/](docs/developing/packages.md), each with a README. One source runs natively, as WebAssembly, and on Quake's own virtual machine:

```bash
blood run hello.main
./bqcc examples/hello/hello.blood -o hello.dat && ./bqcvm run hello.dat play
```

You don't need to know Quake.

→ [A tour of the code](docs/developing/tour.md), and [how to help](CONTRIBUTING.md)

## Thanks

People have kept Quake alive for thirty years by giving their work away with its source. We learnt from it what Quake does, down to its oddities, and translated much of it to Blood. Have a look at what they make:

- **The games.** id Software released the source of [Quake](https://github.com/id-Software/Quake), of [its tools](https://github.com/id-Software/Quake-Tools), of Quake II and of [the 2021 re-release](https://github.com/id-Software/quake-rerelease-qc). Raven Software did so for Hexen II. [QuakeC-releases](https://github.com/maddes-b/QuakeC-releases) keeps each version of Quake's own QuakeC.
- **The engines.** [FTEQW](https://github.com/fte-team/fteqw), by Spike and its team, is our measure for what a mod can do. We also follow [DarkPlaces](https://github.com/xonotic/darkplaces) by LadyHavoc, [QuakeSpasm](https://github.com/sezero/quakespasm), John Fitzgibbons' FitzQuake that it comes from, and Andrei Drexler's [Ironwail](https://github.com/andrei-drexler/ironwail). For QuakeWorld there are [ezQuake](https://github.com/QW-Group/ezquake-source) and [mvdsv](https://github.com/QW-Group/mvdsv), for Hexen II [Hammer of Thyrion](https://github.com/sezero/uhexen2), and for Quake II [q2repro](https://github.com/Paril/q2repro).
- **The tools.** [ericw-tools](https://github.com/ericwa/ericw-tools), by Eric Wasylishen and before him Kevin Shanahan, is what our tools for levels follow and are compared with. [TrenchBroom](https://trenchbroom.github.io) is the editor that we use them in. We measure our compiler against [gmqcc](https://github.com/graphitemaster/gmqcc), by Dale Weiler and Wolfgang Bumiller, and make textures as Andrew Apted's QPakMan does.
- **The levels and mods.** [LibreQuake](https://github.com/lavenderdotpet/LibreQuake) is a free game for everybody, and we have Quake's colours from its files. Arcane Dimensions, [Copper](http://www.lunaran.com/copper/), Quoth and the two mission packs, by Hipnotic and Rogue, are what we try our programs on.
- **The sounds.** Horde's are mixed from [recordings of 33 people](examples/forge/recordings/CREDITS.md) on Freesound.
- **Blood.** [Blood](https://github.com/anomalyco/blood) itself, of course, with the packages that come with it. Parts of our level compiler follow [blood-qbsp](https://github.com/gsimone/blood-qbsp) by Gianmarco, and [korotkoff](https://github.com/sithtoast/korotkoff) by William Holt and [bloodmpeg](https://github.com/HarjjotSinghh/bloodmpeg) by Harjot Singh Rana decode the music. On Linux, [wgpu-native](https://github.com/gfx-rs/wgpu-native) draws the window.

Did we forget you, or get something wrong? [Tell us](https://github.com/phughesmcr/bqtools/issues), and we'll put it right.

## Licence

[GPL](LICENSE), version 2 or later. [COPYRIGHT](COPYRIGHT) lists whose work this follows, and under which licences.

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax.
