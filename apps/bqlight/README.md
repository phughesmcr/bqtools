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
| `--palette FILE` | The game's 256 colours, for levels whose walls colour the light that they throw back (`_bouncecolorscale`). `FILE` can be `pak0.pak:gfx/palette.lmp` |
| `--std=light` | Does it as id's `light` did, with [its flaws](../../pkg/light/README.md#differences). Without it, it's `--std=bqlight` |

If a lamp has a colour, the colours go into a `.lit` file beside the level, which most engines read. If there's a `.lit` file from before and no colour any more, it's written again without any.

If there's a `NAME.texinfo.json` beside `NAME.bsp`, `bqlight` reads it. [bqbsp](../bqbsp/README.md) and `qbsp` of ericw-tools put it there, and it says what single brushes ask for, such as a [least light](../../pkg/light/README.md#models) or [smooth edges](../../pkg/light/README.md#curved-walls). A damaged one, or one for another level, is ignored with a warning.

It reads and writes the formats 29, BSP2 and 2PSB. What a level asks for and doesn't get, it says once for each key:

```text
bqlight: ignored `_project_texture`, which 1 entity has
```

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

A level with a `targetname` on a lamp gets a `style` for each of the names, so that the game can switch them.
