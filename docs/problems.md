[All pages](README.md) / Start here

# If something goes wrong

What to do when a program doesn't start, a game doesn't run or a level looks odd. The heading is what you see.

## Starting

### "there's no Quake or Hexen II here that I can find"

Quake's files aren't part of bqtools. Name the folder that has `id1` in it: [`bqplay`](install.md#start-the-game-with-a-command) `-basedir DIR`. [Where the files go](playing/start.md#where-the-files-go) lists where the programs look by themselves, and where to get a free game.

### macOS doesn't open the app

Choose Open Anyway in System Settings, under Privacy & Security. [The game on a Mac](install.md#the-game-on-a-mac) has more about that.

### "GLIBC_… not found" on Linux

The system is older than the archive. [Get the programs](install.md#the-game-on-linux) says what it needs. [Building from source](building.md) works on an older one too.

### No window on Linux

It takes a Vulkan driver and a few libraries, which [Get the programs](install.md#the-game-on-linux) lists. If you built the game yourself, some headers can have been missing: the build doesn't say so. Install [all of them](building.md#on-linux), and build again.

## Playing

### It's slow

In the console, set `r_renderscale 0.5`, which draws half as many pixels across and down. On Linux and Windows, `vid_renderer gl` has the graphics card draw. Graphics inside a processor can be slower than its cores, and `vid_renderer sw` goes back to those. If it's only slow while rockets fly, set `r_dynamic_shadows 1`. `r_bloom 0` helps a little too. `r_speeds 1` shows how many milliseconds a picture takes.

### There's no music

It has to be in files, as `id1/music/track02.ogg`. Many copies of Quake come without any. [Sound and music](playing/sound.md#where-the-music-comes-from) says which names count.

### The sound stutters

`s_mixahead 0.1` has more of it ready ahead of time.

### A gamepad does nothing on Linux

The system has to let you read `/dev/input`. [gamepad](../pkg/gamepad/README.md) says how.

### Nobody can join

In the same network, the others need the address that the console shows. From outside, the router has to pass on UDP port 26000. [Your own game](playing/hosting.md) has more.

### A mod says "there's no game called …"

Its folder has to be beside `id1`, and `-game` takes the folder's name. If its text names another mod that it needs, give both: `-game quoth -game mymod`.

## Making a level

### Walls are chequered

No WAD has their textures. `bqbsp` names each one, and [Which WADs count](mapping/textures.md#which-wads-count) says where it looks.

### "the level has a hole"

There's a gap in the outer walls. [A hole](mapping/looking.md#a-hole) says how to find it.

### Everything is as bright as can be

The level hasn't been through `bqlight`, or has no lamp. `bqlight` also needs to run again each time that `bqbsp` has.

### A door or a pillar is black

A closed door has the light of [its middle](mapping/surfaces.md#doors-details-and-the-world), and a thing in [another channel](mapping/lamps.md#channels) only that of the lamps for it.

## Making a mod

### Code that compiles with fteqcc fails here

[Move from fteqcc](modding/from-fteqcc.md#if-a-mod-doesnt-compile) has the usual reasons. `-F lax` helps with most.

### Another engine doesn't run the program

With `-T fte`, or a `#pragma target fte` in the code, only FTEQW and bqtools run it. [QuakeC for FTEQW](reference/quakec-fteqw.md) lists what needs that.

### A function goes wrong in play

The console has the file and the line, if the program was compiled with `-g`. `bqcvm debug` [stops in a function](reference/bqcvm.md#stop-in-a-function), and [`bqserver check`](modding/testing.md) looks for faults on every level.

## Building

### Blood refuses to build it

bqtools is written for Blood 0.0.29. [Build from source](building.md#blood) says how to have it beside a newer one.

### The disk fills up

Blood keeps what it has worked out in `~/.cache/blood`. [CONTRIBUTING.md](../CONTRIBUTING.md) says what can go.

## A log

Start the game with `-condebug`, and all that the console says is also in a file, `qconsole.log`. It begins with the version, the system and how many processors it has for the game. Then it says what draws the level, names each level that you play, and ends with the error if the game couldn't go on. Each start begins it anew.

| | |
|---|---|
| Linux, macOS | `~/.local/share/bqtools/qconsole.log` |
| Windows | `%LOCALAPPDATA%\bqtools\qconsole.log` |

With `--saves DIR` it's in that folder. What others say in a game is in it too, so read it before you give it to anybody.

Without `-condebug`, `condump` in the console writes what it still has into a file.

## Tell us

If it's none of these, [open an issue](https://github.com/phughesmcr/bqtools/issues/new/choose). The command, what it printed and the version help most. In the game, [a log](#a-log) has all that, and what the computer is. Please don't attach Quake's own files.

If a file or a player can crash a program or do harm, [report that in private](../SECURITY.md).
