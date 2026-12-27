# card

Draws with the graphics card what [render](../render/README.md) draws in software, on a Mac with Apple's own processor, with Metal. It takes the same `World` and the same `Scene`, so the rest of a game needn't know which of the two is at work.

```text
let card = card.Card.open()?                                // fails where there's no card that it can use
defer card.Card.close(move card)
let listing = render.Listing.new()                          // one for all frames

renderer.list(world, scene, width, height, mut listing)     // what is in the picture
card.draw(world, listing, tone, width, height)?             // waits until the picture is done
window.bind_external(slot, .MetalTexture, card.picture(), true)
```

- **Several views:** `card.begin`, `card.add` and `card.finish` make a picture of several views, each in a part of it, for programs of games and for several players at one screen. `finish` gives each part a tone of its own, and what no part covers is black.
- **Texels:** `draw` takes them from the world. With `begin` and `finish` you bring them in between, one batch after the other: while `card.next_texel()` is a place, `card.take_texels` takes what `world.textures.next` has from there on. The card keeps them, so [the world needn't](../render/README.md#pictures-that-come-later).
- **Quality:** `card.set_quality(card.Quality { samples: 4, anisotropy: 16 })` gives more than `render` has. With several samples in each pixel, edges are smooth. With `anisotropy`, floors and walls seen at a flat angle stay clear far away. The default is 1 for both, and then the two pictures look the same.
- **Errors:** no card, no room on it or a shader that it refuses is an `Error` with a `message`. Nothing is half done then, and `renderer.draw` still works, so a game should go on with that.
- **Waiting:** `draw` waits until the card is done, so a window never gets half a picture. Three pictures take turns, as a window can still show an older one.

## How it draws

`render` lists what can be in sight, and the card finds out what hides what. It gets the level once, and in each frame only what has moved. It places the vertices of a model between two poses itself. Only bones are moved in software.

Texels, samples of light and faces lie in plain lists, as in `render`, and the shaders do the same steps with them. So the two pictures only differ in some pixels along edges. What can be looked through comes last, from far to near, and then the picture gets its tone: its brightness, its tint, and its waves under water.

The tests draw the same scenes with both and compare them. Without a card they do nothing. `MTL_DEBUG_LAYER=1 blood test pkg/card` runs them with Metal's own checks.

## Why the shaders aren't in Blood

The shaders of Blood 0.0.25's package `shader` colour the pixels of a rectangle. They have no triangles, and no textures or lists to read from. So these are in Metal's language, as text in a Blood file. The structs that they share with the rest are Blood's, and its package `abi` makes Metal's declarations of them.

## How it reaches the system

There's no C. [mac.blood](mac.blood) declares the functions of Metal as a service, and a program provides it with `card.Live`. Linear structs hold what Metal hands out, so the compiler checks that all of it is let go of. On other systems `Card.open` fails with `NoCard`.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
