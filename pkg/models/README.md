# models

Reads the models and sprites that go with a level. It takes bytes and never touches a file. A damaged file is refused.

```text
let model = models.Model.from_bytes(bytes)?        // `progs/*.mdl`: a monster, an item or a torch
model.frames.len()
let replacement = models.Replacement.from_bytes(mesh, moves, model)?    // `progs/*.md5mesh` and `*.md5anim`: the same with more triangles
let gun = models.Model.from_md3(bytes)?            // `*.md3`: models of Quake III, which mods of Quake have too
let newer = models.Model.from_iqm(bytes)?          // `*.iqm` and `*.vvm`: models with bones, as newer mods have them
let any = models.Model.from_file(bytes)?           // Any of these but the re-release's: how it starts says which
newer.regroup(models.Group.list(bytes))            // `*.framegroups`: which poses make up its frames
let sprite = models.Sprite.from_bytes(bytes)?      // `progs/*.spr`: a flat picture, such as an explosion
```

As in every engine, the background of a skin gets the colours next to it, so that no line of it shows at the edge of a monster. As in FTEQW, all poses of a frame and all pictures of a skin take as long as the first of them. Models of other games with 16 bits for each number are refused.

`model.dyed(shirt, trousers)` gives a player other colours, each a number from 0 to 13.

**Hexen II's models** are read too, also the kind of its mission pack. `model.trail` knows the trails of that game, `model.paint` says that a skin is of glass or smoke or has holes, and `model.faces_eye` that it turns to you. Its palette is made with `with_shades(bytes)` of [miptex](../miptex/README.md): the last byte of `gfx/colormap.lmp` says how many of the colours shine in the dark.

**The re-release's models** (`Replacement`) have bones and up to 1900 triangles. Their files don't say whether one spins, turns to you or leaves a trail, so `Replacement.from_bytes` takes the old model as well. Their skins are in files of their own: `replacement.skin` says how those are called, such as `ogre` for `progs/ogre_00_00.lmp`, and `model.wear(width, height, skins)` puts them on.

**An `.iqm`** keeps its bones, so that a program can move them: `models.in_model(joints, bones)` says where they are in the model, and `model.bent(bones)` where the corners are then. Each part has a picture of its own, and `model.picture_names` says in which files those are. Without its picture a part is grey. Its animations are frames, and so is each pose if it has none.

**An `.md3`** has a frame for each pose. Its tags, such as `tag_weapon`, are bones on which nothing hangs: `Animations.bones_at` says where they are in a frame, so a program can put something in a hand. Its flags mean what those of an `.mdl` do. `Remake.from_md3(bytes, model)` takes one that stands for an old model.

**Texts beside a model** can change it:

- `model.add_skins(files)` gives an `.md3` or an `.iqm` the skins from the files that `models.skin_files` names, such as `progs/gun.md3_0.skin`. A line such as `body,textures/red.tga` or `replace "body" "textures/red"` says which picture a part has, and `nodraw` hides it. A picture of an `.md3` that is clear in places still hides what's behind it, unless the model's flags say that it has holes: `model.has_clear_pictures` is only for an `.iqm`.
- `model.dress(Outfit.from_bytes(text))` has one thing wear such a file, which a program names while the game runs. Lines such as `qwskin "base"`, `q1upper 4` or `q1lower 0xff0000` stand for a player's skin, shirt and trousers.
- `.framegroups` puts the poses of any model together into frames: `0 15 10 1 hover` has the first pose, how many there are, how many a second, and whether they start again.
- `.events` says what happens in a frame, such as a step that can be heard.

**A sprite** says which way it faces: always to you, to you but upright, or as its angles say. The pictures of a frame that take turns can each have a time of its own. Its texels are numbers in the game's palette, or colours of their own if it has 32 bits for each. Sprites of Half-Life are refused.

## Differences

From FTEQW:

- **Where the corners are in each pose is worked out when a model is read**, and bones only count again if a program moves them. A model with more than 8 million places in all its poses is refused.
- **A short file can't ask for endless work.** Refused too: more than 134 million triangles in all poses together, parts that share triangles, and an `.md5mesh` with more than 1,024 bones or 1 million bones in all its poses. A name stops at 256 bytes, and `.framegroups` at 1 million poses, or at as many bones in them. A model has at most 65,536 parts, and the skins of its `.skin` files count only if there are no more pictures than that in all of them.
- **What only FTEQW's own tools write isn't read:** more skins and other data at the end of an `.iqm`, colours of single corners, and `.framegroups` as JSON. Of an `.md5mesh` it takes one mesh.
- **The bones of an `.md5mesh` go by their names.** FTEQW wants the same bones in the same order in the `.md5anim`. Here the mesh can have more, or others in between, as long as nothing hangs on those.
- **A sprite that shows another picture from each side plays them one after another**, as in id's own engines. FTEQW picks one by the angle.
- **Which way a corner faces comes from the triangles around it.** What the file says only tells where the surface has an edge. In an `.md3` the file's own direction counts.
- **The axes of a tag are as Quake III has them.** FTEQW swaps their rows and columns, so what hangs on a turned tag goes the other way there.
- **An `.md3` that makes no sense is refused:** of another version than 15, with surfaces that differ in their number of poses, or a corner that isn't there.
- **An `.md3` always has all of its triangles.** The simpler ones for far away, such as `gun_1.md3`, aren't read, and neither are pictures that a `.skin` file puts together with `compose`.
