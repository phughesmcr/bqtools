<div align="center">

<img src="assets/bqtools.svg" alt="bqtools: Quake tools written in Blood" width="480">

[![Tests](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml/badge.svg)](https://github.com/phughesmcr/bqtools/actions/workflows/test.yml)

</div>

https://github.com/user-attachments/assets/7d4e99b6-66a9-4b48-b7f8-4ecdfee1784e

**An experimental Quake engine and SDK, written in [Blood](https://github.com/anomalyco/blood).** bqtools is a set of small programs that each do one job: compile QuakeC, build a level, light it, host a game, play it, or let an agent play it. They read and write the files that other engines and tools use, so you can take one of them and keep the rest of what you have.

**[Play it in your browser](https://phughesmcr.github.io/bqtools/)**, or download the game and the tools from the [releases page](https://github.com/phughesmcr/bqtools/releases).

| You want to | |
|---|---|
| [Play](#play) | The game in a window or a web page |
| [Let an agent play](#let-an-agent-play) | The game in lines of text, for agents, scripts and tests |
| [Make a mod](#make-a-mod) | A QuakeC compiler, a debugger and live coding |
| [Make a level](#make-a-level) | The tools that turn an editor's map into a finished, lit level, and a game that changes as you save |
| [Read the code](#read-the-code) | A compiler, a virtual machine, a renderer and a game server in Blood |
| [Know how far it is](#how-far-it-is) | What you can rely on, and what's an experiment |

**[All pages](docs/README.md)** are in `docs/`: guides, and every option, key and setting.

## Get it

Take the programs for macOS or Linux, or the [experimental ones for Windows](docs/install.md#on-windows), from the [releases page](https://github.com/phughesmcr/bqtools/releases), or [build them](docs/building.md) with Blood 0.0.30:

```bash
git clone https://github.com/phughesmcr/bqtools && cd bqtools
blood pkg fetch
for app in bqplay bqagent bqcc bqcvm bqserver bqbsp bqvis bqlight bqlevel bqpack; do blood build $app.main --lto full; done
```

[Get the programs](docs/install.md) says which archive has what.

## Live QuakeC

Save a change to a mod's code, and the running game uses it without restarting the level. A setting can only change a number that the game reads, but this can change anything that the game does. This plays [horde](examples/horde/README.md), a mod in Blood. It needs the clone, but no game files, as the first line makes the few that horde has:

```bash
sh examples/horde/make.sh
./bqplay horde/maps/start.bsp --live examples/horde
```

Then change `fire(mut w, me, loadout.gun)` to `fire(mut w, me, .RocketLauncher)` in `examples/horde/weapons.blood` and save it. Every gun now fires rockets, the one in your hands included. [Live code](docs/modding/live.md) says how to do that with your own mod, in QuakeC or in Blood. A mod's explosions, smoke and sparks [change the same way](docs/modding/effects.md), and that takes only a text file.

## Play

**bqplay** has menus, saved games, music, gamepads, the mission packs and mods, and multiplayer. You can join Quake and QuakeWorld servers, or play split screen with up to four players. Between two copies of bqtools, [your weapons fire with the key](docs/playing/with-others.md#weapons-that-fire-at-once), however far away the server is.

Quake's own files aren't included. bqplay finds them where Steam, GOG or Epic put them. If you don't have Quake, the first page offers Horde, a small game of ours. [LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases) is a complete free game: unpack its `lite.zip`, and name the folder that has `id1` in it.

```bash
./bqplay                   # your Quake
./bqplay -basedir lite     # LibreQuake
```

→ [Start playing](docs/playing/start.md), and [where `bqplay` is](docs/install.md#start-the-game-with-a-command) if you downloaded it

## Let an agent play

**bqagent** plays without a screen, for an agent, a script or a test. It says what a player would notice, and time only passes when it's told to, so there's time to think. This is the start of Quake's first level, with the agent's lines after `>`:

```text
> step 236 +forward
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 668 24, facing 90, moving at 320
> turn -102
tick 236, e1m1: health 100, armour 0, Shotgun 25, at 480 668 24, facing 192, moving at 320
> go 200 +forward
tick 304, e1m1: health 100, armour 0, Shotgun 25, at 302 566 24, facing 192, moving at 322
  304: you see #88 monster_army, 303 away, 14 right, 3 down
> attack
tick 371, e1m1: health 100, armour 0, Shotgun 23, at 273 577 24, facing 185 and 3 down, moving at 47
  369: monster_army #88 is dead
```

`map` draws the level as text, and `save` and `load` are for trying something again. The same lines give the same game every time, so a script can test your mod. An agent can also play with tools, as bqagent is an MCP server. For Claude Code:

```bash
claude mcp add bqagent -- /path/to/bqagent --mcp e1m1 --basedir /path/to/quake
```

Then ask it to play. With `--with-others` it can join a game that you host in bqplay, which tells everyone that it's an agent.

→ [All that bqagent does](docs/reference/bqagent.md), and [Test a mod without a screen](docs/modding/testing.md)

## Make a mod

**bqcc** compiles QuakeC as `fteqcc` does, and takes [the code of the 2021 re-release](https://github.com/id-Software/quake-rerelease-qc) without options. It also shows errors in your editor as you type. **bqcvm** stops in a function and shows its variables, or turns a program back into QuakeC. **bqserver** hosts your mod, or plays every level by itself and names the faults:

```bash
./bqcc mymod/progs.src -o progs.dat           # QuakeC
./bqcc examples/horde/*.blood -o progs.dat    # or a game in Blood, which has a csprogs.dat too
./bqserver check progs.dat id1/pak0.pak
```

A game in Blood can [say which of its fields the players' machines get](docs/modding/in-blood.md#what-a-players-machine-shows), and draw with them. `bqcc` writes all that sends and reads them.

`bqcc --engines` [says where your mod runs](docs/reference/bqcvm.md#which-engines-have-it): what FTEQW, Quakespasm-Spiked, Ironwail, DarkPlaces and bqtools lack of what it calls. After a change, `bqserver compare` plays every level with the old program and the new one, and [names the first thing that differs](docs/modding/testing.md#do-two-programs-play-the-same).

→ [Make your first mod](docs/modding/first-mod.md) goes from pictures and a map to an archive for players. [Move from fteqcc](docs/modding/from-fteqcc.md) is for mods that you have.

## Make a level

**bqbsp**, **bqvis** and **bqlight** take the place of `qbsp`, `vis` and `light`. They work in TrenchBroom, and know the options and the keys of ericw-tools:

```bash
./bqbsp examples/horde/arena.map -o arena.bsp
./bqvis arena.bsp
./bqlight arena.bsp --extra
./bqplay arena.bsp --live examples/horde
```

The last line plays it. It needs no Quake, as `--live` compiles the game's code. The walls are chequered, since the map has no textures beside it: [the guide](docs/mapping/first-level.md) has those too. **bqlevel** looks for mistakes in a finished level, `bqvis check` for [places that it hides by mistake](docs/reference/bqvis.md#check-a-level), and **bqpack** makes WADs from pictures.

To see each change as you save it, start the game with the map: `./bqplay -basedir ~/quake --live mymap.map`. The level [changes around you](docs/modding/live.md#a-level), and the monsters and doors stay as they are.

They're quick: on an M4 Pro, 55 maps of LibreQuake take `bqbsp` 4.4 seconds and ericw's `qbsp` 64. [The times of all three](docs/mapping/from-ericw-tools.md) are beside those of ericw-tools.

→ [Make your first level](docs/mapping/first-level.md), and [If you know ericw-tools](docs/mapping/from-ericw-tools.md)

## How far it is

This is a version before 1.0, so options, file names and the libraries can still change. Few people have played it yet. [Tell us](https://github.com/phughesmcr/bqtools/issues) what goes wrong.

**These are the solid parts.**

| | We check them with |
|---|---|
| The QuakeC compiler and the virtual machine | `qcc`, `fteqcc` and `gmqcc`, by the games of the re-release and by random programs |
| The tools for levels | ericw-tools, by [55 maps of LibreQuake](pkg/mapc/README.md#the-level) and [the light in 16 levels](docs/developing/light-compared.md) |
| The game: Quake, its mission packs, and mods such as Arcane Dimensions | Scripts that play their levels |
| How things and players move | [id's own server](pkg/qcserver/README.md#held-against-ids-own-server), [FTEQW's, and recordings of real matches](pkg/movement/README.md) |

**These work, but have been tried less:**

- **Playing with others.** It joins servers of FTEQW and mvdsv, and FTEQW and QuakeSpasm join ours, all tried on one computer. [A made-up crowd](bench/README.md#a-crowd-on-bad-lines) of 16 stayed on ours for an hour, though their lines lost packets. Nobody has hosted a real one.
- **Hexen II.** Scripts played its demo through, and tried every level of the whole game and its mission pack with each class. Nobody has played those through.
- **The window on Linux.** It ran in containers, and not on a desktop with a graphics card.
- **The web page.** It plays the whole game, but only alone.

**These are experiments:**

- **An agent as a player.** Agents have fought each other and pressed the buttons of Quake's first level, and they get stuck in ways that people don't.
- **The game and the tools on Windows.** The tests pass on GitHub's machines, and each program has run on one PC with Windows 11.
- **Gamepads.** A PlayStation 5 controller works on a Mac and on Windows. Nobody has tried another, such as an Xbox's, or one on Linux.
- **Quake II and Half-Life.** You can walk through their levels, but there's nobody to fight.

[What's next](docs/roadmap.md) is on the roadmap, and [what differs on purpose](docs/differences.md) has a page too.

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
- **The engines.** [FTEQW](https://github.com/fte-team/fteqw), by Spike and its team, is our measure for what a mod can do beyond Quake. We also follow [DarkPlaces](https://github.com/xonotic/darkplaces) by LadyHavoc, [QuakeSpasm](https://github.com/sezero/quakespasm), John Fitzgibbons' FitzQuake that it comes from, and Andrei Drexler's [Ironwail](https://github.com/andrei-drexler/ironwail). For QuakeWorld there are [ezQuake](https://github.com/QW-Group/ezquake-source) and [mvdsv](https://github.com/QW-Group/mvdsv), for Hexen II [Hammer of Thyrion](https://github.com/sezero/uhexen2), and for Quake II [q2repro](https://github.com/Paril/q2repro).
- **The tools.** [ericw-tools](https://github.com/ericwa/ericw-tools), by Eric Wasylishen and before him Kevin Shanahan, is what our tools for levels follow and are compared with. [TrenchBroom](https://trenchbroom.github.io) is the editor that we use them in. We measure our compiler against [gmqcc](https://github.com/graphitemaster/gmqcc), by Dale Weiler and Wolfgang Bumiller, and make textures as Andrew Apted's QPakMan does.
- **The levels and mods.** [LibreQuake](https://github.com/lavenderdotpet/LibreQuake) is a free game for everybody, and we have Quake's colours from its files. Arcane Dimensions, [Copper](http://www.lunaran.com/copper/), Quoth, Brutalist Jam 3 and the two mission packs, by Hipnotic and Rogue, are what we try our programs on.
- **The sounds.** Horde's are mixed from [recordings of 33 people](examples/forge/recordings/CREDITS.md) on Freesound.
- **Blood.** [Blood](https://github.com/anomalyco/blood) itself, of course, with the packages that come with it. Parts of our level compiler follow [blood-qbsp](https://github.com/gsimone/blood-qbsp) by Gianmarco, and [korotkoff](https://github.com/sithtoast/korotkoff) by William Holt decodes the music. On Linux, [wgpu-native](https://github.com/gfx-rs/wgpu-native) draws the window.
- **Claude.** [Claude](https://claude.com), by Anthropic, wrote bqtools with us: the code, the tests and these pages.

Did we forget you, or get something wrong? [Tell us](https://github.com/phughesmcr/bqtools/issues), and we'll put it right.

## Licence

[GPL](LICENSE), version 2 or later. [COPYRIGHT](COPYRIGHT) lists whose work this follows, and under which licences.

Quake is a trademark of its owner. This project isn't connected with or endorsed by id Software, Bethesda or ZeniMax.
