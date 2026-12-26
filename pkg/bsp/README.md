# bsp

The formats of levels for Quake, Hexen II, Half-Life and Quake II. The server, the client and tools that make levels can share it. It takes bytes and gives bytes, and never touches a file.

```text
let level = bsp.Level.from_bytes(bytes)?    // every table, as lists to read or change
for entity in bsp.read_entities(level.entity_text()).list {
    entity.get("_color")                    // the value of a key, or `None`
}
level.set_entity_text(bsp.entities_text(list))
level.textures.get(3)                       // a texture's name, size and pictures, or `None`
let map = level.light_map(i)                // where a face's light samples lie: once per face, then keep it
level.samples(level.lit_face(i), map, 0)    // the samples for its first light style, or `None`
bsp.read_lit(lit, level.light.len())        // their colours, from a `.lit` file
bsp.unpack_row(level.visibility, level.row(leaf), mut row)
level.game.matter(contents)                 // what fills a leaf, whatever the game's number for it is
bsp.Portals.from_prt(prt)?                  // the openings between leaves, from a `.prt` file
bsp.read_wishes(json, level.tex_infos.len())?    // what is asked for some faces, from a `.texinfo.json` file
level.to_bytes(level.game.format())?        // fails with `TooBig` if the format has no room for it

let file = bsp.File.from_bytes(bytes)?      // or only what you need: this borrows the bytes
file.models()?                              // reads one table
file.node(i)?                               // reads one node, and `clip_node` one clip node
file.table(.Visibility)                     // a table's bytes, without a copy
file.block("RGBLIGHTING")                   // what a later tool added, if it's there
bsp.entities_place(head)?                   // from the first `bsp.HEAD` bytes: where the entities are, to read no more
```

| File | |
|---|---|
| [format.blood](format.blood) | The games and their formats: what a file starts with, and which tables it has in which order |
| [file.blood](file.blood) | The header: a level's format, and where its tables are |
| [tables.blood](tables.blood) | What each table holds, the same for every format |
| [layout.blood](layout.blood) | What an entry of each table looks like in a file, and what has to be true of it |
| [pass.blood](pass.blood) | Goes over an entry's fields, and either reads or writes them |
| [contents.blood](contents.blood) | What can fill space |
| [quake2.blood](quake2.blood) | Quake II's bits for contents and surfaces |
| [vec3.blood](vec3.blood) | Points and directions |
| [point.blood](point.blood) | The same in `f64`, for tools that need it more exact |
| [cut.blood](cut.blood) | Planes in `f64`, to divide space with |
| [read.blood](read.blood) | Reads the tables, and refuses an entry that names one that isn't there |
| [textures.blood](textures.blood) | The pictures on the walls, to read or to make a table of |
| [blocks.blood](blocks.blood) | The blocks that later tools add after the tables |
| [face_grids.blood](face_grids.blood) | The block `DECOUPLED_LM`: a grid of light for each face, of any size |
| [light_grid.blood](light_grid.blood) | The block `LIGHTGRID_OCTREE`: the light in the air, for things that move |
| [brush_list.blood](brush_list.blood) | The block `BRUSHLIST`: the brushes, for boxes of any size to collide with |
| [stuck.blood](stuck.blood) | Whether a player who starts at a place would be in a wall |
| [light.blood](light.blood) | Where a face's light samples lie, and `.lit` files |
| [visibility.blood](visibility.blood) | Unpacks and packs the rows that say what can be seen, and in Quake II heard, from a leaf |
| [level.blood](level.blood) | A whole level: every table, to draw, to change or to build from nothing |
| [entities.blood](entities.blood) | Reads and writes the entities' text: the things in the level, with their keys and values |
| [portals.blood](portals.blood) | The openings between a level's leaves, and the `.prt` files that hold them |
| [wishes.blood](wishes.blood) | What mappers ask of the light on single brushes, and the `.texinfo.json` files that hold it |
| [write.blood](write.blood) | Writes a level in any of the formats |
| [testing/](testing/sample_tests.blood) | A small level for the tests |

| Game | Format | What it has |
|---|---|---|
| Quake | version 29 | What the game's own tools write |
| | `BSP2`, `2PSB` | 32 bits for most numbers. Only `BSP2` has fractions in bounds, too |
| Hexen II | version 29, `BSP2`, `2PSB` | Seven trees of clip nodes for each model, where Quake has three |
| Half-Life | version 30 | Light with colours, and a palette for each texture |
| Quake II | `IBSP` 38 | Brushes in place of clip nodes, areas, and the names of textures in files |
| | `QBSP` 38, Qbism's | The same with 32 bits |

A file for Hexen II starts like one for Quake. Like FTEQW, this looks at the models to tell them apart. Quake 64's levels, Quake III's and those of later games are refused.

## One level for all games

A `Level` is the same for every game, and `level.game` says whose numbers it has. What a game doesn't have is empty or 0, so a tool that needs planes, faces or edges doesn't ask which game it is. Where the games say the same thing in different ways, there's one question for all of them: `Level.row` and `Level.cluster` for what a leaf sees, `Game.matter` for what fills it, `Level.light_map` and `Level.samples` for the light, and `Textures.get` for a texture, which is only a name in Quake II.

Each entry's fields are said once, in [layout.blood](layout.blood). A `Pass` goes over them and either reads or writes, so the two can't disagree. The rules for a sound entry stand beside them.

## Damage

A damaged file is refused, whatever is in it. FTEQW is less strict in one way: here a node's children have to come after it, and there nobody checks. That rules out trees that go round in circles, so nobody has to look out for them later. Compilers number the parents first, so real levels pass.

Two parents can still share a child, as they can in FTEQW. In a damaged file, 60 nodes are enough for more ways down than anybody has time for. Going down to one point is always quick, but count your steps if you go down both sides of every node in a level that you don't trust.

## Entities

`read_entities` reads as FTEQW does, and passes over the blocks that later editors put inside of entities. A text that breaks off isn't an error, since engines play on: `problem` says what was wrong where the reading stopped, and the entities before it are there. None of 737 level files had one.

What `entities_text` writes reads back the same, but not always as the same bytes, since spaces and comments aren't kept. No engine can read a value that begins with `}`, so don't set one.

## Textures

Quake II's levels have no table of textures. Each `TexInfo` has the name of a picture in a file of its own. Here, `level.textures` has each name once, without a picture, and a `TexInfo` has its number as in the other games.

A missing texture doesn't make a level damaged, since some of Quake's own have them. Nor does a number in a `TexInfo` that no texture has. `Textures.get` returns `None` for both, and for a texture whose pictures run past the end of the table, and you decide what to draw.

FTEQW draws a chequered picture for a missing texture. It takes a number that is too high modulo the number of textures, so it draws one of the others there. If only a small picture of a texture is damaged, it draws that one black.

Half-Life's textures have a `palette` of 256 colours each. Some tools put more after the pictures of Quake's textures, such as a picture in more colours. That stays in the table, but `Textures.get` doesn't show it, and `Textures.from_list` makes a new table without it.

## Light

A face has a grid of samples over its texture, and its size isn't in the file: every engine works it out from the face's edges, and has to get the same answer as the compiler. `light_map` does it as FTEQW does. In 699 levels, from Quake's own to large new ones, that fits the room that the compiler left for all but 1 face in 4000. Most of those are in Hipnotic's and Rogue's levels, and FTEQW's formula gives the same size for them.

The samples are 16 texels apart, unless the block `LMSHIFT` says otherwise. The later block `DECOUPLED_LM` gives each face a grid of its own instead, with `axes` that say where it lies. The blocks `LMOFFSET` and `LMSTYLE` say where a face's samples start and what styles they have, for engines that know the finer grids, while the face itself has the old ones. `Level.lit_face` gives the face as those blocks have it, so use that for `samples`. The setting `lightmap_scale` of the world, which FTEQW knows, isn't read. None of the levels used it.

A sample is one byte in Quake and Hexen II. In Half-Life and Quake II it is three, for red, green and blue: `Game.sample_bytes` says how many.

A level can also have the block `RGBLIGHTING` and no light besides. `light_size` and `samples_start` count its samples too, and `samples` has none.

Of `.lit` files it takes version 1, with a byte each for red, green and blue. FTEQW knows two more, and it also makes each colour as bright as the level's own sample there. This package leaves the colours as they are.

Nothing here allocates while you draw: `light_map`, `samples`, `Textures.get` and `unpack_row` look at the level or fill what you give them.

## Wishes

A mapper can ask for something on a single brush: no shadow, a least light, lamps of its own, smooth edges with `_phong`, or water that nobody hears. The compiler merges such brushes into the world, and a level has no place to say which faces were theirs. So ericw-tools' `qbsp` puts a file beside the level, `NAME.texinfo.json`, with an entry for each of the level's `tex_infos`, and faces that ask for different things get different `tex_infos`:

```json
{
"0": {},
"1": {"phong_angle":89.0,"minlight":20.0,"minlight_color":[255,128,0],"light_alpha":0.5,"object_channel_mask":2,"no_minlight":false,"no_dirt":false,"no_shadow":true,"no_bounce":false,"light_ignore":false,"noambient":false}
}
```

`read_wishes` and `wishes_text` read and write that form, so tools here and there can light each other's levels. [wishes.blood](wishes.blood) lists the keys. The reader skips others, such as those for Quake 2. It wants an entry for every one of the `tex_infos`: a file with more or fewer is for another level, or an older one of the same name.

## What it keeps

A level that is read and written again has the same tables. Of 808 levels, from the games' own to large new ones, 604 even come out as the same bytes. Among them are the levels of the demos of Quake II and Hexen II. The others had gaps between their tables, something other than zeros in them, bytes after the last table, or the tables in another order. None of that means anything, so it isn't kept.

The blocks that later tools put after the tables, called BSPX, are kept as they are. If you change the faces or the light, blocks that go with them are wrong, so take them out of `level.blocks`. A damaged list of blocks counts as none, as in FTEQW. Here that includes one whose blocks are larger together than the file, since they would have to share their bytes, and a small file could fill the memory.

The old formats have 16 bits for most numbers, and some levels need more. Writing one of those fails and names the table, and leaves it to the caller to pick another: `Format.wider` names the one with more room, if the game has one. Only `BSP2` and Qbism's format have fractions in the bounds of nodes and leaves. In the others they grow to the next whole number.

## Blocks

Any block can be read, as bytes. These have types of their own, as engines use them: `DECOUPLED_LM`, `LMSHIFT`, `LMOFFSET` and `LMSTYLE` through `light_map` and `lit_face`, and `LIGHTGRID_OCTREE` and `BRUSHLIST`. `RGBLIGHTING` has the colours of a `.lit` file without its header, and `LIGHTINGDIR` as many bytes for where the light comes from. `LIGHTING_E5BGR9` has four bytes for each sample, and `bright_sample` turns them into numbers. A `.lit` file can have such samples too, for `read_bright_lit`. [ericw-tools' page](https://ericw-tools.readthedocs.io/en/latest/bspx.html) describes them. Its newer `LIGHTGRIDS` isn't finished, and no engine reads it yet, so it's bytes here.
