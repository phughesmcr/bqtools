# card

Draws with the graphics card what [render](../render/README.md) draws in software. It takes the same `World` and the same `Scene`, so the rest of a game needn't know which of the two is at work. So far it works on a Mac with a processor of Apple's, with Metal.

```text
let card = card.Card.open()?                                // fails where there's no card that it can use
defer card.Card.close(move card)
let listing = render.Listing.new()                          // one for all frames

renderer.list(world, scene, width, height, mut listing)     // what is in the picture
card.draw(world, listing, tone, width, height)?             // waits until the picture is done
window.bind_external(slot, .MetalTexture, card.picture(), true)
```

`card.begin`, `card.add` and `card.finish` make a picture of several views, each in a part of it, as programs of games can ask for. They're also for several players at one screen: `finish` gives each part a tone of its own, and what no part covers is black.

`card.set_quality(card.Quality { samples: 4, anisotropy: 16 })` has the card do more than `render` does. With several samples in each pixel, edges are smooth. With `anisotropy`, a pixel takes several places of a floor or a wall that is seen at a flat angle, one behind the other, and a smaller part of it for each. So what is far away on it is clear, and not a blur. With 1 for both, which is the start, the two pictures look the same. That goes for walls with [reliefs](../render/README.md#reliefs) too.

Everything that can go wrong is an `Error` with a `message`: no card, no room on it, shaders that it refuses. Nothing is half done then, and `renderer.draw` still works. A game should do that.

| File | |
|---|---|
| [card.blood](card.blood) | `Card`: what's copied to the card, and what it draws. [strokes](../strokes/README.md) says how, and what the shaders read |
| [shaders.blood](shaders.blood) | What the card does for each corner and each pixel |
| [gear.blood](gear.blood) | Shaders, memory and textures, each with an owner that has to let go of it |
| [easel.blood](easel.blood) | The pictures that it draws on, and how |
| [mac.blood](mac.blood) | The functions of Metal that those two call |

## How it draws

`render` goes through the level and lists what can be in sight. That's the same work as for a picture in software, but it ends there: the card finds out what hides what. It gets the level once, and in each frame only what has moved. Between the poses of a model it's the card that places the vertices, but bones move them in software, as `render` needs those places too. The films of a program's sheets are copied again when there's a new one.

Depth is the nearness of a pixel, as in `render`: 1 divided by the distance ahead. That way it's as exact far away as a `f32` can be, and big levels don't flicker.

Apart from the pictures it draws on, it has no textures in Metal's sense. Texels, samples of light and faces lie in plain lists, as in `render`, and the shaders do with them what `render` does, in the same steps. So the two pictures are the same but for some pixels along edges, where one takes a pixel for this side and the other for that. What can be looked through comes last, from far to near, in the order in which `render` listed it. At the end the finished picture gets its tone: how bright it is, its tint, and its waves for somebody under water. The tests draw the same scenes with both and compare them. Where there's no card, they do nothing. `MTL_DEBUG_LAYER=1 blood test pkg/card` runs them with Metal's own checks, which find what a card would let pass.

`draw` waits until the card is done, so a window never gets half a picture. Three pictures take turns, as a window can still be showing the last one, or the one before, while the next is drawn.

## Why the shaders aren't in Blood

Blood has a package for shaders, `shader`. In 0.0.23 its shaders say what each pixel of a rectangle shows. They have no triangles whose corners they could place, and no textures or lists to read from. So these are in Metal's own language. They're text in a file of Blood, because Blood can't yet put another file into a program while it compiles. What they share with the rest is written only once: the structs are Blood's, and its package `abi` makes Metal's declarations of them. If a shader is wrong, a test says in which line.

## How it reaches the system

There's no C. [mac.blood](mac.blood) declares the functions of Metal as a service, and a program provides it with `card.Live`. What Metal hands out is held by a linear struct, so the compiler sees to it that all of it is let go of, also when something fails half way. On other systems `Card.open` fails with `NoCard`.

A package that depends on it needs `allow_ffi: true` on its `Dep`.
