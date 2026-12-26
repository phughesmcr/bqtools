# models

Reads what goes with a level. It takes bytes and never touches a file. A damaged file is refused.

```text
let palette = models.Palette.from_bytes(bytes)?    // `gfx/palette.lmp`: 256 colours
palette.rgb(224)                                   // red, green and blue
let model = models.Model.from_bytes(bytes)?        // `progs/*.mdl`: a monster, an item or a torch
model.frames.len()
let remake = models.Remake.from_bytes(mesh, moves, model)?    // `progs/*.md5mesh` and `*.md5anim`: the same with more triangles
let gun = models.Model.from_md3(bytes)?            // `*.md3`: models of Quake III, which mods of Quake have too
let newer = models.Model.from_iqm(bytes)?          // `*.iqm` and `*.vvm`: models with bones, as newer mods have them
let any = models.Model.from_file(bytes)?           // Any of these but the rerelease's: how it starts says which
newer.regroup(models.Group.list(bytes))            // `*.framegroups`: which poses make up its frames
let sprite = models.Sprite.from_bytes(bytes)?      // `progs/*.spr`: a flat picture, such as an explosion
```

| File | |
|---|---|
| [palette.blood](palette.blood) | The colours that every texel is a number of |
| [model.blood](model.blood) | Nets of triangles that move from pose to pose, and their skins |
| [md5.blood](md5.blood) | The newer models of the rerelease, whose corners hang on bones |
| [md3.blood](md3.blood) | The models of Quake III, and the `*.skin` files that go with them |
| [iqm.blood](iqm.blood) | Models with bones that newer mods bring |
| [bones.blood](bones.blood) | Bones: where each is, and what hangs on it |
| [moves.blood](moves.blood) | How those of the rerelease's models move |
| [flesh.blood](flesh.blood) | Where the corners go with the bones they hang on |
| [acts.blood](acts.blood) | The files that say which poses are a frame and what happens in it |
| [anatomy.blood](anatomy.blood) | What programs ask about a model: its frames, and where its bones are in them |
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

An `.iqm` keeps its bones, so that a program can move them: `models.in_model(joints, bones)` says where they are in the model, and `model.bent(bones)` where the corners are then. It can have several parts, each with a picture of its own, and `model.picture_names` says in which files those are. Without the picture a part is grey. Its animations are frames, and so is each pose if it has none.

An `.md3` has several parts too, and a frame for each pose. Its tags, such as `tag_weapon`, are bones on which nothing hangs: `Anatomy.bones_at` says where they are in a frame, so a program can put something in a hand. Its flags mean what those of an `.mdl` do. `Remake.from_md3(bytes, model)` takes one that stands for an old model.

`model.add_skins(files)` gives an `.md3` or an `.iqm` the skins from texts beside it, which `models.skin_files` names: `progs/gun.md3_0.skin` is the first. A line such as `body,textures/red.tga` or `replace "body" "textures/red"` says which picture a part has, and `nodraw` hides it. A picture of an `.md3` that is clear in places still hides what's behind it, unless the model's flags say that it has holes: `model.has_clear_pictures` is only for an `.iqm`.

A `.framegroups` file beside any model puts its poses together into frames: a line such as `0 15 10 1 hover` has the first pose, how many there are, how many a second, and whether they start again. FTEQW reads it for all kinds of models, and so does [play](../play/README.md). `.events` says what happens in a frame, such as a step that can be heard.

`model.dyed(shirt, trousers)` gives a player other colours. The skin has them in two rows of the palette, and each number from 0 to 13 is another row.

A sprite says which way it faces: always to you, to you but upright, or as its angles say. The pictures of a frame that take turns can each have a time of its own. Sprites of Half-Life, and those with 32 bits for each texel, are refused.

## Differences

Next to FTEQW:

- **Where the corners are in each pose is worked out when a model is read**, and not for each picture. That goes for `.iqm` too, and bones only count again if a program moves them. A pose that would take more than 8 million places together is refused.
- **What only FTEQW's own tools write isn't read:** more skins and other data at the end of an `.iqm`, colours of single corners, and `.framegroups` as JSON. We found none of the last two in the mods at hand. Of an `.md5mesh` it takes one mesh, as in the rerelease.
- **Which way a corner faces comes from the triangles around it.** What the file says only tells where the surface has an edge. An `.md3` says it for each pose, and that counts.
- **The axes of a tag are as Quake III has them.** FTEQW swaps their rows and columns, so what hangs on a tag that has turned goes the other way there.
- **An `.md3` that makes no sense is refused:** of another version than 15, with a surface that has more or fewer poses than the others, or a corner that isn't there. FTEQW reads past the end of the file for some of them.
- **An `.md3` always has all of its triangles.** The simpler ones for far away, such as `gun_1.md3`, aren't read. Pictures that a `.skin` file puts together from others with `compose` aren't either.
