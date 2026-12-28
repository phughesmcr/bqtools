[All pages](README.md) / More

# Roadmap

bqtools should become everything you need to make a Quake mod, or a whole game, and an engine to play it in. It's built from small Blood packages that can each be read alone.

It aims to be compatible with the 2021 re-release of Quake. Every game in that compiles and runs here, and the mods made for it should too.

Nothing here has a date.

## Live QuakeC

A game that's running [goes on with the code that you save](modding/live.md). Two things are still missing:

- Players on other machines should get a new `csprogs.dat` too.
- A monster that's there already could take what its spawn function now sets, such as its health.

## An editor in the game

You should be able to change a level while you stand in it: move a lamp and see its shadows follow, or pull a wall back and play on, with the same monsters and doors. It will read and write the `.map` files that TrenchBroom does. Trials of the hardest parts worked, but there's nothing to use yet. It comes first for Quake and on a Mac.

## Games in Blood

[bqcc](reference/blood-to-quakec.md) turns a game in Blood, such as [horde](../examples/horde/README.md), into QuakeC. It takes [part of Blood](reference/blood-to-quakec.md#what-a-game-can-use) so far, and will take more as games need it.

## In a browser

[bqweb](playing/browser.md) plays the whole game in one web page. It lacks two things: other players, for which a server would have to know WebSockets or WebRTC, and more than one core, for which Blood would need threads there.

## The engine

[bqwindow](playing/start.md) and [bqterm](playing/terminal.md) play Quake and Hexen II, alone or with others. The goal is an engine that players would choose, with all that they expect of [FTEQW](https://github.com/fte-team/fteqw). Next comes the graphics card on Linux by default. Today you have to ask for it there, with `vid_renderer gl`, and nobody has tried it on a Linux desktop with a card.

## The tools

[bqlight](reference/bqlight.md) doesn't know [a few keys of ericw-tools](mapping/from-ericw-tools.md#keys-that-do-nothing) yet.

[id's own tools](https://github.com/id-Software/Quake-Tools/tree/master/qutils) and [ericw-tools](https://github.com/ericwa/ericw-tools) are what we check them against. Some things [differ](differences.md) on purpose.

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.
