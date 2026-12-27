[All pages](../README.md) / Developing

# How the light compares

These are measurements of [light](../../pkg/light/README.md): against levels that the games' own tools lit, against ericw-tools 2.0.0-alpha11, and against slower ways that are nearly exact. "Apart" is in steps of a sample's byte, from 0 to 255. To measure again, you need your own copies of the levels.

## With the games' own light

With `.Light` and `.Four`, all 38 of Quake's levels come out nearly as id's `light -extra` left them. In dm2, the furthest off, 98.9% of the samples are equal, and in the others up to 99.9%. In the four levels of Hexen II's demo, 99.8% or more are at most 4 apart.

Quake II's demo has the light of `qrad3`. This is the normal way, with a `_maxlight` of 1.53 in the world, as `qrad3` has nothing brighter than 196:

| Level | At most 4 apart | At most 16 | Brighter here by |
|---|---|---|---|
| demo1 | 76.2% | 93.6% | 2.1 |
| demo2 | 74.9% | 93.6% | 2.0 |
| demo3 | 78.0% | 95.0% | 1.3 |

ericw-tools' own light has 20.1% at most 4 apart from `qrad3`'s in demo2. Lamps on doors and lifts are dark in these levels, and shine here.

In the ten levels of Half-Life's demo, 48 to 78% are at most 4 apart from Valve's light, and 76 to 97% at most 16. That's with one bounce, as `qrad` has it, and says less than for the other games: the demo lacks `lights.rad`, so we worked out how bright each texture shines from the levels themselves. Backs and undersides of doors are black in Valve's and lit here.

## With ericw-tools

These are levels with all of their lamps, suns and least light, but without bounces and dirt, both with `-extra`:

| Level | At most 1 apart | At most 4 | At most 16 |
|---|---|---|---|
| lqdm4 | 94.6% | 97.9% | 99.4% |
| ad_e1m1 | 85.2% | 94.9% | 99.0% |
| ad_necrokeep | 84.5% | 94.3% | 98.6% |
| alk_undead | 83.8% | 92.7% | 97.9% |

Bounced light is worked out differently, so it's further apart. This is how many samples are at most 4 apart:

| Level | Neither | Only dirt | Only bounces | Both | Both, at most 16 | Brighter here by |
|---|---|---|---|---|---|---|
| ctf3 of the re-release | 90.9% | 89.3% | 54.5% | 77.3% | 96.8% | 0.6 |
| e1m1 of the re-release | 91.8% | 87.6% | 64.4% | 78.0% | 97.0% | 1.1 |
| hip1m1 of the re-release | 90.0% | 89.1% | 50.8% | 78.8% | 96.6% | 2.0 |
| e5m1 of the re-release | 87.8% | | 55.5% | | 84.3% | -4.1 |
| lq_e0m5 of LibreQuake | 98.1% | 97.7% | 21.0% | 33.2% | 84.4% | -10.1 |
| lq_e1m1 of LibreQuake | 91.3% | 91.1% | 65.2% | 74.5% | 95.0% | 1.1 |

Single keys were compared in small rooms made for it:

| What | At most 1 apart | At most 4 | At most 16 |
|---|---|---|---|
| `_shadow` -1 | 99.4% | 99.7% | 99.9% |
| Fences, of the world and as a model | 98.4% | 99.6% | 99.7% |
| Glass with `_light_alpha` | 96.5% | 99.3% | 99.8% |
| What players go through, with `_shadow` 1 | 94.5% | 96.0% | 97.3% |
| Channels, with a sun and dirt | 93.2% | 99.7% | 100.0% |
| `_gamma` 1.5 | 95.8% | 99.6% | 100.0% |
| Two lamps with `_deviance` | 85.0% | 92.3% | 95.4% |
| `_project_texture`, straight down | 100.0% | 100.0% | 100.0% |
| Two suns and a sky with `_suntexture` | 99.7% | 99.9% | 99.9% |
| Coloured glass in a model, a lamp above | 95.6% | 97.7% | 98.3% |
| `_surface_radiosity`, a panel on a wall | 98.6% | 99.7% | 99.9% |
| `_surface_radiosity`, lava on the floor | 95.5% | 99.2% | 100.0% |

On faces with `_surface_radiosity`, ericw-tools was run with `-emissivequality HIGH`. Normally it has one lamp in the middle of such a face.

The air is darker here between lamps, since a point has the light of its brightest side and not the sum of all lamps: in half of e1m1, at most 0.91 times as bright. Finer samples in e1m1 are at most 4 apart in 96.9%. Where the light comes from is 1 to 2 degrees apart on average in most levels, and much more where walls shine or throw light back, as ericw-tools' `LIGHTINGDIR` leaves that light out.

## Seams

Where two faces in one plane meet, both have a sample at the same place, and those should be equal. This is the average gap, and how many are over 24:

| Level | Places | Average gap: id's | ericw-tools | This | Gaps over 24: id's | ericw-tools | This |
|---|---|---|---|---|---|---|---|
| start | 8470 | 0.58 | 0.62 | 0.01 | 0.65% | 0.34% | 0.00% |
| e1m1 | 9997 | 0.68 | 0.61 | 0.11 | 0.74% | 0.37% | 0.07% |
| e4m7 | 12379 | 0.41 | 0.42 | 0.01 | 0.55% | 0.58% | 0.00% |
| dm4 | 5452 | 0.66 | 0.84 | 0.00 | 0.81% | 1.14% | 0.00% |
| dm2 | 10161 | 2.20 | 1.75 | 0.21 | 2.82% | 2.83% | 0.27% |

## Curved walls

A round pillar can be worked out exactly. These pillars are made of flat sides, 64 units in radius, with `_phong` 1 and a lamp beside them. This is how far their light is from a round one's, as the root of the mean square, and at most:

| Sides | Lamp from the pillar's middle | Without `_phong` | ericw-tools | This |
|---|---|---|---|---|
| 6 | 120, 130 | 28.5, 90 | 13.3, 65 | 0.5, 1 |
| 8 | 200, 60 | 14.5, 68 | 1.6, 5 | 0.3, 1 |
| 8 | 110, 10 | 17.2, 80 | 16.4, 80 | 0.5, 2 |
| 12 | 200, 60 | 12.0, 62 | 0.9, 4 | 0.5, 2 |
| 16 | 150, -100 | 12.9, 59 | 0.7, 2 | 0.3, 1 |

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

In all, 1.04 times as much light comes back as in ericw-tools, on average over 16 levels.

## Dirt

This is with nothing but a least light of 200, against 4096 ways. It's how many samples are at most 1 apart:

| Level | These 64 ways | The 48 of ericw-tools, looked along by this package | ericw-tools itself |
|---|---|---|---|
| ctf3 of the re-release | 92.9% | 69.5% | 60.4% |
| hip1m1 of the re-release | 94.4% | 72.7% | 56.6% |
| lq_e1m1 of LibreQuake | 96.0% | 78.0% | 58.3% |

ericw-tools' light also differs for other reasons, such as where a sample is measured.

## Time

These are large levels, on all 12 cores of an M4 Pro on 27 December 2026. Each is the best of two or three runs. We built ericw-tools from its source for this computer, as the one to download for macOS is made for Intel processors and has to be translated:

| Level | ericw-tools | This | Processor time there | Here |
|---|---|---|---|---|
| `map2` of the re-release's `mg3` | 25.6 s | 4.3 s | 298 s | 49 s |
| `map2b` of the same | 18.9 s | 4.7 s | 218 s | 54 s |
| The same without its bounces | 3.5 s | 1.8 s | 39 s | 21 s |
| `alk_pillars` | 27.3 s | 11.1 s | 312 s | 130 s |

Processor time is that of all cores together. The programs ran as `light LEVEL` and `bqlight LEVEL`, and without bounces with `-bounce 0` and `--world _bounce=0`.

### Lamps that are far away

A lamp whose light never fades to nothing is left out where it gives less than `Options.gate`, which is 0.1. This is every 64th face of `alk_dismal`, with 3784 lamps and without bounces, on the same computer:

| Gate | Time on one core | Samples as with 0.001 | At most 1 of 255 apart |
|---|---|---|---|
| 0.001 | 3.7 s | | |
| 0.01 | 3.6 s | 100.0% | 100.0% |
| 0.1 | 2.9 s | 99.0% | 99.9% |
| 0.5 | 1.8 s | 81.0% | 93.7% |
| 1 | 1.4 s | 60.5% | 78.0% |

### With and without the visibility table

Without the table, those faces take 4.5 s and not 2.9. Getting it ready takes 3.5 s, once for the whole level. In 53 real levels with 10.2 million samples, it changes 12 samples and three more faces.
