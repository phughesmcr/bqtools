# models

Reads what goes with a level. It takes bytes and never touches a file. A damaged file is refused.

```text
let palette = models.Palette.from_bytes(bytes)?    // `gfx/palette.lmp`: 256 colours
palette.rgb(224)                                   // red, green and blue
let model = models.Model.from_bytes(bytes)?        // `progs/*.mdl`: a monster, an item or a torch
model.frames.len()
let remake = models.Remake.from_bytes(mesh, moves, model)?    // `progs/*.md5mesh` and `*.md5anim`: the same with more triangles
let sprite = models.Sprite.from_bytes(bytes)?      // `progs/*.spr`: a flat picture, such as an explosion
```

| File | |
|---|---|
| [palette.blood](palette.blood) | The colours that every texel is a number of |
| [model.blood](model.blood) | Nets of triangles that move from pose to pose, and their skins |
| [md5.blood](md5.blood) | The newer models of the rerelease, whose corners hang on bones |
| [bones.blood](bones.blood) | Those bones, and how they move |
| [sprite.blood](sprite.blood) | Flat pictures that hang in the air, and which way they face |
| [numbers.blood](numbers.blood) | Reads the numbers in the older models and in sprites |
| [text.blood](text.blood) | Reads the words and numbers in the newer models, which are text |
| [normals.blood](normals.blood) | The 162 ways that a corner of a model can face |
| [background.blood](background.blood) | What is around the figure on a skin gets the colour next to it |
| [error.blood](error.blood) | Why a file was refused |
| [testing/](testing/files_tests.blood) | Writes small models for the tests |

It read all 1263 models at hand: those of Quake and its mission packs, of LibreQuake, and of mods such as Arcane Dimensions, Copper and Quoth. It read all 108 sprites of the same games too.

A skin is a flat picture on a plain background, in a colour that nobody was meant to see. In places a thin line of it would show at the edge of a monster. So the background of the first skin gets the colours next to it, and black further away, as in every engine.

As in FTEQW, all poses of a frame and all pictures of a skin take as long as the first of them. Models of other games, with 16 bits for each number, are refused.

Those of Hexen II are read too, also the kind that its mission pack brought, where a corner can have several places on the skin. `model.trail` knows the trails of that game, `model.paint` says that a skin is of glass, of smoke or has holes, and `model.faces_eye` that it turns to you. Its palette comes with `palette.with_shades(bytes)`: the last byte of `gfx/colormap.lmp` says how many of the colours shine in the dark, which is one there, and 32 in Quake.

The rerelease of Quake has a newer model beside most of the old ones, with bones and up to 1900 triangles. Its files don't say whether it spins or leaves a trail, so `Remake.from_bytes` takes the old model as well. Where all corners are in each frame is worked out once, when it's read. They go straight from there to the next frame, which is just where the bones would take them. So it draws like an old one, and all 63 of the rerelease take less than 20 MB together.

Such a model gets its skins from `model.wear(width, height, skins)`. They are in files of their own, and `remake.skin` says how those are called: `ogre` for `progs/ogre_00_00.lmp`.

`model.dyed(shirt, trousers)` gives a player other colours. The skin has them in two rows of the palette, and each number from 0 to 13 is another row.

A sprite says which way it faces: always to you, to you but upright, or as its angles say. The pictures of a frame that take turns can each have a time of its own. Sprites of Half-Life, and those with 32 bits for each texel, are refused.
