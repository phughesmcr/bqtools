# gles

Draws with the graphics card of a Linux system what [render](../render/README.md) draws in software, with OpenGL ES 3. It takes the same `World` and the same listing as [card](../card/README.md), which does this on a Mac.

**So far it has only drawn with llvmpipe, Mesa's software driver, and never on a real card.** If you have one, please tell us how it does. Without a card, `render` is the faster of the two.

```text
let card = gles.Card.open()?                                // fails where there's no card that it can use
defer gles.Card.close(move card)
let listing = render.Listing.new()                          // one for all frames
let bytes: Vec<u8> = []

renderer.list(world, scene, width, height, mut listing)     // what is in the picture
card.draw(world, listing, tone, width, height, mut bytes)?  // red, green, blue and 255 for each pixel, from the top
```

`card.begin`, `card.add`, `card.finish` and `card.set_quality` work as in `card`. Everything that can go wrong is an `Error` with a `message`, and then `renderer.draw` still works.

- **Nothing is linked.** It looks for `libEGL.so.1` while the program runs. Where that's missing, `Card.open` fails with `NoCard`.
- **It has no window.** It draws in memory of the card and copies the picture from there, as Blood's `ui` takes no texture from OpenGL.
- **Only `gear.blood` uses `std.Unsafe`**, to call the functions that it has looked up.
- **The tests compare it with the renderer.** Without EGL they do nothing, but with `BQTOOLS_NEEDS_CARD=1` one of them fails then.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
