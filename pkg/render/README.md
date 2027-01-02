# render

Draws a level of Quake, Hexen II, Quake II or Half-Life as you see it from the inside, in software and on every core. It works in plain memory and never touches a file or a screen: you bring the level, and get a picture. [metal](../metal/README.md) draws the same with the graphics card.

```text
let picture = render.Picture.new(320, 200)
let camera = render.Camera { eye, angles }

provide { std.tasks.PoolTasks } {
    // Once for each level: a `bsp.Level`, a `miptex.Palette` and what `bsp.read_lit` makes of a `.lit` file.
    let world = render.World.new(level, palette, render.Extras { lit })
    let renderer = render.Renderer.new(world)           // the room that drawing needs
    renderer.draw(world, render.Scene { camera, time, light_styles }, mut picture)
    let bytes: Vec<u8> = []                             // keep it for the next frame
    picture.rgba_into(render.Tone {}, mut bytes)        // four bytes a pixel, as windows and PNG files take them
}
```

The `Tone` can also set the brightness, lay a colour over the picture, and have it sway for an eye under water.

Several views can share a picture. `picture.paste(view, left: 160, top: 100)` puts a smaller one where it belongs. With `shows_level: false` in the `Scene` only the things show, and pasted with `is_clear: true` they stand on what is there already.

## How it draws

It goes through the level's tree with what is on the eye's side of each plane first, and leaves out what the visibility table hides, what is beside the picture, and what is too small to cover the middle of a pixel. What's left goes into a plan: the outline of each face, and how its texture lies in it.

Then the picture is cut into bands of 16 rows. Each core takes a band, and works out which pixels of it each face covers. A pixel that already has something nearer stays as it is. No two cores ever have the same pixel: `std.tasks.par_for_chunks_mut` hands out parts that don't overlap, so nothing has to wait. The picture is the same on any number of cores. What you can look through comes last, from back to front.

Eight pixels side by side are worked out together, with the vectors of `std.simd`.

| | One core | All twelve |
|---|---|---|
| Start of `e1m1`, 1280 by 720 | 3.4 ms | 0.52 ms |
| The same, 3456 by 2160: the whole screen of a MacBook Pro | 27 ms | 3.3 ms |
| Start of the far larger `shib3`, 1280 by 720 | 5.8 ms | 1.1 ms |
| The same, 3456 by 2160 | 41 ms | 5.4 ms |
| The foundry of [horde](../../examples/horde/README.md) in a fight, 1920 by 1080 | 31 ms | 4.9 ms |

These are from an M4 Pro, in a program built with `--lto full`. The first four are from 1 January 2027, and each is the fastest of 100 frames or more, with the level's doors but without monsters and items. The foundry is from 27 December 2026, when the renderer was a little slower. There the player turns and shoots while a wave comes in, and it's the middle one of 600 frames. The graphics card takes 1.1 ms for that, with [metal](../metal/README.md).

In `bqplay`, `host_speeds 1` shows how long each picture takes your computer, and `vid_renderer sw` has the processor draw it. [`blood bench -k draw`](../../bench/README.md) times a hall that needs no game, in an ordinary build.

A picture of 4 by 3 shows as many degrees from left to right as `fov` says, and a wider one shows more at its sides, as in FTEQW.

### What stays as it is

`renderer.renew` draws like `draw`, but colours only what has changed since the last frame, and returns whether anything has. `picture.freshen(tone, mut bytes)` then brings the bytes for the window up to date in the same places. The picture is the same as a new one.

`Scene.flow_time` holds back liquids, the sky and lights that flicker. `renderer.may_show(picture, low, high)` says whether anything in a box could show, so that a monster behind a wall is no reason for another frame.

### A world with less

`World.new` takes a `Style`, which leaves things out: light brighter than a wall was painted (`has_overbright`), colours that shine in the dark (`has_shine`), all light (`has_light`), the pictures on the walls (`has_pictures`), the clouds and pictures in the sky (`has_clouds`), and the level's visibility table (`has_visibility`). To change it, make the world anew.

### The next level

To read the models takes far longer than the level itself, and most levels share them. So one world can take them over from another:

```text
let wanted = [player, axe, ammo]                            // shapes that the next level needs too
let (next, shapes) = world.followed_by(wanted, level, palette, extras, style)
let renderer = render.Renderer.new(next)
```

`shapes` has the new name of each, or nothing for one that has to be read. Those that aren't wanted are gone. With another palette or style, all have to be read.

### Another way to draw

A `World` and a `Scene` don't say how they get drawn. `Renderer.list` fills a `Listing` for other renderers, without any pixels: which triangles can be in sight, where each door and monster is, how bright the light styles are, and what can be looked through, from the back to the front.

A graphics card needs a copy of what those triangles are made of. That's all it reads of a `World`:

| | |
|---|---|
| `stock(.Level)`, `stock(.Models)` | Faces, corners, textures and light. A `Listing` counts through both halves, and each says at which number its own begin |
| `textures.count()`, `textures.next()` | The texels of both halves, in batches: [some can come later](#pictures-that-come-later) |
| `figures` | The vertices and triangles of the models, by the number in `What.Model` |
| `films`, `films_turn` | The pictures of sheets and of some sprites. The number goes up when there's another |
| `sky`, `brightest` | The pictures around the level, and how bright a pixel can get |

A copy is good until `Listing.world_turn` goes up, or `films_turn` for the films. The texels are good until `Listing.world_number` does, and until then there can only be more of them. [drawcalls](../drawcalls/README.md) makes the lists for a card out of all this.

### Shadows of moving lights

In Quake, the light of an explosion shines through walls. `Scene.shadows` says whether it does here:

- `.None`: as in Quake.
- `.Walls`: a light only gets to what can be seen from where it is, by the level's visibility table. That costs next to nothing.
- `.All(room)`: some lights cast shadows too. The others stop at walls.

Whoever draws a `Listing` can do all of it. `Renderer.draw`, which has only the processor, does less: at most two lights cast shadows, and only the level and its doors are in their way. It follows a line to the light from each place between four samples of a wall's light, so those shadows are as soft as the level's own.

`Renderer.list_shadows` fills a `ShadowListing` for the lights that cast shadows. It needs no graphics card, so tests can ask whether it's right.

A light sees what's in its way as up to six square pictures, one for each side, and they all lie in one texture. A `ShadowRoom` says how much there is for them:

```text
let room = render.ShadowRoom { lights: 2, sides: 12 }       // at most 4 and 24, and 512 texels a side
let shadows = render.ShadowListing.new()                    // keep it: it knows the last frame
renderer.list_shadows(world, scene, size, room, mut shadows)
for i in 0..shadows.sides.len() {
    let picture = shadows.sides[i]
    let runs = shadows.runs[picture.first_run..][..picture.run_count]
    // Draw each run into room.area_of(i), as seen with picture.side.view(shadows.bodies[run.body].view).
}
```

- **Which lights:** those with a `number` that are bright and light up much of the picture. A light keeps its place until another one is half as important again. Its shadows come and go within a quarter of a second, which is their `strength`. One within 32 units of the eye has none, as they would lie behind what you see.
- **Which sides:** those where the light shines on something that can be in the picture.
- **What's in the way:** walls and the sky by the faces that turn towards the light, fences too but with their holes, and models from both sides. Liquids, glass, sprites and what glows let light through, and so does the light's `carrier`.
- **What a light can light** is in `shadows.reaches`, for lights without shadows too. It goes by the level's visibility table, so most light stays on its own side of a wall.
- **What stays:** a light that doesn't move keeps its walls, and `level_turn` stays the same while all of them do.

To look a place up, `room.texel_of(way)` says on which side and texel it is, for the way from the light to there. For something that has turned, `Body.level_axes` turns that way back into the level's.

A few of id's levels have rock with no face on it, and light gets through there. In 152 million lines from a light to a place, over the 68 levels of the rerelease, that was 1 in 5000 of those that a wall blocks.

## Textures

Every pixel shows the texel in its middle, so a wall that you stand close to is made of sharp squares, as in Quake's own renderer. A texture has eight sizes, each half as wide as the one before, and each pixel takes the one that comes nearest to one texel for it.

### Smooth textures

`Scene.mode` can have a pixel blend the four texels around its middle, and two sizes of the texture. `TextureMode.from_name` knows FTEQW's names for `gl_texturemode`:

| Name | The same | Near by | Far away |
|---|---|---|---|
| `nn`, the default | `nnn`, `GL_NEAREST_MIPMAP_NEAREST` | sharp | sharp, from one size |
| `nl` | `nln`, `GL_NEAREST_MIPMAP_LINEAR` | sharp | sharp, two sizes blended |
| `nll` | | sharp | smooth, two sizes blended |
| `ln` | `lnl`, `GL_LINEAR_MIPMAP_NEAREST` | smooth | smooth, from one size |
| `ll` | `lll`, `GL_LINEAR_MIPMAP_LINEAR` | smooth | smooth, two sizes blended |
| `n`, `l` | `n.n` and `GL_NEAREST`, `l.l` and `GL_LINEAR` | sharp, smooth | the same, always from the full size |

The first of three letters is for near by, the second for the sizes and the third for far away, so `nnl`, `lnn`, `lln`, `n.l` and `l.n` work too.

It takes longer. This is the start of `e1m1` at 1280 by 720 again, on the same M4 Pro:

| Mode | One core | All cores |
|---|---|---|
| `nn` | 3.4 ms | 0.52 ms |
| `nll` | 5.5 ms | 0.75 ms |
| `ln` | 7.3 ms | 0.95 ms |
| `ll` | 7.8 ms | 0.99 ms |

### Names

The start of a texture's name can make it more than a picture, as in FTEQW:

| Name | |
|---|---|
| `*water`, or `!water` in Half-Life | A liquid. It swings to and fro |
| `sky` | Two layers of clouds, side by side in one picture. Where the front one has colour 0 you see the back one |
| `{fence` | A wall with holes where it has colour 255 |
| `+0lamp`, `+1lamp` … `+9lamp` | They take turns, five a second. If a number is missing they stand still. `+alamp` to `+jlamp` are a second set. |

A button or door shows the second set while its `frame` isn't 0.

### Quake II and Half-Life

In Quake II, bits say what a face is like, and not the name of its texture:

| Bit | |
|---|---|
| 4 | The sky |
| 8 | A liquid, with light on it if it has some |
| 16, 32 | Glass, which hides a third or two of what's behind it |
| 64 | It flows: 1.6 pictures a second, or half of one if it's a liquid. Its light stays where it is |
| 128, 256, 512 | Nobody sees it |
| 33554432 | A wall with holes |

A level for Quake II has only the names of its pictures. Put them into `level.textures` before, or bring [paintings](#paintings).

In Half-Life each texture has its own 256 colours, and none of them shines. Textures whose names start with `scroll` are conveyors, and move 100 texels a second. The sky of both games is a [box of pictures](#a-sky-of-six-pictures).

### Paintings

A picture in a file of its own can stand for a texture, with more texels and any colours. You bring them by the numbers of the textures:

```text
let paintings: Map<u32, render.Painting> = Map.new()
paintings.insert(7, render.Painting { picture: wall, glow: .Some(lamps) })
let world = render.World.new(level, palette, render.Extras { lit, paintings })
```

It lies on the wall just as the texture did, whatever its size. In a fence, what is less than two thirds solid is a hole. `glow` shows what shines in the dark, and is black elsewhere.

### Reliefs

Light can make a flat wall look carved. That takes a picture that says which way each texel faces, and a level that says which way its light comes from. `bqlight --lux` writes the second, into a `.lux` file or into the level's block `LIGHTINGDIR`:

```text
let ways = bsp.read_lit(bytes, samples)                     // reads a `.lux` file too
let reliefs: Map<u32, render.Relief> = Map.new()
reliefs.insert(7, render.Relief { ways: slopes, gloss: .Some(shine) })
let world = render.World.new(level, palette, render.Extras { lit, ways, paintings, reliefs })
```

Without `ways` the block of the level counts, and without that nothing is carved. In the picture red is for along the texture, green for up it and blue for out of the wall. `Relief.from_heights` makes one of a picture that says how high each texel is. `gloss` is the colour that a texel throws back when it lies just between the eye and the light, like a wet stone.

The skin of a model can have a relief too, in any level: `world.add_model(model, paintings, reliefs)`, by the numbers of the model's pictures. A model always knows where its light comes from, so what shines slides over it as it walks. In its picture, too, green is for up the picture, and red for along it to the right. Where half of a model wears the picture of the other half the wrong way round, the relief goes with it. A skin without one costs no more than before.

### Pictures that come later

With finer pictures for everything, a world can have more texels than should lie in memory, and a graphics card needs each only once. So a painting or a relief can say only how large it is, and where it is:

```text
let from = render.Elsewhere { first: "textures/wall.png" }  // a name that you give it
let wall = image.Image { w: 1024, h: 1024, pixels: [] }     // its size alone
paintings.insert(7, render.Painting { picture: wall, elsewhere: .Some(from) })
```

`world.textures.next(place, most)` says which texels come next: a `Batch` that is here, or orders for pictures, which `order.paint` and `order.carve` make batches of. An order has all that takes in it but the picture, so any thread can do that. The world keeps none of them. The renderer needs them all, so before it draws, `world.textures.take` puts each batch in its place, and `world.textures.first_late()` is the place to go on from. `Style.halvings` makes such pictures smaller, each time to a fourth of the texels.

## A sky of six pictures

In place of the clouds, the sky can have pictures of all that's around. Each is an `image.Image`, and upright for somebody who looks that way:

```text
world.set_sky([(.North, mountains), (.Up, moon)])
renderer.start_over()
```

A side without a picture is black. `world.set_sky([])` brings the clouds back. What you add to a world shows from the next picture on. Any other change after the first one needs `start_over` too, or `renew` keeps what it has.

## Fog and water

Fog hides more of what's further away. The scene says how much there is, and how much of it covers the sky, in the numbers that levels give in their key `fog`:

```text
let fog = render.Fog { density: 0.05, colour: [0.3, 0.3, 0.4], sky: 0.5 }
let liquids = render.Liquids { water: 0.6 }
renderer.draw(world, render.Scene { camera, time, fog, liquids }, mut picture)
```

`Liquids` says how much water, slime, lava and teleporters hide of what's behind them, from 0 to 1. If the level wasn't compiled for looking into them, they hide all.

## Things

A door, a lift or a button is a part of the level that can move. The level has a number for it, and the scene says where it is by now:

```text
let door = render.Thing { shape: .Brushes(3), place, angles, frame }
renderer.draw(world, render.Scene { camera, time, things: [door] }, mut picture)
```

A few things have a level file of their own, such as a box of shells: `World.add_level`. A monster, an item or a torch is a model from a file: `World.add_model`. An explosion or a bubble is a flat picture that hangs in the air: `World.add_sprite`. If its texels have 32 bits, they can be half transparent, and any colour. Add all of them before you make the renderer.

```text
let dog = world.add_model(models.Model.from_bytes(bytes)?)
let thing = render.Thing { shape: dog, place, angles, frame: 7, last_frame: 6, progress: 0.4, skin: 0, glows: false }
```

A game moves its monsters ten times a second. `last_frame` and `progress` say how far one is on its way to `frame`, so that it moves smoothly.

A model gets the light of the floor under it, or that of the air if the level has the block `LIGHTGRID_OCTREE`. If a wall up to 128 units away is brighter, it gets some of that too. Its bright side is towards where the light comes from, which is best known in a level with a `.lux` file. These change how a thing looks:

| Field | |
|---|---|
| `glows` | It gives its own light, as flames do |
| `strength`, `overlay` | You see through it, or its colours are added to those behind it, or taken out of them |
| `scale`, `growth` | Its size, or its size along some axes |
| `tint`, `own_light` | The colour of the light on it, or a light of its own: all round, or more of it from one side |
| `wrap` | Another picture over it, from `World.add_wrap`, such as ice |
| `is_held` | A weapon in the player's hand: no wall hides it, and it's never all dark |
| `least_light` | It's never all dark, as Quake's players |

Sparks, blood and smoke are particles, round and smaller further away. [particles](../particles/README.md) knows how they move:

```text
let spark = render.Particle { place, colour: 111, strength: 0.5 }
renderer.draw(world, render.Scene { camera, time, particles: [spark] }, mut picture)
```

With `is_soft`, a particle has a soft edge and is drawn out along its `tail`. If its colour is as bright as fire, it glows, brightest in its middle. Blood and dust stay dull.

A sheet is a triangle that a program made, such as a piece of a beam or a trail, or two of them if it has a `fourth` corner. A film is its picture, whose texels each say how much they hide. `overlay` says whether its colours cover those behind it, are added to them or taken out of them. Nothing lights a sheet. `add_smooth_film` is for smoke and the like, and `add_film` for a picture that is to show its texels:

```text
let smoke = world.add_smooth_film(64, 64, texels)
let sheet = render.Sheet { corners, film: .Some(smoke) }
renderer.draw(world, render.Scene { camera, time, sheets: [sheet] }, mut picture)
```

`world.stamp(stamp, mut scene.sheets)` makes sheets that lie on the level's walls, for the mark of a shot. `world.cut` hands over its triangles on one part of the level instead, such as a door, or on a box that has a level file of its own, for whoever has the mark go along with that. `world.shade(thing, time, 0.6, mut scene.sheets)` makes a soft shadow on the floor under a model. A `Pencil` makes sheets that look like lines, one pixel wide at any distance:

```text
let pencil = render.Pencil.new(scene.camera, picture.size())
pencil.shows_all = true                                     // or walls hide them
pencil.draw_box(low, high, [1.0, 0.0, 0.0], mut scene.sheets)
```

`renderer.trace(world, scene, pencil, mut sheets)` draws the edges of the level and its models with one.

## Light

A level comes with samples of its light, one every 16 texels or so, and a pixel gets a blend of the four around it. Light makes a texture up to twice as bright as it was painted. A level with light that can be brighter than white has no such end. The last 32 colours of the palette but one shine by themselves. All of that is as in FTEQW.

Coloured light comes from a `.lit` file, from the block `LIGHTING_E5BGR9` or `RGBLIGHTING` in the level, or from the level itself in Quake II and Half-Life. Finer samples in the block `DECOUPLED_LM` are used too.

An explosion, a rocket or a shot lights up what's around it. A colour can be more than 1. Below 0, the light takes light away from the level, but not from the models near it:

```text
let blast = render.DynamicLight { place, radius: 350.0, colour: [4.0, 2.0, 0.5] }
renderer.draw(world, render.Scene { camera, time, lights: [blast] }, mut picture)
```

As in Quake, a wall doesn't stop this light, so a rocket can light up a bit of the next room. With `shadows: .Walls` in the scene, a wall does, and there are [shadows](#shadows-of-moving-lights) too.

## Differences

In pictures of the same place from FTEQW, with `gl_texturemode nn` and `gl_specular 0` there, most pixels are the same or 1 of 255 apart. These things differ on purpose:

- **Texels are sharp by default.** FTEQW has the mode `ll`.
- **The smaller sizes of a texture** are made from the full one, by its light. Those in levels are rough, and those of FTEQW too dark where a texture has a lot of contrast.
- **Each pixel chooses a size** by how much of the texture it covers. FTEQW goes by the longer side of that, which is more blurred.
- **Lamps fade smoothly** from one step of their pattern to the next. FTEQW jumps ten times a second, unless `r_lightstylesmooth` is on. A broken lamp still flickers.
- **Fog goes by how far away a thing is**, as in Ironwail. In FTEQW and QuakeSpasm, the fog at the sides of the picture gets thicker as you turn.
- **What shines in a painting** is as bright as its glow. Other engines add the glow to the lit wall.
- **What you look through** is laid down in the order of the level's tree. Other engines sort by the distance of a middle, so a pane in front of a long pool can vanish behind it.
- **Liquids hide all where a level isn't made for looking through them**, as in Ironwail. FTEQW doesn't look at the level for that, and has lava, slime and teleporters go by what a level says of its water.
- **In Quake II**, glass has light on it, and the waves of flowing liquids go along with the stream.
- **Nothing has a shine without a picture for it.** FTEQW puts a faint one on everything (`gl_specular`).
- **Reliefs:** light that comes in nearly along a wall counts as if it came in a bit steeper, or small bumps would be far too bright. How sharp a shine is, is the same everywhere. On a model, relief and shine go by the side that its light comes from, and with light from all sides alike there is neither. Without real-time lights, FTEQW has only the shine there, and lights the relief like a flat skin.
- **The light under a monster** is a blend of the four samples around it. FTEQW takes one, so a monster gets brighter and darker in steps as it walks. A weapon in hand has some light on all sides, even in the dark.
- **A bright wall lights the monsters in front of it.** In FTEQW they are dark there if the floor is, unless the level has a light grid.
- **Light from a `.lux`** shines on a monster from its true side, and from the walls around it too. FTEQW goes by the floor alone, and takes the ways along its texture for ways in the level. With a light grid, all of its light comes from the same way.
- **With a light grid**, a monster is darker on the side away from the light than FTEQW makes it: that has down to a seventh of what the bright side gets, and in FTEQW a third. The way to the light is also where the grid gets brighter.
- **The light of an explosion** is round and gets weaker all the way to its end, and only falls on the side of a wall that faces it. Where it has no shadows, `shadows: .Walls` keeps it from going through walls. FTEQW has it without shadows if `r_shadow_realtime_dlight` is 0, and then it goes through them.
- **A particle in view always has a pixel.** In a small picture, FTEQW's can vanish.
- **Particles can be soft and glow.** Those that aren't are squares as in Quake. FTEQW's are round, or whatever a script says.
- **A sprite that is rolled** is turned by as many degrees as its angle says. FTEQW takes the degrees for radians, and Quake didn't.
- **In a level without light**, monsters look as they were painted. In FTEQW they are half black.

### Light as in Quake

With `has_quake_light` in the scene, light falls as in Quake's own renderer, and with `flow: render.LIVELY` clouds and liquids move as they do there:

- Lamps jump from one step of their pattern to the next.
- A dynamic light also shines on faces that turn away from it, and makes an octagon.
- What shines looks as it was painted. Else its own light comes on top of that around it.
- All of a model gets the one sample of light right under it, and what faces east gets more, but no more than so much.
- Clouds are a third smaller and go twice as fast. Half a wave fits in a picture of water, in place of a sixth, and it moves in 20 steps a second.

What is still different:

- **Colours.** Quake has 256 of them, and 64 shades of each. Here a colour can have any brightness, so the dark is smoother and has no tint.
- **Brightness** is up to `Tone`. [play](../play/README.md) has 0.7 for `gamma` and 1.3 for `contrast`, also with `classic 1`, as Quake's own look is dark on a screen of today. `gamma 1; contrast 1` brings it back.
- **Under water**, Quake's picture bends in short waves and has at most 320 by 200 pixels. Here all of it sways, in its full size.
- **A tint** lies over the picture of the level. In Quake it also changes the status bar and the console, as it changes the palette.
- **The size of a texture** goes by each pixel, and in Quake by the whole face.
- **The skin of a model** goes evenly across each triangle in space. Quake leaves out perspective there, so near skins bend.
- **Things with a level file of their own**, such as boxes of ammo, get light from explosions. In Quake they don't.
- **The light of a shot** gets weaker all the way to its end. In Quake it has an edge, as places that would get less than 32 of 255 get nothing (`minlight`).
- **The weapon** shows whatever `fov` is. In Quake it's gone over 90.

## What it can take

A frame allocates nothing, unless there's more in it than in any before. The room that a renderer needs is 16 bytes for each sample of the level's light: 100 MB for the largest level at hand, and a few for one of Quake's own.

Any level that `bsp` reads can be drawn, whatever is damaged in it, and so can any camera.
