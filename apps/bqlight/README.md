# bqlight

Works out how bright every place on a level's walls is, from the lamps in it, and writes that into the level. It works for Quake, Hexen II, Half-Life and Quake II, and takes the place of `light`.

```bash
blood build bqlight.main
./bqlight room.bsp --extra    # after bqbsp and bqvis
```

- [All options](../../docs/reference/bqlight.md), and which files it reads and writes
- [Lamps, spotlights and suns](../../docs/mapping/lamps.md)
- [Walls, water and models in the light](../../docs/mapping/surfaces.md)

[light](../../pkg/light/README.md) does the work, and its README says how, and what's different from other tools.
