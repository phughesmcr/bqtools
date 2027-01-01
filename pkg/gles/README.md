# gles

Draws with the graphics card, on Linux and Windows, what [render](../render/README.md) draws in software, with OpenGL ES 3. It takes the same `World` and the same listing as [metal](../metal/README.md), which does this on a Mac.

**It has drawn on Windows 11 and through WSL with an RTX 4090 and the graphics of a Ryzen 9900X, and with llvmpipe, Mesa's software driver.** On Windows all comparisons with `render` came out right on both. Nobody has tried it on a Linux desktop with a card, so if you have one, please tell us how it does. On the 4090 it's faster than `render` with smooth textures and at 4K. The graphics of the Ryzen are slower than its cores: Horde had 36 pictures a second in a window and 10 on the full screen, where `render` had the 60 that the display shows. Without a card, `render` is the faster of the two as well. With Mesa's driver for WSL most tests of this package hang, though the game didn't.

```text
let card = gles.Card.open()?                                // fails where there's no card that it can use
defer gles.Card.close(move card)
let listing = render.Listing.new()                          // one for all frames
let bytes: Vec<u8> = []

let size = render.Size { width, height }
renderer.list(world, scene, size, mut listing)              // what is in the picture
let whole = render.Area.whole(size)
card.begin(width, height)
card.add(world, listing, whole, whole)
while card.next_texel() is .Some(place) && world.textures.next(place, 1 << 20) is .Here(batch) {
    card.take_texels(batch.clone())?                        // only those that it doesn't have yet
}
card.finish([(tone, whole)], mut bytes)?                    // red, green, blue and 255 for each pixel, from the top
```

`card.begin`, `card.add`, `card.next_texel`, `card.take_texels`, `card.finish` and `card.set_quality` work as in `metal`. Everything that can go wrong is an `Error` with a `message`, and then `renderer.draw` still works.

- **The first start takes time.** Drivers turn the shaders into machine code, and keep it for the next start. For the RTX 4090 that took eight seconds, or four once the driver was allowed to use several threads, which we do now. `Card.open` waits for it. `gles.Opening.start()` doesn't: call its `go_on` once for each frame, and draw with `render` until it returns true. To begin all shaders then took 0.14 seconds of the program's own time.
- **No library of a card is linked.** It looks for `libEGL.so.1` while the program runs, or for `opengl32.dll` on Windows. Where that's missing, or has no OpenGL ES 3, `Card.open` fails with `NoCard`.
- **Nobody sees a window.** Windows wants one for OpenGL, so there it has one that never shows. It draws in memory of the card and copies the picture from there, as Blood's `ui` takes no texture from OpenGL.
- **Only `gear.blood` uses `std.Unsafe`**, to call the functions that it has looked up.
- **The tests compare it with the renderer.** Without a card they do nothing, but with `BQTOOLS_NEEDS_CARD=1` one of them fails then.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
