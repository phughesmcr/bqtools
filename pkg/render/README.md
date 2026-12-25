# render

Draws a level of Quake as you see it from the inside, in software. It works in plain memory and never touches a file or a screen: you bring the level, and get a picture.

```text
let world = render.World.new(level, palette)    // once for each level: a `bsp.Level` and a `models.Palette`
let renderer = render.Renderer.new(world)       // the room that drawing needs
let picture = render.Picture.new(320, 200)
let camera = render.Camera { eye, angles }

renderer.draw(world, render.Scene { camera }, mut picture)
picture.rgba()                                  // four bytes a pixel, as windows and PNG files take them
```

So far it draws the walls of the world with their textures, as bright as they were painted.

| File | |
|---|---|
| [scene.blood](scene.blood) | What to draw in a frame: where the eye is, and which way it looks |
| [picture.blood](picture.blood) | The pixels, and how near each one is |
| [world.blood](world.blood) | A level made ready to draw |
| [textures.blood](textures.blood) | The pictures on its walls |
| [renderer.blood](renderer.blood) | Goes through the level from near to far |
| [sight.blood](sight.blood) | What the level's visibility table lets you see |
| [view.blood](view.blood) | Where places come out in the picture |
| [outline.blood](outline.blood) | Which pixels a polygon covers |
| [surface.blood](surface.blood) | Which texel a face has at each pixel |
| [fill.blood](fill.blood) | Colours the pixels |
| [point.blood](point.blood) | Points and directions in `f64` |
| [testing/](testing/rooms_tests.blood) | Small levels for the tests, and [a slow and obvious way to draw](testing/rays_tests.blood) that the real one has to agree with |

## How it draws

It goes through the level's tree with what is on the eye's side of each plane first, and leaves out what the visibility table hides and what is beside the picture. For each face it works out which pixels it covers in every row. A pixel that already has something nearer stays as it is, and that costs very little.

Quake's own renderer kept lists of edges instead, and found out what was in front before it coloured a single pixel. That was the right way for the computers of 1996. This one is shorter, it has no limit to how many faces it can show, and doors and monsters don't have to be cut to fit into the level.

A pixel belongs to the face that its middle lies in, and two faces that share an edge work out the same columns for it. So there are no cracks between them. If a corner of one face touches the middle of another's edge, a pixel there can still show what's behind. Compilers for Quake add corners to stop that.

A picture of 4 by 3 shows as many degrees from left to right as `fov` says, and a wider one shows more at its sides, as in FTEQW. Things less than 1 unit ahead of the eye aren't drawn, and FTEQW does the same.

## Textures

Every pixel shows one texel, the one in its middle. So a wall that you stand close to is made of sharp squares, as in Quake's own renderer. FTEQW blends neighbouring texels unless you tell it not to (`gl_texturemode`), and its pictures look smoother and more blurred.

A texture comes in four sizes. Each pixel takes the one with the nearest to one texel for it, so that far walls glitter less when you move. Quake chose one size for a whole face.

A face without a texture gets the chequered one of FTEQW. So does one whose texture is only a name, for a file of its own: this package doesn't look for that.

## What it can take

A frame allocates nothing, unless the picture is higher than any before. A test sees to that.

Any level that `bsp` reads can be drawn, whatever is damaged in it, and so can any camera. `World.new` takes out what would make a damaged level take for ever: a node, a face or an edge that is in two places at once. None of 56 real levels had one. `World.level` gives you the level back to look at.
