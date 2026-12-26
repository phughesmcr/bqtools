# Roadmap

bqtools should become everything you need to make a Quake mod, or a whole game, and an engine to play it in. It will be built from small Blood packages that are each worth reading by themselves.

The 2021 re-release of Quake is what we aim to be compatible with. Every game in it already compiles and runs here. The mods made for it should too.

Nothing here has a date.

## Three experiments

The first two are at the centre of the project, and nobody knows yet how far they go. The third works.

### Live QuakeC

Save a file, and the game that's running goes on with the new code.

`bqcc` compiles all of Quake's own QuakeC, 16,100 lines, in [8.0 ms](README.md#speed) of processor time on an M4 Pro. A frame lasts 16.7 ms at 60 a second, so compiling fits inside one. The goal is that the rest does too.

Compiling is the easy half. The game then has to move into the new program while monsters are in the middle of things. FTEQW has a command for that, `applycompile`: it writes every global and entity out as text, with functions by name, and reads it all into the new program. We'll start there. Then comes the interesting question: what does a monster do when the function it was about to call is gone?

### Games in Blood

[b2qc](apps/b2qc/README.md) turns a game in Blood into QuakeC, so other Quake engines can run it too. [horde](examples/horde/README.md) is a complete mod made that way. `b2qc` takes only part of Blood so far, and more of the language comes as games need it. Live code should work for these games as well.

### In a browser

A link that opens a level, with nothing to install. [bqweb](apps/bqweb/README.md) does that: the whole game as WebAssembly, in one page, with [LibreQuake](https://github.com/lavenderdotpet/LibreQuake), which is free to share, or with your own files. One core draws 640 x 400 pixels in 6 to 9 ms on an M4 Pro, [three to four times as long](apps/bqweb/README.md#how-fast-it-is) as a native one, and that's enough for 60 pictures a second. What's missing is others to play with, for which a server would have to know WebSockets or WebRTC, and more than one core, for which Blood would need threads there.

## The engine

Today [bqwindow](apps/bqwindow/README.md) plays a level in a window, with its textures, light, fog, skies, monsters, sound and music, and [bqclient](apps/bqclient/README.md) in a terminal. Both have a console and saved games, and are small apps on top of [play](pkg/play/README.md), [engine](pkg/engine/README.md), [qcserver](pkg/qcserver/README.md) and [render](pkg/render/README.md). `render` draws in software, on every core, into plain memory. It has `caps: []`, so it can't touch a file or a screen. On a Mac, [card](pkg/card/README.md) draws the same with the graphics card. It also takes the sharper textures and the newer models that mods and the re-release have. Both apps play [Hexen II](apps/bqwindow/README.md#hexen-ii) as well, and open [levels of Quake II and Half-Life](apps/bqwindow/README.md#quake-ii-and-half-life) to look around in.

The goal is an engine that players would choose, with all that they expect of [FTEQW](https://github.com/fte-team/fteqw). What's to come, in order:

1. **Playing together.** [bqserver](apps/bqserver/README.md#a-server-to-play-on) is a server that QuakeSpasm and FTEQW can join, and in QuakeWorld's protocol without lag. [qw](pkg/qw/README.md) can join QuakeWorld's servers, and [demo](pkg/demo/README.md) reads recorded games of both. The clients join servers of both kinds, make and play recordings, and open games of their own, and bqwindow's menu has all of that. Up to four can play [at one screen](apps/bqwindow/README.md#at-one-screen). Hexen II can be played with others in the same ways.
2. **The graphics card on Linux** too. Today only a Mac's draws.
3. **Live QuakeC**, as above. A saved game already holds most of the state that it needs.

## The tools

An editor and this repository are enough to make a level, compile it and walk around in it:

- **[bqcc](apps/bqcc/README.md)** compiles the QuakeC that mods are written in now, along with all [six codebases of the re-release](https://github.com/id-Software/quake-rerelease-qc) and both halves of [Copper](http://www.lunaran.com/copper/), the one in the server and the one in the player's client. It takes what `fteqcc` added to the language too, such as pointers, whole numbers and classes, and all of Hexen II's code.
- **[bqbsp](apps/bqbsp/README.md)** makes a level of the `.map` from an editor, and again each time you save it, for Quake, Hexen II, Half-Life and Quake II. It takes what mappers use now, such as Valve 220 texture axes, models that turn around an `origin` brush and brushes from other maps, and writes BSP2 for big levels.
- **[bqvis](apps/bqvis/README.md)** works out what can be seen from where, for the same games.
- **[bqlight](apps/bqlight/README.md)** lights the level, in colour: lamps, suns, sky and lava, what walls throw back, dirt in corners, and smooth light over curved walls. It lights levels of the same games.
- **[bqlevel](apps/bqlevel/README.md)** says what's in a finished level, looks for mistakes in it, and changes its entities, textures or format without the map.
- **[bqpack](apps/bqpack/README.md)** packs a mod into a PAK or a PK3, and turns pictures, or the textures of other levels and games, into a WAD for the editor.

[A small mod](examples/hop/README.md) goes through most of them, from a picture to an archive.

The three that make a level work on every core, and what they write is the same on any number of them. They start from [blood-qbsp](https://github.com/gsimone/blood-qbsp) by Gianmarco, which does much of this in Blood already. It is unlicensed, and used with permission. [id's own tools](https://github.com/id-Software/Quake-Tools/tree/master/qutils) and [ericw-tools](https://github.com/ericwa/ericw-tools) are what we check them against. `bqcc --std=qcc` writes the same bytes as `qcc` for Quake's own code, and `bqlight --std=light` gives over 98% of the samples in each of its levels the same light as id's `light` did. Elsewhere they [do some things differently](DIFFERENCES.md) on purpose.

What the light still lacks is in [its README](pkg/light/README.md#what-isnt-there-yet).

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.
