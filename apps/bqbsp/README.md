# bqbsp

Turns the `.map` from an editor into a level for Quake, Hexen II, Half-Life or Quake II, and names the mistakes in it, such as a hole. It takes the place of `qbsp`.

```bash
blood build bqbsp.main
./bqbsp room.map    # makes room.bsp
```

- [A level, from .map to playing](../../docs/mapping/first-level.md): with [bqvis](../bqvis/README.md) and [bqlight](../bqlight/README.md), which come after it
- [All options](../../docs/reference/bqbsp.md)
- [What a brush becomes](../../docs/mapping/brushes.md)
- [Set up TrenchBroom](../../docs/mapping/trenchbroom.md)
- [If you know ericw-tools](../../docs/mapping/from-ericw-tools.md)

[mapfile](../../pkg/mapfile/README.md) reads the map, and [mapc](../../pkg/mapc/README.md) makes the level. Its README says how, and what's different from other compilers.
