# Roadmap

bqtools should become everything you need to make a Quake mod, or a whole game, and an engine to play it in. It will be built from small Blood packages that are each worth reading by themselves.

The 2021 re-release of Quake is what we aim to be compatible with. Every game in it already compiles and runs here. The mods made for it should too.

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

Today [bqwindow](apps/bqwindow/README.md) plays a level in a window, with its textures, light, monsters and sound, and [bqclient](apps/bqclient/README.md) in a terminal. Both have a console and saved games, and are small apps on top of [play](pkg/play/README.md), [engine](pkg/engine/README.md), [qcserver](pkg/qcserver/README.md) and [render](pkg/render/README.md). `render` draws in software, on every core, into plain memory. It has `caps: []`, so it can't touch a file or a screen.

The goal is an engine that players would choose, with all that they expect of [FTEQW](https://github.com/fte-team/fteqw). What's to come, in order:

1. **The rest of the client.** Music, whose files [vorbis](pkg/vorbis/README.md) reads already, gamepads, and on Linux the mouse and the sound. It should find your copy of Quake and your mods by itself, and start with a menu.
2. **The rest of the picture:** skyboxes, fog, water to see through, and the better textures and models of the re-release.
3. **Playing together.** Co-op and deathmatch over a network, also on QuakeWorld servers, and recorded games, which are made of the same messages.
4. **Hexen 2**, and Quake 2's and Half-Life's levels to walk around in.
5. **A second renderer, on the graphics card.** The one in software stays.
6. **Live QuakeC**, as above. A saved game already holds most of the state that it needs.

## The tools

An editor and this repository are enough to make a level, compile it and walk around in it:

- **[bqcc](apps/bqcc/README.md)** compiles the QuakeC that mods are written in now, along with all [six codebases of the re-release](https://github.com/id-Software/quake-rerelease-qc) and both halves of [Copper](http://www.lunaran.com/copper/), the one in the server and the one in the player's client. It leaves out what those don't use, such as pointers and classes, until a mod needs it.
- **[bqbsp](apps/bqbsp/README.md)** makes a level of the `.map` from an editor, and again each time you save it. It takes what mappers use now, such as Valve 220 texture axes, models that turn around an `origin` brush and brushes from other maps, and writes BSP2 for big levels.
- **[bqvis](apps/bqvis/README.md)** works out what can be seen from where.
- **[bqlight](apps/bqlight/README.md)** lights the level, in colour: lamps, suns, sky and lava, what walls throw back, dirt in corners, and smooth light over curved walls.

The last three work on every core, and what they write is the same on any number of them. They start from [blood-qbsp](https://github.com/gsimone/blood-qbsp) by Gianmarco, which does much of this in Blood already. It is unlicensed, and used with permission. [id's own tools](https://github.com/id-Software/Quake-Tools/tree/master/qutils) and [ericw-tools](https://github.com/ericwa/ericw-tools) are what we check them against. `bqcc --std=qcc` writes the same bytes as `qcc` for Quake's own code, and `bqlight --std=light` gives over 98% of the samples in each of its levels the same light as id's `light` did. Elsewhere they [do some things differently](DIFFERENCES.md) on purpose.

The level tools will learn the formats of Hexen 2, Half-Life and Quake 2 too, and `bqcc` Hexen 2's language.

What a mapper may still miss:

- **Solid brushes that throw no shadow**, if the compiler made them a part of the world.
- **Shadows of fences and glass** that are part of the world. Those of a model have some.

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.