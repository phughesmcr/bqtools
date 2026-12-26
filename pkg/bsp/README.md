# bsp

The format of Quake's levels. The server, the client and tools that make levels can share it. It takes bytes and gives bytes, and never touches a file.

```text
let level = bsp.Level.from_bytes(bytes)?    // every table, as lists to read or change
for entity in bsp.read_entities(level.entity_text()).list {
    entity.get("_color")                    // the value of a key, or `None`
}
level.set_entity_text(bsp.entities_text(list))
level.textures.get(3)                       // a texture's name, size and pictures, or `None`
let map = level.light_map(i)                // where a face's light samples lie: once per face, then keep it
level.samples(level.faces[i], map, 0)       // the samples for its first light style, or `None`
bsp.read_lit(lit, level.light.len())        // their colours, from a `.lit` file
bsp.unpack_row(level.visibility, leaf.row, mut row)
bsp.Portals.from_prt(prt)?                  // the openings between leaves, from a `.prt` file
bsp.read_wishes(json, level.tex_infos.len())?    // what is asked for some faces, from a `.texinfo.json` file
level.to_bytes(.Version29)?                 // fails with `TooBig` if the format has no room for it

let file = bsp.File.from_bytes(bytes)?      // or only what you need: this borrows the bytes
file.models()?                              // reads one table
file.node(i)?                               // reads one node, and `clip_node` one clip node
file.table(.Visibility)                     // a table's bytes, without a copy
file.block("RGBLIGHTING")                   // what a later tool added, if it's there
bsp.entities_place(head)?                   // from the first `bsp.HEAD` bytes: where the entities are, to read no more
```

| File | |
|---|---|
| [file.blood](file.blood) | The header: a level's format, and where its 15 tables are |
| [tables.blood](tables.blood) | What each table holds, the same for every format |
| [vec3.blood](vec3.blood) | Points and directions |
| [point.blood](point.blood) | The same in `f64`, for tools that need it more exact |
| [cut.blood](cut.blood) | Planes in `f64`, to divide space with |
| [read.blood](read.blood) | Reads the tables, and checks every number that names an entry of another one |
| [textures.blood](textures.blood) | The pictures on the walls, to read or to make a table of |
| [blocks.blood](blocks.blood) | The blocks that later tools add after the tables |
| [light.blood](light.blood) | Where a face's light samples lie, and `.lit` files |
| [visibility.blood](visibility.blood) | Unpacks and packs the rows that say which leaves can be seen from a leaf |
| [level.blood](level.blood) | A whole level: every table, to draw, to change or to build from nothing |
| [entities.blood](entities.blood) | Reads and writes the entities' text: the things in the level, with their keys and values |
| [portals.blood](portals.blood) | The openings between a level's leaves, and the `.prt` files that hold them |
| [wishes.blood](wishes.blood) | What mappers ask of the light on single brushes, and the `.texinfo.json` files that hold it |
| [write.blood](write.blood) | Writes a level in any of the formats |
| [testing/](testing/sample_tests.blood) | A small level for the tests |

It reads and writes version 29, which is what Quake's own tools write, and both kinds of BSP2: `BSP2` and the older `2PSB`. Levels for Half-Life, Hexen II and Quake 64 have formats of their own, which it doesn't know.

A damaged file is refused, whatever is in it. FTEQW is less strict in one way: here a node's children have to come after it, and there nobody checks. That rules out trees that go round in circles, so nobody has to look out for them later. Compilers number the parents first, so real levels pass.

Two parents can still share a child, as they can in FTEQW. In a damaged file, 60 nodes are enough for more ways down than anybody has time for. Going down to one point is always quick, but count your steps if you go down both sides of every node in a level that you don't trust.

## Entities

`read_entities` reads as FTEQW does, and passes over the blocks that later editors put inside of entities. A text that breaks off isn't an error, since engines play on: `problem` says what was wrong where the reading stopped, and the entities before it are there. None of 737 level files had one.

What `entities_text` writes reads back the same, but not always as the same bytes, since spaces and comments aren't kept. No engine can read a value that begins with `}`, so don't set one.

## Textures

A missing texture doesn't make a level damaged, since some of Quake's own have them. Nor does a number in a `TexInfo` that no texture has. `Textures.get` returns `None` for both, and for a texture whose pictures run past the end of the table, and you decide what to draw.

FTEQW draws a chequered picture for a missing texture. It takes a number that is too high modulo the number of textures, so it draws one of the others there. If only a small picture of a texture is damaged, it draws that one black.

Some tools put more after a texture's pictures, such as a palette of its own or a picture in more colours. That stays in the table, but `Textures.get` doesn't show it, and `Textures.from_list` makes a new table without it.

## Light

A face has a grid of samples over its texture, and its size isn't in the file: every engine works it out from the face's edges, and has to get the same answer as the compiler. `light_map` does it as FTEQW does. In 699 levels, from Quake's own to large new ones, that fits the room that the compiler left for all but 1 face in 4000. Most of those are in Hipnotic's and Rogue's levels, and FTEQW's formula gives the same size for them.

The samples are 16 texels apart, unless the block `LMSHIFT` says otherwise. The later block `DECOUPLED_LM` gives each face a grid of its own instead. This package doesn't read that one, so the light of such a level comes out wrong. It doesn't read the blocks `LMOFFSET` and `LMSTYLE` either, nor the setting `lightmap_scale` of the world, which FTEQW knows. None of the levels used them.

Of `.lit` files it takes version 1, with a byte each for red, green and blue. FTEQW knows two more, and it also makes each colour as bright as the level's own sample there. This package leaves the colours as they are.

Nothing here allocates while you draw: `light_map`, `samples`, `Textures.get` and `unpack_row` look at the level or fill what you give them.

## Wishes

A mapper can ask for something on a single brush: no shadow, a least light, lamps of its own, or smooth edges with `_phong`. The compiler merges such brushes into the world, and a level has no place to say which faces were theirs. So ericw-tools' `qbsp` puts a file beside the level, `NAME.texinfo.json`, with an entry for each of the level's `tex_infos`, and faces that ask for different things get different `tex_infos`:

```json
{
"0": {},
"1": {"phong_angle":89.0,"minlight":20.0,"minlight_color":[255,128,0],"light_alpha":0.5,"object_channel_mask":2,"no_minlight":false,"no_dirt":false,"no_shadow":true,"no_bounce":false,"light_ignore":false}
}
```

`read_wishes` and `wishes_text` read and write that form, so tools here and there can light each other's levels. [wishes.blood](wishes.blood) lists the keys. The reader skips others, such as those for Quake 2. It wants an entry for every one of the `tex_infos`: a file with more or fewer is for another level, or an older one of the same name.

## What it keeps

A level that is read and written again has the same tables. Of 699 levels, from Quake's own to large new ones, most even come out as the same bytes. The others had gaps between their tables, something other than zeros in them, bytes after the last table, or the tables in another order. None of that means anything, so it isn't kept.

The blocks that later tools put after the tables, called BSPX, are kept as they are. If you change the faces or the light, blocks that go with them are wrong, so take them out of `level.blocks`. A damaged list of blocks counts as none, as in FTEQW. Here that includes one whose blocks are larger together than the file, since they would have to share their bytes, and a small file could fill the memory.

Version 29 has 16 bits for most numbers, and some levels need more. Writing one of those fails and names the table, and leaves it to the caller to pick BSP2. Only BSP2 has fractions in the bounds of nodes and leaves. In the other two formats they grow to the next whole number.
