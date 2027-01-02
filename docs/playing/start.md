[All pages](../README.md) / Playing

# Start playing

How to play Quake and Hexen II with bqtools, from the first start on. First [get the programs](../install.md), or [build them](../building.md).

## The two that play

Two programs play the same games, and these pages are for both:

- **bqplay** plays in a window. The pages describe it where they don't name another.
- **bqweb** plays [in a web page](browser.md), for one player.

An agent, a script or a test plays with [bqagent](../reference/bqagent.md), by lines of text.

## The first game

```bash
./bqplay                                      # the menu
./bqplay e1m1                                 # one level
./bqplay -hipnotic                            # a mission pack
./bqplay -game quoth +skill 2 +map start      # a mod, with console commands
./bqplay mine/new.bsp                         # a level from anywhere
./bqplay mine/new.zip                         # the same, still in its ZIP
```

With the download, [`bqplay` is in another folder](../install.md#start-the-game-with-a-command). [The command line](../reference/command-line.md) takes more than this. Escape opens the menu, and `?` lists [the keys](controls.md#keys).

## Where the files go

Quake's own files aren't included. The programs find them where Steam, GOG or Epic put them, or in `~/.quake`:

```text
~/.quake/id1/pak0.pak       Quake. pak1.pak too, if you have the registered game
~/.quake/id1/music/         its music, as track02.ogg and so on, or as .mp3, .opus, .flac or .wav
~/.quake/hipnotic/          a mission pack
~/.quake/quoth/             a mod
~/.hexen2/data1/            Hexen II
```

If Quake is in another folder, name the one that has `id1` in it, once: `basedir DIR` in the console. [installs](../../pkg/installs/README.md#where-it-looks) lists every place that counts.

Your saved games, recordings, screenshots and settings go to `~/.local/share/bqtools/id1`, or to the folder of the mod that you play. Nothing goes into the game's own folder unless you ask for it. `$XDG_DATA_HOME` takes the place of `~/.local/share`. On Windows it's `%LOCALAPPDATA%`.

## If you have no Quake

**Horde** is a small game of ours: ten waves of machines in an old foundry, with textures and models of its own, and sounds mixed from [recordings that people gave away](../../examples/forge/recordings/CREDITS.md). bqplay offers it on its first page, where Enter starts it. If you do have Quake, it's in the menu under **Mods**, and `-game horde` starts it too. If you built the programs yourself, `sh examples/horde/make.sh` makes it first.

**[LibreQuake](https://github.com/lavenderdotpet/LibreQuake/releases)** is a free game that takes Quake's place, with levels, monsters and music of its own. Unpack its `lite.zip`, and name the folder that has `id1` in it:

```bash
./bqplay -basedir lite
```

A level and code of your own [need no game at all](../modding/live.md#the-code).

## Mods and mission packs

A mod is a folder beside `id1`. Unpack it there, and choose it in the menu under **Mods**, start with `-game NAME`, or type `game NAME` in the console. If its text says that it needs another mod, name both. The last counts most.

## Levels that you download

A level can stay in the ZIP that it came in. Put the file into `id1`, or into the folder of the mod that it's for, and it's in the menu under **Levels**. Or start with it, as above: that plays `start` if the ZIP has such a level, or the one called like the ZIP, or else the first. The game also takes the level's sky, music and sounds from there, but nothing that would replace a file of the game or the mod.

A ZIP with a `progs.dat`, a `.pak` or a `.pk3` in it is a whole mod. Unpack that into a folder of its own.

## Go on

- [Keys, mouse and menu](controls.md), and [gamepads](gamepads.md)
- [The picture](picture.md), and [sound and music](sound.md)
- [Games with others](with-others.md)
- [If something goes wrong](../problems.md)
