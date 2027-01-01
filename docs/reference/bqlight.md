[All pages](../README.md) / Reference

# bqlight: light a level

What `bqlight` takes, which files it reads and writes, and what it can add for engines of today. The keys of [lamps](../mapping/lamps.md) and of [walls and doors](../mapping/surfaces.md) have pages of their own.

| Command | What it does |
|---|---|
| `bqlight LEVEL` | Lights a level in place |
| `bqlight LEVEL -o OUT` | Writes it somewhere else. `LEVEL` can be `PAK:MEMBER` |
| `bqlight compare A B` | Says how much the light of two levels differs that were made from the same map |

## Options

| | |
|---|---|
| `--extra` | Measures the light at four places for each sample, which softens the edges of shadows |
| `--extra4` | Measures it at sixteen, which softens them more |
| `--units-per-sample N` | Adds light with a sample every N units, for [some engines](#more-for-some-engines) |
| `--light-grid` | Adds the light of the air, so that some engines can light monsters by where they are |
| `--hdr` | Adds light that can be brighter than white, for some engines. There's no `.lit` file then, so others show the level without colours |
| `--lux` | Writes a `.lux` file too, which says where the light comes from. [Some engines](#more-for-some-engines) need that for textures with bumps, and `bqplay` lights monsters by it too |
| `--bspx` | Puts the colours, and with `--lux` where the light comes from, into the level itself instead of files beside it |
| `--only-colours` | Leaves the level as it is, and only writes a `.lit` file for it, so that players without the file can still join a game with it. A face gets no light in a style that it didn't have |
| `--palette FILE` | The game's 256 colours, for levels whose walls colour the light that they throw back (`_bouncecolorscale`) or shine in their own colour (`_surface_radiosity`), whose lamps throw a picture (`_project_texture`), or whose glass has colours. `FILE` can be `pak0.pak:gfx/palette.lmp`. The default is the one in the game's folder. Without a game it's Quake's, which is built in. Hexen II's isn't |
| `--world KEY=VALUE` | A key for the world while it's lit, such as [`_bounce=1`](../mapping/surfaces.md#light-that-walls-throw-back) or [`_dirt=1`](../mapping/surfaces.md#dark-corners), whatever the map says. It can be repeated, and the level's own keys stay as they are |
| `--game-folder DIR` | Where the game's files are, for a level that isn't in its `maps` folder. It can be repeated |
| `--std=light` | Does it as id's `light` did, with [its flaws](../../pkg/light/README.md#differences). The default is `--std=bqlight` |

The options of ericw's `light` [work too](../mapping/from-ericw-tools.md#options): `-extra4` is `--extra4`. Those that are keys of the world as well go there: `-bounce 3` is `--world _bounce=3`. `light -onlyents`, which scripts call after `qbsp -onlyents`, has nothing to do here, and only says so.

## Coloured light for an old level

If a lamp has a colour, the colours go into a `.lit` file beside the level, which most engines read. A `.lit` or `.lux` file from before is made again too, so that it fits the new light.

id's levels have no coloured lamps, but walls can colour the light that they throw back. This gives one such light, and its file stays as it is:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --extra --only-colours --world _bounce=1 --world _bouncecolorscale=1 -o id1/maps/e1m1.bsp
```

For other lamps in a level that has to stay, put them into a copy with [`bqbsp --only-entities`](bqbsp.md), and light that with `--only-colours -o LEVEL`.

## Files of the game

It reads and writes levels for Quake, Hexen II, Half-Life and Quake II, and lights each [as its own game does](../mapping/light-in-other-games.md). For some of that it needs files of the game. It looks for them in the folder that `maps` is in, and beside that in `id1`, `data1`, `valve` or `baseq2`:

| Game | Files |
|---|---|
| Quake, Hexen II | `gfx/palette.lmp`, for walls that colour the light or shine, and what else `--palette` is for |
| Quake II | `textures/NAME.wal` for each texture, and `pics/colormap.pcx` for their colours |
| Half-Life | The WADs that the world names, `lights.rad` for the textures that shine, and `NAME.rad` beside `NAME.bsp` for those of one level |

They can be in a PAK. Without them, walls are grey, but in Quake, whose colours are built in. The light of the last two has colours in the level itself, so there's no `.lit`, and `--std=light` isn't for them.

## Files beside the level

`bqlight` reads the `NAME.texinfo.json` that [bqbsp](bqbsp.md) and ericw-tools' `qbsp` put beside `NAME.bsp`. It says what single brushes ask for, such as a [least light](../mapping/surfaces.md#doors-details-and-the-world) or [smooth edges](../mapping/surfaces.md#curved-walls). A damaged one, or one for another level, is ignored with a warning.

## What it says

It names each key of ericw-tools' `light` that [does nothing here](../mapping/from-ericw-tools.md#keys-that-do-nothing), once. So it does with a key that starts with `_` and is a letter or two from one that these tools know, and says which one. It says nothing of any other key that nobody knows, as that may be the mod's own:

```text
bqlight: ignored `_lightmap_scale`, which 1 entity has
bqlight: ignored `_minligth`, which 2 entities have: did you mean `_minlight`?
```

## Compare two levels

`compare` goes through the samples of all faces, without their colours:

```text
$ ./bqlight id1/pak0.pak:maps/e1m1.bsp --std=light --extra -o e1m1.bsp
$ ./bqlight compare id1/pak0.pak:maps/e1m1.bsp e1m1.bsp
faces with light: 4563, 100.0% with the same styles
samples: 163096
99.9% are equal
99.9% are at most 1 of 255 apart
99.9% are at most 2 of 255 apart
99.9% are at most 4 of 255 apart
100.0% are at most 16 of 255 apart
0.00 apart on average, and the second is 0.00 brighter
```

## More for some engines

A level can have extra lumps at its end that some engines read, and the others skip. The level still has all of its usual light:

| Extra lump | What it's for | Option, or key | Engines |
|---|---|---|---|
| `DECOUPLED_LM` | Samples every few units of the level, however the texture is stretched | `--units-per-sample`, or `_world_units_per_luxel` in the world or a model | FTEQW, QSS, ezQuake |
| `LMSHIFT`, `LMOFFSET` | Samples every 8, 4 or 2 texels | `_lmscale` in a map, for `qbsp` of ericw-tools, which writes `LMSHIFT` | FTEQW, QSS |
| `LIGHTGRID_OCTREE` | The light of the air | `--light-grid` | FTEQW, QSS |
| `LIGHTING_E5BGR9` | Light that can be brighter than white | `--hdr` | FTEQW, QSS, ezQuake, and [render](../../pkg/render/README.md#light) |
| `RGBLIGHTING` | The colours that are in a `.lit` file otherwise, if there are any | `--bspx` | FTEQW, QSS, ezQuake |
| `LIGHTINGDIR` | Which way the light comes from, for textures with bumps | `--bspx --lux` | FTEQW, and [render](../../pkg/render/README.md#reliefs) |

Ironwail, vkQuake and DarkPlaces read none of these.

- **Finer samples** come at most 64 to a side of a face, as ezQuake has no room for more. On a large face they are further apart.
- **The light of the air** is for monsters and weapons, which are as bright as the floor below them otherwise. It's measured every 32 units.
- **Light brighter than white** goes up to 65408 instead of 255. Engines take a `.lit` file before the level's own light, so if there's one beside the level, `bqlight` writes the new light into it, in a form that engines without it leave alone. Other engines show the level without colours.
- **Where light comes from** can also go into a `.lux` file beside the level, which FTEQW reads. DarkPlaces wants that under the name `.dlit`.
