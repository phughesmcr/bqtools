# bqlevel

`bqlevel` says what's in a finished level of Quake, Hexen II, Half-Life or Quake II, looks for mistakes in it, changes parts of it without the map, and makes a map of it. It takes the place of `bspinfo` and `bsputil` from ericw-tools.

From the root of the repository:

```bash
blood build bqlevel.main
./bqlevel info e1m1.bsp
```

| Command | What it does |
|---|---|
| `bqlevel info LEVEL...` | Says which game and format a level is for, how large it is, and what's in it. With `--json`, [for scripts](#for-scripts) |
| `bqlevel check LEVEL...` | Looks for mistakes |
| `bqlevel find LEVEL NAME` | Says [where](#where-something-is) a texture, or an entity by its class, `targetname`, `target` or `killtarget`, is |
| `bqlevel extract LEVEL PART` | Writes a part of the level into a file of its own |
| `bqlevel insert LEVEL PART FILE` | Puts a part from a file into the level, in place of the old one |
| `bqlevel remove LEVEL PART` | Takes a block out, or the pictures of the textures |
| `bqlevel rename LEVEL OLD NEW` | Gives a texture another name |
| `bqlevel decompile LEVEL` | Makes a map of it, for an editor |
| `bqlevel convert LEVEL FORMAT` | Writes the level in another format of its game: `original`, `bsp2`, `2psb` or `qbism` |

A level can be in a PAK: `id1/pak0.pak:maps/e1m1.bsp`. `insert`, `remove`, `rename` and `convert` replace the level's file, unless `-o OUT` names another. A PAK is never changed, so there `-o` has to say where the level goes. No file is replaced before the new one is finished.

## Where something is

```text
$ ./bqlevel find id1/pak0.pak:maps/e1m1.bsp '*teleport'
the texture `*teleport` at '1312 1096 -368'
the texture `*teleport` at '1312 1096 -368'
$ ./bqlevel find id1/pak0.pak:maps/e1m1.bsp t1
the func_door with the model *3, around '0 576 -120', called `t1`
the func_button with the model *4, around '-64 576 48', with the target `t1`
the func_button with the model *19, around '96 708 -176', with the target `t1`
```

Each face with the texture has its line, with the middle of it, so there are two for one that's seen from both sides. `*` stands for any letters and `?` for one, and capitals don't matter. If there's nothing with that name, the exit status is 1.

## For scripts

`info --json` writes an object for each level, on a line of its own:

```bash
./bqlevel info --json maps/*.bsp | jq -r 'select(.seen == null) | .file'            # those that bqvis hasn't seen
./bqlevel info --json maps/*.bsp | jq -r '.textures[]' | sort | uniq -c | sort -n   # how many levels have each texture
```

| Name | |
|---|---|
| `file`, `bytes`, `game`, `format`, `title` | What the first lines say without `--json` |
| `classes` | How many entities there are of each class |
| `textures` | The names of all textures |
| `size` | How far the level goes along x, y and z |
| `light` | `is_there`, `has_colours` and `has_other_samples`, for light that's finer or coarser than usual |
| `places`, `seen` | How many leaves there are, or clusters in Quake II, and how many one sees of them on average. `seen` is `null` if nobody has worked that out |
| `tables`, `blocks` | How many entries or bytes each table and BSPX block has |

## Parts

| Part | As a file | |
|---|---|---|
| `entities` | `.ent` | The text with all monsters, doors and lamps |
| `textures` | `.wad` | The pictures on the walls. Quake II's levels have only their names |
| `lit` | `.lit` | The colours of the light, for Quake and Hexen II |
| `LMSHIFT` or another name in capitals | the bytes as they are | A BSPX block: something that newer tools add for newer engines |

`extract` writes beside the level, with the level's name. For a block, `-o` says where. So this moves a monster without the map, and leaves the light alone:

```bash
./bqlevel extract room.bsp entities    # writes room.ent
./bqlevel insert room.bsp entities room.ent
```

What doesn't fit stays out, and the level stays as it was: entities that an engine couldn't read to their end, or that need a model that the level doesn't have, a `.lit` file for another version of the level, or a WAD for a game with other colours. A texture lies on its wall by its texels, so a picture of another size isn't taken either, and a line says which.

`remove LEVEL textures` keeps the names and sizes. Half-Life then looks for the pictures in its WADs.

`rename LEVEL OLD NEW` changes only the name. The picture stays, until `insert LEVEL textures` brings one with the new name. A level's tree already says what is water or sky, so a wall that's called `*water1` now looks like water, and still is a wall.

If the map is still there, [`bqbsp --only-entities`](../bqbsp/README.md#new-entities-for-an-old-level) is the better way to new entities.

## Back to a map

```text
$ ./bqlevel decompile id1/pak0.pak:maps/e1m1.bsp -o e1m1.map
bqlevel: e1m1.map: 1767 brushes, made from the leaves of its tree
```

Without `-o` it writes beside the level, as `e1m1.decompile.map`, so that it never takes the place of the map that the level was made of. The map is in Valve's format. [bqbsp](../bqbsp/README.md) finds its textures in WADs, and `bqlevel extract LEVEL textures` makes one.

If the level still has its brushes, as those of Quake II do, you get them as they were. Else it's pieces of them, which are good to look at and to measure, or to mend a level whose map is gone. [What is lost](../../pkg/decompile/README.md#what-is-lost) has the rest.

## What it checks

`check` ends with exit status 1 if there's a mistake:

- There's no place for a player to begin, or whoever begins there is in a wall and can't get out. A place that Quake moves a player out of by itself doesn't count.
- Engines can't read the entities to their end, or one needs a model that the level doesn't have.
- A texture is missing, has no picture, or has a size that isn't a multiple of 16.
- A face has fewer than three corners, or light that isn't there.
- A block is for another version of the level.

Other lines are notes. They're often on purpose, or no engine minds: a `target` that nothing is called, a name that nothing mentions, a level that `bqvis` hasn't seen, a face that isn't quite flat, or a table that's too large for the game's first engine.

```text
$ ./bqlevel check room.bsp
room.bsp: note: the func_button at '1 2 3' has `gate` as its `target`, and nothing has that name
room.bsp: no mistake found
```

Whether a level hides something that should be seen is a question for [`bqvis check`](../bqvis/README.md#checking-a-level).

## If you know bsputil

| `bsputil` | Here |
|---|---|
| `--extract-entities room.bsp` | `extract room.bsp entities` |
| `--replace-entities room.ent room.bsp` | `insert room.bsp entities room.ent` |
| `--extract-textures room.bsp` | `extract room.bsp textures` |
| `--replace-textures new.wad room.bsp` | `insert room.bsp textures new.wad` |
| `--extract-bspx-lump RGBLIGHTING light.bin room.bsp` | `extract room.bsp RGBLIGHTING -o light.bin` |
| `--convert bsp2rmq room.bsp` | `convert room.bsp 2psb` |
| `--decompile room.bsp` | `decompile room.bsp` |
| `--check`, `--modelinfo` | `check`, `info` |
| `--findfaces`, `--findleaf`, `--settexinfo` | Nothing: they are for whoever writes a compiler |
| `--svg`, and the `.obj` of `bspinfo` | Nothing: [bqwindow](../bqwindow/README.md) shows a level, and [bqclient](../bqclient/README.md) has a map of it from above |

## Differences

- `convert` stays within one game. ericw-tools also turns a level for Quake into one for Half-Life, but the numbers for contents, the colours and the sizes of players differ, so a map is the better start.
- There's no way to make a level larger or smaller.
- What a part is called is the same for `extract`, `insert` and `remove`, where `bsputil` has a switch for each.
- `check` looks at what a mapper can do something about. A damaged file is refused by every command.
