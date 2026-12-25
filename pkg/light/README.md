# light

Works out how bright every place on a level's faces is, for lighting tools. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file.

```text
let tree = light.Tree.from_level(level)                // what stops light
let grid = light.Grid.from_face(level, face, .Four)?   // the places on a face, or `None` if it has no light
grid.leave_walls(tree)
tree.find_shadows(lamp, grid.places, mut hidden)       // which of them the lamp can't reach
```

| File | |
|---|---|
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [tree.blood](tree.blood) | What stops light, and which places a lamp can't reach |
| [testing/](testing/room_tests.blood) | Small rooms for the tests, and shadows worked out the long way to compare with |

## Places

A face has a sample of light every 16 texels, or as many as the level's block `LMSHIFT` says. This measures the light one unit in front of the face, as id's `light` does, and at the same places. `.One` measures it at the sample. `.Four` measures it at four places and takes their average, which softens the edges of shadows. That is `light -extra`, which Quake's own levels were made with.

Samples cover a little more than their face, so some of the places are in a wall. `leave_walls` moves those towards the middle of the face, in up to five steps, as id's `light` does.

## Shadows

A place is dark if there's something solid on the way to the lamp. Water, slime, lava and sky let light through. Only the world throws shadows, not doors or other models.

The way to look is down the level's own tree. All ways to a face start at the same lamp, so four of them go down together, and they start at the smallest part of the tree that holds the lamp and the face. The tests compare that with a slow way, on trees made up at random: cut the line at every plane of the level, and look up what is in each piece.
