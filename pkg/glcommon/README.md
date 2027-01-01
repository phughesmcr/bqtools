# glcommon

Says what a graphics card has to do for a picture that [render](../render/README.md) has listed: a list of steps, and the numbers that go with them. It calls no card itself. [gles](../gles/README.md) carries the steps out on Linux and Windows with OpenGL ES 3, and [card.js](../../apps/bqweb/card.js) in a web page with WebGL 2. Both use the shaders that are here.

```text
let commands = glcommon.CommandList.new()                              // one for all pictures
renderer.list(world, scene, render.Size { width, height }, mut listing)

commands.begin(width, height)
commands.add(world, listing, area, room)                               // once for each view: where it is, and where it's cut off
commands.finish([(tone, room)])                                        // the parts of the picture, each with its own tone
while commands.supply.next() is .Some(place) { ... }                   // the texels that the card lacks: `commands.supply.take` has the line
for step in commands.blockers { ... }                                  // what lights see, in a texture of `commands.shadow_size`
for step in commands.steps { ... }                                     // which program, how it mixes, where, and which triangles
```

- **It's all plain numbers.** The lists hold whole numbers of four bytes, and a real number is there bit by bit. `world` only comes when it has changed or a program has a new picture. `fresh`, `corners` and `uniforms` come with each picture.
- **Texels come one batch after the other**, and only once, so nobody has to hold all of them. They go into `paint`, which should have `commands.supply.lines` lines. When it gets more, what's in it has to stay.
- **`world`, `fresh` and `paint` are textures of whole numbers**, with 2048 groups of four in a line, because OpenGL ES 3 has no lists that a shader can read freely.
- **The names in the shaders come from the structs of [drawcalls](../drawcalls/README.md).** `Face_dist` is where the distance of a `drawcalls.Face` is. If a shader reads a field that has gone, a test says so, without a driver.
- **Row 0 is the upper one.** For OpenGL it's the lower one, so the picture is drawn upside down, and what `glReadPixels` returns begins with the upper row.
- **Depth goes from 0 to 1**, which takes the extension `EXT_clip_control`. A card without it can't draw this.
- **Shadows need a picture of their own first.** `commands.blockers` draws [what each light sees](../render/README.md#shadows-of-moving-lights), and only its depths count. The shaders read them as `shadows`, a `sampler2D` with the filter `NEAREST` and without a comparison: the shaders compare and blend 16 texels themselves, so that edges are as soft with every driver. If nothing casts a shadow there are no such steps, and nobody has to have the texture.
- **A glow needs small pictures of its own.** With a `Tone.bloom`, some of the last steps don't draw on the screen but on one of `drawcalls.MAX_HALOS` pictures in `SRGB8_ALPHA8`: `Step.to` says on which, and `Step.from` which one to read, both from 1. Without it there are no such steps.
- **A run whose `drawcalls.Shape` has no shader here is left out**, and the rest of the picture is right. At the moment every shape has one.
