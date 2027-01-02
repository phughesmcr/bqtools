# bqtools documentation

How to play, make mods and levels, and change the code. New here? The [front page](../README.md) shows what bqtools can do.

| You want to | Start with |
|---|---|
| Play | [Start playing](playing/start.md) |
| Make a mod | [Make your first mod](modding/first-mod.md) |
| Make a level | [Make your first level](mapping/first-level.md) |
| Read or change the code | [A tour of the code](developing/tour.md) |

## Start here

- [Get the programs](install.md)
- [Build from source](building.md)
- [If something goes wrong](problems.md)

## Playing

- [Start playing](playing/start.md): the first game, and where the files go
- [Keys, mouse and menu](playing/controls.md)
- [Gamepads](playing/gamepads.md)
- [Saved games and recordings](playing/saves.md)
- [What differs from Quake](playing/like-quake.md), and how to have it as it was
- [The picture and the status bar](playing/picture.md)
- [Sound and music](playing/sound.md)
- [Play with others](playing/with-others.md): join, talk, watch
- [Host a game or play split screen](playing/hosting.md)
- [Run a server](playing/server.md)
- [Hexen II, Quake II and Half-Life](playing/other-games.md)
- [Play in a web page](playing/browser.md)
- [If you know another engine](playing/from-other-engines.md): FTEQW, Ironwail, QuakeSpasm

## Modding

- [Make your first mod](modding/first-mod.md): pictures, a map, code and an archive
- [Draw a status line of your own](modding/first-csprogs.md): a first `csprogs.dat`, and a test for it
- [Change a game while it runs](modding/live.md): save a map or its code, and play on
- [Change an explosion while you play](modding/effects.md): effects from a text file
- [Say in words what a mod sounds like](modding/captions.md), for players who can't hear it
- [Test a mod without a screen](modding/testing.md), and [on GitHub](modding/testing-on-github.md) with each push
- [A mod in Blood](modding/in-blood.md)
- [Move from fteqcc](modding/from-fteqcc.md)

## Mapping

- [Make your first level](mapping/first-level.md)
- [Set up TrenchBroom](mapping/trenchbroom.md)
- [What a brush becomes](mapping/brushes.md): textures, classes and keys
- [Textures for a map](mapping/textures.md)
- [Lamps, spotlights and suns](mapping/lamps.md)
- [Walls, water and models in the light](mapping/surfaces.md)
- [Light in Quake II and Half-Life](mapping/light-in-other-games.md)
- [Work on a large map](mapping/large-maps.md)
- [Inspect a level and find errors](mapping/looking.md)
- [If you know ericw-tools](mapping/from-ericw-tools.md)

## Developing

- [A tour of the code](developing/tour.md)
- [How a frame goes through the packages](developing/frame.md), and a server's tick
- [Packages](developing/packages.md), and the examples
- [What Blood does here](developing/blood.md): by feature of the language, with notes on 0.0.30
- [How the renderer uses SIMD](developing/simd.md): the code that colours a wall, and the instructions it compiles to
- [How the light compares](developing/light-compared.md) with other tools
- [CONTRIBUTING.md](../CONTRIBUTING.md): what has to pass before you send a change

## Reference

**The game**

- [The console](reference/console.md)
- [The command line](reference/command-line.md)

**[The programs](reference/programs.md)**

- For code: [bqcc](reference/bqcc.md), also [in an editor](reference/editors.md), [bqcvm](reference/bqcvm.md) and [bqserver](reference/bqserver.md)
- Between QuakeC and Blood: [what a game in Blood can use](reference/blood-to-quakec.md), [how to translate QuakeC](reference/translating.md) and [how each thing goes](reference/quakec-to-blood.md)
- For agents, scripts and tests: [bqagent](reference/bqagent.md)
- For levels and files: [bqbsp](reference/bqbsp.md), [bqvis](reference/bqvis.md), [bqlight](reference/bqlight.md), [bqlevel](reference/bqlevel.md) and [bqpack](reference/bqpack.md)
- [How fast they are](reference/speed.md)

**QuakeC**

- [The QuakeC that bqcc takes](reference/quakec.md)
- [Classes and properties](reference/quakec-classes.md)
- [Macros and files](reference/quakec-macros.md)
- [QuakeC for FTEQW](reference/quakec-fteqw.md)
- [HexenC](reference/quakec-hexen-ii.md)
- [Where id's compiler differs](reference/quakec-and-qcc.md)
- [How QuakeC maps to Blood](reference/quakec-to-blood.md)

**Other engines**

- [FTEQW, QSS, Ironwail, DarkPlaces and bqtools compared](reference/engines.md)
- Their [settings](reference/engines-settings.md), [commands](reference/engines-commands.md) and [QuakeC](reference/engines-quakec.md)
- [Which of them have what a mod calls](reference/bqcvm.md#which-engines-have-it)

## More

- [What's different on purpose](differences.md) from other tools and engines
- [Roadmap](roadmap.md): what comes next
- [Changelog](../CHANGELOG.md): what each version brings
