# drawcalls

Says how to draw with a graphics card what [render](../render/README.md) lists of a scene. It calls no card, so the packages that do only need their shaders and the calls: [metal](../metal/README.md) for Metal, and [glcommon](../glcommon/README.md) for OpenGL ES 3 and WebGL 2.

```text
renderer.list(world, scene, render.Size { width, height }, mut listing)

let corners = drawcalls.corners_of(world)                     // once for a world: the lists that its shaders read
let frame = drawcalls.frame_of(world, listing, area, 1)       // once for a picture
for run in listing.runs {
    let call = drawcalls.DrawCall.from_run(run)               // which shaders, what hides what, and which triangles
    let eye = drawcalls.eye_for(listing, run)               // the eye, as this body sees it
    ...
}
```

- **The structs are laid out as in C**, and every part of them takes four bytes, so there are no gaps. The three numbers of a place take twelve bytes, and not sixteen as in some shader languages.
- **Depth is `Eye.nearness` divided by the distance ahead**, from 0 far away to 1. It needs 32-bit floats and a range from 0 to 1, or big levels flicker far away.
- **What stays the same is only read again when it has changed.** `Listing.world_turn` and `Listing.level_turn` go up then.
- **`Supply` knows which texels a card still lacks.** They come in batches from `world.textures.next`, each only once.
- **The picture's alpha says how much of a pixel's light is that of something that shines by itself**, such as fire, lava or a lamp in a texture. `DrawCall.ink` has how each run mixes, for the colour and for that. If `Tone.bloom` isn't 0, this light spreads before a part gets its tone: `spreadings_of(part)` has the steps, each from one small picture to the next. The small pictures should be sRGB, so that a card blends light and not numbers.
- **For tests**, `drawcalls.Trial` has what every card is asked to draw, and what has to come out: `trial.check(seed, 20) { world, order => .. }` calls the block for each picture. `render.random_stage` has the scenes, and `render.drawn_bytes` what they should look like.
