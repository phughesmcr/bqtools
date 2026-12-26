# strokes

Says how to draw with a graphics card what [render](../render/README.md) lists of a scene. It's the same for every card and calls none, so the packages that do only need their shaders and the calls: [card](../card/README.md) is the one for Metal, and [reel](../reel/README.md) the one for OpenGL ES 3 and WebGL 2.

```text
renderer.list(world, scene, width, height, mut listing)

let corners = strokes.corners_of(world)                     // once for a world: the lists that its shaders read
let frame = strokes.frame_of(world, listing, area, 1)       // once for a picture
for run in listing.runs {
    let stroke = strokes.Stroke.of(run)              // which shaders, what hides what, and which triangles
    let stand = strokes.stand_for(listing, run)             // the eye, as this body sees it
    ...
}
```

| File | |
|---|---|
| [strokes.blood](strokes.blood) | `Stroke`: how to draw a run of a listing |
| [numbers.blood](numbers.blood) | What shaders read, as structs, and what of a world goes there |
| [words.blood](words.blood) | `Words`: turns such a struct into whole numbers of four bytes, for shaders that have no structs |

- **The structs are laid out as in C**, and every part of them takes four bytes, so there are no gaps. Three numbers of a place take twelve bytes and not sixteen, as they would in some languages for shaders.
- **Depth is `Stand.nearness` divided by the distance ahead**, from 0 far away to 1. What is nearer has more. That needs 32-bit floats and a range from 0 to 1, or big levels flicker far away.
- **What stays the same is only read again when it has changed.** `Listing.world_turn` and `Listing.level_turn` go up then.
- **`strokes.count_others`** is for tests: how many pixels of two pictures aren't about the same. `strokes.count_strange` leaves out those that only rounding decides. `render.random_stage` has scenes for that, and `render.drawn_bytes` what they should look like.
