# mapbuild

Finds the WADs, pictures and other maps that go into a level, and takes it from its map to one with light in one go. [bqbsp and bqlight](../../docs/mapping/first-level.md#2-the-three-tools) use the first half, and [live levels](../../docs/modding/live.md#a-level) all of it.

```text
let material = mapbuild.Material { places: mapbuild.Places { map: path, folders: [id1] } }
let numbers = mapbuild.Numbers.new()
let build = material.build(mut numbers)?        // or `Unplayable`: the mistakes with their lines, and the way out of a hole
let first = build.sketch()?                     // a `bsp.Level` with direct light, soon
let finished = build.finish() { is_wanted() }?  // the same with all of its light, or nothing if nobody wants it any more
material.level_file(first)?                     // the file, in a larger format if the game's own has no room
material.warnings                               // such as a texture that's in no WAD
material.inputs.have_changed()                  // whether the map or something that it needs was saved since
```

[mapc](../mapc/README.md), [vis](../vis/README.md) and [light](../light/README.md) do the work, and none of them touches a file. This package reads the files, and writes none.

- **`build` is strict.** bqbsp makes the best of a map with a hole or with a brush that makes no sense. For a game that goes on, the last level is better than that one.
- **The sketch leaves out what takes long:** the light that walls throw back, the darkness in corners, and the exact answer to what can be seen from where. The rough answer hides nothing that should show.
- **`Numbers` keeps who is `*1`, `*2` and so on** from one version to the next. A compiler counts them, so one more door at the start of a map would give all others another number, and a game that goes on knows its doors by those.
- **`finish` looks between the steps of `vis`** whether anybody still wants it, and once more before the light. The light itself can't be given up.
- **A level with more than 10,000 openings keeps the rough answer**, as the exact one can take minutes on every core, and the game needs those too. Quake's own levels have some 3,000. Such a level takes longer to draw, and [bqvis](../../docs/mapping/first-level.md#2-the-three-tools) gives the file the exact one when it's done.

These are times on a Ryzen 9 9900X, in milliseconds. The two large maps are from Ter Shibboleth, and `e1m1` and `e3m4` are Quake's levels, turned back into maps with [bsp2map](../bsp2map/README.md).

| Map | Size | Walls | `sketch` | `finish` |
|---|--:|--:|--:|--:|
| `e1m1` | 1 MB | 59 | 15 | 89 |
| `e3m4` | 1 MB | 70 | 16 | 56 |
| `shib2` | 7 MB | 591 | 535 | 554 |
| `shib3` | 21 MB | 2070 | 6524 | 6544 |
