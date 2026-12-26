# How the light compares

These are the measurements behind [light](README.md): with id's own levels, with ericw-tools, and with slower ways that are nearly exact. "Apart" is always in steps of a sample's byte, from 0 to 255. The levels aren't in this repository, so to measure again you need your own copies.

## With id's levels

Quake's levels were lit in 1996 with id's `light -extra`. All 38 of them, lit again here with `.Light` and `.Four`, come out nearly as they were:

| Level | Samples | Equal | Faces with the same styles |
|---|---|---|---|
| start | 179946 | 99.9% | 100.0% |
| e1m1 | 163096 | 99.9% | 100.0% |
| e1m3 | 166428 | 99.9% | 100.0% |
| e2m2 | 187080 | 99.9% | 100.0% |
| e4m7 | 238231 | 99.8% | 100.0% |
| dm4 | 41754 | 99.8% | 100.0% |

The furthest off is dm2, with 98.9%. [bqlight](../../apps/bqlight/README.md) compares, as [the README](README.md#is-it-right) shows.

## With Hexen II's and Quake II's levels

The levels of the two demos were lit with the games' own tools. Hexen II's come out nearly as they were with `.Light`, without `-extra`:

| Level | Samples | At most 4 apart |
|---|---|---|
| demo1 | 189739 | 99.9% |
| demo2 | 291393 | 99.8% |
| demo3 | 154830 | 99.9% |
| ravdm1 | 140307 | 99.9% |

For Quake II, there's no second way that does it all as `qrad3` did. This is the normal one, and then with a `_maxlight` of 1.53 in the world, as `qrad3` has nothing brighter than 196:

| Level | Samples | At most 4 apart | At most 16 | Brighter here by | With the limit: at most 4 | At most 16 | Brighter by |
|---|---|---|---|---|---|---|---|
| demo1 | 572613 | 71.5% | 89.9% | 3.9 | 76.2% | 93.6% | 2.1 |
| demo2 | 707454 | 66.7% | 87.1% | 5.1 | 74.9% | 93.6% | 2.0 |
| demo3 | 751992 | 73.6% | 91.9% | 2.7 | 78.0% | 95.0% | 1.3 |

Lamps on doors and lifts are dark in these levels, though the `qrad3` that id published lights them. Here they shine. Without them, each column would be about one percent better.

Without any light that walls throw back, only 33.3% of demo2 would be at most 4 apart, and with one bounce instead of eight 73.1%, both with the limit. In the faces that are furthest off, `qrad3` has a straight dark edge across the light of the sky, where one part of a wall sees it and the next one doesn't. ericw-tools' own light has 20.1% at most 4 apart from `qrad3`'s in demo2.

## With Half-Life's levels

Valve lit the ten levels of Half-Life's demo, Uplink, with its own `qrad`. The list of textures that shine, `lights.rad`, isn't in there. So we worked out how brightly each of them does from the levels: its colour is on its own faces, and its brightness is the one that fits the rest best, with one number for a texture in a level. Much of the light depends on those numbers, so this says less than it does for the other games. But they come out alike: `~light3c` has between 3210 and 3410 in six levels, and 3700 in the seventh.

The three `hldemo` levels have darker shadows than the others. Everything in them fits `qrad`'s options `-gamma 0.6 -scale 1.1`, so our light went through the same curve before it was compared. Light is thrown back once, as often as `qrad` does it by itself. This is the world, without faces that shine or show the sky:

| Level | Samples | At most 1 apart | At most 4 | At most 16 |
|---|---|---|---|---|
| hldemo1 | 94585 | 34.2% | 77.6% | 97.4% |
| hldemo2 | 137496 | 27.7% | 59.5% | 87.3% |
| hldemo3 | 110838 | 28.7% | 62.5% | 88.7% |
| t0a0 | 176732 | 37.6% | 73.7% | 93.6% |
| t0a0a | 186725 | 38.3% | 74.6% | 94.1% |
| t0a0b | 273117 | 36.1% | 71.0% | 90.2% |
| t0a0b1 | 182444 | 39.9% | 76.2% | 89.7% |
| t0a0b2 | 103214 | 37.9% | 73.5% | 94.3% |
| t0a0c | 127397 | 31.2% | 66.1% | 92.1% |
| t0a0d | 59015 | 21.2% | 47.9% | 75.8% |

With the eight times that we throw light back otherwise, 38 to 74% are at most 4 apart. Doors and other models are further off, with 26 to 56%: their backs and undersides, which touch a wall, are black in Valve's and get light here.

Lamps with a switch have samples of their own, which no texture has a part in. Where Valve's have any light, 92.1% of them are at most 4 apart in hldemo1, 87.3% in hldemo3 and 70.7% in t0a0. In t0a0b2 only 45.6% are: `qrad` leaves out a switched lamp where it gives less than 1 of 256, and there up to 18 of them light the same wall.

The sun and the sky fit too: in the middle, sunlit ground in hldemo2 has 147.0 here and 147.9 in Valve's. Two things there don't. In the three levels with a sun, 125 faces are black in Valve's and lit here, and 124 of them are out of sight of every `light_environment`, which `qrad` needs. And some walls just below the sky are up to four times as bright as here; we don't know why.

## With ericw-tools

This is compared with ericw-tools 2.0.0-alpha11 and its `-extra`. Of start, e1m1, e4m7, dm4 and dm2, 85 to 89% of the samples are at most 1 of 255 apart, and 92 to 95% at most 4. For what id's `light` doesn't have, each kind of light was compared by itself, with the others taken out of the level, and then all of a level's lamps, suns and least light together. Bounced light and dirt were taken out of those too:

| Light | Level | At most 1 apart | At most 4 | At most 16 |
|---|---|---|---|---|
| `_sunlight` | lqdm2 | 97.4% | 97.5% | 99.4% |
| `_sunlight`, with a penumbra | lqdm9 | 85.9% | 93.7% | 98.6% |
| `_sunlight2` | lqdm2 | 99.7% | 100.0% | 100.0% |
| `_sunlight3` | lqdm13 | 47.2% | 48.9% | 64.0% |
| The same, on the world alone | lqdm13 | 95.2% | 98.8% | 100.0% |
| `_minlight` 60 | e1m1 | 88.1% | 94.9% | 98.3% |
| `_shadow` on all 31 models, on the world | e1m1 | 85.1% | 93.4% | 97.7% |
| The same, on the models | e1m1 | 73.9% | 86.3% | 91.5% |
| `_surface` | lqdm4 | 91.0% | 96.1% | 98.7% |
| `_surface` | ad_e1m1 | 89.3% | 97.2% | 99.1% |
| `_surface` | alk_geo | 82.7% | 87.1% | 93.0% |
| All | lqdm4 | 94.6% | 97.9% | 99.4% |
| All | ad_e1m1 | 85.2% | 94.9% | 99.0% |
| All | ad_necrokeep | 84.5% | 94.3% | 98.6% |
| All | alk_undead | 83.8% | 92.7% | 97.9% |

With bounced light the two are further apart, since it's worked out so differently. Dirt makes less of a difference. These levels ask for both, but for e5m1, which has no dirt. This is how many samples are at most 4 apart:

| Level | Neither | Only dirt | Only bounces | Both | Both, at most 16 | Brighter here by |
|---|---|---|---|---|---|---|
| ctf3 of the re-release | 90.9% | 89.3% | 54.5% | 77.3% | 96.8% | 0.6 |
| e1m1 of the re-release | 91.8% | 87.6% | 64.4% | 78.0% | 97.0% | 1.1 |
| hip1m1 of the re-release | 90.0% | 89.1% | 50.8% | 78.8% | 96.6% | 2.0 |
| e5m1 of the re-release | 87.8% | | 55.5% | | 84.3% | -4.1 |
| lq_e0m5 of LibreQuake | 98.1% | 97.7% | 21.0% | 33.2% | 84.4% | -10.1 |
| lq_e1m1 of LibreQuake | 91.3% | 91.1% | 65.2% | 74.5% | 95.0% | 1.1 |

With `_bouncecolorscale` 1, a palette and no dirt, 79.2% are at most 4 apart in hip1m1 and 95.9% at most 16, since walls that aren't grey throw less light back there.

Four levels of LibreQuake were compiled from their sources, with `NAME.texinfo.json` beside them. They have hundreds of beams and pipes that players go through, with a shadow, and flames with a `light` of 0:

| Level | At most 1 apart | At most 4 | At most 16 | Apart on average |
|---|---|---|---|---|
| lq_e1m4 | 91.4% | 97.4% | 99.5% | 0.97 |
| lq_e1m2 | 90.1% | 94.8% | 98.7% | 1.34 |
| lqdm9 | 84.9% | 93.5% | 98.4% | 1.54 |
| lq_e1m3 | 89.2% | 95.2% | 98.7% | 1.27 |

A look past so many of them takes longer. lq_e1m4 took 45 s of processor time without those shadows and 70 to 72 s with them, on a busy computer. ericw-tools took 151 s.

Shadows on single brushes of the world, and some keys, were compared on small levels made for it, a room with a lamp or two and some blocks each:

| What | At most 1 apart | At most 4 | At most 16 |
|---|---|---|---|
| `_shadow` -1 | 99.4% | 99.7% | 99.9% |
| Fences, of the world and as a model | 98.4% | 99.6% | 99.7% |
| Glass with `_light_alpha` | 96.5% | 99.3% | 99.8% |
| What players go through, with `_shadow` 1 | 94.5% | 96.0% | 97.3% |
| Channels: the lowest of five levels | 96.9% | 99.6% | 100.0% |
| Channels, with a sun and dirt | 93.2% | 99.7% | 100.0% |
| `_gamma` 1.5 | 95.8% | 99.6% | 100.0% |
| Two lamps with `_deviance` | 85.0% | 92.3% | 95.4% |
| One, with `delay` 2 | 95.8% | 98.7% | 99.9% |
| `_project_texture`, straight down | 100.0% | 100.0% | 100.0% |
| The same, slanted, tilted and with a `_project_fov` | 98.8% | 99.0% | 99.9% |
| `_project_texture` with a block in the way | 94.1% | 96.2% | 97.6% |
| Two suns and a sky with `_suntexture` | 99.7% | 99.9% | 99.9% |
| Coloured glass in a model, a lamp above | 95.6% | 97.7% | 98.3% |
| The same in a `func_detail` | 98.2% | 99.6% | 99.9% |
| Coloured glass in a model, a sun | 98.4% | 98.5% | 98.5% |
| The same in a `func_detail` | 99.9% | 99.9% | 99.9% |
| `_surface_radiosity`, a panel on a wall | 98.6% | 99.7% | 99.9% |
| The same on a ceiling | 98.3% | 99.6% | 99.8% |
| The same with lava on the floor | 95.5% | 99.2% | 100.0% |

In the fourth, a block that is neither a fence nor glass threw a shadow only in ericw-tools when this was measured. Now it does here too. In the third, four faces of the glass get light in single corners only there, at most 15 of 255. Why isn't known. The levels with channels have models, blocks of the world, fences and glass in channel 2 or 3, and lamps that light one channel and have shadows in another. In one, a lamp with `delay` 4 lights the edges of seven more faces in ericw-tools, all turned away from it.

With coloured glass in a model, what differs most is the light on the glass itself.

Faces with `_surface_radiosity` were compared with `-emissivequality HIGH`, where ericw-tools has many small lamps on such a face. Normally it has one in the middle, whose shadows are sharp. The panels are 128 by 128 units with a `light` of 200, in a room of 512 by 512 by 256 with a block in the light, and the lava is lit too. On average, the panel itself is 2.3 brighter here, and 23 near its corners. Every other face in the rooms with a panel is at most 0.6 apart on average, and at most 5 in single places. Beside the lava, it's 3.2 and 15.

Without a `_color`, such faces have the average colour of their texture in both. With two of id's, these are the averages of red, green and blue over all samples of the room, and over those of the face itself:

| | The room, ericw-tools | Here | The face, ericw-tools | Here |
|---|---|---|---|---|
| `*lava1` on the floor | 114.5, 20.5, 4.6 | 115.4, 22.1, 5.8 | 250.4, 45.2, 10.8 | 254.4, 48.9, 13.0 |
| `metal5_2` on a wall | 1.7, 1.1, 0.5 | 2.3, 1.7, 0.9 | 32.8, 23.7, 14.0 | 35.1, 25.7, 15.2 |
| `metal5_2` on the ceiling | 1.8, 1.2, 0.4 | 2.3, 1.7, 1.1 | 32.8, 23.7, 14.0 | 35.1, 25.7, 15.2 |

ericw-tools rounds the colour of the texture down, and each sample too, where this takes the nearest number.

In map2b of the re-release's Dimension of the Machine, lava shines that way. Without bounces, 94.4% are at most 4 apart from ericw-tools at that quality, and 98.4% at most 16. With its one bounce it's 72.7% and 94.2%, at the normal quality.

Of real levels, only two were found that use channels. In lq_e1m1 three faint lamps are kept off the world, and now 91.3% of the faces have the same styles, where it was 86.3% before. alk_pillars has 27 doors and other models in channels 1 and 2, and 20 lamps that only light 2. There, 84.1% are at most 4 apart, and 96.7% at most 16. Without bounces and dirt it's 88.8% and 98.7%. What's left was looked into:

- 15 sounds have a `light` that somebody left there, and here they shine. Without them it's 89.1% and 99.0%.
- Over a third of the difference is in 16 models of glass that are partly in a wall. ericw-tools puts the light that they get from their middle through `_gamma` twice. Here it's once.
- Of the world's difference, about a fifth is in places inside of walls, which nobody sees.
- 39 lamps are deep in walls, and ericw-tools lets some of them shine out.

### Finer samples and the light of the air

These were compared with the blocks that ericw-tools writes with `-world_units_per_luxel` and `-lightgrid`, sample by sample at the same places of the level, and point by point:

| | | At most 1 of 255 apart | 4 | 16 |
|---|---|---|---|---|
| A room with two lamps and a `_gamma` | A sample every 4 units | 99.9% | 100.0% | 100.0% |
| e1m1 | A sample every 8 units | 95.0% | 96.9% | 98.7% |
| | Its usual samples | 94.3% | 96.3% | 98.3% |

Where the first styles of a face aren't the same in both, the finer samples were left out.

The air of that room is at most 1 apart at 99.2% of its points, and at most 4 at 99.9%. Where more lamps shine it's darker here, since a point has the light of its brightest side and not the sum of all lamps. In e1m1, half of the points have at most 0.91 times the light that they have there, and in start of the re-release, with bounces, 0.77 times. Every point that's open there is open here.

### Where the light comes from

This is how many degrees the ways are apart from those of ericw-tools' `-lux`, both with `-extra`. Only samples count that are at least 8 bright and at most 4 apart:

| Level | On average | At most 2 | 5 | 15 |
|---|---|---|---|---|
| e1m1 | 0.9 | 95.1% | 98.2% | 99.1% |
| e1m3 | 1.1 | 92.6% | 97.2% | 98.7% |
| e4m2 | 0.9 | 93.9% | 97.7% | 99.0% |
| dm3 | 0.7 | 97.2% | 98.8% | 99.2% |
| e1m1quoth | 1.4 | 90.2% | 96.3% | 98.5% |
| e1m2quoth | 4.3 | 84.8% | 89.1% | 92.0% |
| ad_e1m1, with a sun and a sky | 1.6 | 83.6% | 93.5% | 98.3% |
| lq_e1m7 of LibreQuake, with a large lake of lava | 22.5 | 74.6% | 75.3% | 76.9% |
| hub of the re-release's Dimension of the Machine | 24.8 | 12.7% | 18.5% | 38.4% |
| The same without bounces | 8.0 | 58.0% | 72.6% | 88.0% |

In e1m2quoth, 33 lamps give a least light (`delay` 4), which comes from straight ahead here and has no way there. Without those it's 2.0 on average. In lq_e1m7, 23% of the samples are lit from behind their face there, and the faces looked at are of lava. For hub, most of it is light that walls throw back, which has no way there. For the same reason the first level of Quake II's demo has little in common.

### What was found in single levels

- In the faces of alk_geo that were looked into, the gaps are in samples beyond the edges of slanted faces, which aren't seen. ericw-tools moves those to the face, and here they stay where they are.
- What is so far off in lqdm13 is the outside of one large model, whose bottom and sides lie right on the sky around the level. Light is measured one unit in front of them, which is in the sky. Here such a place is lit from below like any other. In ericw-tools it counts as in a wall, and gets the light in the middle of the model instead: with `_autominlight` -1, those faces are black there.
- In lqdm2 the floor under some torches is darker in ericw-tools, because their holders throw a shadow. They are brushes that let everything through, and those only should if they ask for it. `qbsp` says which they are in a file of its own, and that wasn't there.

## Seams

Where two faces in one plane meet, both have a sample at the same place, and those should be equal. These are all such places in five levels:

| Level | Places | Average gap: id's | ericw-tools | This | Gaps over 24: id's | ericw-tools | This |
|---|---|---|---|---|---|---|---|
| start | 8470 | 0.58 | 0.62 | 0.01 | 0.65% | 0.34% | 0.00% |
| e1m1 | 9997 | 0.68 | 0.61 | 0.11 | 0.74% | 0.37% | 0.07% |
| e4m7 | 12379 | 0.41 | 0.42 | 0.01 | 0.55% | 0.58% | 0.00% |
| dm4 | 5452 | 0.66 | 0.84 | 0.00 | 0.81% | 1.14% | 0.00% |
| dm2 | 10161 | 2.20 | 1.75 | 0.21 | 2.82% | 2.83% | 0.27% |

## Curved walls

A round pillar can be worked out exactly: each place looks straight out of it, and nothing but the pillar itself is in the way. These are pillars from flat sides, 64 units in radius, in an empty room, with a lamp of 400 beside them. `qbsp` of ericw-tools made the levels, with `_phong` 1. This is how far the samples on the sides are from what's right for a round one, as the root of the mean square, and at most:

| Sides | Lamp from the pillar's middle | Without `_phong` | ericw-tools | This |
|---|---|---|---|---|
| 6 | 120, 130 | 28.5, 90 | 13.3, 65 | 0.5, 1 |
| 8 | 200, 60 | 14.5, 68 | 1.6, 5 | 0.3, 1 |
| 8 | 110, 10 | 17.2, 80 | 16.4, 80 | 0.5, 2 |
| 12 | 200, 60 | 12.0, 62 | 0.9, 4 | 0.5, 2 |
| 16 | 150, -100 | 12.9, 59 | 0.7, 2 | 0.3, 1 |

Real levels aren't as neat. shib2, whose map comes with the level, was made with `_phong` 1 in its world. In 16191 places, two of the world's faces meet at an angle of up to 87 degrees. This is the light in the middle of those edges, as each of the two has it:

| | Average gap | Gaps over 4 | Gaps over 16 |
|---|---|---|---|
| Without `_phong` | 5.84 | 32.2% | 11.7% |
| ericw-tools, without | 5.48 | 31.8% | 10.7% |
| ericw-tools | 2.40 | 15.9% | 4.5% |
| This | 2.24 | 15.9% | 3.4% |

The gaps that are left were only looked into in a few places. There, an edge was close to that of a shadow, or a side was much narrower than the 16 units between samples.

## Bounces

Each sample looks along 128 ways, and each part of a wall along 64. This is how close that comes to 4096 ways, 1024 for walls and parts of 16 units:

| Level | At most 1 of 255 apart | At most 4 |
|---|---|---|
| hip1m1 | 92.1% | 98.9% |
| e5m1 | 97.5% | 99.7% |
| lq_e0m1 | 79.8% | 98.5% |
| lq_e0m5 | 93.6% | 99.4% |
| lq_e1m1 | 90.3% | 97.6% |
| e1m1 | 95.4% | 99.4% |
| ctf3 | 96.6% | 99.4% |

An earlier version took each part of a wall for a small lamp, and every sample asked all of them. That was slower and lost light in corners, since from close by one lamp is a bad stand-in for its whole part. A room whose walls are all equally bright shows it, as every sample has to come to the same:

| | Middle of a wall | At an edge | In a corner |
|---|---|---|---|
| What's right | 159.8 | 159.8 | 159.8 |
| Parts as lamps | 160.3 | 130.0 | 115.0 |
| Looking around | 159.8 | 159.8 | 159.8 |

Parts of 16 units instead of 32 didn't help: that gave 130.2 at an edge and 115.1 in a corner.

How much light comes back in all was compared with ericw-tools on 16 levels. It's 1.04 times as much on average, from 0.66 times in alk_bdown to 1.31 times in alk_head.

## Dirt

How close the 64 ways come was measured with nothing but a least light of 200 in three levels, against 4096 ways. This is how many samples are at most 1 of 255 apart:

| Level | These 64 ways | The 48 of ericw-tools, looked along by this package | ericw-tools itself |
|---|---|---|---|
| ctf3 of the re-release | 92.9% | 69.5% | 60.4% |
| hip1m1 of the re-release | 94.4% | 72.7% | 56.6% |
| lq_e1m1 of LibreQuake | 96.0% | 78.0% | 58.3% |

With the 64 ways, no more than one sample in 2000 is more than 4 apart. ericw-tools' own light also differs for other reasons, such as where a sample is measured.

## Time

| Level | | 1 core | 4 cores | All 12 |
|---|---|---|---|---|
| e1m1 | `--extra` | 0.15 s | 0.04 s | 0.02 s |
| shib1, a file of 59 MB | `--extra` | 5.03 s | 1.35 s | 0.59 s |
| `alk_dismal`, the hardest one found | | 158 s | 41 s | 18 s |

Light that walls throw back takes more than all the rest, and dirt little. These are levels that ask for both, with `--extra`:

| Level | | 1 core | 4 cores | All 12 |
|---|---|---|---|---|
| e1m1 of the re-release | Neither | 0.19 s | 0.05 s | 0.02 s |
| | Dirt | 0.55 s | 0.14 s | 0.06 s |
| | Bounces | 3.29 s | 0.87 s | 0.38 s |
| | Both | 3.70 s | 0.97 s | 0.42 s |
| lq_e1m1 of LibreQuake | Neither | 5.35 s | 1.39 s | 0.58 s |
| | Dirt | 6.50 s | 1.68 s | 0.71 s |
| | Bounces | 12.83 s | 3.33 s | 1.38 s |
| | Both | 14.42 s | 3.73 s | 1.55 s |

That's the best of several runs of [bqlight](../../apps/bqlight/README.md) on an M4 Pro, reading and writing too, but of only one for `alk_dismal`. 4 of its 12 cores are slower ones.

With bounces and no dirt, ericw-tools 2.0.0-alpha11 took this long for the same levels on all 12 cores, one run after the other in turn. Its program for macOS is made for Intel processors, so the computer has to translate it first, and one made for this computer would be faster:

| Level | ericw-tools | This |
|---|---|---|
| hip1m1 | 3.1 s | 0.4 s |
| e5m1 | 2.3 s | 0.3 s |
| lq_e0m1 | 4.6 s | 0.3 s |
| lq_e0m5 | 12.5 s | 0.4 s |
| lq_e1m1 | 11.6 s | 1.4 s |
| e1m1 of the re-release | 5.9 s | 0.4 s |
| ctf3 | 4.8 s | 0.4 s |

The two tables above are from before lamps, models and walls were in trees of boxes, which made this faster. Large levels with bounces and dirt take it longest, and these are from after that. They are the shorter of two runs, one after the other in turn. The computer was busy with other work, so compare them only with each other. The processor time is that of all cores together. `alk_pillars` was measured on another day than the rest:

| Level | ericw-tools | This | Processor time there | Here |
|---|---|---|---|---|
| mg3m2 of the re-release | 109.2 s | 12.9 s | 516.9 s | 51.6 s |
| mg3m2b of the re-release | 97.5 s | 12.1 s | 391.2 s | 61.6 s |
| The same without its bounces | 12.3 s | 4.8 s | 53.4 s | 25.7 s |
| `alk_pillars` | 125.7 s | 23.8 s | 537.0 s | 123.6 s |

### Lamps that are far away

A lamp whose light never fades to nothing is left out where it gives less than `Options.gate`. These are for every 64th face of `alk_dismal`, from the Alkaline mod, with 3784 lamps. The computer was busy with other work, so compare them only with each other:

| Gate | Time on all cores together | Samples as with 0.001 | At most 1 of 255 apart |
|---|---|---|---|
| 0.001 | 16.9 s | | |
| 0.01 | 16.5 s | 100.0% | 100.0% |
| 0.1 | 13.7 s | 99.0% | 99.9% |
| 0.5 | 7.2 s | 81.0% | 93.7% |
| 1 | 4.7 s | 60.5% | 78.0% |

### With and without the visibility table

In `alk_dismal` the table halves the time.

In 53 real levels, with 10.2 million samples, 12 samples and three more faces aren't the same. In the one that was looked into, the light goes exactly through an edge where two rooms touch without an opening. The table is right about that one, and it's the look at the shadows that lets a hair's breadth through. Looks at walls don't ask the table. With bounced light, five of seven levels had the same bytes with and without it. In one a single sample was 4 apart, and in one a face had one style less.
