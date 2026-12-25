# light

Works out how bright every place on a level's faces is, for lighting tools. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file.

```text
let entities = bsp.read_entities(level.entity_text()).list
light.number_styles(mut entities)                      // a style for each group of lamps that a game can switch
let lamps = light.read_lamps(entities)
let tree = light.Tree.from_level(level)                // what stops light
let grid = light.Grid.from_face(level, face, .Four)?   // the places on a face, or `None` if it has no light
grid.leave_walls(tree)
tree.find_shadows(lamps[0].place, grid.places, mut hidden)       // which of them the lamp can't reach
```

| File | |
|---|---|
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [tree.blood](tree.blood) | What stops light, and which places a lamp can't reach |
| [lamps.blood](lamps.blood) | The entities that give light, and how they fade with distance |
| [values.blood](values.blood) | Numbers, colours and angles, as mappers write them |
| [styles.blood](styles.blood) | A light style for each group of lamps that a game can switch |
| [warnings.blood](warnings.blood) | What a mapper asked for and doesn't get |
| [testing/](testing/room_tests.blood) | Small rooms for the tests, and shadows worked out the long way to compare with |

## Places

A face has a sample of light every 16 texels, or as many as the level's block `LMSHIFT` says. This measures the light one unit in front of the face, as id's `light` does, and at the same places. `.One` measures it at the sample. `.Four` measures it at four places and takes their average, which softens the edges of shadows. That is `light -extra`, which Quake's own levels were made with.

Samples cover a little more than their face, so some of the places are in a wall. `leave_walls` moves those towards the middle of the face, in up to five steps, as id's `light` does.

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime, lava and sky let light through. Only the world throws shadows, not doors or other models.

The way to look is down the level's own tree. All ways to a face start at the same lamp, so four of them go down together, and they start at the smallest part of the tree that holds the lamp and the face. The tests compare that with a slow way, on trees made up at random: cut the line at every plane of the level, and look up what is in each piece.

## Lamps

Every entity whose class starts with `light` is a lamp. These keys count:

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
