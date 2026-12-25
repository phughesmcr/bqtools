# light

Works out how bright every place on a level's faces is, for lighting tools. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file.

```text
let lit = light.light_level(mut level, light.Options { detail: .Four })?
lit.colours   // for `bsp.lit_bytes`, if a lamp has a colour
lit.warnings  // what the mapper asked for and doesn't get
```

That puts light into the level's faces, on all cores. A tool that wants to share out the work itself, or to light only some faces, takes these steps:

```text
let entities = bsp.read_entities(level.entity_text()).list
light.number_styles(mut entities)                         // a style for each group of lamps that a game can switch
let scene = light.Scene.new(level, entities, options)     // the lamps, and what stops their light
let face = scene.light_face(level, i)                     // red, green and blue for every sample, before they are bytes
let colours = light.put_light(mut level, faces)?
```

A face's light depends on no other face, so it's the same whichever task lights it, and the level is the same however many cores made it. The arithmetic is plain floats without a maths library, so it should be the same on every computer too. A test holds the checksum of a small level against that, on macOS and on Linux.

| File | |
|---|---|
| [level.blood](level.blood) | Lights a whole level |
| [scene.blood](scene.blood) | What it takes to light any face: the options, the lamps and the tree |
| [face.blood](face.blood) | Lights one face, with a layer for each style |
| [rays.blood](rays.blood) | What one lamp gives to each place on a face |
| [put.blood](put.blood) | Puts light into a level, as bytes |
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [tree.blood](tree.blood) | What stops light, and which places a lamp can't reach |
| [lamps.blood](lamps.blood) | The entities that give light, and how they fade with distance |
| [values.blood](values.blood) | Numbers, colours and angles, as mappers write them |
| [styles.blood](styles.blood) | A light style for each group of lamps that a game can switch |
| [warnings.blood](warnings.blood) | What a mapper asked for and doesn't get |
| [compare.blood](compare.blood) | How much the light of two levels differs |
| [testing/](testing/room_tests.blood) | Small rooms for the tests, and shadows worked out the long way to compare with |

## Places

A face has a sample of light every 16 texels, or as many as the level's block `LMSHIFT` says. This measures the light one unit in front of the face, as id's `light` does, and at the same places. `.One` measures it at the sample. `.Four` measures it at four places and takes their average, which softens the edges of shadows. That is `light -extra`, which Quake's own levels were made with.

Samples cover a little more than their face, so some of the places are in a wall. `leave_walls` moves those towards the middle of the face, in up to six steps, as id's `light` does. Many places are right on the edge between a floor and a wall. Those are not in the wall, and neither is what's up to a tenth of a unit past it.

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime, lava and sky let light through. Only the world throws shadows, not doors or other models.

The way to look is down the level's own tree. All ways to a face start at the same lamp, so four of them go down together, and they start at the smallest part of the tree that holds the lamp and the face. The tests compare that with a slow way, on trees made up at random: cut the line at every plane of the level, and look up what is in each piece.

## Lamps

Every entity whose class starts with `light` is a lamp. As in id's `light`, so is any other that has a `light` of its own, such as the teleporter's destination in dm1. The world and models aren't: `light` there asks for a least light, which isn't there yet. These keys count:

| Key | |
|---|---|
| `light`, `_light` | How bright it is: 300 if there's none. Below zero, it takes light away |
| `wait` | How many units each unit of distance counts for |
| `delay` | How it fades: 0 evenly, 1 by the distance, 2 by its square, 3 not at all, 4 as the least light that a place has, 5 like 2 but not brighter close by |
| `_color` | Red, green and blue, up to 1 or up to 255 |
| `style` | The light style that makes it flicker |
| `targetname` | The name that switches it. `number_styles` gives each name a style, from 32 to 63 |
| `target` | Makes it a spotlight that shines at the entity of that name |
| `mangle` | Makes it a spotlight, by yaw and pitch |
| `angle`, `_softangle` | How wide a spotlight is, and the part in its middle that has the full light |
| `_anglescale` | How much darker a face gets as it turns away: 0.5 if there's none |

In the world, `_dist` makes all lamps fade sooner. id's `light` knows `light`, `style`, `targetname`, `target` and `angle`. The other keys are those of ericw-tools, as its manual describes them. Keys of its that do nothing here yet are what `find_warnings` reports.

## Light

What a lamp gives a place is what's left of its brightness at that distance, less if the face turns away from it. That is added up for all lamps, and then halved, as in id's `light`. The world's `_range` is another number to multiply with than 0.5.

A face has a layer of samples for each style that shines on it, and at most four. As in id's `light`, a style gets its layer from the first lamp that gives some place more than 1 of 255 before that's halved. If more styles than four shine on a face, those of the first lamps in the level stay, and `Crowded` says how many faces that is.

Levels hold one byte for a sample, so that's the most of its red, green and blue. An engine that reads `.lit` files uses the colours instead. A sample that's too bright for a byte gets darker in all three, so that it keeps its colour.

Blocks at the end of a level's file that hold light from before, such as `RGBLIGHTING` and `LMSTYLE`, are taken out.

## How close it is to id's light

Quake's levels were lit in 1996 with id's `light -extra`. All 38 of them, lit again here with `.Four`, come out nearly as they were:

| Level | Samples | Equal | Faces with the same styles |
|---|---|---|---|
| start | 179946 | 99.9% | 100.0% |
| e1m1 | 163096 | 99.9% | 100.0% |
| e1m3 | 166428 | 99.9% | 100.0% |
| e2m2 | 187080 | 99.9% | 100.0% |
| e4m7 | 238231 | 99.8% | 100.0% |
| dm4 | 41754 | 99.7% | 100.0% |

The furthest off is dm2, with 98.9%. To check it, you need your own copy of the game. [bqlight](../../apps/bqlight/README.md) compares:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --extra -o /tmp/e1m1.bsp
./bqlight compare id1/pak0.pak:maps/e1m1.bsp /tmp/e1m1.bsp
```

Where the tools of id and of ericw differ, this follows id's. In the picture, the one that counts is where the four places of `-extra` are. id's are the sample's own and three before it, and ericw-tools puts them around the sample. So light and shadows lie 4 texels further along here than there. On walls with gentle light that's a step or two of 255, and at the edges of shadows it's more. ericw-tools 2.0.0-alpha11, on the six levels above, gives 21 to 30% of the samples the same byte as id's tool, and 86 to 90% are at most 4 apart. Most of that is because of the places: with them around the sample here too, 69 to 75% were the same as from ericw-tools on the four levels tried. With one place for each sample, 87% of e1m1's samples get the same byte in both.

## What isn't there yet

- Suns, light from the sky and from surfaces such as lava
- The least light of the world and of models, and shadows of doors and other models
- Light that bounces off walls, and dirt in corners. Levels that are made with bounced light come out darker without it
- Smooth light over curved walls, called phong
