[All pages](../README.md) / Reference

# bqbsp: make a level of a map

What `bqbsp` takes, says and writes. [The first level](../mapping/first-level.md) shows it at work, and [What a brush becomes](../mapping/brushes.md) says what's done to each brush.

```bash
./bqbsp room.map
```

It writes `room.bsp` beside the map. That can be played already, but until `bqvis` and `bqlight` have run it's bright everywhere, and an engine draws all of it all the time.

[mapfile](../../pkg/mapfile/README.md) says which formats it reads. Only a map that can't be read is refused, with exit status 1. Anything else is a warning, with its line:

```text
$ ./bqbsp room.map
room.map:131: no WAD has the texture `door02`
room.map:190: this brush has no inside, so it's left out
room.map:204: ignored `_minligth`: did you mean `_minlight`?
room.map: 14 entities, 52 brushes, 316 sides, 9 textures
  func_detail: 2 entities, 8 brushes
  func_door: 1 entity, 2 brushes
  worldspawn: 1 entity, 42 brushes
  level: 268 faces, 214 nodes, 380 clip nodes, 193512 bytes
$ ./bqbsp broken.map
broken.map:212: expected a number, found `x`
```

A key that starts with `_` gets such a warning if it's a letter or two from one that the tools know. Mods have keys of their own, so nothing is said of any other.

## Options

| Option | |
|---|---|
| `-o`, `--output FILE` | Where to write the level, instead of beside the map. `bqbsp MAP LEVEL` does the same, where `LEVEL` needs no `.bsp` |
| `--game GAME` | `quake`, `hexen2`, `half-life` or `quake2` |
| `--game-folder DIR` | A folder to look for textures in. It can be repeated |
| `--wad FILE` | A WAD to look in first. It can be repeated |
| `--add FILE` | Puts [another map](../mapping/large-maps.md#add-or-leave-out-parts-of-a-map) into this one. It can be repeated |
| `--omit KIND` | Leaves out [detail](../mapping/large-maps.md#add-or-leave-out-parts-of-a-map): `detail` for all of it, or `detail-wall`, `detail-fence` or `detail-illusionary`. It can be repeated |
| `--subdivide TEXELS` | Cuts surfaces that are wider than so many texels, at least 32. The default is 256, which suits every engine, and with 0 nothing is cut |
| `--lit-liquids` | Lets water, slime and lava have light. Older engines show them as bright as ever, and there are more surfaces. A map can ask for it with `_litwater` in the world or in a `func_group` |
| `--no-fill` | Keeps what's outside of the level, as if it had a hole |
| `--original-format` | Fails if the level is too large for the game's own format |
| `--no-pictures` | Writes only the names and sizes of textures, for engines that find the pictures in WADs |
| `--brush-list` | Puts the brushes into the level too, for engines such as FTEQW, where boxes of any size can collide with them |
| `--only-entities` | Puts the map's entities into the level that's there already, which keeps its light |
| `--leaktest` | Fails if the level has a hole |
| `--opaque-liquids` | Hides what's on the other side of a liquid's surface |
| `--watch` | Makes the level again whenever the map has changed |
| `--convert FORMAT` | Makes no level, but writes the map in [another format](#a-map-in-another-format): `standard`, `valve` or `primitives` |

Those of ericw's `qbsp` [work too](../mapping/from-ericw-tools.md#options).

## Which game

TrenchBroom writes the game into the first line of a map, as in `// Game: Half-Life`. `--game` says it for a map without such a line, or names another one. Without either, the level is for Quake, or for Quake II if the second line is `// Format: Quake2`, and for Hexen II if it's `// Format: Hexen2`. If the map names an unknown game, a warning says which game the level is for.

A level can be too large for the game's own format, which has 16 bits for most numbers. For Quake and Hexen II it's then written as BSP2, and for Quake II as QBISM, with a warning. FTEQW, QuakeSpasm, Ironwail and the re-release read BSP2, but the first engines don't. With `--original-format` such a level isn't written, and the exit status is 1. Half-Life has no larger format, so there it's always like that.

## A player in a wall

If a player who starts at an `info_player_start`, or another place to begin, would be stuck in a wall, there's a warning with its line. Quake moves a player who's only a little in the floor up by itself, so that doesn't count. For Quake II it's only a warning if the player's middle is in the wall. Monsters and things to pick up aren't looked at.

## Files beside the level

A closed level gets a `.prt` file: the openings between its rooms, for [bqvis](bqvis.md). `--opaque-liquids` leaves out those between water and air.

If the level has a hole, there's a warning and a `.pts` file with the way through it, from the nearest thing in the level to the outside:

```text
$ ./bqbsp room.map
room.map:212: the level has a hole: there's a way from this `light` to the outside
```

Editors draw that file as a line, and Quake shows it with `pointfile`. A level with a hole can still be played, so the exit status is 0, or 1 with `--leaktest`. Of the two files only the one that fits stays. [Look at a level](../mapping/looking.md#a-hole) says how to find the hole.

Some brushes ask something of the light, with keys such as `_phong`, `_minlight` or `_shadow`, or `_noambient` for silent water and sky. That goes into a `.texinfo.json` file for [bqlight](bqlight.md) and [bqvis](bqvis.md), in ericw-tools' form. Keys of ericw-tools that do nothing here, such as `_minlight_mottle` or `_lmscale`, are named once each. Others aren't, as they may be the mod's own.

Neither the map nor the level can have a name that ends in `.prt`, `.pts` or `.texinfo.json`. If a WAD or another map that the level needs is in the place of one of those files, nothing is written, and the exit status is 1.

## A map in another format

Editors have three ways to say how a texture lies on a side, and not each of them reads all three. `--convert` writes the map with another one:

```text
$ ./bqbsp --convert standard room.map
room.map:84: the texture of this side is slanted, which an angle can't say, so it lies as near as it can
room.map: written as room-standard.map
```

| Format | |
|---|---|
| `standard` | Quake's own, with an angle, which every editor for these games reads |
| `valve` | Valve's, version 220, with the directions of the texture. TrenchBroom likes it best |
| `primitives` | The brush primitives of Quake III's editors, such as NetRadiant |

The planes stay as they are, and no texture moves by more than a fiftieth of a texel. Only `standard` can't say everything: its rows and columns always have a right angle between them. A side for which that isn't enough gets the nearest that there is, and `bqbsp` says how many there are.

Brush primitives count in whole pictures. So `bqbsp` has to find the textures for them, as it does for a level, and counts one that's missing as 64 by 64 texels.

Everything else in the map stays, layers too, but not the comments. `--game quake2` turns a map for Quake into one for Quake II. The other way round, a side loses the three numbers that only Quake II knows.

## Quake II's names

A texture's name has room for 31 letters in Quake II's levels. A longer one is cut, with a warning.
