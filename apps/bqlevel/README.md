# bqlevel

Says what's in a finished level of Quake, Hexen II, Half-Life or Quake II, looks for mistakes in it, changes parts of it without the map, and makes a map of it. It takes the place of `bspinfo` and `bsputil` from ericw-tools.

```bash
blood build bqlevel.main
./bqlevel info e1m1.bsp
./bqlevel check room.bsp
./bqlevel decompile e1m1.bsp    # makes e1m1.decompile.map
```

[All commands](../../docs/reference/bqlevel.md) have a page. [bsp](../../pkg/bsp/README.md) reads and writes the levels, and [decompile](../../pkg/decompile/README.md) makes the maps.
