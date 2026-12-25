# bqbsp

This will turn the `.map` from an editor into a level that Quake can play. So far it reads the map, makes the trees that a level needs, says what's in it, and finds what's wrong with it, such as a hole:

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
  trees: 214 nodes, 380 clip nodes
$ ./bqbsp broken.map
broken.map:212: expected a number, found `x`
```

[mapfile](../../pkg/mapfile/README.md) says which formats it reads. Only a map that can't be read is refused, with exit status 1. Anything else is a warning. [mapc](../../pkg/mapc/README.md) makes the trees, and says what each texture and class does to a brush.

## Beside the map

A closed level gets a `.prt` file: the openings between its rooms, for tools that work out what can be seen from where. `--opaque-liquids` leaves out those between water and air.

If the level has a hole, there's a warning and a `.pts` file with the way through it, from the nearest thing in the level to the outside:

```text
$ ./bqbsp room.map
room.map:212: the level has a hole: there's a way from this `light` to the outside
```

Editors draw that file as a line, and Quake shows it with `pointfile`. A level with a hole can still be played, so the exit status is 0, or 1 with `--leaktest`. Of the two files only the one that fits stays, so an old one doesn't lead you astray.

## Textures

An editor writes only the names of the textures into a map. The pictures are in WAD files, and the key `wad` of the world names those:

```text
"wad" "../wads/stone.wad;../wads/metal.wad"
```

`bqbsp` looks for each of them from the map's folder. If it isn't there, it looks for a file of that name beside the map, since the path is often from somebody else's computer. `--wad FILE` names one more, and can be repeated. Those come first, so their textures replace others with the same name.

It warns about a WAD that it can't open, and about each texture that no WAD has, with the first line that uses it. Some names never need a picture, because they only tell the compiler something: `clip`, `skip`, `hint`, `hintskip`, `origin`, `*waterskip`, `*slimeskip` and `*lavaskip`.
