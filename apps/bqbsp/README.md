# bqbsp

This turns the `.map` from an editor into a level that Quake can play, and says what's in it and what's wrong with it, such as a hole:

```bash
blood build bqbsp.main
```

```text
$ ./bqbsp room.map
room.map:131: no WAD has the texture `door02`
room.map:190: this brush has no inside, so it's left out
room.map: 14 entities, 52 brushes, 316 sides, 9 textures
  func_detail: 2 entities, 8 brushes
  func_door: 1 entity, 2 brushes
  worldspawn: 1 entity, 42 brushes
  level: 268 faces, 214 nodes, 380 clip nodes, 193512 bytes
$ ./bqbsp broken.map
broken.map:212: expected a number, found `x`
```

That writes `room.bsp` beside the map, or wherever `-o FILE` says. It's still without light, and an engine draws all of it all the time. Two more tools change that, in this order:

```bash
./bqvis room.bsp      # what can be seen from where
./bqlight room.bsp    # the light
```

[mapfile](../../pkg/mapfile/README.md) says which formats it reads. Only a map that can't be read is refused, with exit status 1. Anything else is a warning. [mapc](../../pkg/mapc/README.md) makes the level, and says what each texture and class does to a brush.

It uses every core. LibreQuake's largest level takes about a second.

A level can be too large for Quake's own format, which has 16 bits for most numbers. Then it's written as BSP2, with a warning. FTEQW, QuakeSpasm, Ironwail and the re-release read that, but the first engines don't. With `--only-version-29` such a level isn't written, and the exit status is 1.

## Beside the level

A closed level gets a `.prt` file: the openings between its rooms, for [bqvis](../bqvis/README.md). `--opaque-liquids` leaves out those between water and air.

If the level has a hole, there's a warning and a `.pts` file with the way through it, from the nearest thing in the level to the outside:

```text
$ ./bqbsp room.map
room.map:212: the level has a hole: there's a way from this `light` to the outside
```

Editors draw that file as a line, and Quake shows it with `pointfile`. A level with a hole can still be played, so the exit status is 0, or 1 with `--leaktest`. Of the two files only the one that fits stays, so an old one doesn't lead you astray.

Some brushes ask something of the light, with keys such as `_phong`, `_minlight` or `_shadow`. That goes into a `.texinfo.json` file for [bqlight](../bqlight/README.md), in the same form as ericw-tools has it. If no brush does, there's no such file.

Neither the map nor the level can have a name that ends in `.prt`, `.pts` or `.texinfo.json`, since those files are written and removed beside the level.

## Brushes from other maps

What's in many levels, or many times in one, can have a map of its own. A `misc_external_map` brings in its brushes, and becomes something else that's made of brushes:

```text
"classname" "misc_external_map"
"_external_map" "parts/lamp.map"
"_external_map_classname" "func_detail"
"origin" "256 0 64"
"_external_map_angle" "90"
```

| Key | |
|---|---|
| `_external_map` | The other map, from this map's folder. If it isn't there, a file of that name beside this map will do |
| `_external_map_classname` | What the entity becomes |
| `origin` | Where the other map's `0 0 0` goes |
| `_external_map_angle` | Turns it to the left, in degrees |
| `_external_map_angles` | Three angles instead: how far down, to the left, and over to its right |
| `_external_map_scale` | How much larger it gets: one number, or one for each axis. Below zero it's as in a mirror |

All brushes of the other map come in, whatever they belong to there, and nothing else of it. An `origin` brush among them is the point that a door turns around. The entity keeps its other keys, so `speed` or `_shadow` work as on any other.

If the map isn't there, can't be read, has no brushes or is the level's own, the entity is left out, with a warning:

```text
room.map:56: this `misc_external_map` is left out: parts/lamp.map:12: expected a number, found `x`
```

Only the level's own map can bring in others. A `misc_external_map` in one of those gives a warning, so there's never a circle of them. All of them together can add a million sides. Warnings about a brush name the map that it's from.

## Textures

An editor writes only the names of the textures into a map. The pictures are in WAD files, and the key `wad` of the world names those:

```text
"wad" "../wads/stone.wad;../wads/metal.wad"
```

`bqbsp` looks for each of them from the map's folder. If it isn't there, it looks for a file of that name beside the map, since the path is often from somebody else's computer. `--wad FILE` names one more, and can be repeated. Those come first, so their textures replace others with the same name.

It warns about a WAD that it can't open, and about each texture that no WAD has, with the first line that uses it. Such a texture is chequered in the level, so it still works everywhere.

A texture whose name starts with `+0` moves, and one with `+a` is for a button that has been pressed. The other pictures of that kind come into the level too, though the map doesn't name them.

Some names never need a picture, because they only tell the compiler something: `clip`, `skip`, `hint`, `hintskip`, `origin`, `*waterskip`, `*slimeskip` and `*lavaskip`.
