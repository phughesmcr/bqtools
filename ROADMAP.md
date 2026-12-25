# Roadmap

bqtools should become everything you need to make a Quake mod, or a whole game, and an engine to play it in. It will be built from small Blood packages that are each worth reading by themselves.

The 2021 re-release of Quake is what we aim to be compatible with. Every game in it already compiles here, and runs without a screen. The mods made for it should too, and there should be more to see than a map.

Nothing here has a date.

## Three experiments

The first two are at the centre of the project. Nobody knows yet how far any of them goes.

### Live QuakeC

Save a file, and the game that's running goes on with the new code.

`bqcc` compiles all of Quake's own QuakeC, 16,100 lines, in [8.0 ms](README.md#speed) of processor time on an M4 Pro. A frame lasts 16.7 ms at 60 a second, so compiling fits inside one. The goal is that the rest does too.

Compiling is the easy half. The game then has to move into the new program while monsters are in the middle of things. FTEQW has a command for that, `applycompile`: it writes every global and entity out as text, with functions by name, and reads it all into the new program. We'll start there. Then comes the interesting question: what does a monster do when the function it was about to call is gone?

### Games in Blood

[b2qc](apps/b2qc/README.md) turns a game in Blood into QuakeC, so other Quake engines can run it too. [horde](examples/horde/README.md) is a complete mod made that way. `b2qc` takes only part of Blood so far, and more of the language comes as games need it. Live code should work for these games as well.

### In a browser

A link that opens a level, with nothing to install. Blood builds for WebAssembly, and the server's code already compiles for it. What's missing is a way to get at files there, and then the renderer. The levels would come from [LibreQuake](https://github.com/lavenderdotpet/LibreQuake), which is free to share.

## The engine

Today [bqclient](apps/bqclient/README.md) shows a level as a map in a terminal, on top of [engine](pkg/engine/README.md) and [qcserver](pkg/qcserver/README.md). In order:

1. **A console, and saved games.** *Next.* You can type commands, change settings, bind keys, and carry on where you stopped. The `console` package draws nothing itself. A saved game is the state of a level as text: its entities, the program's globals, the light styles and the clock. FTEQW loads ours, and its own load here. *Both work in [bqserver](apps/bqserver/README.md)'s scripts*, and bqclient gets them now.
2. **Live QuakeC**, which needs most of that state too.
3. **Walls.** You see the level from the inside, with its textures, light and monsters, in the terminal at first. The `render` package draws in software, into plain memory, so tests can compare pictures. It has `caps: []`, so it can't touch a file or a screen, and a test holds it to no allocations per frame. The colours come from your own copy of Quake, or a free one.
4. **A window, and sound**, both in the client. Blood's `ui` can open the window. Capturing the mouse and reaching the speakers may take a little C.
5. **Playing together.** Co-op and deathmatch over a network, and recorded games, which are made of the same messages.

## The tools

Today [bqcc](apps/bqcc/README.md) compiles the QuakeC that mods are written in now, along with all [six codebases of the re-release](https://github.com/id-Software/quake-rerelease-qc). It leaves out what those don't use, such as `#if` and macros with arguments, until a mod needs it. [bsp](pkg/bsp/README.md) reads and writes whole levels, with their textures, light and visibility. Making one still takes other people's tools. In order:

1. **`bqbsp`** turns the `.map` from an editor into a level, with textures from a WAD, and shows you where it leaks.
2. **`bqvis`** works out what can be seen from where, on every core. Random levels check that the fast way never misses anything, and never sees more than a slow and obvious one.
3. **`bqlight`** lights a level, with a `.lit` file for coloured light. Every face is a task of its own, with SIMD for the rays, and the file is the same however many cores made it. *Lamps work.* Sunlight, glowing surfaces and light that bounces come next.

Then an editor and this repository are enough to make a level, compile it and walk around in it.

These three start from [blood-qbsp](https://github.com/gsimone/blood-qbsp) by Gianmarco, which does much of this in Blood already, and is used with permission. [id's own tools](https://github.com/id-Software/Quake-Tools/tree/master/qutils) are what we check them against. Ours will take what mappers use now: Valve 220 texture axes, BSP2 for big levels, and coloured light. `bqcc --std=qcc` writes the same bytes as `qcc` for Quake's own code, and `bqlight` gives over 98% of the samples in each of its levels the same light as id's `light` did. The other two won't try to match.

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.
- **A renderer that uses the graphics card.** Software first.
