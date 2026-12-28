[All pages](../README.md) / Mapping

# Lamps, spotlights and suns

The keys that a lamp can have, and what stops its light. [bqlight](../reference/bqlight.md) reads them. They are ericw-tools', but for `light`, `style`, `targetname`, `target` and `angle`, which id's `light` knows too. A key that starts with `_` also counts without it.

## The keys of a lamp

Every entity whose class starts with `light` is a lamp, and so is any other with a `light` of its own, but for the world and models. These keys count:

| Key | |
|---|---|
| `light`, `_light` | How bright it is. The default is 300. 0 gives no light, except in Quake II and Half-Life, where it's as if there were no number. A number below zero takes light away |
| `wait` | How many units each unit of distance counts for |
| `delay` | How it fades: 0 evenly, 1 by the distance, 2 by its square, 3 not at all, 4 as the least light that a place has, 5 like 2 but not brighter close by |
| `_color` | Red, green and blue, up to 1 or up to 255. They can also come first in `light`, before how bright it is |
| `style` | The light style that makes it flicker |
| `targetname` | The name that switches it. Each name gets a style, from 32 to 63, or as the world's `_compilerstyle_start` and `_compilerstyle_max` say |
| `target` | Makes it a spotlight that shines at the entity of that name |
| `mangle` | Makes it a spotlight, by yaw and pitch, if it has no target |
| `angle`, `_softangle` | How wide a spotlight is, and the part in its middle that has the full light |
| `_anglescale` | How much darker a face gets as it turns away. The default is the world's, or 0.5 |
| `_falloff` | How far away a lamp with `delay` 0 has faded to nothing, instead of `wait`. With `_spotlightautofalloff` 1 in the world, spotlights do so just behind their `target` |
| `_deviance` | How far its light reaches from its middle, in units, which makes the edges of shadows soft |
| `_samples` | How many small lamps stand for one with `_deviance`: 16 if there's none, and up to 256 |
| `_dirt`, `_dirtscale`, `_dirtgain` | How much darker its light is in corners, if not as the world says. See [Dirt](surfaces.md#dark-corners) |
| `_dirt_off_radius`, `_dirt_on_radius` | Closer to the lamp than the first there's no dirt, and from the second on there's all of it |
| `_nostaticlight` | Makes it give no light at all |
| `_light_channel_mask`, `_shadow_channel_mask` | What it lights, and what's in its way. See [Channels](#channels) |
| `_switchableshadow_target` | The name of a model whose shadow goes on and off with the lamp's style. The lamp gives no light itself |
| `_surface` | A texture whose faces [give light](surfaces.md#textures-that-give-light) as this lamp would |
| `_surface_radiosity` | With 1, those faces shine all over |
| `_project_texture` | A texture that the lamp [throws on the walls](#a-lamp-that-throws-a-picture) |
| `_surface_offset` | How far in front of the face that light comes from, instead of 2 units |
| `_surface_spotlight` | With 1, it shines like a spotlight away from the face |

A lamp that's right on a wall, or no more than 2 units deep in it, shines from beside it, unless it has a `_nonudge` of 1.

A lamp with `delay` 4 has no direction, as in ericw-tools: `target`, `mangle` and `_surface_spotlight` do nothing to it.

With `delay` 0 or 4, each small lamp of one with `_deviance` is as bright as the whole, as in ericw-tools, so set the light by `_samples`.

## Suns

A sun shines the same way everywhere, on each place from which the first thing in its way is the sky. These are keys of the world:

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

## A lamp that throws a picture

A lamp with a `_project_texture` throws that texture on the walls, like a slide projector. The picture's middle is where the lamp's `_project_mangle`, `mangle`, `target` or `angles` point, the first of these that's there, and its longer side is `_project_fov` degrees wide, or 90. The colours are multiplied by the lamp's own and by 2. The lamp is a spotlight as well, if it has a `mangle` or a `target`, so the picture is cut off where the cone ends. The texture has to be in the level, and the colours are those of [the game's palette](../reference/bqlight.md#files-of-the-game). Without them, the lamp shines without a picture, and there's a warning.

## What's in the way

A place is dark if there's something solid on the way to the lamp. Water, slime and lava let light through, and the sky doesn't. Doors and other models throw shadows only if they [ask for it](surfaces.md#doors-details-and-the-world).

A fence is a face whose texture's name starts with `{`. Colour 255 is a hole in it, and lets light through. Glass with a `_light_alpha` stops that share of the light, and gives the rest its colour.

### Channels

You can light a thing by itself, or let a lamp shine through a wall. For that there are 32 channels, and three keys that name some of them, as the sum of 1, 2, 4 and so on:

| Key | Of | |
|---|---|---|
| `_object_channel_mask` | A model or a `func_detail` | The channels that it's in: 1 if there's none |
| `_light_channel_mask` | A lamp | It only lights what's in one of these: 1 if there's none |
| `_shadow_channel_mask` | A lamp | Only what's in one of these is in the way of its light. If there's none, it's what the lamp lights |

So with `_object_channel_mask` 2, a statue is black until a lamp with `_light_channel_mask` 2 shines on it, which lights nothing else and goes through the walls of the world. With 3, a lamp or a statue is in both.

What isn't in channel 1 alone throws a shadow without a `_shadow`, throws no light back, and is only darker in corners with things that share a channel with it. Suns, and the light that walls throw back, are always in channel 1.

## All lamps of a level

These keys of the world count for all light:

| Key | |
|---|---|
| `_dist` | Above 1, all lamps fade sooner |
| `_range` | All light is added up and then multiplied by this: 0.5 if there's none, as in id's `light` |
| `_gamma` | Above 1, the dark parts get brighter |

A face can have light in four styles at most. If there are more, those that give the most light stay, and a warning says how many faces that is.

## Go on

- [Walls, water and models in the light](surfaces.md): textures that shine, least light, light that walls throw back, dark corners
- [Light in Quake II and Half-Life](light-in-other-games.md)
- [What bqlight does differently](../../pkg/light/README.md#differences) from the tools of id and ericw
