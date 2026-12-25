# light

Works out how bright every place on a level's faces is, for lighting tools. It takes a level, as [bsp](../bsp/README.md) has it, and never touches a file.

```text
let grid = light.Grid.from_face(level, face, .Four)?   // the places on a face, or `None` if it has no light
grid.places                                            // row by row
```

| File | |
|---|---|
| [surface.blood](surface.blood) | A face's plane, and where the texels of its texture are in the level |
| [grid.blood](grid.blood) | The places on a face where its light is measured |
| [testing/](testing/room_tests.blood) | Small rooms for the tests |

## Places

A face has a sample of light every 16 texels, or as many as the level's block `LMSHIFT` says. This measures the light one unit in front of the face, as id's `light` does, and at the same places. `.One` measures it at the sample. `.Four` measures it at four places and takes their average, which softens the edges of shadows. That is `light -extra`, which Quake's own levels were made with.
