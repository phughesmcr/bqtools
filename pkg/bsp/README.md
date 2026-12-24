# bsp

The format of Quake's levels. The server, the client and tools that make levels can share it. It takes bytes and gives bytes, and never touches a file.

```text
let level = bsp.Level.from_bytes(bytes)?    // every table, as lists to read or change
level.set_entity_text(text)
level.textures.get(3)                       // a texture's name, size and pictures, or `None`
level.to_bytes(.Version29)?                 // fails with `TooBig` if the format has no room for it

let file = bsp.File.from_bytes(bytes)?      // or only what you need: this borrows the bytes
file.models()?                              // reads one table
file.table(.Visibility)                     // a table's bytes, without a copy
file.block("RGBLIGHTING")                   // what a later tool added, if it's there
```

| File | |
|---|---|
| [file.blood](file.blood) | The header: a level's format, and where its 15 tables are |
| [tables.blood](tables.blood) | What each table holds, the same for every format |
| [read.blood](read.blood) | Reads the tables, and checks every number that names an entry of another one |
| [textures.blood](textures.blood) | The pictures on the walls, to read or to make a table of |
| [blocks.blood](blocks.blood) | The blocks that later tools add after the tables |
| [level.blood](level.blood) | A whole level: every table, to draw, to change or to build from nothing |
| [write.blood](write.blood) | Writes a level in any of the formats |
| [testing/](testing/sample_tests.blood) | A small level for the tests |

It reads and writes version 29, which is what Quake's own tools write, and both kinds of BSP2: `BSP2` and the older `2PSB`. Levels for Half-Life, Hexen II and Quake 64 have formats of their own, which it doesn't know.

A damaged file is refused, whatever is in it. FTEQW is less strict in one way: here a node's children have to come after it, and there nobody checks. That rules out trees that go round in circles, so nobody has to look out for them later. Compilers number the parents first, so real levels pass.

Two parents can still share a child, as they can in FTEQW. In a damaged file, 60 nodes are enough for more ways down than anybody has time for. Going down to one point is always quick, but count your steps if you go down both sides of every node in a level that you don't trust.

## Textures

A missing texture doesn't make a level damaged, since some of Quake's own have them. Nor does a number in a `TexInfo` that no texture has. `Textures.get` returns `None` for both, and for a texture whose pictures run past the end of the table, and you decide what to draw.

FTEQW draws a chequered picture for a missing texture. It takes a number that is too high modulo the number of textures, so it draws one of the others there. If only a small picture of a texture is damaged, it draws that one black.

Some tools put more after a texture's pictures, such as a palette of its own or a picture in more colours. That stays in the table, but `Textures.get` doesn't show it, and `Textures.from_list` makes a new table without it.

## What it keeps

A level that is read and written again has the same tables. Of 699 levels, from Quake's own to large new ones, most even come out as the same bytes. The others had gaps between their tables, something other than zeros in them, bytes after the last table, or the tables in another order. None of that means anything, so it isn't kept.

The blocks that later tools put after the tables, called BSPX, are kept as they are. If you change the faces or the light, blocks that go with them are wrong, so take them out of `level.blocks`. A damaged list of blocks counts as none, as in FTEQW.

Version 29 has 16 bits for most numbers, and some levels need more. Writing one of those fails and names the table, and leaves it to the caller to pick BSP2. Only BSP2 has fractions in the bounds of nodes and leaves. In the other two formats they grow to the next whole number.
