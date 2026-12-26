# gles

Draws with the graphics card of a Linux system what [render](../render/README.md) draws in software, with OpenGL ES 3. It takes the same `World` and the same listing as [card](../card/README.md), which does this on a Mac.

```text
let card = gles.Card.open()?                                // fails where there's no card that it can use
defer gles.Card.close(move card)
let listing = render.Listing.new()                          // one for all frames
let bytes: Vec<u8> = []

renderer.list(world, scene, width, height, mut listing)     // what is in the picture
card.draw(world, listing, tone, width, height, mut bytes)?  // red, green, blue and 255 for each pixel, from the top
```

`card.begin`, `card.add` and `card.finish` make a picture of several views. `card.set_quality` has the card do more than `render` does: several samples in a pixel, and several places of a floor that's seen at a flat angle. Everything that can go wrong is an `Error` with a `message`, and then `renderer.draw` still works.

| File | |
|---|---|
| [card.blood](card.blood) | `Card`, which is all that others need |
| [gear.blood](gear.blood) | What's on the card, and how it takes the steps of [reel](../reel/README.md), which also has the shaders |
| [context.blood](context.blood) | A place for OpenGL ES to work in, from EGL |
| [library.blood](library.blood) | The functions of both, and how they're found |

- **Nothing is linked.** It looks for `libEGL.so.1` while the program runs. So nobody needs it to build a program, and where it's missing, `Card.open` fails with `NoCard`.
- **It has no window.** It draws in memory of the card and copies the picture from there, as `ui` has a graphics system of its own and takes no texture from this one.
- **Only `gear.blood` uses `std.Unsafe`**, as calling a function that was looked up needs that. `Card` calls a few functions there, which get plain numbers and lists.
- **The tests compare it with the renderer**, as those of `card` do. Where there's no EGL, such as on a Mac, they find no card and do nothing. With `BQTOOLS_NEEDS_CARD=1` one of them fails then, so that nobody takes that for a success.

## Nobody has tried it on a real card

So far it has only drawn with llvmpipe, which is Mesa's way to do without a card. All tests pass there. Copying a picture from it takes 0.05 ms at 640x400 and 0.83 ms at 2304x1440, but that's from memory to memory, so it says nothing about a card. There, the program has to wait until the picture is done and has come over the bus. Without a card, `render` is the faster of the two: in bqwindow, at 1152x720 and turning all the time, llvmpipe took 21 to 23 ms for the view and `render` 4 to 5. If you have such a system, we'd like to know how it does.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
