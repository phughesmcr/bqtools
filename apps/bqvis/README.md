# bqvis

Works out which parts of a level can be seen from which, on every core, and writes that into the level. Without it, a game draws and sends everything, which is slow in a large level. It works for Quake, Hexen II, Half-Life and Quake II, and takes the place of `vis`.

```bash
blood build bqvis.main
./bqvis room.bsp          # after bqbsp
./bqvis check e1m1.bsp    # looks for mistakes in what a level says already, whichever tool made it
```

[All options](../../docs/reference/bqvis.md) have a page. [vis](../../pkg/vis/README.md) does the work, and its README says how, and what's different from other tools.
