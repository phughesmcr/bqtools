[All pages](../README.md) / Mapping

# Walls, water and models in the light

What faces, doors and the world can ask of the light: to shine, never to be dark, to look round, and to throw light back. [Lamps](lamps.md) have a page of their own. Where a key belongs to a `func_detail` or another brush of the world, [bqbsp](../reference/bqbsp.md#files-beside-the-level) leaves it for `bqlight` in `NAME.texinfo.json`, so keep that file beside the level.

## Textures that give light

Lava, slime, a sky or a panel in the ceiling can give light. A lamp with a `_surface` says how. It gives no light where it is. Instead there's a copy of it over each face with that texture, or over each part of up to 128 units of a large one, with all its other keys.

Water, slime and lava only give light on the side of the air. A level can have up to 65536 copies. There's a warning if there would be more, or if no face has the texture.

With a `_surface_radiosity` of 1, the face shines all over, as in Quake II. `light` then says how bright the face itself is, so a large face gives more light than a small one. The colour is `_color`, or the average of the texture, for which Quake and Hexen II need [the game's palette](../reference/bqlight.md#files-of-the-game). `_tex_saturation_boost` in the world makes that colour stronger. `delay`, `wait` and `_surface_offset` don't count. A `_surflight_radiosity` of 1 in the world asks for this from all lamps that don't say 0.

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

## Doors, details and the world

Doors, lifts and the world itself can ask for these:

| Key | |
|---|---|
| `_minlight`, `_minlight_color` | The least light that each place has. A model that only has one of the two takes the other from the world. In Quake it can't have less than the world, and in Quake II it can. In the world, `light` is the same as `_minlight` |
| `_minlight_exclude`, and the same with `2` or `3` | A texture that doesn't get it |
| `_addmin` | With 1 in the world, all least light comes on top of the rest, and also where there's enough |
| `_maxlight` | No sample is brighter than this, with the usual `_range` of 0.5 |
| `_lightignore` | The model gets no light from lamps and suns, only the least light |
| `_shadow` | It throws a shadow on everything |
| `_shadowself`, `_shadowworldonly` | It throws one only on itself, or only on the world |
| `_switchableshadow` | It throws one that a game can switch off, by the style that `bqlight` puts into `switchshadstyle` |
| `_lightcolorscale` | How much of its colour the light on it keeps, from 0 for grey to 1 |
| `_light_twosided` | With 1, light from behind counts too, as it does for water |
| `_dirt` | With -1, it has no dirt |
| `_object_channel_mask` | Which lamps light it. See [Channels](lamps.md#channels) |
| `alpha` | Glass: light comes from both sides, and this share of it is stopped if the model throws a shadow |
| `_light_alpha` | How much of the light its shadow stops, if that's another share than `alpha` |
| `_autominlight`, `_autominlight_target` | See below |
| `origin` | Where the game puts it. That's where it's lit, and where its shadow falls from |

A `func_detail` becomes a part of the world, but these still count for its brushes: `_minlight`, `_minlight_color`, `_maxlight`, `_lightignore`, `_lightcolorscale`, `_light_twosided`, `_dirt`, `_bounce` and `_object_channel_mask`. So does `_minlight` -1, for no least light at all. With `_shadow` -1, [light goes through it](lamps.md#whats-in-the-way), and it throws none back. With `_light_alpha`, it's glass that stops that share of the light, from 0 to 1.

Something that players go through throws a shadow if it has `_shadow` 1, such as the leaves of a tree or a beam in a `func_detail_illusionary`. Water never throws one.

The sides of a closed door are in the wall, and would be black once it opens. So they get the light in the door's middle. `_autominlight` 1 gives that light to all places of the door that have less, and 0 or -1 to none. `_autominlight_target` names an entity that is a better place to measure it.

A switched shadow only stops the light of lamps without a style.

## Curved walls

A round pillar in a level is made of flat sides. With `_phong` the light goes on over the edges as if it were round. The world, a model or a `func_detail` can ask for it:

| Key | |
|---|---|
| `_phong` | With 1, it's smooth over edges of up to 89 degrees |
| `_phong_angle` | Another angle than that |
| `_phong_angle_concave` | The angle for edges that go inwards, if it's not the same |
| `_phong_group` | A number. Light only goes on between faces with the same one |

`_phong` 0 in the world turns all of it off. Both faces at an edge have to ask for its angle, and be of the same model. Water stays flat, and curved walls throw light back as the flat ones that they are.

## Light that walls throw back

Walls, floors and ceilings throw light back, which lights the corners that no lamp shines into. The world asks for it, or [`bqlight --world _bounce=1`](../reference/bqlight.md) for a map that doesn't:

| Key | |
|---|---|
| `_bounce` | How many times light is thrown back, up to 100 |
| `_bouncescale` | How bright it is then, 1 if there's none. For one lamp's light, it's a key of the lamp |
| `_bouncecolorscale` | How much of a wall's own colour the light takes on, from 0 to 1. That needs [the game's palette](../reference/bqlight.md#files-of-the-game) in Quake and Hexen II |
| `_tex_saturation_boost` | How much stronger that colour is, from 0 to 1. Not in Quake II, where all colours are as strong as they get |
| `_bouncelightsubdivision` | How long the parts of a wall are at most, instead of 32 units. Shorter ones are slower and more exact |
| `_bouncestyled` | With 1, light that flickers or can be switched is thrown back too |

A door throws light back if it throws a shadow on everything, and with `_bounce` -1 it never does. Liquids, the sky and textures with holes don't.

[How it's worked out](../../pkg/light/README.md#how-light-bounces) is beside the code.

## Dark corners

Corners are darker than open walls, as if less light found its way there. ericw-tools calls that dirt, and so do the keys. The world asks for it:

| Key | |
|---|---|
| `_dirt`, or `_dirty` | With 1, all light has dirt that doesn't say otherwise |
| `_minlight_dirt`, `_sunlight_dirt`, `_sunlight2_dirt` | The same for the least light, for the suns and for the glow of the sky, above and below. With -1, they have none |
| `_dirtdepth` | How far away things can be and still make a place darker: 128 units if there's none |
| `_dirtscale` | How much of its light a place loses that's closed in on all sides: 1 for all of it |
| `_dirtgain` | Above 1, only tight corners are dark. Below 1, wide ones are too |
| `_dirtangle` | How many degrees places look to the side at most: 88 if there's none |

A lamp can have more or less of it than the rest, or none, with [keys of its own](lamps.md#the-keys-of-a-lamp). Light that walls throw back has it if any light has. The sky and open air close nothing in, and neither does a door, unless it throws a shadow there. Water and the sides of a closed door have no dirt.
