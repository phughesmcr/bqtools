# light

Works out how bright every place on a level's faces is, for lighting tools. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file.

```text
let lit = light.light_level(mut level, light.Options { detail: .Four })?
lit.colours   // for `bsp.lit_bytes`, if a lamp has a colour
lit.warnings  // what the mapper asked for and doesn't get
```

If the level has to stay as it is, since those who play it together need the same file, `colours_in_place` puts the new light where the level has its old one, for a `.lit` file.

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
| [customs.blood](customs.blood) | What the tool of each game does in its own way |
| [kinds.blood](kinds.blood) | What a face is: water, sky, glass or a fence |
| [scene.blood](scene.blood) | What it takes to light any face: the options, the lamps and the tree |
| [face.blood](face.blood) | Lights one face, with a layer for each style |
| [rays.blood](rays.blood) | What one lamp or sun gives to each place on a face |
| [ways.blood](ways.blood) | Which way the light of each sample comes from |
| [put.blood](put.blood) | Puts light into a level, as bytes |
| [in_place.blood](in_place.blood) | Colours for a level that can't change |
| [finer.blood](finer.blood) | Samples that are closer together, for engines that know where to find them |
| [air.blood](air.blood) | The light of the air, for monsters and weapons |
| [bright.blood](bright.blood) | Samples that can be brighter than white |
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [outline.blood](outline.blood) | A face's outline, and the way back into it for places that are in a wall |
| [curves.blood](curves.blood) | Which faces make a curved wall, and which way their corners look |
| [bends.blood](bends.blood) | Where the light of a curved wall is measured, and which way each place looks |
| [views.blood](views.blood) | Which lamps and suns a face needn't ask about, by the level's visibility |
| [box.blood](box.blood) | Boxes around things, to see quickly what's far apart |
| [boxes.blood](boxes.blood) | Many boxes in a tree, to find the few lamps, models and walls that matter to a face |
| [tree.blood](tree.blood) | What stops light, and which places a lamp can't reach |
| [sieve.blood](sieve.blood) | What is solid in the world and lets light through all the same |
| [sides.blood](sides.blood) | Which solid parts of the tree that is, by their faces |
| [lamps.blood](lamps.blood) | The entities that give light, and how they fade with distance |
| [quake2.blood](quake2.blood), [half_life.blood](half_life.blood) | The same where Quake II and Half-Life have keys of their own |
| [spread.blood](spread.blood) | Lamps that are as big as a ball |
| [skies.blood](skies.blood) | Suns that only shine through one kind of sky |
| [stains.blood](stains.blood) | The colours of glass |
| [slides.blood](slides.blood) | Lamps that throw a picture on the walls |
| [suns.blood](suns.blood) | Suns and the glow of the sky, as the ways that their light comes from |
| [panels.blood](panels.blood) | Faces that give light, such as lava |
| [shine.blood](shine.blood) | Faces that shine all over, in Quake II and Half-Life |
| [surfaces.blood](surfaces.blood) | What the world and single brushes ask of faces that shine |
| [walls.blood](walls.blood) | Faces that throw light back, cut into parts |
| [sight.blood](sight.blood) | Which of those parts a place sees when it looks around |
| [bounce.blood](bounce.blood) | How much light each part throws back, and what a face gets of it |
| [dirt.blood](dirt.blood) | How closed in a place is, and how much darker that makes a light |
| [polygon.blood](polygon.blood) | Outlines of faces, and how to cut them into parts |
| [models.blood](models.blood) | What the world, doors and other models ask for |
| [casters.blood](casters.blood) | Models that throw shadows |
| [channels.blood](channels.blood) | Which lamps light which things |
| [values.blood](values.blood) | Numbers, colours and angles, as mappers write them |
| [styles.blood](styles.blood) | A light style for each group of lamps or shadows that a game can switch |
| [keep_styles.blood](keep_styles.blood) | The same styles again, for new entities in a level that has its light |
| [warnings.blood](warnings.blood) | What a mapper asked for and doesn't get |
| [compare.blood](compare.blood) | How much the light of two levels differs |
| [testing/](testing/room_tests.blood) | Small rooms for the tests, and shadows worked out the long way to compare with |

## Places

A face has a sample of light every 16 texels, and there can be [finer ones](#more-for-some-engines) too. This measures the light one unit in front of the face. `.One` measures it at the sample. `.Four` measures it at four places around it and takes their average, which softens the edges of shadows, and `.Sixteen` does it at sixteen.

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

A level with more than 268 million samples is damaged, and `light_level` refuses it with `TooBig` before it starts. The most that a real one was found to have is 9 million.

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime and lava let light through. The sky doesn't, and ericw-tools agrees. Doors and other models throw shadows only if they [ask for it](#models).

The way to look is down the level's own tree. All ways to a face start at the same lamp, so eight of them go down together, and they start at the smallest part of the tree that holds the lamp and the face. The tests compare that with a slow way, on trees made up at random: cut the line at every plane of the level, and look up what is in each piece.

A face only asks the lamps whose reach it's in, and a line only the models that it can meet. Both are in trees of boxes, which find them without a look at the others.

A `func_detail` with `_shadow` -1 is solid, but light goes through it. It also gets through the holes of a fence, and some of it through glass with a `_light_alpha`. The tree can't tell, as a compiler makes one solid part of such a brush and the wall behind it. So the faces say it: light gets into a solid part through such a face, and stops at the part's other faces, or at the next part that has none like it. The inside of a brush can be cut up into parts without any face. Those let light on if they are in the box around the open faces next to them, but only light that's in the brush already.

Each line goes down a tree where all those parts are open, since what it meets there stops it for good. If it meets nothing, it goes down one where they are solid. Only the few that this one stops are followed by themselves, face by face. A level without such faces needs none of that, and takes no longer. With `.Four`, alk_pillars took 16% more processor time than without its fences' holes, and ad_sepulcher 40%.

A fence is a face whose texture's name starts with `{`, and colour 255 is a hole in it. Glass takes its share once, where light gets in. If the level has its picture and `Options.palette` the colours, that share goes on in the colour that the glass has there, as below the window of a church. So red glass with a `_light_alpha` of 1 in Quake II lets all red light through and nothing else. Without them, the share is lost.

### Channels

A mapper can light a thing by itself, or let a lamp shine through a wall. For that there are 32 channels, and three keys that name some of them, as the sum of 1, 2, 4 and so on:

| Key | Of | |
|---|---|---|
| `_object_channel_mask` | A model or a `func_detail` | The channels that it's in: 1 if there's none |
| `_light_channel_mask` | A lamp | It only lights what's in one of these: 1 if there's none |
| `_shadow_channel_mask` | A lamp | Only what's in one of these is in the way of its light. If there's none, it's what the lamp lights |

So with `_object_channel_mask` 2, a statue is black until a lamp with `_light_channel_mask` 2 shines on it, which lights nothing else and goes through the walls of the world. With 3, a lamp or a statue is in both.

The keys are those of ericw-tools, and so is the rest: what isn't in channel 1 alone throws a shadow without a `_shadow`, throws no light back, and is only darker in corners with things that share a channel with it. Suns, and the light that walls throw back, are always in channel 1.

What's in the world and in another channel isn't in the way of light in the first one, so that goes through it as through a `_shadow` of -1. For light in the other channels, those faces are looked at one by one, like the fences of a door. A level with none of these keys takes no longer.

## Big levels

Every face is lit by itself, so they are shared out among all cores, and the level comes out the same on any number of them. Reading and writing the file is nearly all that's left for one. With `--extra`:

| Level | 1 core | 4 cores | All 12 |
|---|---|---|---|
| e1m1 | 0.15 s | 0.04 s | 0.02 s |
| e1m1 of the re-release, with bounces and dirt | 3.70 s | 0.97 s | 0.42 s |
| shib1, a file of 59 MB | 5.03 s | 1.35 s | 0.59 s |

That's the best of several runs of [bqlight](../../apps/bqlight/README.md) on an M4 Pro. [COMPARED.md](COMPARED.md#time) has more.

Two things save most of the time in levels with thousands of lamps:

- **Reach.** A lamp with `delay` 1, 2 or 5 never fades to nothing, so its reach ends where it gives less than `Options.gate`, which is 0.1 of 255. A lower gate changes next to nothing but takes longer. A higher one is faster, and you'd see it.
- **Visibility.** If the level has a visibility table, `skip_unseen` leaves out lamps whose light can't get to any leaf that the face touches. Many tables end at the surface of water, where light goes on. So wherever the light gets to a leaf at such a surface, it goes on from the leaves behind it too. The tests make levels up at random, let [vis](../vis/README.md) make their tables, and check that the light has the same bytes with and without them.

## Lamps

Every entity whose class starts with `light` is a lamp. As in id's `light`, so is any other that has a `light` of its own, such as the teleporter's destination in dm1, and `find_warnings` counts those. The world and models aren't: `light` in the world asks for a least light. These keys count:

| Key | |
|---|---|
| `light`, `_light` | How bright it is: 300 if there's none. With 0 it gives no light, like a flame that's only there to be seen. Below zero, it takes light away |
| `wait` | How many units each unit of distance counts for |
| `delay` | How it fades: 0 evenly, 1 by the distance, 2 by its square, 3 not at all, 4 as the least light that a place has, 5 like 2 but not brighter close by |
| `_color` | Red, green and blue, up to 1 or up to 255. They can also come first in `light`, before how bright it is |
| `style` | The light style that makes it flicker |
| `targetname` | The name that switches it. `number_styles` gives each name a style, from 32 to 63, or as the world's `_compilerstyle_start` and `_compilerstyle_max` say |
| `target` | Makes it a spotlight that shines at the entity of that name |
| `mangle` | Makes it a spotlight, by yaw and pitch, if it has no target |
| `angle`, `_softangle` | How wide a spotlight is, and the part in its middle that has the full light |
| `_anglescale` | How much darker a face gets as it turns away. If there's none it's the world's, and 0.5 without that |
| `_falloff` | How far away a lamp with `delay` 0 has faded to nothing, instead of `wait` |
| `_deviance` | How far its light reaches from its middle, in units, which makes the edges of shadows soft |
| `_samples` | How many small lamps stand for one with `_deviance`: 16 if there's none, and up to 256 |
| `_dirt`, `_dirtscale`, `_dirtgain` | How much darker its light is in corners, if not as the world says. See [Dirt](#dirt) |
| `_dirt_off_radius`, `_dirt_on_radius` | Closer to the lamp than the first there's no dirt, and from the second on there's all of it |
| `_nostaticlight` | Makes it give no light at all |
| `_light_channel_mask`, `_shadow_channel_mask` | What it lights, and what's in its way. See [Channels](#channels) |
| `_switchableshadow_target` | The name of a model whose shadow goes on and off with the lamp's style. The lamp gives no light itself |
| `_surface` | A texture whose faces [give light](#surfaces) as this lamp would |
| `_surface_radiosity` | With 1, those faces shine all over |
| `_project_texture` | A texture that the lamp [throws on the walls](#pictures) |
| `_surface_offset` | How far in front of the face that light comes from, instead of 2 units |
| `_surface_spotlight` | With 1, it shines like a spotlight away from the face |

A lamp that's no more than 2 units deep in a wall shines from beside it, unless it has a `_nonudge` of 1.

The small lamps of one with `_deviance` share its brightness. With `delay` 0 or 4, each is as bright as the whole, as in ericw-tools, so there the light has to be set by `_samples`. If a level has more than 65536 lamps by then, the rest stay points.

In the world, `_dist` makes all lamps fade sooner. id's `light` knows `light`, `style`, `targetname`, `target` and `angle`. The other keys are those of ericw-tools, as its manual describes them. A key that starts with a line also counts without it, as it does there. Keys of its that do nothing here yet are what `find_warnings` reports, and with `.Light` those that id's `light` doesn't know too.

## Surfaces

Lava, slime, a sky or a panel in the ceiling can give light. A lamp with a `_surface` says how: it gives no light where it is, but there's a copy of it over each face with that texture, or over each part of a large one. Faces are cut at every 128 units along the axes of the level, as ericw-tools and GLQuake cut them, and a copy is in the middle of each part. Its other keys count for all copies, such as `light`, `delay`, `_color` and `style`.

Water, slime and lava only give light on the side of the air. If a door has the texture, the light comes from where the game puts the door. `NoSurface` says how many lamps name a texture that no face has, and the first of those. A level gets no more than 65536 copies, since a damaged one could ask for millions, and `TooManyLamps` says how many faces are left without. The most that a real level was found to have is 3784 lamps of all kinds, without the pieces that are below.

With a `_surface_radiosity` of 1, a face shines all over, as in Quake II. The number in `light` then says how bright the face is by itself, and so a large face gives more light than a small one. Without a `_color`, it shines in the average colour of its texture, which needs `Options.palette` in Quake and Hexen II, and is grey if nobody knows it. `_tex_saturation_boost` makes that colour stronger, also in Quake II. `delay`, `wait` and `_surface_offset` don't count, and lava also lights its ground. Liquids and glass get as much of such light however they are turned to it, as in ericw-tools. A `_surflight_radiosity` of 1 in the world asks for this from all lamps that don't say 0.

The light comes from pieces of the face: small ones of up to 16 units for what's less than 192 units away, and large ones of up to 64 for the rest, which couldn't tell the difference. In a level with much lava, that took a quarter of the processor time that small ones for everything did. If a level would need more than 65536 small ones, some faces have only the large ones.

These keys change the light of faces that shine all over, also of those that do in Quake II and Half-Life:

| Key | Of | |
|---|---|---|
| `_surflightscale`, `_surflightskyscale` | The world | How much more they give to others, and how much more the sky does. Without the key it's 1, or 0.65 in Quake II, where the numbers are smaller |
| `_surflight_minlight_scale` | The world, a lamp, a brush | How much more they have themselves. The world's only counts if neither of the others is there |
| `_surflight_group` | A lamp, a brush | A number. A lamp with a `_surface` only counts for brushes with the same |
| `_surflight_color` | A brush | Another colour than the lamp's or the texture's |
| `_surflight_rescale` | A brush | With 0, what's beside a face gets less of its light and what's in front as much as before. That's usual in Quake II and Half-Life, where 1 turns it off |

Those of a brush, also of one in a door, need `Options.wishes`, which [say what single brushes ask for](#models).

## Pictures

A lamp with a `_project_texture` throws that texture on the walls, like a slide projector. The picture's middle is where the lamp's `_project_mangle`, `mangle`, `target` or `angles` point, whichever is there first, and its longer side is `_project_fov` degrees wide, or 90. The colours are multiplied by the lamp's own and by 2. The lamp is a spotlight as well, if it has a `mangle` or a `target`, so the picture is cut off where the cone ends. The texture has to be in the level, and colours need `Options.palette`. `NoPicture` counts the lamps that miss either, which shine without a picture.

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

A lamp with `_sun` is a sun too, with the lamp's `light`, `_color`, `style`, `_anglescale` and `_dirt`. It shines at its `target`, or by its `mangle`, or at the middle of the map, and `_deviance` makes it soft. With a `_suntexture`, it only shines through a sky with that texture. With `_sunlight2` or `_sunlight3` it's the glow of the sky.

A soft sun shines from 64 places on its disc, and the sky from 65 on its dome. Some compilers fill the sky around a level with something solid. It's still the sky where a face with its texture is in front.

## Other games

Mappers set their lamps by what the tool of their game makes of them, so `level.game` decides about some numbers. Hexen II was lit with Quake's `light`, and is the same here. In the other two, light falls on a slanted wall as in nature, with an `_anglescale` of 1, and walls throw it back up to 8 times unless the world has a `_bounce`. All keys in this file count in every game, and these are for one:

| Quake II | |
|---|---|
| A texture with the bit for light | Its faces shine, as brightly as its number in the level says, in the colour of its picture |
| `_cone` | How many degrees a spotlight has from its middle to its edge: 10 if there's none |
| `light_spot` | Shines along its `angle` if it has no target. -1 is up, and -2 is down |
| `_minlight`, `_maxlight` | Count in 128ths, so 1 is half as bright as can be |
| Glass | Lets 67% or 34% of the light through, by its bits. It's lit from behind too |

| Half-Life | |
|---|---|
| `_light` | Red, green, blue, and how bright that is. It fades with the square of the distance, and twice the number is 8 times the light |
| `_fade`, `_falloff` | Makes it fade sooner, or with the distance if it's 1 |
| `_cone`, `_cone2` | Where a spotlight starts to fade and where it ends, in degrees from its middle |
| `angles`, `pitch`, `angle` | Where a `light_spot` or a `light_environment` points |
| `light_environment` | The sun, and the glow of the sky: `_light`, `_diffuse_light` and `_spread`. Only the first one counts |
| `info_texlights` | Textures that shine, with a key for each. `Options.glows` has those of a `lights.rad` |

A level of Half-Life whose lamps have a `light` or a `delay` is for ericw-tools, and is lit in Quake's way, without `light_environment` and without textures that shine.

A face that shines is cut into parts of up to 64 units, and each lights what's in front of it as a flat piece of its size. A lamp on a door shines from where the door is at the start.

Quake II's levels have only the names of their textures, and Half-Life's can leave the pictures in a WAD. `Options.pictures` takes them, and `Options.palette` the 256 colours of Quake II's. Without pictures all is grey, and fences have no holes. In both games light has colours in the level itself, so `Lit.colours` is always empty.

## Models

The first model is the world. Doors, lifts and so on are the others, and with `.Bqlight` their entities can ask for more. These keys are ericw-tools' too:

| Key | |
|---|---|
| `_minlight`, `_minlight_color` | The least light that each place has. A model without one, or with a lower one, has the world's. In the world, `light` is the same |
| `_minlight_exclude`, and the same with `2` or `3` | A texture that doesn't get it |
| `_maxlight` | No sample is brighter than this, with the usual `_range` of 0.5 |
| `_lightignore` | The model gets no light from lamps and suns, only the least light |
| `_shadow` | It throws a shadow on everything |
| `_shadowself`, `_shadowworldonly` | It throws one only on itself, or only on the world |
| `_switchableshadow` | It throws one that a game can switch off. `number_styles` puts the style for that into `switchshadstyle` |
| `_dirt` | With -1, it has no dirt |
| `_object_channel_mask` | Which lamps light it. See [Channels](#channels) |
| `alpha` | Glass: light comes from both sides, and this share of it is stopped if the model throws a shadow |
| `_light_alpha` | How much of the light its shadow stops, if that's another share than `alpha` |
| `_autominlight`, `_autominlight_target` | See below |
| `origin` | Where the game puts it. That's where it's lit, and where its shadow falls from |

A compiler makes some brushes a part of the world, such as those of a `func_detail`, and their keys get lost. [bqbsp](../../apps/bqbsp/README.md) and `qbsp` of ericw-tools write them into a file beside the level, `NAME.texinfo.json`, which [bsp](../bsp/README.md#wishes) reads. `Options.wishes` takes what's in there, and then these count for each brush: `_minlight`, `_minlight_color`, `_maxlight`, `_lightignore`, `_dirt`, `_bounce` and `_object_channel_mask`. So does `_minlight` -1, for no least light at all. With `_shadow` -1, [light goes through it](#shadows), and it throws none back. With `_light_alpha`, it's glass that stops that share of the light, from 0 to 1.

The keys that make a wall [look round](#curved-walls) only come in that file, too.

Something that players go through throws a shadow if it has `_shadow` 1, such as the leaves of a tree or a beam in a `func_detail_illusionary`. That needs `Options.wishes` too, as without them nobody knows whether the mapper wants it. Water never throws one. A fence that's solid always has its shadow with holes.

A door that's closed has sides in the wall, where it's black, and they come out once it opens. So places in a wall get the light that there is in the door's middle, as the mean of six ways to look from there. `_autominlight` 1 gives that to all places that have less, and 0 or -1 to none. `_autominlight_target` names an entity that is a better place to measure it.

The light that a switched shadow takes goes into a layer of its own, and a game shows that as long as the shadow is off. Only the light of lamps without a style does so. The others shine through, since four styles are all that a face can have.

## Curved walls

A level has no curved walls, so mappers build pillars and pipes from flat ones, and each of those has one light and an edge where the next begins. With ericw-tools' `_phong`, the light goes on over the edges as if they were round. A mapper can ask for that in the world, for a model or for a `func_detail`:

| Key | |
|---|---|
| `_phong` | With 1, it's smooth over edges of up to 89 degrees |
| `_phong_angle` | Another angle than that |
| `_phong_angle_concave` | The angle for edges that go inwards, if it's not the same |
| `_phong_group` | A number. Light only goes on between faces with the same one |

A level doesn't say which faces were a brush's, so for a `func_detail`, and for the last two keys, `Options.wishes` has to have them, from the `NAME.texinfo.json` of a compiler. The first two count without that in the world and in models. `_phong` with 0 in the world turns all of it off, whatever the brushes say, so `--world _phong=0` shows the level without. Both faces at an edge have to ask for its angle, and they have to be of the same model. Water stays flat.

First, all faces that are smooth with each other in a corner get one way to look there, between their own. A face counts by its angle in that corner and by the size of the flat wall that it's a part of. Between the corners, places look the ways in between.

Where the light is measured is a little different too:

- A place beyond an edge goes round it, and lies as far beyond it on the next face.
- A place on a face moves out to where the wall would be if it were round, but no further than 16 units. The middle of a flat side lies further in than that, so the solid pillar would throw a shadow on it, and the light would end at an edge.

A lamp was put beside pillars with 6, 8, 12 and 16 sides, 64 units in radius. Their samples are at most 2 of 255 from what a round one would have. Curved walls get dirt and bounced light as they look, too, but throw light back as the flat ones that they are.

## Bounces

Walls, floors and ceilings throw light back, which lights the corners that no lamp shines into. id's `light` knows nothing of that, and with `.Bqlight` the world has to ask for it with ericw-tools' keys, or `Options.world` with the same ones:

| Key | |
|---|---|
| `_bounce` | How many times light is thrown back, up to 100 |
| `_bouncescale` | How bright it is then, 1 if there's none. For one lamp's light, it's a key of the lamp |
| `_bouncecolorscale` | How much of a wall's own colour the light takes on, from 0 to 1. That needs `Options.palette` |
| `_tex_saturation_boost` | How much stronger that colour is, from 0 to 1. Not in Quake II, where all colours are as strong as they get |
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

All samples of a face look the same ways, so eight of them go down the tree at once, and there's no grain. A model that lets light through, or that a game can take away, takes its share of what's behind it.

Of all the light that a grey wall gets, half comes back. The light is made 1.2 times as bright as that, since mappers have set their lamps by ericw-tools: with that, 16 levels get 1.04 times as much of it as there, on average.

In a room whose walls are all equally bright, every sample has to see just that much, whether it's in the middle of a wall or in a corner. A test holds it to that. [COMPARED.md](COMPARED.md#bounces) says how close 128 ways come in real levels.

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

The ways are spread like the seeds of a sunflower, so that no two are equally steep. In three levels, 93 to 96% of the samples are at most 1 of 255 apart from what [4096 ways](COMPARED.md#dirt) give.

## Light

What a lamp gives a place is what's left of its brightness at that distance, less if the face turns away from it. That is added up for all lamps, and then halved, as in id's `light`. The world's `_range` is another number to multiply with than 0.5. After that, its `_gamma` makes the dark parts brighter if it's more than 1, and leaves black and the brightest white as they are.

A face has a layer of samples for each style that shines on it, and at most four. If there are more, those that give the most light stay, and `Crowded` says how many faces that is.

Levels hold one byte for a sample, so that's the most of its red, green and blue. An engine that reads `.lit` files uses the colours instead. A sample that's too bright for a byte gets darker in all three, so that it keeps its colour.

Water that has light of its own gets it from above and from below, as in ericw-tools.

Blocks at the end of a level's file that hold light from before, such as `RGBLIGHTING` and `LMSTYLE`, are taken out.

## More for some engines

A level can have blocks at its end that some engines read, and the others never see. For these the level still has all of its usual light:

| Block | What it's for | Who asks for it | Engines |
|---|---|---|---|
| `DECOUPLED_LM` | Samples every few units of the level, however the texture is stretched | `Options.sample_units`, or `_world_units_per_luxel` in the world or a model | FTEQW, QSS, ezQuake |
| `LMSHIFT`, `LMOFFSET` | Samples every 8, 4 or 2 texels | `_lmscale` in a map, for `qbsp` of ericw-tools, which writes `LMSHIFT` | FTEQW, QSS |
| `LIGHTGRID_OCTREE` | The light of the air | `Options.has_air` | FTEQW, QSS |
| `LIGHTING_E5BGR9` | Light that can be brighter than white | `Options.has_bright` | FTEQW, QSS, ezQuake, and [render](../render/README.md#light) |
| `RGBLIGHTING` | The colours that are in a `.lit` file otherwise, if there are any | `Options.has_colours` | FTEQW, QSS, ezQuake |
| `LIGHTINGDIR` | Which way the light comes from, for textures with bumps | `Options.has_ways` | FTEQW, and [render](../render/README.md#reliefs) |

That's what their source says. Ironwail, vkQuake and DarkPlaces read none of these. As ericw-tools' notes have it, the re-release of Quake II knows the first and the third.

**Finer samples** come after the usual ones in the level's light, and those stay as they are without them. No side of a face gets more than 64, since ezQuake has no room for more, so on a large face they are further apart. A face has one list of styles for both.

**The light of the air** is for monsters and weapons, which are as bright as the floor below them otherwise. It's measured every 32 units, or every 64 and so on in a level that would need more than 8 million points. A point in a wall or in a door is hidden, but one that's up to 2 units deep in there moves out. For each style, a point is as bright as the brightest of six walls that would be there, one on each side of a small cube. So a monster is as bright as a wall beside it.

**Light brighter than white** goes up to 65408 instead of 255, and is finer in the dark. All three engines take the colours of a `.lit` file before these, so there must be none, and engines that don't know the block show the level without colours.

**Where light comes from** has three bytes for each sample of a `.lit` file: along the rows of the texture, up its columns, and straight out of the wall. 128 is 0, and 0 is -1. If more than one lamp lights a place, their ways are added up, each by how bright it is there. The light of a sample already counts how slanted it is, so an engine has to divide by the third number before it puts the bumps in. FTEQW does, for walls whose light doesn't flicker. It also reads the same bytes from a `.lux` file beside the level, and DarkPlaces wants that under the name `.dlit`.

## Differences

`Options.standard` chooses between two ways, and `bqlight --std=light` does too: `.Light` is what id's `light -extra` did, and `.Bqlight` is the normal way. How bright a lamp is, how it fades and how it lights a slanted face are the same in both, since mappers have set their lamps by it.

What `.Bqlight` does otherwise than id's `light`:

- **Places of a sample** are around it, not on it and before it. id's light and shadows are 4 texels off, along both axes of the texture.
- **Places in a wall** don't count, or go to the nearest place on the face. id's move towards the middle of the face in steps, which leaves seams where one face ends and the next goes on.
- **More than four styles on a face:** the four that give the most light stay, not the first four in the level's list. A bright lamp can be missing in id's.
- **Faint lamps** of one style count together. In id's, one of them has to give more than 1 of 255 by itself.
- **The sky** stops the light of lamps, as in ericw-tools, so they don't shine over walls.
- **Faces with the texture `trigger`** have no light, as in ericw-tools. Games hide them, so the file is just smaller.
- **Bytes** are the nearest number, not the next lower one, which is darker by half a step.

What it does otherwise than ericw-tools:

- **Bounced light** comes from what each sample sees. There, each face is one lamp in its middle, so a wall with one bright spot shines from its middle, and the floor right beside a bright wall is too dark.
- **A lamp's `_bouncescale`** counts. ericw-tools' manual has it, but its code never looks at it. `_bouncestyled` is off unless it's asked for, as in its code, though the manual says that it's on.
- **Dirt** looks along 64 ways that are all differently steep, where ericw-tools has 16 ways round at 3 heights. `_dirtmode` 1 draws them by chance there, which makes corners grainy. There's nothing to choose here, so that key does nothing.
- **The sides of a closed door** have no dirt, since a player only sees them once it's open. There they have all of it, and lose their least light to it.
- **Soft suns** shine from places spread evenly over a disc. There they are drawn by chance from a square of longitude and latitude, so shadows of a sun that's right above are soft on only two sides.
- **A door that throws a shadow** isn't in its own when the light in its middle is measured. There its sides are black.
- **A model that the game moves by its `origin`** has its middle where the game puts it. There it's looked for where it would be without that.
- **Glass behind glass** stops its share of what's left. There, only one of the two counts.
- **Light takes on the colour of glass** where it gets in. There, it's where it gets out, which can be another part of the picture if the glass is thick.
- **Glass that a game can take away** gives no colour to light, only a shadow.
- **Glass without a picture** or a palette takes light away. There, all light goes through it if its picture is missing.
- **A lamp just inside a wall** shines from beside it if the wall is in its way, whatever channels it has. There, only one whose masks are both 1 does.
- **A lamp with `_deviance`** is a ball that is evenly full, as its manual says, and none of it is in a wall or behind one. There, its parts are drawn by chance from a cube, and those that end up in a wall can shine out of it.
- **A lamp in the plane of a wall** doesn't light that wall, as in id's. There, it does.
- **A `light` of 0** is none, as in ericw-tools. In id's, such a lamp is as bright as one without the key, and with `.Light` it's so here. The tools of Quake II and Half-Life do the same, so lamps that are written for them always shine.
- **Any entity with a `light`** shines, as in id's. There, only those whose class starts with `light` do.
- **The light that the sides of a door get** from its middle goes through `_range` and `_gamma` once, like all other light. There it does so twice.
- **A lamp with `delay` 4** lights no wall that is turned away from it. There, it lights the upper edge of one if nothing is between the two.
- **A sun's masks** do nothing, as there, but here there's a warning.
- **Curved walls** have no seam where more than two faces meet: all that are smooth with each other look the same way there. There, each face adds up only those that it's smooth with itself, so two that meet can look different ways.
- **Lamps of Quake II and Half-Life** are as bright as from the games' own tools. ericw-tools lights Half-Life's levels as Quake's, and in Quake II it halves the difference that the angle of a wall makes, throws light back once and dims faces that shine.
- **A wall that the compiler cut** has the same light as a whole one. There, the size of each piece counts by itself, so the light of a pillar depends on where the tree cuts it.
- **Places beyond an edge** go as far round it as they were beyond it. There, they fall straight onto the next face, so they end up closer to the edge.
- **The flat sides of a pillar** throw no shadow on themselves. There, the side that light goes on to can be black, and the light ends at the edge.
- **`_phong_angle_concave`** makes a wall smooth by itself. There, it does nothing without `_phong`.
- **The light of the air** is that of the brightest side. There, the most that each lamp gives to any side is added up, so between two lamps a monster is brighter than any wall can be. It also reaches the far sides of the level here, where there the last points are missing.
- **`_world_units_per_luxel`** counts by itself. There, it does nothing without an option on the command line.
- **Where light comes from** counts all light: what walls throw back or shine with comes from those walls, and the least light from straight ahead, also that of a lamp with `delay` 4. In ericw-tools' `LIGHTINGDIR`, only lamps and suns count. Light from behind water or glass counts as if it were in front. There, it leads into the face, and engines can't use that.
- **Where light comes from on a curved wall** goes by the way that the place looks, not by the flat face.
- **With finer samples**, the usual ones have ways too. There, theirs are three zeros.

What it does otherwise than Quake II's `qrad3`, and Half-Life's tools:

- **Bright light** can be as bright as a byte. `qrad3` stops at 196, which leaves flat spots under lamps. A `_maxlight` of 1.53 in the world does the same.
- **Bounced light** comes from what each sample sees, as in the other games. There, each part of a wall is one lamp, and light can stop at the edges of those parts.
- **Black** is black. `qrad3` makes no sample darker than 1.
- **Faint lamps with a switch** count too. Half-Life's `qrad` leaves out each that gives a place less than 1 of 256, which can be seen as an edge.
- **Water lets light through.** In Half-Life's levels it's dark below.
- **Light is thrown back up to 8 times** in Half-Life, and with its `qrad` only once unless a mapper asks for more. A `_bounce` of 1 in the world does the same.
- **The sun shines wherever the sky can be seen.** In Half-Life's levels, a place also has to be in sight of a `light_environment`.
- **Places in a wall**, and the sides of closed doors, get light as in Quake's levels.

[COMPARED.md](COMPARED.md) says how far apart the light of the three is, with id's levels and others.

## Is it right?

Quake's levels were lit in 1996 with id's `light -extra`. All 38 of them, lit again here with `.Light` and `.Four`, come out nearly as they were: 98.9% of the samples are equal in the furthest off, and up to 99.9% in the others. To check it, you need your own copy of the game. [bqlight](../../apps/bqlight/README.md) compares:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --std=light --extra -o /tmp/e1m1.bsp
./bqlight compare id1/pak0.pak:maps/e1m1.bsp /tmp/e1m1.bsp
```

The light of lamps, suns and surfaces was compared with that of ericw-tools, and in most levels over 90% of the samples are at most 4 of 255 apart. Bounced light is worked out in another way, so it differs more. [COMPARED.md](COMPARED.md#with-ericw-tools) has the tables.

## What isn't there yet

To see what mappers use, the entities of 468 levels, the sources of about 100 more, and the maps and entity files on GitHub were searched for the keys of ericw-tools. These do nothing here, and `find_warnings` names them. Outside of ericw-tools' own tests, none was found that needs one:

- **More about faces that shine:** `_surflight_atten`, `_surflight_style`, `_surflight_targetname`, `_surflightskydist`, `_surflightsubdivision` and `_sky_surface`.
- **`_minlight_mottle`, `_addmin`, `_lightcolorscale`, `_spotlightautofalloff` and `_bleed`**. One level turns the first off.

Some of what ericw-tools has is left out on purpose:

- **`_world_units_per_luxel` for a single `func_detail`**: such a brush has the samples of the world. A compiler keeps no such key, so nobody can say how often it's used. Doors and other models can have it.
- **`-novanilla`** drops the usual light, and most engines would show the level dark.
- **`-wrnormals`**: the light has the [round edges](#curved-walls) in it already. FTEQW could use the normals for its own moving lights.
- **`-facestyles`**: a face has 4 styles at most. Where there are more, the brightest stay.
- **`-lightgrid_dist`**: the light of the air is measured every 32 units, as is usual there too.
- **`-soft`** blurs each face by itself, which leaves seams between them. `.Sixteen`, `_deviance` and `_sunlight_penumbra` make soft shadows without any.
- **`-lightmap_scale` and `_lightmap_scale`**: `_world_units_per_luxel` does the same for more engines.
