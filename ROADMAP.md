# Roadmap

bqtools should become everything you need to make a Quake mod, or a whole game, and an engine to play it in. It's built from small Blood packages that can each be read alone.

It aims to be compatible with the 2021 re-release of Quake. Every game in that compiles and runs here, and the mods made for it should too.

Nothing here has a date.

## Live QuakeC

Save a file, and the game that's running [goes on with the new code](PLAYING.md#for-those-who-write-mods). bqwindow, bqclient and bqserver do that. What's left:

- Players on other machines should get a new `csprogs.dat` too.
- A monster that's there already could take what its spawn function now sets, such as its health.

## Games in Blood

[b2qc](apps/b2qc/README.md) turns a game in Blood into QuakeC, so other Quake engines can run it too. [horde](examples/horde/README.md) is a complete mod made that way. `b2qc` takes [part of Blood](apps/b2qc/README.md#what-a-game-can-use) so far, and will take more as games need it. [Live code](#live-quakec) works for these games as well.

## In a browser

[bqweb](apps/bqweb/README.md) plays the whole game in one web page. It lacks two things: other players, for which a server would have to know WebSockets or WebRTC, and more than one core, for which Blood would need threads there.

## The engine

[bqwindow](apps/bqwindow/README.md) and [bqclient](apps/bqclient/README.md) play Quake and Hexen II, alone or with others. The goal is an engine that players would choose, with all that they expect of [FTEQW](https://github.com/fte-team/fteqw). Next comes the graphics card on Linux by default. Today you have to ask for it there, with `vid_renderer gl`, and we haven't tried it on a real card.

## The tools

With an editor and this repository you can make a level, compile it, light it, pack it and walk around in it. [The main README](README.md#apps) lists the tools, and [a small mod](examples/hop/README.md) goes through most of them. What the light still lacks is in [its README](pkg/light/README.md#what-isnt-there-yet).

[id's own tools](https://github.com/id-Software/Quake-Tools/tree/master/qutils) and [ericw-tools](https://github.com/ericwa/ericw-tools) are what we check them against. Some things [differ](DIFFERENCES.md) on purpose.

## Not planned

- **Quake's own files**, or anything made from them. You bring your own.
