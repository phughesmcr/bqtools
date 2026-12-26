# render

Draws a level of Quake as you see it from the inside, in software, on every core that you have. It works in plain memory and never touches a file or a screen: you bring the level, and get a picture.

```text
let picture = render.Picture.new(320, 200)
let camera = render.Camera { eye, angles }

provide { std.tasks.PoolTasks } {
    let world = render.World.new(level, palette, lit)   // once for each level: a `bsp.Level`, a `models.Palette`
                                                        // and what `bsp.read_lit` makes of a `.lit` file
    let renderer = render.Renderer.new(world)           // the room that drawing needs
    renderer.draw(world, render.Scene { camera, time, light_styles }, mut picture)
}
picture.rgba()                                          // four bytes a pixel, as windows and PNG files take them
```

`picture.rgba_into(tone, mut bytes)` writes them for each frame into the same bytes, on every core. On the way it sets how bright it all is, lays a colour over it, and has it sway for an eye under water. Swaying takes longer: 0.5 ms for 1280 by 720 pixels on all cores of an M4 Pro, and 0.1 without.

Several views can share a picture. Each is drawn into one of its own size, and `picture.paste(view, left, top, false)` puts that where it belongs, on every core. With `shows_level: false` in the `Scene` only the things show, and pasted with `true` they stand on whatever is there already. `Camera.nearest` cuts off all that is nearer to the eye. So an eye far above a room, with a narrow view, sees into it from outside.

It draws the level with its textures, its light, its fog, its water and its sky, and what is in it: doors, lifts and buttons, monsters, items and torches, explosions, blood and smoke.

| File | |
|---|---|
| [scene.blood](scene.blood) | What to draw in a frame: where the eye is, which way it looks, how the lights flicker, and what is in the level |
| [picture.blood](picture.blood) | The pixels, and how near each one is |
| [paste.blood](paste.blood) | A picture put over another |
| [eights.blood](eights.blood) | Eight pixels side by side, which are worked out together |
| [world.blood](world.blood) | A level made ready to draw, with the things that can be in it |
| [style.blood](style.blood) | What of all that a world can do without |
| [faces.blood](faces.blood) | Its faces, and how their textures and their light lie on them |
| [textures.blood](textures.blood) | The pictures on its walls, and what each is for |
| [paintings.blood](paintings.blood) | Pictures in files of their own that stand for those |
| [reliefs.blood](reliefs.blood) | Walls that look carved, by pictures that say which way each texel faces |
| [smooth.blood](smooth.blood) | Smooth textures, and the names of their modes |
| [blend.blood](blend.blood) | Blends texels into one, for the smaller sizes |
| [quake2.blood](quake2.blood) | What the bits of Quake II's textures make of them |
| [frames.blood](frames.blood) | Pictures that take turns, for lamps that blink and screens that run |
| [light.blood](light.blood) | The light on those walls |
| [fog.blood](fog.blood) | What the fog hides |
| [clear.blood](clear.blood) | Which liquids of a level can be looked through |
| [lamps.blood](lamps.blood) | Light that comes and goes, of explosions and rockets |
| [renderer.blood](renderer.blood) | Goes through the level from near to far, and makes a plan of what is in the picture |
| [plan.blood](plan.blood) | That plan: polygons, and how each lies in the picture |
| [listing.blood](listing.blood) | What is in the picture as plain lists, for another way to draw it |
| [changes.blood](changes.blood) | Finds out what has changed since the last frame, so that only that is coloured |
| [strips.blood](strips.blood) | Which columns of a row those are |
| [hidden.blood](hidden.blood) | Says what can't show in a picture, whatever it does |
| [bands.blood](bands.blood) | Colours the picture by the plan, on every core |
| [veils.blood](veils.blood) | What you look through: water, glass and ghosts, from back to front |
| [figures.blood](figures.blood) | Adds monsters, items and torches to it |
| [floors.blood](floors.blood) | The light at their feet |
| [sprites.blood](sprites.blood) | Adds explosions and other flat pictures |
| [specks.blood](specks.blood) | Particles: sparks, blood and smoke |
| [sheets.blood](sheets.blood) | Triangles that a program makes, with pictures of their own |
| [stamps.blood](stamps.blood) | Pictures that lie on the level's walls |
| [shadows.blood](shadows.blood) | Soft shadows on the floor under monsters and items |
| [lines.blood](lines.blood) | Thin lines for those who make levels: the edges of all that's drawn, and boxes |
| [tally.blood](tally.blood) | How much there is in a picture |
| [shrink.blood](shrink.blood) | Makes a small picture from a large one, for smooth edges on few pixels |
| [tone.blood](tone.blood) | How bright it is shown then |
| [ripple.blood](ripple.blood) | How it sways under water |
| [tint.blood](tint.blood) | A colour over all of it, for a player who is under water or hurt |
| [sight.blood](sight.blood) | What the level's visibility table lets you see |
| [ways.blood](ways.blood) | How far a line gets before a wall or a door |
| [view.blood](view.blood) | Where places come out in the picture |
| [outline.blood](outline.blood) | Which pixels a polygon covers |
| [surface.blood](surface.blood) | Which texel a face or a triangle has at each pixel |
| [fill.blood](fill.blood) | Colours the pixels, of walls, of fences with holes and of monsters |
| [liquids.blood](liquids.blood) | Colours those of water, slime, lava and teleporters |
| [sky.blood](sky.blood) | Colours those of the sky |
| [skybox.blood](skybox.blood) | The same for a sky of six pictures |
| [testing/](testing/rooms_tests.blood) | Small levels and [monsters](testing/monsters_tests.blood) for the tests, and a slow and obvious way to [draw](testing/rays_tests.blood) and to [light](testing/lamps_tests.blood) them that the real one has to agree with |

## How it draws

It goes through the level's tree with what is on the eye's side of each plane first, and leaves out what the visibility table hides and what is beside the picture. What's left goes into a plan: the outline of each face, and how its texture lies in it.

Then the picture is cut into bands of 16 rows. Each core takes a band, goes through the plan, and works out which pixels of the band each face covers. A pixel that already has something nearer stays as it is, and that costs very little. No two cores ever have the same pixel, and Blood's compiler sees to that: `std.tasks.par_for_chunks_mut` hands out parts that don't overlap. So nothing has to wait for anything else, and the picture is the same on any number of cores. A test says so.

What you can look through comes last, from back to front. The level's tree tells the order, as it does for the rest.

Eight pixels side by side are worked out together, with the vectors of `std.simd`. Mostly all eight lie between the same four samples of light and show the same size of the texture. Where they don't, each group of them gets its own.

| The fastest of hundreds of frames on an M4 Pro, without the time to show them | One core | All twelve |
|---|---|---|
| Start of `e1m1`, 1280 by 720 | 4.4 ms | 0.67 ms |
| The same, 3456 by 2160: the whole screen of a MacBook Pro | 34 ms | 4.7 ms |
| Start of the far larger `shib3`, 1280 by 720 | 8.9 ms | 3.0 ms |
| The same, 3456 by 2160 | | 8.7 ms |

The machine did other work too, and that slows the right column most. The larger the level, the longer it takes to make the plan, which one core does alone. [`blood bench -k draw`](../../bench/README.md) times a place that needs no game: a hall that it makes up, on one core.

Quake's own renderer kept lists of edges instead, and found out what was in front before it coloured a single pixel. That was the right way for the computers of 1996. This one is shorter, it has no limit to how many faces it can show, and doors and monsters don't have to be cut to fit into the level.

A pixel belongs to the face that its middle lies in, and two faces that share an edge work out the same columns for it. So there are no cracks between them. If a corner of one face touches the middle of another's edge, a pixel there can still show what's behind. Compilers for Quake add corners to stop that.

A picture of 4 by 3 shows as many degrees from left to right as `fov` says, and a wider one shows more at its sides, as in FTEQW. Things less than 1 unit ahead of the eye aren't drawn, and FTEQW does the same.

### What stays as it is

While you stand still, most of the picture doesn't change. `renderer.renew` draws like `draw`, but it holds the new plan against the last one, polygon by polygon, and colours only what is around those that differ. What's between two of them stays as it is. It returns whether there were any. `picture.freshen(tone, mut bytes)` then brings the bytes for the window up to date in the same places. The picture is the same as a new one, and a test says so.

`Scene.flow_time` holds back liquids, the sky and lights that flicker, which would change a lot of the picture in every frame. `renderer.may_show(picture, low, high)` says whether anything in a box could show, so that a monster behind a wall is no reason for another frame.

### A world with less

`World.new` takes a `Style`, which leaves things out: light brighter than a wall was painted (`has_overbright`), colours that shine in the dark (`has_shine`), all light (`has_light`), the pictures on the walls (`has_pictures`), the clouds and pictures in the sky (`has_clouds`), and what the level says about what can be seen from where (`has_sight`). It goes for what is added later too. To change it, make the world anew.

### Another way to draw

A `World` has what is in the level: its faces, the pictures on them and their smaller sizes, the light as it was measured, and the models. A `Scene` has what there is to see in one frame. Neither knows how it gets drawn, and whoever fills them needn't either. So [card](../card/README.md), which uses the graphics card, takes both as they are.

`Renderer.list` does for it what has nothing to do with pixels. It fills a `Listing`: which triangles of which faces can be in sight, where each door and monster is as the eye sees it, how bright the light styles are, and what can be looked through, sheets too, from the back to the front. The list goes with a world's `pub` fields, and this package knows nothing of who takes it.

## Textures

Every pixel shows one texel, the one in its middle. So a wall that you stand close to is made of sharp squares, as in Quake's own renderer. That can be changed, see below.

A texture has eight sizes, each half as wide and as high as the one before. Each pixel takes the one with the nearest to one texel for it, so that far walls glitter less when you move. `World.new` makes the smaller sizes, on every core: with the rest of its work that takes about 3 ms for `e1m1`, and 50 for `shib3`.

### Smooth textures

`Scene.mode` can have a pixel blend the four texels around its middle, and two sizes of the texture. `TextureMode.from_name` knows all names that `gl_texturemode` has in FTEQW, in small or capital letters:

| Name | The same | Near by | Far away |
|---|---|---|---|
| `nn`, at first | `nnn`, `GL_NEAREST_MIPMAP_NEAREST` | sharp | sharp, from one size |
| `nl` | `nln`, `GL_NEAREST_MIPMAP_LINEAR` | sharp | sharp, two sizes blended |
| `nll` | | sharp | smooth, two sizes blended |
| `ln` | `lnl`, `GL_LINEAR_MIPMAP_NEAREST` | smooth | smooth, from one size |
| `ll` | `lll`, `GL_LINEAR_MIPMAP_LINEAR` | smooth | smooth, two sizes blended |
| `n`, `l` | `n.n` and `GL_NEAREST`, `l.l` and `GL_LINEAR` | sharp, smooth | the same, always from the full size |

The first of three letters is for near by, the second for the sizes and the third for far away, so `nnl`, `lnn`, `lln`, `n.l` and `l.n` work too.

The holes of a fence add no colour to its edges, and skins and sprites don't start again at theirs. Two walls whose textures don't continue each other can show a line where they meet, half a texel wide.

It takes longer. These are for the start of `e1m1` at 1280 by 720 on an M4 Pro, each the fastest of hundreds of frames:

| Mode | One core | All twelve |
|---|---|---|
| `nn` | 4.4 ms | 0.67 ms |
| `nll` | 11.6 ms | 1.7 ms |
| `ln` | 15.6 ms | 2.4 ms |
| `ll` | 16.0 ms | 2.1 ms |

Only sharp textures are drawn eight pixels at once.

A face without a texture gets the chequered one of FTEQW. So does one whose texture is only a name, if there's no painting for it.

The start of a texture's name can make it more than a picture. All of these are as in FTEQW:

| Name | |
|---|---|
| `*water`, `!water` | A liquid. It swings to and fro by an eighth of its size. Most liquids have no light on them, and look as bright as they were painted. |
| `sky` | Two layers of clouds, side by side in one picture. They move over the level, and the front one is twice as fast. Where it has colour 0 you see the back one. |
| `{fence` | A wall with holes where it has colour 255. You see what's behind them. |
| `+0lamp`, `+1lamp` … `+9lamp` | They take turns, five a second. If a number is missing they stand still. `+alamp` to `+jlamp` are a second set. |

Doors, lifts and buttons have the first set while their `frame` is 0, and the second set otherwise. So a button changes when it's pressed.

### Quake II and Half-Life

`World.new` takes their levels too. In Quake II bits say what a face is like, and not the name of its texture:

| Bit | |
|---|---|
| 4 | The sky |
| 8 | A liquid, with light on it if it has some |
| 16, 32 | Glass, which hides a third or two of what's behind it |
| 64 | It flows: 1.6 pictures a second, or half of one if it's a liquid. Its light stays where it is |
| 128, 256, 512 | Nobody sees it |
| 33554432 | A wall with holes |

Textures that follow each other in the level's own table take turns there, two a second. A level for Quake II has only the names of its pictures. Put them into `level.textures` before, as [play](../play/view/textures.blood) does, or bring [paintings](#paintings), which also say how large the texture is.

In Half-Life each texture has its own 256 colours, and none of them shines. The brightest light shows them as they were painted, where in the other games that's half of it. Textures whose names start with `scroll` are conveyors, and move 100 texels a second.

The sky of both is a [box of pictures](#a-sky-of-six-pictures), and plain without those.

### Paintings

A picture in a file of its own can stand for a texture, with more texels and with any colours. You bring those that there are, by the numbers of the textures:

```text
let paintings: Map<u32, render.Painting> = Map.new()
paintings.insert(7, render.Painting { picture: wall, glow: .Some(lamps) })
let world = render.World.new(level, palette, lit, paintings)
```

It lies on the wall just as the texture did, whatever its size. In a fence, what is less than two thirds solid is a hole. `glow` shows what shines in the dark, and is black elsewhere. Without it nothing does. The clouds of a `sky` stay as they are.

### Reliefs

Light can make a flat wall look carved. That takes two things: a picture that says which way each texel faces, and a level that says which way its light comes from. The second is what `bqlight --lux` writes, either into a `.lux` file or into the level's block `LIGHTINGDIR`:

```text
let ways = bsp.read_lit(bytes, samples)                     // reads a `.lux` file too
let reliefs: Map<u32, render.Relief> = Map.new()
reliefs.insert(7, render.Relief { ways: slopes, gloss: .Some(shine) })
let world = render.World.new(level, palette, lit, paintings, ways, reliefs)
```

Without `ways` the block of the level counts, and without that nothing is carved. In the picture red is for along the texture, green for up it and blue for out of the wall, as in most pictures of this kind. `Relief.from_heights` makes one of a picture that says how high each texel is. `gloss` is the colour that a texel throws back when it lies just between the eye and the light, like a wet stone.

Explosions and rockets light the relief from where they are. Liquids and the sky have none, nor do monsters.

## A sky of six pictures

In place of the clouds, the sky can have pictures of all that's around: mountains, a moon, a city. Each is an `image.Image`, and upright for somebody who looks that way:

```text
world.set_sky([(.North, mountains), (.Up, moon)])
renderer.start_over()
```

They are always smooth, also with sharp textures. A side without a picture is black. The clouds come back with `world.set_sky([])`. Any other change to a world after its first picture needs `start_over` too, or `renew` keeps what it has.

## Fog and water

Fog hides more of what's further away. The scene says how much of it there is, and how much of it covers the sky:

```text
let fog = render.Fog { density: 0.05, colour: [0.3, 0.3, 0.4], sky: 0.5 }
let liquids = render.Liquids { water: 0.6 }
renderer.draw(world, render.Scene { camera, time, fog, liquids }, mut picture)
```

The numbers are those that levels give in their key `fog`, and mean as much as in QuakeSpasm and Ironwail.

`Liquids` says how much water, slime, lava and teleporters hide of what's behind them, from 0 to 1. In most of id's levels you can't look into the water: their compiler took it for a wall, and left out all that's behind it. There the liquids stay as they are.

## Things

A door, a lift or a button is a part of the level that can move. The level has a number for it, and the scene says where it is by now, how it's turned, and its `frame`:

```text
let door = render.Thing { shape: .Brushes(3), place, angles, frame }
renderer.draw(world, render.Scene { camera, time, things: [door] }, mut picture)
```

A few things have a level file of their own, such as a box of shells. `World.add_level` takes that and gives you its shape. Add all of them before you make the renderer.

The light on a door stays as it was measured where the door was made, wherever it goes. It lies a tiny bit further away than it is, so that it doesn't flicker where it's flush with a wall.

A monster, an item or a torch is a model from a file, and `World.add_model` gives you its shape:

```text
let dog = world.add_model(models.Model.from_bytes(bytes)?)
let thing = render.Thing { shape: dog, place, angles, frame: 7, last_frame: 6, progress: 0.4, skin: 0, glows: false }
```

It takes paintings as well, by the numbers of the model's pictures, and [models](../models/README.md) reads the newer ones of the rerelease too.

A game moves its monsters ten times a second. So that they move smoothly all the same, a thing says which frame it had before, and how far it is on its way from there to `frame`. A frame of several poses, such as a torch's, goes through them by itself, and `age` says since when. Skins with several pictures show them in turn, and weapons and keys spin. If a model has no such frame or skin, one that it has takes its place, as in FTEQW.

A model gets the light of the floor under it, unless the level has light in the air: the block `LIGHTGRID_OCTREE`, which `bsp` reads. Then it's a blend of the eight points around it, as in FTEQW. The sides that face up and east get more of it than the others. `glows` is for flames, which give their own.

`strength` is for ghosts and glass, which you see through. What `adds` its colours to those behind it looks like light itself, and black shows nothing there. `scale` makes a thing larger or smaller, and `tint` colours the light on it.

Hexen II asks for a few more things. `own_light` gives a model or a door a light of its own, or that of a style. `growth` makes it larger along some axes and from a root of its own, so that a thing can grow out of the floor. `wrap` puts another picture over it in place of its skin: `World.add_wrap` takes that, and there it's stone or ice for whoever got frozen. Models of glass and of smoke let through as much as each texel says, in four steps of strength for smoke, where the original has 16.

`is_held` is for the weapon in the player's hand. No wall hides it, however near, and it's never all dark. Its place is the eye's, as weapons are made for that. `least_light` does the same for others, as Quake does for players.

An explosion or a bubble is a sprite: a flat picture that hangs in the air. `World.add_sprite` takes it, and it's a thing like the others. Its file says whether it turns to you, and whether it stays upright. A frame of several pictures shows them in turn, by `age`. A sprite looks as it was painted, whatever the light.

Sparks, blood and smoke are specks. Each has a place, a colour of the palette and a strength, and you see through the weak ones:

```text
let spark = render.Speck { place, colour: 111, strength: 0.5 }
renderer.draw(world, render.Scene { camera, time, specks: [spark] }, mut picture)
```

They are round, and get smaller further away. [particles](../particles/README.md) knows how they move.

A sheet is a triangle that a program made: a piece of a beam, a trail or a mark on a wall. Each of its corners has a place, a colour, a strength, and a place on the sheet's film. That's a picture whose texels each say how much they hide:

```text
let smoke = world.add_film(64, 64, texels)
let sheet = render.Sheet { corners, film: .Some(smoke) }
renderer.draw(world, render.Scene { camera, time, sheets: [sheet] }, mut picture)
```

Nothing lights a sheet, and its texels are always sharp. Those that you look through are laid down from the back to the front, with the water and the glass. Unlike a model, a film can come after the renderer was made.

`world.stamp(stamp, mut scene.sheets)` makes sheets that lie on the level's walls, for the mark of a shot or a picture that somebody has sprayed there. It cuts them off where the wall ends.

`world.shade(thing, time, 0.6, mut scene.sheets)` does so for a model's shadow: a soft round spot on the floor under it. It gets fainter as the model goes up, and 160 units above the floor there's none.

A `Pencil` makes sheets that look like lines, one pixel wide at any distance. It's for one camera and one size of the picture, and says whether walls hide what it draws:

```text
let pencil = render.Pencil.new(scene.camera, width, height, true)
pencil.draw_box(low, high, [1.0, 0.0, 0.0], mut scene.sheets)
```

`renderer.trace(world, scene, pencil, mut sheets)` draws the edges of the level and its models with one.

## Light

A level comes with samples of its light, one every 16 texels or so. A pixel gets a blend of the four around it, so that light changes smoothly over a wall. A sample can have up to four styles, and each flickers in its own way.

Light makes a texture up to twice as bright as it was painted. If it would be more, all of it is turned down, so that it keeps its hue. Only a level with light that can be brighter than white has no such end: there, a dark floor in the sun gets as bright as the level says. The last 32 colours of the palette but one shine by themselves, on top of the light on them. All of that is as in FTEQW, and a level without light looks as it was painted.

Quake's own renderer had only white light, in 64 steps of brightness, and every step took its colours from the palette. This one has all colours of light and no steps, so a dark corner has no bands in it. Coloured light comes from a `.lit` file, from the block `LIGHTING_E5BGR9` or `RGBLIGHTING` in the level, whichever is there first, or from the level itself in Quake II and Half-Life. That first block has the light that can be brighter than white, and so can a `.lit` file: see `bsp.read_bright_lit`. Where the block `DECOUPLED_LM` has finer samples for the faces, they are used. The starts of `e1m1` and `start` were drawn with the light that ericw-tools puts into these blocks, `LMSHIFT` and `LIGHTGRID_OCTREE`, and look right with each.

An explosion, a rocket or a shot lights up what's around it for as long as it's there. The scene says where such lamps are in this frame, how far each one reaches, and its colour, which can be more than 1. It can also be less than 0, and then the lamp takes light away from the level, but not from the models near it:

```text
let blast = render.Lamp { place, radius: 350.0, colour: [4.0, 2.0, 0.5] }
renderer.draw(world, render.Scene { camera, time, lamps: [blast] }, mut picture)
```

They add to the samples of the walls and doors that they reach, and to the light of the models. As in Quake, a wall doesn't stop them, so a rocket can light up a bit of the next room.

## Differences

Everything has the shape, the place and the light that it has in FTEQW. In pictures of the same place from both, with the settings `gl_texturemode nn` and `gl_specular 0` there, most pixels are the same or 1 of 255 apart. These things are different on purpose:

- **Texels are sharp at first.** FTEQW has the mode `ll` then, and its pictures look more blurred.
- **Under water each pixel shows one of the picture's**, as in Quake, so what is sharp stays so. FTEQW blends four. With its `r_waterwarp -1` the view gets wider and narrower instead, and here that's the same as 1.
- **A mode with a name that doesn't exist** leaves them sharp. FTEQW takes `ln`.
- **The smaller sizes of a texture are made from the full one, by its light.** Levels bring their own, but those are often a rough choice from 256 colours, and they put yellow specks on a far desert. FTEQW makes its own too, from the numbers of the colours. Where a texture has a lot of contrast, those come out too dark. To compare, look at a far floor in both.
- **Each pixel chooses a size** by how much of the texture it covers. FTEQW goes by the longer side of that, which is smoother on the ground ahead, and more blurred. Quake chose one size for a whole face.
- **Light goes smoothly from one step of its pattern to the next.** FTEQW jumps ten times a second, unless `r_lightstylesmooth` is on. A step of six letters or more still is a jump, so a broken lamp flickers as it should.
- **A door never flickers where it's flush with a wall.** FTEQW sees to that in Quake's own levels only.
- **What shines in a painting is as bright as its glow.** Other engines add the glow to the lit wall, and where both show the same lamp it comes out too bright.
- **Fog goes by how far away a thing is.** FTEQW and QuakeSpasm go by how far ahead it is, so there the fog at the sides of the picture gets thicker as you turn. Ironwail does it as here.
- **What you look through is laid down in the order of the level's tree.** Other engines sort it by the distance of a middle, so that a pane in front of a long pool can vanish behind it.
- **Liquids hide all where a level isn't made for looking through them**, as in Ironwail. FTEQW doesn't look at the level for that.
- **What a level says of its water is for its water alone.** In FTEQW lava, slime and teleporters go by it as well, if nothing is said of them.
- **Quake II's glass has light on it**, as other walls have. The game draws it as if it were painted that bright.
- **Liquids that flow take their waves along** in Quake II. In the game the waves stay, and run against the stream.
- **Conveyors of Half-Life always move**, as fast as they do if their level says nothing.
- **Nothing has a shine without a picture for it.** FTEQW puts a faint one around the middle of what you look at (`gl_specular`), which adds up to 2 of 255 on walls and more on monsters.
- **A flat part of a relief is as bright as the wall was without it.** Light that comes in nearly along the wall would make a small bump many times as bright. Here, it counts as if it came in a bit steeper.
- **Lamps that flicker light a relief like any others.** Where FTEQW's shader blends them itself, it leaves out the step that keeps such a wall as bright as before, and has the shine come from straight ahead.
- **How sharp a shine is** is the same everywhere. FTEQW reads that from the gloss picture's fourth colour, and it can also shift the texels by how high they are.
- **The light under a monster is a blend of the four samples around it**, as it is on the floor itself. FTEQW takes one of the four, and a monster gets brighter and darker in steps as it walks.
- **A weapon in hand has some light on all of its sides**, even in the dark. In FTEQW those that face away from the light can be black.
- **The light of an explosion has no shadows.** FTEQW gives it some, and takes away its reach through walls, unless `r_shadow_realtime_dlight` is 0. Compare with that.
- **That light is round, and gets weaker all the way to its end.** FTEQW's has eight corners, like Quake's, and some of its lights stop at an edge. On a slope, or where a texture is stretched, it's round here too.
- **It only falls on the side of a wall that faces it.** In Quake and FTEQW the back gets as much.
- **A monster outside of the points of light in the air** gets that on the floor. In FTEQW it's dark.
- **Only a floor gives light to a monster.** FTEQW takes the first face on the way down, from whichever side, so a monster under a low ceiling can get the light of the room above.
- **A frame's light and shade go smoothly to the next**, as its shape does.
- **A speck in view always has a pixel.** In a small picture, FTEQW's can be smaller than that, and then many of them don't show.
- **A sprite that lies flat to you and is rolled** is turned by as many degrees as its angle says. FTEQW takes the degrees for radians, and Quake didn't.
- **No sprite takes light.** FTEQW gives some to those with `!` in their name.
- **A sky without clouds has the colour that its front clouds have on average.** In FTEQW and QuakeSpasm it can also be one that the player names.
- **In a level without light, monsters look as they were painted**, like everything else in it. In FTEQW they are half black.

## What it can take

A frame allocates nothing, unless there's more in it than in any before. A test sees to that, on one core and on all.

The room that a renderer needs grows with the level's light: 16 bytes for each sample. That makes 100 MB for the largest level at hand, `shib3`, and a few for one of Quake's own.

Any level that `bsp` reads can be drawn, whatever is damaged in it, and so can any camera. `World.new` takes out what would make a damaged level take for ever: a node, a face or an edge that is in two places at once. None of 56 real levels had one.
