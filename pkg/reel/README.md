# reel

Says what a graphics card has to do for a picture that [render](../render/README.md) has listed: a list of steps, and the numbers that go with them. It calls no card. Whoever has one goes through the steps from the first to the last, and needn't know what a level is.

```text
let reel = reel.Reel.new()                                  // one for all pictures
renderer.list(world, scene, width, height, mut listing)

reel.begin(width, height)
reel.add(world, listing, area, room)                        // once for each view: where it is, and where it's cut off
reel.finish([(tone, room)])                                 // the parts of the picture, each with its own tone
for step in reel.steps { ... }                              // which program, how it mixes, where, and which triangles
```

There are two that do this so far. [gles](../gles/README.md) is for Linux, with OpenGL ES 3, and [card.js](../../apps/bqweb/card.js) of bqweb does it in a web page, with WebGL 2. Both have the same language for shaders, so there's one set of them.

| File | |
|---|---|
| [reel.blood](reel.blood) | `Reel` and `Step` |
| [shaders.blood](shaders.blood) | The shaders, in GLSL ES 3.00 |

- **It's all plain numbers.** `strokes` says how each run of a listing is drawn and has the structs for the shaders. Here they become lists of whole numbers of four bytes: `world`, which only comes when it has changed or a program has a new picture, and `fresh`, `corners` and `uniforms` for each picture. A real number is there bit by bit.
- **OpenGL ES 3 has no lists that a shader could read as it likes**, so `world` and `fresh` are textures of whole numbers with 2048 groups of four in a line. The shaders take every texel, sample of light and corner out of those, and do with them what the renderer does.
- **The names in the shaders come from the structs.** `Plate_dist` is where the distance of a `strokes.Plate` is. If a struct changes, they follow. If a part has gone that a shader reads, a test says so on every system, without a driver.
- **Row 0 is the upper one.** For OpenGL it's the lower one, so all is drawn upside down, and what `glReadPixels` returns begins with the upper row.
- **Depth has to go from 0 to 1**, which takes the extension `EXT_clip_control`. A card without it can't draw this.

## What it draws more simply than Metal

The shaders follow those of [card](../card/README.md), which are often a step ahead. Until there's one here for a new `strokes.Shape`, such runs are left out, and the rest of the picture is as it should be.

| What | Here |
|---|---|
| Everything that `strokes.Shape` has at the moment | The same |
