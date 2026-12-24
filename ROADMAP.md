# Roadmap

bqtools should become a complete set of tools for making Quake mods and games, and an engine to play them in. All of it is to be built from small Blood packages that are worth reading by themselves.

It's for people who make mods, and for those who want to write one, or a whole game, in Blood.

There are two tracks, and neither has to wait for the other. Each is in order, but nothing here has a date.

## The engine

Today [bqclient](apps/bqclient/README.md) shows a level as a map in a terminal, on top of [engine](pkg/engine/README.md) and [qcserver](pkg/qcserver/README.md).

1. **A console, and saved games.** *Next.* A `console` package has commands, settings, key bindings, history and completion, and draws nothing itself. Most of what comes later is switched on or off there. A saved game is a level's entities written as text, which the next step needs too.
2. **Live QuakeC.** Save a file, and the game that's running goes on with the new code: see [below](#live-quakec).
3. **Walls.** A `render` package draws the level in software, with its textures, light and models. It draws into plain memory, so tests can compare pictures. It starts in the terminal.
4. **A window, and sound**, both in the client. Blood's `ui` package can open the window.
5. **Playing together.** Co-op and deathmatch over a network, and recorded games. This comes last, as it asks the most of everything before it.

## The tools

Today [bqcc](apps/bqcc/README.md) compiles the QuakeC of 1996, and maps need other people's tools.

1. **Today's QuakeC.** *Next.* What mods use now: a preprocessor, `+=`, `switch`, locals without `local`, and builtins known by name. The goal is to compile the game code of the 2021 re-release.
2. **`bsp`**, a package that reads and writes all of a level's file. The server reads its own part of one now. The renderer needs this as well.
3. **`bqbsp`** turns a `.map` from an editor into a level.
4. **`bqvis`** works out what can be seen from where.
5. **`bqlight`** lights a level, with a `.lit` file for coloured light.

Then a mod can go from its source to a level that you walk around in without leaving this repository. The three map tools follow [id's own](https://github.com/id-Software/Quake-Tools/tree/master/qutils), as `bqcc` follows `qcc`.

## Experiments

These two are at the centre of the project, but nobody knows yet how far they go.

### Live QuakeC

At 60 frames a second, a frame lasts 16.7 ms. `bqcc` compiles all of Quake's own QuakeC, 16,100 lines, in [6.1 ms](README.md#speed) of processor time on an M4 Pro. So a change could be in the game by the next frame or two.

Compiling is the easy half. The game that's running then has to move into the new program, where a field may be gone, or the function that a monster was about to call. FTEQW has two commands for this, `compile` and `applycompile`. The second writes out every entity as text and reads them into the new program, and that's where we'll start.

### Games in Blood

[b2qc](apps/b2qc/README.md) turns a game in Blood into QuakeC, and [horde](examples/horde/README.md) is a complete mod made that way. A whole game goes the same way: it always becomes QuakeC, which other Quake engines can run too. `b2qc` takes only part of Blood so far, and more of the language comes as games need it. Live code should work for these games too.

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.
- **Drawing on a graphics card**, for now.
