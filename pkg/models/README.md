# models

Reads what goes with a level. It takes bytes and never touches a file. A damaged file is refused.

```text
let palette = models.Palette.from_bytes(bytes)?    // `gfx/palette.lmp`: 256 colours
palette.rgb(224)                                   // red, green and blue
let model = models.Model.from_bytes(bytes)?        // `progs/*.mdl`: a monster, an item or a torch
model.frames.len()
let sprite = models.Sprite.from_bytes(bytes)?      // `progs/*.spr`: a flat picture, such as an explosion
```

| File | |
|---|---|
| [palette.blood](palette.blood) | The colours that every texel is a number of |
| [model.blood](model.blood) | Nets of triangles that move from pose to pose, and their skins |
| [sprite.blood](sprite.blood) | Flat pictures that hang in the air, and which way they face |
| [numbers.blood](numbers.blood) | Reads the numbers in both |
| [normals.blood](normals.blood) | The 162 ways that a corner of a model can face |
| [background.blood](background.blood) | What is around the figure on a skin gets the colour next to it |
| [error.blood](error.blood) | Why a file was refused |
| [testing/](testing/files_tests.blood) | Writes small models for the tests |

It read all 1263 models at hand: those of Quake and its mission packs, of LibreQuake, and of mods such as Arcane Dimensions, Copper and Quoth. It read all 108 sprites of the same games too.

A skin is a flat picture on a plain background, in a colour that nobody was meant to see. In places a thin line of it would show at the edge of a monster. So the background of the first skin gets the colours next to it, and black further away, as in every engine.

As in FTEQW, all poses of a frame and all pictures of a skin take as long as the first of them. Models of other games, with 16 bits for each number, are refused.

`model.dyed(shirt, trousers)` gives a player other colours. The skin has them in two rows of the palette, and each number from 0 to 13 is another row.

A sprite says which way it faces: always to you, to you but upright, or as its angles say. The pictures of a frame that take turns can each have a time of its own. Sprites of Half-Life, and those with 32 bits for each texel, are refused.
