# bqlight

`bqlight` lights a level: it works out how bright every place on its walls is, from the lamps in it, and writes that into the level. It takes the place of the `light` tools of id and of ericw-tools. The work itself is done by a library, [light](../../pkg/light/README.md), which also says which keys of a lamp count and what isn't there yet.

From the root of the repository:

```bash
blood build bqlight.main
./bqlight e1m1.bsp --extra
```

| Command | What it does |
|---|---|
| `bqlight LEVEL` | Lights a level in place |
| `bqlight LEVEL -o OUT` | Writes it somewhere else. `LEVEL` can be `PAK:MEMBER` |
| `bqlight compare A B` | Says how much the light of two levels differs that were made from the same map |

| Option | |
|---|---|
| `--extra` | Measures the light at four places for each sample, which softens the edges of shadows |
| `--extra4` | Measures it at sixteen, which softens them more |
| `--units-per-sample N` | Adds light with a sample every N units, for [some engines](../../pkg/light/README.md#more-for-some-engines) |
| `--light-grid` | Adds the light of the air, so that some engines can light monsters by where they are |
| `--hdr` | Adds light that can be brighter than white, for some engines. There's no `.lit` file then, so others show the level without colours |
| `--lux` | Writes a `.lux` file too, which says where the light comes from. [Some engines](../../pkg/light/README.md#more-for-some-engines) need that for textures with bumps |
| `--bspx` | Puts the colours, and with `--lux` where the light comes from, into the level itself instead of files beside it |
| `--only-colours` | Leaves the level as it is, and only writes a `.lit` file for it, so that those without the file can still join a game with the same level. The light goes where the level's own is, so a face gets none in a style that it didn't have |
| `--palette FILE` | The game's 256 colours, for levels whose walls colour the light that they throw back (`_bouncecolorscale`) or shine in their own colour (`_surface_radiosity`), whose lamps throw a picture (`_project_texture`), or whose glass has colours. `FILE` can be `pak0.pak:gfx/palette.lmp`. Without this, it's the one in the game's folder |
| `--world KEY=VALUE` | A key for the world while it's lit, such as [`_bounce=1`](../../pkg/light/README.md#bounces) or [`_dirt=1`](../../pkg/light/README.md#dirt), whatever the map says. It can be there more than once, and the level's own keys stay as they are |
| `--game-folder DIR` | Where the game's files are, for a level that isn't in its `maps` folder. It can be there more than once |
| `--std=light` | Does it as id's `light` did, with [its flaws](../../pkg/light/README.md#differences). Without it, it's `--std=bqlight` |

The options of ericw's `light` work too, [as far as there's need for them](../bqbsp/README.md#old-profiles-and-scripts): `-extra4` is `--extra4`. Those that are keys of the world as well go there: `-bounce 3` is `--world _bounce=3`. After `qbsp -onlyents`, scripts call `light -onlyents` too. Nothing is left to do then, and it only says so.

If a lamp has a colour, the colours go into a `.lit` file beside the level, which most engines read. If there's a `.lit` file from before and no colour any more, it's written again without any. A `.lux` file from before is made again too, since it would be wrong for the new light.

id's levels have no coloured lamps, but walls can colour the light that they throw back. This gives one such light, and its file stays as it is:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --extra --only-colours --world _bounce=1 --world _bouncecolorscale=1 -o id1/maps/e1m1.bsp
```

For other lamps in a level that has to stay, put them into a copy with [`bqbsp --only-entities`](../bqbsp/README.md), and light that with `--only-colours -o LEVEL`.

If there's a `NAME.texinfo.json` beside `NAME.bsp`, `bqlight` reads it. [bqbsp](../bqbsp/README.md) and `qbsp` of ericw-tools put it there, and it says what single brushes ask for, such as a [least light](../../pkg/light/README.md#models) or [smooth edges](../../pkg/light/README.md#curved-walls). A damaged one, or one for another level, is ignored with a warning.

It reads and writes levels for Quake, Hexen II, Half-Life and Quake II, and lights each [as its own game does](../../pkg/light/README.md#other-games). For some of that it needs files of the game. It looks for them in the folder that `maps` is in, and beside that in `id1`, `data1`, `valve` or `baseq2`:

| Game | Files |
|---|---|
| Quake, Hexen II | `gfx/palette.lmp`, for walls that colour the light or shine, and what else `--palette` is for |
| Quake II | `textures/NAME.wal` for each texture, and `pics/colormap.pcx` for their colours |
| Half-Life | The WADs that the world names, `lights.rad` for the textures that shine, and `NAME.rad` beside `NAME.bsp` for those of one level |

They can be in a PAK. Without them, walls are grey. The light of the last two has colours in the level itself, so there's no `.lit`, and `--std=light` isn't for them.

What a level asks for and doesn't get, it says once for each key:

```text
bqlight: ignored `_surflight_atten`, which 1 entity has
```

`compare` goes through the samples of all faces, without their colours. Finer ones only count if both levels have them in the same places:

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

A level with a `targetname` on a lamp gets a `style` for each of the names, so that the game can switch them.
