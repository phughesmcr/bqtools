[All pages](../README.md) / Mapping

# If you know ericw-tools

Which program takes the place of which, what becomes of the options in your scripts, and what comes out differently.

| ericw-tools | Here |
|---|---|
| `qbsp` | [`bqbsp`](../reference/bqbsp.md) |
| `vis` | [`bqvis`](../reference/bqvis.md) |
| `light` | [`bqlight`](../reference/bqlight.md) |
| `bspinfo`, `bsputil` | [`bqlevel`](../reference/bqlevel.md) |
| `maputil` | [`bqbsp --convert`](../reference/bqbsp.md#a-map-in-another-format) |

They take less time. On all 12 cores of an M4 Pro, [55 maps of LibreQuake](../../pkg/mapc/README.md#the-level) went through `bqbsp` in 4.4 seconds and through `qbsp` in 64. `bqvis` had [the largest level that we tried](../../pkg/vis/README.md#how-long-it-takes), `mge5m1`, in 50 seconds, and `vis` in an hour. `bqlight` took [between a sixth and a half](../developing/light-compared.md#time) of the time of `light`.

Your maps need no change: the classes, the textures with a meaning and the keys are the same, but for [a few](#keys-that-do-nothing).

## Options

The options of ericw's `qbsp`, `vis` and `light` work here too: `-leaktest` is `--leaktest`, and `-omitdetail` is `--omit detail`. A name can do without its ending: `room` is `room.map` or `room.bsp`, unless there's a file called `room`.

What can be on or off takes `1`, `0` or `-1` as it did there: `-litwater 1` is `--lit-liquids`, and `-transwater 0` is `--opaque-liquids`. Most of what `light` can be told is a key of the map's world, so `-bounce 3` is `--world _bounce=3` here.

These options change nothing any more, and can stay:

- `-threads`, `-nopercent`, `-log` and all else that's about how a tool talks and how it uses the computer.
- `-bsp2`, as a level gets the larger format if it needs it, and only then. `-qbism` is `-q2bsp` here: all that it still says is that the level is for Quake II.
- `-oldaxis`, `-forcegoodtree`, `-level`, `-gate` and others that chose between fast and good.
- `-nochop`, `-nomerge`, `-filltype`, `-leakdist` and others for the authors of those tools.
- `-soft`, which blurs each face by itself and leaves seams. `--extra4`, `_deviance` and `_sunlight_penumbra` make soft shadows without any.
- `-lightgrid_dist`, as the light of the air is always measured every 32 units.

Anything else is refused, with exit status 2, and the reason if there's one worth knowing:

```text
$ ./bqbsp -noclip room.map
error: `-noclip` isn't an option here: things collide with those trees
$ ./bqlight -lmshift 2 room.bsp
error: `-lmshift` isn't an option here: `--units-per-sample` makes light finer
```

Left out on purpose:

- `-bmodelcontents`: water in a `func_door` is water only for FTEQW. Here it's solid for every engine, and in Quake II it's water anyway.
- `-notriggermodels` and `-includeskip` are for a single engine or game each.
- `-filepriority archive`: what lies in a folder counts more than what's in its PAKs.
- `-objexport` and other files that show how those tools work inside.
- `.wal_json` files. Quake II's textures come with their `.wal`, and a side can say everything itself.
- `-novanilla` drops the usual light, and most engines would show the level dark.
- `-wrnormals`: the light has the round edges in it already.
- `-facestyles`: a face has 4 styles at most.
- The Lua scripts of `maputil`. A `.map` is text, so any language can go through it.

## Keys that do nothing

These keys of `light` do nothing here, and `bqlight` names them. We searched the entities of 468 levels and found none that needs one:

- **`_surflightskydist` and `_surflightsubdivision`**, about faces that shine
- **`_world_units_per_luxel` for a single `func_detail`**, as compilers don't keep that key. Doors and other models can have it
- **`_lightmap_scale`**: `_world_units_per_luxel` does the same for more engines
- **`_minlight_mottle`**, which puts grain into the least light, **and `_bleed`**

## bsputil and bspinfo

| `bsputil` | Here |
|---|---|
| `--extract-entities room.bsp` | `extract room.bsp entities` |
| `--replace-entities room.ent room.bsp` | `insert room.bsp entities room.ent` |
| `--extract-textures room.bsp` | `extract room.bsp textures` |
| `--replace-textures new.wad room.bsp` | `insert room.bsp textures new.wad` |
| `--extract-bspx-lump RGBLIGHTING light.bin room.bsp` | `extract room.bsp RGBLIGHTING -o light.bin` |
| `--convert bsp2rmq room.bsp` | `convert room.bsp 2psb` |
| `--decompile room.bsp` | `decompile room.bsp` |
| `--check`, `--modelinfo` | `check`, `info` |
| `--findfaces`, `--findleaf`, `--settexinfo` | Nothing: they are for authors of compilers |
| `--svg`, and the `.obj` of `bspinfo` | Nothing, but [bqplay](../playing/start.md) shows a level, and [bqagent](../reference/bqagent.md#the-map) draws a map of it from above |

## What comes out differently

- [Levels](../../pkg/mapc/README.md#differences): nothing is drawn inside of solid, and closed rooms stay open in the trees to collide with.
- [Light](../../pkg/light/README.md#differences): light that walls throw back comes from what each place sees, and dark corners have no grain. [A comparison](../developing/light-compared.md) has the figures.
- **Water, slime and lava have no light**, unless `--lit-liquids` or [a `_litwater`](brushes.md) asks for it, because older engines show them as bright as ever. ericw-tools 2.0 lights them by default.
- **Levels for Quake II are darker**, as from the game's own tool: `base1` has a mean of 53 out of 255, and 67 from ericw-tools. `-anglescale 0.5`, or an `_anglescale` of 0.5 in the world, makes lamps as bright as there. Faces that shine stay darker.
- [What can be seen](../../pkg/vis/README.md#differences): fewer places see each other by mistake, and a level without a `.prt` file works too. `bqvis check` looks for [places that a level hides by mistake](../reference/bqvis.md#check-a-level), also in levels from other tools.
