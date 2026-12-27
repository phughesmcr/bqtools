# light

Works out how bright every place on a level's faces is. [bqlight](../../apps/bqlight/README.md) is the command around it. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file. Mappers will want the keys: [lamps](#lamps), [surfaces](#surfaces), [suns](#suns), [models](#models), [curved walls](#curved-walls), [bounces](#bounces) and [dirt](#dirt).

```text
let lit = light.light_level(mut level, light.Options { detail: .Four })?
lit.colours   // for `bsp.lit_bytes`, if a lamp has a colour
lit.warnings  // what the mapper asked for and doesn't get
```

That lights the level's faces on all cores, and the result is the same on any number of them. `colours_in_place` leaves the level as it is and only makes colours for a `.lit` file. A tool that wants to light single faces, or to share out the work itself, takes these steps:

```text
let entities = bsp.read_entities(level.entity_text()).list
light.number_styles(mut entities)                         // a style for each group of lamps that a game can switch
let scene = light.Scene.new(level, entities, options)     // the lamps, and what stops their light
scene.skip_unseen(level)                                  // optional: leaves out lamps by the level's visibility
scene.bounce_light(level)                                 // what the walls throw back, if the world asks for it
let face = scene.light_face(level, i)                     // red, green and blue for every sample, before they are bytes
let colours = light.put_light(mut level, faces, options)?
```

## Places

A face has a sample of light every 16 texels, or [more](#more-for-some-engines). `Options.detail` says how each is measured: `.One` at the sample, `.Four` at four places around it, which softens the edges of shadows, and `.Sixteen` at sixteen. Some of these places lie beyond the face's edge:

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

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime and lava let light through, and the sky doesn't. Doors and other models throw shadows only if they [ask for it](#models).

A fence is a face whose texture's name starts with `{`. Colour 255 is a hole in it, and lets light through. Glass with a `_light_alpha` stops that share of the light, and gives the rest its colour if `Options.palette` has the colours.

### Channels

A mapper can light a thing by itself, or let a lamp shine through a wall. For that there are 32 channels, and three keys that name some of them, as the sum of 1, 2, 4 and so on:

| Key | Of | |
|---|---|---|
| `_object_channel_mask` | A model or a `func_detail` | The channels that it's in: 1 if there's none |
| `_light_channel_mask` | A lamp | It only lights what's in one of these: 1 if there's none |
| `_shadow_channel_mask` | A lamp | Only what's in one of these is in the way of its light. If there's none, it's what the lamp lights |

So with `_object_channel_mask` 2, a statue is black until a lamp with `_light_channel_mask` 2 shines on it, which lights nothing else and goes through the walls of the world. With 3, a lamp or a statue is in both.

The keys are ericw-tools'. What isn't in channel 1 alone throws a shadow without a `_shadow`, throws no light back, and is only darker in corners with things that share a channel with it. Suns, and the light that walls throw back, are always in channel 1.

## Lamps

Every entity whose class starts with `light` is a lamp, and so is any other with a `light` of its own, but for the world and models. These keys count:

| Key | |
|---|---|
| `light`, `_light` | How bright it is. The default is 300. 0 gives no light, and a number below zero takes light away |
| `wait` | How many units each unit of distance counts for |
| `delay` | How it fades: 0 evenly, 1 by the distance, 2 by its square, 3 not at all, 4 as the least light that a place has, 5 like 2 but not brighter close by |
| `_color` | Red, green and blue, up to 1 or up to 255. They can also come first in `light`, before how bright it is |
| `style` | The light style that makes it flicker |
| `targetname` | The name that switches it. `number_styles` gives each name a style, from 32 to 63, or as the world's `_compilerstyle_start` and `_compilerstyle_max` say |
| `target` | Makes it a spotlight that shines at the entity of that name |
| `mangle` | Makes it a spotlight, by yaw and pitch, if it has no target |
| `angle`, `_softangle` | How wide a spotlight is, and the part in its middle that has the full light |
| `_anglescale` | How much darker a face gets as it turns away. The default is the world's, or 0.5 |
| `_falloff` | How far away a lamp with `delay` 0 has faded to nothing, instead of `wait`. With `_spotlightautofalloff` 1 in the world, spotlights do so just behind their `target` |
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

A lamp that's right on a wall, or no more than 2 units deep in it, shines from beside it, unless it has a `_nonudge` of 1.

With `delay` 0 or 4, each small lamp of one with `_deviance` is as bright as the whole, as in ericw-tools, so set the light by `_samples`. In the world, `_dist` makes all lamps fade sooner.

id's `light` knows `light`, `style`, `targetname`, `target` and `angle`. The other keys are ericw-tools'. A key that starts with `_` also counts without it.

## Surfaces

Lava, slime, a sky or a panel in the ceiling can give light. A lamp with a `_surface` says how. It gives no light where it is. Instead there's a copy of it over each face with that texture, or over each part of up to 128 units of a large one, with all its other keys.

Water, slime and lava only give light on the side of the air. A level can have up to 65536 copies. `find_warnings` says if there would be more, or if no face has the texture.

With a `_surface_radiosity` of 1, the face shines all over, as in Quake II. `light` then says how bright the face itself is, so a large face gives more light than a small one. The colour is `_color`, or the average of the texture, which needs `Options.palette` in Quake and Hexen II. `_tex_saturation_boost` in the world makes that colour stronger. `delay`, `wait` and `_surface_offset` don't count. A `_surflight_radiosity` of 1 in the world asks for this from all lamps that don't say 0.

These keys change the light of faces that shine all over, in every game:

| Key | Of | |
|---|---|---|
| `_surflightscale`, `_surflightskyscale` | The world | How much more they give to others, and how much more the sky does. Without the key it's 1, or 0.65 in Quake II, where the numbers are smaller |
| `_surflight_minlight_scale` | The world, a lamp, a brush | How much more they have themselves. The world's only counts if neither of the others is there |
| `_surflight_group` | A lamp, a brush | A number. A lamp with a `_surface` only counts for brushes with the same |
| `_surflight_color` | A brush | Another colour than the lamp's or the texture's |
| `_sky_surface`, or `_sun_surface` | The world | The colour of a sky that shines, if neither its lamp nor its brush has one |
| `_surflight_atten` | The world, a brush | How many units each unit of distance counts for, as `wait` does for lamps. 2 ends their light at half the distance |
| `_surflight_style` | A brush | The light style that makes them flicker |
| `_surflight_targetname` | A brush | The `targetname` of a lamp. What switches that lamp switches them too |
| `_surflight_rescale` | A brush | With 0, what's beside a face gets less of its light and what's in front as much as before. That's usual in Quake II and Half-Life, where 1 turns it off |

The keys of a brush need [`Options.wishes`](#models).

## Pictures

A lamp with a `_project_texture` throws that texture on the walls, like a slide projector. The picture's middle is where the lamp's `_project_mangle`, `mangle`, `target` or `angles` point, the first of these that's there, and its longer side is `_project_fov` degrees wide, or 90. The colours are multiplied by the lamp's own and by 2. The lamp is a spotlight as well, if it has a `mangle` or a `target`, so the picture is cut off where the cone ends. The texture has to be in the level, and colours need `Options.palette`. `NoPicture` counts the lamps that miss either, which shine without a picture.

## Suns

A sun shines the same way everywhere, on each place from which the first thing in its way is the sky. The world has ericw-tools' keys for it:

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


## Other games

A level is lit as its own game's tool does it. Hexen II is as Quake. In Quake II and Half-Life the default `_anglescale` is 1, and walls throw light back up to 8 times unless the world has a `_bounce`. All keys on this page count in every game, and these in one:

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

Quake II's levels have only the names of their textures, and Half-Life's can leave the pictures in a WAD. `Options.pictures` takes them, and `Options.palette` the 256 colours of Quake II's. Without pictures all is grey, and fences have no holes. In both games the level itself has the light's colours, so `Lit.colours` is empty.

## Models

Doors, lifts and the world itself can ask for these, with ericw-tools' keys:

| Key | |
|---|---|
| `_minlight`, `_minlight_color` | The least light that each place has. A model that only has one of the two takes the other from the world. In Quake it can't have less than the world, and in Quake II it can. In the world, `light` is the same as `_minlight` |
| `_minlight_exclude`, and the same with `2` or `3` | A texture that doesn't get it |
| `_addmin` | With 1 in the world, all least light comes on top of the rest, and also where there's enough |
| `_maxlight` | No sample is brighter than this, with the usual `_range` of 0.5 |
| `_lightignore` | The model gets no light from lamps and suns, only the least light |
| `_shadow` | It throws a shadow on everything |
| `_shadowself`, `_shadowworldonly` | It throws one only on itself, or only on the world |
| `_switchableshadow` | It throws one that a game can switch off. `number_styles` puts the style for that into `switchshadstyle` |
| `_lightcolorscale` | How much of its colour the light on it keeps, from 0 for grey to 1 |
| `_light_twosided` | With 1, light from behind counts too, as it does for water |
| `_dirt` | With -1, it has no dirt |
| `_object_channel_mask` | Which lamps light it. See [Channels](#channels) |
| `alpha` | Glass: light comes from both sides, and this share of it is stopped if the model throws a shadow |
| `_light_alpha` | How much of the light its shadow stops, if that's another share than `alpha` |
| `_autominlight`, `_autominlight_target` | See below |
| `origin` | Where the game puts it. That's where it's lit, and where its shadow falls from |

A `func_detail` becomes a part of the world, and the level loses its keys. [bqbsp](../../apps/bqbsp/README.md) and ericw-tools' `qbsp` write them into a file beside the level, `NAME.texinfo.json`. [bsp](../bsp/README.md#wishes) reads it, and `Options.wishes` takes it. Then these count for each such brush: `_minlight`, `_minlight_color`, `_maxlight`, `_lightignore`, `_lightcolorscale`, `_light_twosided`, `_dirt`, `_bounce` and `_object_channel_mask`. So does `_minlight` -1, for no least light at all. With `_shadow` -1, [light goes through it](#shadows), and it throws none back. With `_light_alpha`, it's glass that stops that share of the light, from 0 to 1.

Something that players go through throws a shadow if it has `_shadow` 1, such as the leaves of a tree or a beam in a `func_detail_illusionary`. That needs the file too. Water never throws one.

The sides of a closed door are in the wall, and would be black once it opens. So they get the light in the door's middle. `_autominlight` 1 gives that light to all places of the door that have less, and 0 or -1 to none. `_autominlight_target` names an entity that is a better place to measure it.

A switched shadow only stops the light of lamps without a style.

## Curved walls

A round pillar in a level is made of flat sides. With ericw-tools' `_phong` the light goes on over the edges as if it were round. The world, a model or a `func_detail` can ask for it:

| Key | |
|---|---|
| `_phong` | With 1, it's smooth over edges of up to 89 degrees |
| `_phong_angle` | Another angle than that |
| `_phong_angle_concave` | The angle for edges that go inwards, if it's not the same |
| `_phong_group` | A number. Light only goes on between faces with the same one |

For a `func_detail`, and for the last two keys, [`Options.wishes`](#models) has to be there. `_phong` 0 in the world turns all of it off. Both faces at an edge have to ask for its angle, and be of the same model. Water stays flat, and curved walls throw light back as the flat ones that they are.

## Bounces

Walls, floors and ceilings throw light back, which lights the corners that no lamp shines into. The world asks for it with ericw-tools' keys, or `Options.world` with the same ones:

| Key | |
|---|---|
| `_bounce` | How many times light is thrown back, up to 100 |
| `_bouncescale` | How bright it is then, 1 if there's none. For one lamp's light, it's a key of the lamp |
| `_bouncecolorscale` | How much of a wall's own colour the light takes on, from 0 to 1. That needs `Options.palette` |
| `_tex_saturation_boost` | How much stronger that colour is, from 0 to 1. Not in Quake II, where all colours are as strong as they get |
| `_bouncelightsubdivision` | How long the parts of a wall are at most, instead of 32 units. Shorter ones are slower and more exact |
| `_bouncestyled` | With 1, light that flickers or can be switched is thrown back too |

A door throws light back if it throws a shadow on everything, and with `_bounce` -1 it never does. Liquids, the sky and textures with holes don't.

Every wall is cut into parts for this. Each part, and at the end each sample, looks around and gets the mean of what it sees:

```text
  ##############################
  #     .  lit part            #     A look ends at the first wall. The tree says on which plane that is,
  #      \   |   .             #     and the walls on that plane which part is there.
  #       \  |  /              #
  #   _    \ | /    _          #     The ways lie closer together straight ahead, as light from there
  #     `-. \|/ .-'            #     counts more. So every way counts the same, and the light of a sample
  ##########sample##############     is the mean of what it sees.
```

A part looks along 64 ways and a sample along 128. [COMPARED.md](COMPARED.md#bounces) says how close that comes.

## Dirt

Corners are darker than open walls, as if less light found its way there. The world asks for it with ericw-tools' keys:

| Key | |
|---|---|
| `_dirt`, or `_dirty` | With 1, all light has dirt that doesn't say otherwise |
| `_minlight_dirt`, `_sunlight_dirt`, `_sunlight2_dirt` | The same for the least light, for the suns and for the glow of the sky, above and below. With -1, they have none |
| `_dirtdepth` | How far away things can be and still make a place darker: 128 units if there's none |
| `_dirtscale` | How much of its light a place loses that's closed in on all sides: 1 for all of it |
| `_dirtgain` | Above 1, only tight corners are dark. Below 1, wide ones are too |
| `_dirtangle` | How many degrees places look to the side at most: 88 if there's none |

A lamp can have more or less of it than the rest, or none, with [keys of its own](#lamps). Light that walls throw back has it if any light has. The sky and open air close nothing in, and neither does a door, unless it throws a shadow there. Water and the sides of a closed door have no dirt.

## Light

The light of all lamps is added up, and then multiplied by the world's `_range`. The default is 0.5, as in id's `light`. After that, a `_gamma` above 1 in the world makes the dark parts brighter.

A face has a layer of samples for each style that shines on it, and at most four. If there are more, those that give the most light stay, and `Crowded` says how many faces that is. In a `.lit` file, a sample that's too bright for a byte gets darker in all three colours, so that it keeps its colour.

## More for some engines

A level can have blocks at its end that some engines read, and the others skip. The level still has all of its usual light:

| Block | What it's for | Who asks for it | Engines |
|---|---|---|---|
| `DECOUPLED_LM` | Samples every few units of the level, however the texture is stretched | `Options.sample_units`, or `_world_units_per_luxel` in the world or a model | FTEQW, QSS, ezQuake |
| `LMSHIFT`, `LMOFFSET` | Samples every 8, 4 or 2 texels | `_lmscale` in a map, for `qbsp` of ericw-tools, which writes `LMSHIFT` | FTEQW, QSS |
| `LIGHTGRID_OCTREE` | The light of the air | `Options.has_air` | FTEQW, QSS |
| `LIGHTING_E5BGR9` | Light that can be brighter than white | `Options.has_bright` | FTEQW, QSS, ezQuake, and [render](../render/README.md#light) |
| `RGBLIGHTING` | The colours that are in a `.lit` file otherwise, if there are any | `Options.has_colours` | FTEQW, QSS, ezQuake |
| `LIGHTINGDIR` | Which way the light comes from, for textures with bumps | `Options.has_ways` | FTEQW, and [render](../render/README.md#reliefs) |

Ironwail, vkQuake and DarkPlaces read none of these.

- **Finer samples** come at most 64 to a side of a face, as ezQuake has no room for more. On a large face they are further apart.
- **The light of the air** is for monsters and weapons, which are as bright as the floor below them otherwise. It's measured every 32 units.
- **Light brighter than white** goes up to 65408 instead of 255. There must be no `.lit` file beside it, as engines take that first. Other engines show the level without colours.
- **Where light comes from** can also go into a `.lux` file beside the level, which FTEQW reads. DarkPlaces wants that under the name `.dlit`.

## Big levels

In a level with thousands of lamps, two things save most of the time. A lamp with `delay` 1, 2 or 5 is left out where it gives less than `Options.gate`, which is 0.1 of 255. And `skip_unseen` leaves out lamps that the level's visibility table says a face can't see. [COMPARED.md](COMPARED.md#time) has the times.

## Differences

`Options.standard` chooses between two ways, and so does `bqlight --std=light`. `.Bqlight` is the default. `.Light` does what id's `light -extra` did. How bright a lamp is, how it fades and how it lights a slanted face are the same in both, since mappers have set their lamps by it.

`.Bqlight` differs from id's `light` here:

- **Shadows** are where they belong. id's light is 4 texels off, along both axes of the texture.
- **Places in a wall** don't count, or go to the nearest place on the face. id's move towards its middle, which leaves seams.
- **More than four styles on a face:** the brightest stay, not the first in the level's list.
- **The sky** stops the light of lamps, as in ericw-tools, so they don't shine over walls.
- **Faces with the texture `trigger`** have no light, as games hide them.

It differs from ericw-tools here:

- **Bounced light** comes from what each sample sees. There, each face is one lamp in its middle, so the floor right beside a bright wall is too dark. `_bouncestyled` is off by default, as in its code, though its manual says on.
- **A lamp's `_bouncescale`** counts. ericw-tools' manual has it, but its code ignores it.
- **Dirt** has no grain, and `_dirtmode` does nothing: there's only one way.
- **The sides of a closed door** have no dirt, as a player only sees them once it's open.
- **Soft suns and lamps with `_deviance`** shine from places that are spread evenly, not by chance, and never from inside a wall.
- **Glass behind glass** stops its share too. There, only one of the two counts.
- **Any entity with a `light`** shines, as in id's. There, only those whose class starts with `light` do.
- **A lamp just inside a wall** shines from beside it, whatever channels it has.
- **Curved walls** have no seam where more than two faces meet, and a pillar's flat sides throw no shadow on themselves. `_phong_angle_concave` works without `_phong`.
- **The light of the air** is that of the brightest side. There, all lamps are added up, so a monster can be brighter than any wall.
- **`_world_units_per_luxel`** counts without an option on the command line.
- **`LIGHTINGDIR`** counts bounced light too, and light from behind water or glass counts as if it were in front.
- **Quake II and Half-Life** are as bright as from the games' own tools. ericw-tools lights Half-Life as Quake, and makes slanted walls and shining faces in Quake II differ from the game.

It differs from Quake II's `qrad3` and Half-Life's `qrad` here:

- **Bright light** goes up to 255. `qrad3` stops at 196, which leaves flat spots under lamps. A `_maxlight` of 1.53 in the world does the same.
- **Black** is black. `qrad3` makes no sample darker than 1.
- **Half-Life's light bounces up to 8 times.** `qrad` does it once. A `_bounce` of 1 in the world does the same.
- **Water lets light through** in Half-Life's levels too.
- **The sun shines wherever the sky can be seen.** In Half-Life's levels, a place also has to be in sight of a `light_environment`.

## Is it right?

All 38 of Quake's levels, lit again with `.Light` and `.Four`, come out nearly as id's own tool left them in 1996: 98.9% to 99.9% of the samples are equal. With your own copy of the game, [bqlight](../../apps/bqlight/README.md) shows it:

```bash
./bqlight id1/pak0.pak:maps/e1m1.bsp --std=light --extra -o /tmp/e1m1.bsp
./bqlight compare id1/pak0.pak:maps/e1m1.bsp /tmp/e1m1.bsp
```

Against ericw-tools, in most levels over 90% of the samples are at most 4 of 255 apart, without bounces. [COMPARED.md](COMPARED.md#with-ericw-tools) has the tables.

## What isn't there yet

These keys of ericw-tools do nothing here, and `find_warnings` names them. We searched the entities of 468 levels and found none that needs one:

- **`_surflightskydist` and `_surflightsubdivision`**, about faces that shine
- **`_minlight_mottle`**, which puts grain into the least light, **and `_bleed`**

These are left out on purpose:

- **`_world_units_per_luxel` for a single `func_detail`**: compilers don't keep that key. Doors and other models can have it.
- **`-novanilla`** drops the usual light, and most engines would show the level dark.
- **`-wrnormals`**: the light has the [round edges](#curved-walls) in it already.
- **`-facestyles`**: a face has 4 styles at most.
- **`-lightgrid_dist`**: the light of the air is measured every 32 units.
- **`-soft`** blurs each face by itself, which leaves seams. `.Sixteen`, `_deviance` and `_sunlight_penumbra` make soft shadows without any.
- **`-lightmap_scale` and `_lightmap_scale`**: `_world_units_per_luxel` does the same for more engines.
