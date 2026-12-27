[All pages](../README.md) / Mapping

# A level, from .map to playing

How to turn a map from an editor into a level, play it, and find a hole in it. It takes [the tools](../install.md) and [the repository](https://github.com/phughesmcr/bqtools), whose `examples/horde/arena.map` is the map here. Quake isn't needed.

## 1. The map

An editor such as [TrenchBroom](https://trenchbroom.github.io) saves a text file, the `.map`. It has brushes, which are blocks with flat sides, and entities, such as lamps, monsters and the place where a player starts. From the root of the repository, take a copy to work on:

```bash
cp examples/horde/arena.map .
```

It's a yard with a ledge, a few pillars and sky above. Its textures come from a WAD, `horde.wad`, that has to lie beside it. A program in the repository draws them as PNGs, and `bqpack` puts those together:

```bash
blood run forge.main -- examples/forge/castings examples/forge/recordings art
./bqpack make horde.wad art/wad
```

## 2. The three tools

```bash
./bqbsp arena.map            # the walls, as an engine wants them
./bqvis arena.bsp            # what can be seen from where
./bqlight arena.bsp --extra  # the light
```

`bqbsp` says what's in the map, and names what's odd in it with the line:

```text
arena.map: 25 entities, 37 brushes, 238 sides, 8 textures
  func_detail: 3 entities, 25 brushes
  worldspawn: 1 entity, 12 brushes
  level: 404 faces, 128 nodes, 238 clip nodes, 171344 bytes
```

If a line says that a WAD or a texture is missing, those walls will be chequered. [Textures](textures.md) says how to make your own. For a map with Quake's textures, which belong to id, `bqpack` takes them out of the levels of a game that you have, and `--wad` names the result:

```bash
./bqpack make id.wad ~/.quake/id1/pak1.pak 'maps/*.bsp'
./bqbsp mymap.map --wad id.wad
```

## 3. Play it

```bash
./bqwindow arena.bsp                          # with Quake
./bqwindow arena.bsp --live examples/horde    # without, with the code of horde
```

The game's console, on the key left of 1, has commands that [show what's in a level](looking.md#in-the-game), such as `r_showbboxes 1`.

## 4. Make a hole

Open `arena.map` in the editor, delete one of the four outer walls, and save. Now `bqbsp` says:

```text
arena.map:353: the level has a hole: there's a way from this `info_player_deathmatch` to the outside
```

A level with a hole still plays, but `bqvis` refuses it, so an engine draws all of it all the time. In a large level, a hole is hard to see. Start the level and type `pointfile` in the console: a line of dots leads through it. In TrenchBroom the file `arena.pts` does the same.

Undo the change, and save again.

## 5. Change something

A lamp's `light` is how bright it is, and `_color` its colour. [The other keys](lamps.md) make a spotlight of it, or have it flicker. Run the tools again after a change, and type `restart` in the console: that loads the new level.

TrenchBroom can [run the tools and start the game](trenchbroom.md) by itself.

## 6. Give it to others

Engines look for levels in the folder `maps` of the game or of a mod, and `map arena` in the console starts it from there. `arena.lit` has the colours of the light, so it goes along:

```bash
mkdir -p ~/.quake/arena/maps
cp arena.bsp arena.lit ~/.quake/arena/maps
./bqwindow -game arena +map arena
```

[A mod, from nothing](../modding/first-mod.md) goes on from here: with textures of your own, game code, and an archive for players.

## Go on

- [What a brush becomes](brushes.md): water, sky, fences and doors
- [Lamps, spotlights and suns](lamps.md)
- [mason](../../examples/mason/README.md), a program that builds a large level, to open in the editor and look into
- [If you know ericw-tools](from-ericw-tools.md)
