# light

Works out how bright every place on a level's faces is. [bqlight](../../apps/bqlight/README.md) is the command around it. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file. The keys that count are in [Lamps, spotlights and suns](../../docs/mapping/lamps.md) and [Walls, water and models in the light](../../docs/mapping/surfaces.md).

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

A face has a sample of light every 16 texels, or [more](../../docs/reference/bqlight.md#more-for-some-engines). `Options.detail` says how each is measured: `.One` at the sample, `.Four` at four places around it, which softens the edges of shadows, and `.Sixteen` at sixteen. Some of these places lie beyond the face's edge:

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

## How light bounces

If the world has a `_bounce`, every wall is cut into parts. Each part, and at the end each sample, looks around and gets the mean of what it sees:

```text
  ##############################
  #     .  lit part            #     A look ends at the first wall. The tree says on which plane that is,
  #      \   |   .             #     and the walls on that plane which part is there.
  #       \  |  /              #
  #   _    \ | /    _          #     The ways lie closer together straight ahead, as light from there
  #     `-. \|/ .-'            #     counts more. So every way counts the same, and the light of a sample
  ##########sample##############     is the mean of what it sees.
```

A part looks along 64 ways and a sample along 128. [The comparison](../../docs/developing/light-compared.md#bounces) says how close that comes.

## Light

The light of all lamps is added up, and then multiplied by [the world's `_range`](../../docs/mapping/lamps.md#all-lamps-of-a-level). A face has a layer of samples for each style that shines on it, and at most four. If there are more, those that give the most light stay, and `Crowded` says how many faces that is. In a `.lit` file, a sample that's too bright for a byte gets darker in all three colours, so that it keeps its colour.

## What a level can have besides

`Options` says what else goes into a level, such as finer samples or the light of the air. [bqlight](../../docs/reference/bqlight.md#more-for-some-engines) lists the extra lumps for that, and which engines read them. It also takes what isn't in the level: `pictures` and `palette` for the colours of walls, `glows` for Half-Life's textures that shine, and `wishes` for what single brushes ask for, as [bsp](../bsp/README.md#extended-texinfo) reads it. `find_warnings` says which keys do nothing.

## Big levels

In a level with thousands of lamps, two things save most of the time. A lamp with `delay` 1, 2 or 5 is left out where it gives less than `Options.gate`, which is 0.1 of 255. And `skip_unseen` leaves out lamps that the level's visibility table says a face can't see. [The comparison](../../docs/developing/light-compared.md#time) has the times.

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

Against ericw-tools, in most levels over 90% of the samples are at most 4 of 255 apart, without bounces. [The comparison](../../docs/developing/light-compared.md#with-ericw-tools) has the tables.

What ericw-tools has and we don't is [on a page for its users](../../docs/mapping/from-ericw-tools.md#keys-that-do-nothing).
