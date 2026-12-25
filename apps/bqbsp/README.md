# bqbsp

This will turn the `.map` from an editor into a level that Quake can play. So far it reads the map, says what's in it, and finds what's wrong with it:

```bash
blood build bqbsp.main
```

```text
$ ./bqbsp room.map
room.map: 14 entities, 52 brushes, 316 sides, 9 textures
  func_detail: 2 entities, 8 brushes
  func_door: 1 entity, 2 brushes
  worldspawn: 1 entity, 42 brushes
$ ./bqbsp broken.map
broken.map:212: expected a number, found `x`
```

[mapfile](../../pkg/mapfile/README.md) says which formats it reads. Only a map that can't be read is refused, with exit status 1.
