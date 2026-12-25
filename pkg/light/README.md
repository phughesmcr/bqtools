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
scene.skip_unseen(level)                                  // optional: leaves out lamps by the level's visibility
scene.bounce_light(level)                                 // what the walls throw back, if the world asks for it
let face = scene.light_face(level, i)                     // red, green and blue for every sample, before they are bytes
let colours = light.put_light(mut level, faces, options.standard)?
```

Once the scene is ready, a face's light depends on no other face, so it's the same whichever task lights it, and the level is the same however many cores made it. The arithmetic is plain floats without a maths library, so it should be the same on every computer too. A test holds the checksum of a small level against that, on macOS and on Linux.

| File | |
|---|---|
| [level.blood](level.blood) | Lights a whole level |
| [standard.blood](standard.blood) | Whose way it's done: this package's own, or that of id's `light` |
| [scene.blood](scene.blood) | What it takes to light any face: the options, the lamps and the tree |
| [face.blood](face.blood) | Lights one face, with a layer for each style |
| [rays.blood](rays.blood) | What one lamp or sun gives to each place on a face |
| [put.blood](put.blood) | Puts light into a level, as bytes |
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [outline.blood](outline.blood) | A face's outline, and the way back into it for places that are in a wall |
| [views.blood](views.blood) | Which lamps and suns a face needn't ask about, by the level's visibility |
| [box.blood](box.blood) | Boxes around things, to see quickly what's far apart |
| [tree.blood](tree.blood) | What stops light, and which places a lamp can't reach |
| [lamps.blood](lamps.blood) | The entities that give light, and how they fade with distance |
| [suns.blood](suns.blood) | Suns and the glow of the sky, as the ways that their light comes from |
| [panels.blood](panels.blood) | Faces that give light, such as lava |
| [walls.blood](walls.blood) | Faces that throw light back, cut into parts |
| [sight.blood](sight.blood) | Which of those parts a place sees when it looks around |
| [bounce.blood](bounce.blood) | How much light each part throws back, and what a face gets of it |
| [dirt.blood](dirt.blood) | How closed in a place is, and how much darker that makes a light |
| [polygon.blood](polygon.blood) | Outlines of faces, and how to cut them into parts |
| [models.blood](models.blood) | What the world, doors and other models ask for |
| [casters.blood](casters.blood) | Models that throw shadows |
| [values.blood](values.blood) | Numbers, colours and angles, as mappers write them |
| [styles.blood](styles.blood) | A light style for each group of lamps or shadows that a game can switch |
| [warnings.blood](warnings.blood) | What a mapper asked for and doesn't get |
| [compare.blood](compare.blood) | How much the light of two levels differs |
| [testing/](testing/room_tests.blood) | Small rooms for the tests, and shadows worked out the long way to compare with |

## Places

A face has a sample of light every 16 texels, or as many as the level's block `LMSHIFT` says. This measures the light one unit in front of the face. `.One` measures it at the sample. `.Four` measures it at four places around it and takes their average, which softens the edges of shadows.

Samples cover a little more than their face, so some of the places lie beyond its edge:

```text
        wall
  ###################
  ###o####o####o####o     Beyond the edge between the faces, the light of face one goes on
  +--------+--------+     as it does on face two, so those places stay where they are.
  |  o    o|   o    o
  |        |        |     Those in the wall would be dark. If others of the same sample aren't,
  |  one   |  two   |     only the others count. If all of them are, each goes to the nearest
  |  o    o|   o    o     place on the face.
  +--------+--------+
```

A place is in a wall if there's something solid between it and the nearest place on the face. Many places are right on the edge between a floor and a wall. Those are not in the wall, and neither is what's up to a tenth of a unit past it.

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime and lava let light through. The sky doesn't, and ericw-tools agrees. Doors and other models throw shadows only if they [ask for it](#models).

The way to look is down the level's own tree. All ways to a face start at the same lamp, so four of them go down together, and they start at the smallest part of the tree that holds the lamp and the face. The tests compare that with a slow way, on trees made up at random: cut the line at every plane of the level, and look up what is in each piece.

## Big levels

Every face is lit by itself, so they are shared out among all cores, and the level comes out the same on any number of them. Reading and writing the file is nearly all that's left for one.

| Level | | 1 core | 4 cores | All 12 |
|---|---|---|---|---|
| e1m1 | `--extra` | 0.21 s | 0.05 s | 0.02 s |
| shib1, a file of 59 MB | `--extra` | 7.33 s | 2.14 s | 0.99 s |
| `alk_dismal`, the hardest one found | | 305 s | 85 s | 30 s |

Light that walls throw back takes more than all the rest, and [dirt](#dirt) little. These are levels that ask for both, with `--extra`:

| Level | | 1 core | 4 cores | All 12 |
|---|---|---|---|---|
| e1m1 of the re-release | Neither | 0.20 s | 0.06 s | 0.03 s |
| | Dirt | 0.57 s | 0.15 s | 0.06 s |
| | Bounces | 3.38 s | 0.87 s | 0.39 s |
| | Both | 3.79 s | 0.97 s | 0.44 s |
| lq_e1m1 of LibreQuake | Neither | 5.45 s | 1.39 s | 0.60 s |
| | Dirt | 6.64 s | 1.69 s | 0.72 s |
| | Bounces | 13.25 s | 3.35 s | 1.47 s |
| | Both | 14.82 s | 3.75 s | 1.60 s |

That's the best of several runs of [bqlight](../../apps/bqlight/README.md) on an M4 Pro, reading and writing too, but of only one for `alk_dismal` on 1 core. Other work kept the computer busy meanwhile, and 4 of its 12 cores are slower ones.

With bounces and no dirt, ericw-tools 2.0.0-alpha11 took this long for the same levels on all 12 cores, one run after the other in turn. Its program for macOS is made for Intel processors, so the computer has to translate it first, and one made for this computer would be faster:

| Level | ericw-tools | This |
|---|---|---|
| hip1m1 | 3.3 s | 0.4 s |
| e5m1 | 2.3 s | 0.3 s |
| lq_e0m1 | 4.7 s | 0.3 s |
| lq_e0m5 | 13.1 s | 0.4 s |
| lq_e1m1 | 11.8 s | 1.5 s |
| e1m1 | 6.1 s | 0.4 s |
| ctf3 | 4.9 s | 0.5 s |

For each face, a lamp is skipped if the face looks away from it or is out of its reach. A lamp with `delay` 1, 2 or 5 never fades to nothing, so its reach ends where it gives less than `Options.gate`, which is 0.1 of 255. A lower gate changes next to nothing but takes longer. A higher one is faster, and you'd see it in a level with thousands of such lamps. These are for every 64th face of `alk_dismal`, from the Alkaline mod, with 3784 lamps:

| Gate | Time on all cores together | Samples as with 0.001 | At most 1 of 255 apart |
|---|---|---|---|
| 0.001 | 16.9 s | | |
| 0.01 | 16.5 s | 100.0% | 100.0% |
| 0.1 | 13.7 s | 99.0% | 99.9% |
| 0.5 | 7.2 s | 81.0% | 93.7% |
| 1 | 4.7 s | 60.5% | 78.0% |

If the level has a visibility table, `skip_unseen` also leaves out lamps whose light can't get to any leaf that the face touches. In `alk_dismal` that takes the time from 568 to 285 seconds of all cores together. Many tables end at the surface of water, where light goes on. So wherever the light gets to a leaf at such a surface, it goes on from the leaves behind it too. The tests make levels up at random, let [vis](../vis/README.md) make their tables, and check that the light has the same bytes with and without them.

In 53 real levels, with 10.2 million samples, 12 samples and three more faces aren't the same. In the one that was looked into, the light goes exactly through an edge where two rooms touch without an opening. The table is right about that one, and it's the look at the shadows that lets a hair's breadth through. Looks at walls don't ask the table. With bounced light, five of seven levels had the same bytes with and without it. In one a single sample was 4 apart, and in one a face had one style less.

## Lamps

Every entity whose class starts with `light` is a lamp. As in id's `light`, so is any other that has a `light` of its own, such as the teleporter's destination in dm1. The world and models aren't: `light` in the world asks for a least light. These keys count:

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
| `_anglescale` | How much darker a face gets as it turns away. If there's none it's the world's, and 0.5 without that |
| `_falloff` | How far away a lamp with `delay` 0 has faded to nothing, instead of `wait` |
| `_dirt`, `_dirtscale`, `_dirtgain` | How much darker its light is in corners, if not as the world says. See [Dirt](#dirt) |
| `_dirt_off_radius`, `_dirt_on_radius` | Closer to the lamp than the first there's no dirt, and from the second on there's all of it |
| `_nostaticlight` | Makes it give no light at all |
| `_switchableshadow_target` | The name of a model whose shadow goes on and off with the lamp's style. The lamp gives no light itself |
| `_surface` | A texture whose faces [give light](#surfaces) as this lamp would |
| `_surface_offset` | How far in front of the face that light comes from, instead of 2 units |
| `_surface_spotlight` | With 1, it shines like a spotlight away from the face |

A lamp that's no more than 2 units deep in a wall shines from beside it.

In the world, `_dist` makes all lamps fade sooner. id's `light` knows `light`, `style`, `targetname`, `target` and `angle`. The other keys are those of ericw-tools, as its manual describes them. A key that starts with a line also counts without it, as it does there. Keys of its that do nothing here yet are what `find_warnings` reports.

## Surfaces

Lava, slime, a sky or a panel in the ceiling can give light. A lamp with a `_surface` says how: it gives no light where it is, but there's a copy of it over each face with that texture, or over each part of a large one. Faces are cut at every 128 units along the axes of the level, as ericw-tools and GLQuake cut them, and a copy is in the middle of each part. Its other keys count for all copies, such as `light`, `delay`, `_color` and `style`.

Water, slime and lava only give light on the side of the air. If a door has the texture, the light comes from where the game puts the door. `NoSurface` says how many lamps name a texture that no face has. A level gets no more than 65536 copies, since a damaged one could ask for millions, and `TooManyLamps` says how many faces are left without. The most that a real level was found to have is 3784 lamps of all kinds.

## Suns

A sun shines the same way everywhere, on each place from which the first thing in its way is the sky. id's `light` has none, so these are ericw-tools' keys of the world:

| Key | |
|---|---|
| `_sunlight` | How bright the sun is |
| `_sunlight_mangle` | Which way it shines, by yaw and pitch: straight down if there's none |
| `_sunlight_color` | Its colour |
| `_sunlight_penumbra` | How many degrees it reaches from its middle, which makes the edges of shadows soft |
| `_sun2`, `_sun2_mangle`, `_sun2_color` | The same for a second one |
| `_sunlight2`, `_sunlight2_color` | The glow of all the sky, down to the horizon |
| `_sunlight3`, `_sunlight3_color` | The same from below, for levels that float in the sky |

A lamp with `_sun` is a sun too, with the lamp's `light`, `_color`, `style`, `_anglescale` and `_dirt`. It shines at its `target`, or by its `mangle`, or at the middle of the map, and `_deviance` makes it soft. With `_sunlight2` or `_sunlight3` it's the glow of the sky.

A soft sun shines from 64 places on its disc, and the sky from 65 on its dome.

## Models

The first model is the world. Doors, lifts and so on are the others, and with `.Bqlight` their entities can ask for more. These keys are ericw-tools' too:

| Key | |
|---|---|
| `_minlight`, `_minlight_color` | The least light that each place has. A model without one, or with a lower one, has the world's. In the world, `light` is the same |
| `_minlight_exclude`, and the same with `2` or `3` | A texture that doesn't get it |
| `_maxlight` | No sample is brighter than this |
| `_lightignore` | The model gets no light from lamps and suns, only the least light |
| `_shadow` | It throws a shadow on everything |
| `_shadowself`, `_shadowworldonly` | It throws one only on itself, or only on the world |
| `_switchableshadow` | It throws one that a game can switch off. `number_styles` puts the style for that into `switchshadstyle` |
| `_dirt` | With -1, it has no dirt |
| `alpha` | Glass: light comes from both sides, and this share of it is stopped if the model throws a shadow |
| `_autominlight`, `_autominlight_target` | See below |
| `origin` | Where the game puts it. That's where it's lit, and where its shadow falls from |

In a texture whose name starts with `{`, colour 255 is a hole, and light gets through those of a model.

A door that's closed has sides in the wall, where it's black, and they come out once it opens. So places in a wall get the light that there is in the door's middle, as the mean of six ways to look from there. `_autominlight` 1 gives that to all places that have less, and 0 or -1 to none. `_autominlight_target` names an entity that is a better place to measure it.

The light that a switched shadow takes goes into a layer of its own, and a game shows that as long as the shadow is off. Only the light of lamps without a style does so. The others shine through, since four styles are all that a face can have.

## Bounces

Walls, floors and ceilings throw light back, which lights the corners that no lamp shines into. id's `light` knows nothing of that, and with `.Bqlight` the world has to ask for it with ericw-tools' keys:

| Key | |
|---|---|
| `_bounce` | How many times light is thrown back, up to 100 |
| `_bouncescale` | How bright it is then, 1 if there's none. For one lamp's light, it's a key of the lamp |
| `_bouncecolorscale` | How much of a wall's own colour the light takes on, from 0 to 1. That needs `Options.palette` |
| `_bouncelightsubdivision` | How long the parts of a wall are at most, instead of 32 units. Shorter ones are slower and more exact |
| `_bouncestyled` | With 1, light that flickers or can be switched is thrown back too |

A door throws light back if it throws a shadow on everything, and with `_bounce` -1 it never does. Liquids, the sky and textures with holes don't.

First the lamps light every wall, which is cut into parts for that, up to 32 units long. Then each part looks around, along 64 ways, and gets what the parts that it sees throw back. That goes on as often as `_bounce` says, or until nobody would see one more. What a part throws back all those times is added up, so at the end each sample of a face looks around once, along 128 ways:

```text
  ##############################
  #     .  lit part            #     A look ends at the first wall. The tree says on which plane that is,
  #      \   |   .             #     and the walls on that plane which part is there.
  #       \  |  /              #
  #   _    \ | /    _          #     The ways lie closer together straight ahead, as light from there
  #     `-. \|/ .-'            #     counts more. So every way counts the same, and the light of a sample
  ##########sample##############     is the mean of what it sees.
```

All samples of a face look the same ways, so four of them go down the tree at once, and there's no grain. A model that lets light through, or that a game can take away, takes its share of what's behind it.

Of all the light that a grey wall gets, half comes back. The light is made 1.2 times as bright as that, since mappers have set their lamps by ericw-tools: with that, 16 levels get 1.04 times as much of it as there, on average.

In a room whose walls are all equally bright, every sample has to see just that much, whether it's in the middle of a wall or in a corner. A test holds it to that. In real levels, this is how many samples are as with 4096 ways, 1024 for walls and parts of 16 units:

| Level | At most 1 of 255 apart | At most 4 |
|---|---|---|
| hip1m1 | 92.1% | 98.9% |
| e5m1 | 97.5% | 99.7% |
| lq_e0m1 | 79.8% | 98.5% |
| lq_e0m5 | 93.6% | 99.4% |
| lq_e1m1 | 90.3% | 97.6% |
| e1m1 | 95.4% | 99.4% |
| ctf3 | 96.6% | 99.4% |

## Dirt

Corners are darker than open walls, as if less light found its way there. id's `light` has nothing of the kind, and with `.Bqlight` the world asks for it with ericw-tools' keys:

| Key | |
|---|---|
| `_dirt`, or `_dirty` | With 1, all light has dirt that doesn't say otherwise |
| `_minlight_dirt`, `_sunlight_dirt`, `_sunlight2_dirt` | The same for the least light, for the suns and for the glow of the sky, above and below. With -1, they have none |
| `_dirtdepth` | How far away things can be and still make a place darker: 128 units if there's none |
| `_dirtscale` | How much of its light a place loses that's closed in on all sides: 1 for all of it |
| `_dirtgain` | Above 1, only tight corners are dark. Below 1, wide ones are too |
| `_dirtangle` | How many degrees places look to the side at most: 88 if there's none |

A lamp can have more or less of it than the rest, or none, with [keys of its own](#lamps). Light that walls throw back always has it, if any light has.

Each sample looks 64 ways, up to `_dirtdepth` units far. What it can't see of that, because something solid is in between, is how closed in it is. The sky closes nothing in, and neither does a door, unless it throws a shadow on that place that no game switches off. Water has no dirt on it. The side of a closed door has none either, since it's out in the open once a player sees it.

The ways are spread like the seeds of a sunflower, so that no two are equally steep. How close they come was measured with nothing but a least light of 200 in three levels, against 4096 ways. This is how many samples are at most 1 of 255 apart:

| Level | These 64 ways | The 48 of ericw-tools, looked along by this package | ericw-tools itself |
|---|---|---|---|
| ctf3 of the re-release | 92.9% | 69.5% | 60.4% |
| hip1m1 of the re-release | 94.4% | 72.7% | 56.6% |
| lq_e1m1 of LibreQuake | 96.0% | 78.0% | 58.3% |

With the 64 ways, no more than one sample in 2000 is more than 4 apart. ericw-tools' own light also differs for other reasons, such as where a sample is measured.

## Light

What a lamp gives a place is what's left of its brightness at that distance, less if the face turns away from it. That is added up for all lamps, and then halved, as in id's `light`. The world's `_range` is another number to multiply with than 0.5.

A face has a layer of samples for each style that shines on it, and at most four. If there are more, those that give the most light stay, and `Crowded` says how many faces that is.

Levels hold one byte for a sample, so that's the most of its red, green and blue. An engine that reads `.lit` files uses the colours instead. A sample that's too bright for a byte gets darker in all three, so that it keeps its colour.

Blocks at the end of a level's file that hold light from before, such as `RGBLIGHTING` and `LMSTYLE`, are taken out.

## Differences

`Options.standard` chooses between two ways, and `bqlight --std=light` does too. `.Light` is what id's `light -extra` did, and `.Bqlight`, the normal way, does better where that shows. How bright a lamp is, how it fades and how it lights a slanted face are the same in both, since mappers have set their lamps by it.

| | `.Light` | `.Bqlight` | What you see |
|---|---|---|---|
| The four places of a sample | On the sample and before it | Around it | id's light and shadows are 4 texels off, along both axes of the texture |
| Places in a wall | Move towards the middle of the face in steps of 8 texels, up to six times | Don't count, or go to the nearest place on the face | id's have seams at walls, where one face ends and the next goes on |
| Styles, if there are more than four on a face | The first four in the level's list of entities | The four that give the most light | A bright lamp can be missing in id's |
| Styles with little light | One lamp has to give more than 1 of 255 somewhere | All of its lamps together have to come to 1 | Several faint lamps are lost in id's |
| The sky | Lets the light of lamps through | Stops it, as in ericw-tools | Lamps can shine over walls in id's |
| Faces with the texture `trigger` | Have light | Have none, as in ericw-tools | Nothing, since games hide them. The file is smaller |
| Bytes | The next lower number | The nearest number | id's are darker by half a step |

Suns are as in ericw-tools, but for the soft ones. There, the places that they shine from are drawn by chance from a square of longitude and latitude, which gets narrower the higher the sun is. The shadows of one that's right above are soft on two sides, and sharp on the other two. Here they are spread evenly over a disc.

Bounced light is worked out in another way than in ericw-tools, as [Bounces](#bounces) says. There, a face is a single lamp in its middle, however large it is, and closer than 128 units it gets no brighter. Its light is the mean of all its samples, also of those that lie beyond its edge. So a wall with one bright spot shines from its middle, and the floor right beside a bright wall is too dark. Here every sample looks at the walls themselves. ericw-tools' code never looks at a lamp's `_bouncescale`, although its manual has it. Here it counts. `_bouncestyled` is off unless it's asked for, as in its code, though the manual says that it's on.

For [dirt](#dirt), ericw-tools looks along 16 ways round, each at 3 heights, from all four places of a sample. With `_dirtmode` 1, which many levels of the re-release have, it draws the ways by chance, and corners are grainy. Here each sample looks once, along 64 ways that are all differently steep. There's nothing to choose, so `_dirtmode` does nothing. A closed door's sides get no dirt either. In ericw-tools they have all of it, and lose their least light to it.

Water that has light of its own gets it from above and from below, as in ericw-tools.

Two more things differ from ericw-tools. There, a door that throws a shadow has black sides, because its middle is in its own shadow. And if the game moves a model by its `origin`, its middle is looked for where it would be without that. Here both count as they are in the game.

The seams can be counted. Where two faces in one plane meet, both have a sample at the same place, and those should be equal. These are all such places in five levels:

| Level | Places | Average gap: id's | ericw-tools | This | Gaps over 24: id's | ericw-tools | This |
|---|---|---|---|---|---|---|---|
| start | 8470 | 0.58 | 0.62 | 0.01 | 0.65% | 0.34% | 0.00% |
| e1m1 | 9997 | 0.68 | 0.61 | 0.11 | 0.74% | 0.37% | 0.07% |
| e4m7 | 12379 | 0.41 | 0.42 | 0.01 | 0.55% | 0.58% | 0.00% |
| dm4 | 5452 | 0.66 | 0.84 | 0.00 | 0.81% | 1.14% | 0.00% |
| dm2 | 10161 | 2.20 | 1.75 | 0.21 | 2.82% | 2.83% | 0.27% |

Compared with ericw-tools 2.0.0-alpha11 and its `-extra`, 85 to 89% of the samples of these levels are at most 1 of 255 apart, and 92 to 95% at most 4. For what id's `light` doesn't have, each kind of light was compared by itself, with the others taken out of the level, and then all of a level's lamps, suns and least light together. Bounced light and dirt were taken out of those too:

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

In the faces of alk_geo that were looked into, the gaps are in samples beyond the edges of slanted faces, which aren't seen. ericw-tools moves those to the face, and here they stay where they are. What is so far off in lqdm13 is the outside of one large model, whose bottom and sides lie right on the sky around the level. Light is measured one unit in front of them, which is in the sky. Here such a place is lit from below like any other. In ericw-tools it counts as in a wall, and gets the light in the middle of the model instead: with `_autominlight` -1, those faces are black there. In lqdm2 the floor under some torches is darker in ericw-tools, because their holders throw a shadow. They are brushes that let everything through, and those only should if they ask for it. `qbsp` says which they are in a file of its own, and that wasn't there.

## Is it right?

Quake's levels were lit in 1996 with id's `light -extra`. All 38 of them, lit again here with `.Light` and `.Four`, come out nearly as they were:

| Level | Samples | Equal | Faces with the same styles |
|---|---|---|---|
| start | 179946 | 99.9% | 100.0% |
| e1m1 | 163096 | 99.9% | 100.0% |
| e1m3 | 166428 | 99.9% | 100.0% |
| e2m2 | 187080 | 99.9% | 100.0% |
| e4m7 | 238231 | 99.8% | 100.0% |
| dm4 | 41754 | 99.8% | 100.0% |

The furthest off is dm2, with 98.9%. To check it, you need your own copy of the game. [bqlight](../../apps/bqlight/README.md) compares:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --std=light --extra -o /tmp/e1m1.bsp
./bqlight compare id1/pak0.pak:maps/e1m1.bsp /tmp/e1m1.bsp
```

## What isn't there yet

- Surfaces that give light from all over them, as in Quake 2 (`_surface_radiosity`), and groups of them (`_surflight_group`)
- The colour of glass in the light behind it, and shadows of fences and glass that are part of the world
- Keys such as `_shadow` on brushes that a level's compiler makes a part of the world. `qbsp` of ericw-tools writes those into a file of its own
- Smooth light over curved walls, called phong
