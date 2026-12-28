[All pages](../README.md) / Mapping

# Light in Quake II and Half-Life

Which keys are for one game only, and how the light differs from Quake's. The keys of [lamps](lamps.md) and [surfaces](surfaces.md) count in every game.

A level is lit as its own game's tool does it. Hexen II is as Quake. In Quake II and Half-Life the default `_anglescale` is 1, and walls throw light back up to 8 times unless the world has a `_bounce`. These keys count in one game only:

## Quake II

| | |
|---|---|
| A texture with the bit for light | Its faces shine, as brightly as its number in the level says, in the colour of its picture |
| `_cone` | How many degrees a spotlight has from its middle to its edge. Without it, that's half of its `angle`, or 10 |
| `light_spot` | Shines along its `angle` if it has no target. -1 is up, and -2 is down |
| `_minlight`, `_maxlight` | Count in 128ths, so 1 is half as bright as can be |
| Glass | Lets 67% or 34% of the light through, by its bits. It's lit from behind too |

## Half-Life

| | |
|---|---|
| `_light` | Red, green, blue, and how bright that is. It fades with the square of the distance, and twice the number is 8 times the light |
| `_fade`, `_falloff` | Makes it fade sooner, or with the distance if it's 1 |
| `_cone`, `_cone2` | Where a spotlight starts to fade and where it ends, in degrees from its middle |
| `angles`, `pitch`, `angle` | Where a `light_spot` or a `light_environment` points |
| `light_environment` | The sun, and the glow of the sky: `_light`, `_diffuse_light` and `_spread`. Only the first one counts |
| `info_texlights` | Textures that shine, with a key for each, as in a `lights.rad` |

A level of Half-Life whose lamps have a `light` or a `delay` is for ericw-tools, and is lit in Quake's way, without `light_environment` and without textures that shine.

Quake II's levels have only the names of their textures, and Half-Life's can leave the pictures in a WAD. So `bqlight` [looks for the files](../reference/bqlight.md#files-of-the-game). Without pictures all is grey, and fences have no holes. In both games the level itself has the light's colours, so there's no `.lit` file.

[The differences](../../pkg/light/README.md#differences) from `qrad3` and `qrad` are beside the code.
