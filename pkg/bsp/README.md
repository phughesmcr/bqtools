# bsp

The format of Quake's levels. The server, the client and tools that make levels can share it. It takes bytes and gives bytes, and never touches a file.

```text
let level = bsp.Level.from_bytes(bytes)?    // every table, as lists to read or change
level.set_entity_text(text)
level.to_bytes(.Version29)?                 // fails with `TooBig` if the format has no room for it

let file = bsp.File.from_bytes(bytes)?      // or only what you need: this borrows the bytes
file.models()?                              // reads one table
file.table(.Visibility)                     // a table's bytes, without a copy
```

| File | |
|---|---|
| [file.blood](file.blood) | The header: a level's format, and where its 15 tables are |
| [tables.blood](tables.blood) | What each table holds, the same for every format |
| [read.blood](read.blood) | Reads the tables, and checks every number that names an entry of another one |
| [level.blood](level.blood) | A whole level: every table, to draw, to change or to build from nothing |
| [write.blood](write.blood) | Writes a level in any of the formats |
| [testing/](testing/sample_tests.blood) | A small level for the tests |

It reads and writes version 29, which is what Quake's own tools write, and both kinds of BSP2: `BSP2` and the older `2PSB`. Levels for Half-Life, Hexen II and Quake 64 have formats of their own, which it doesn't know.

A damaged file is refused, whatever is in it. FTEQW is less strict in one way: here a node's children have to come after it, and there nobody checks. That rules out trees that go round in circles, so nobody has to look out for them later. Compilers number the parents first, so real levels pass.

## What it keeps

A level that is read and written again has the same tables. Of 699 levels, from Quake's own to large new ones, most even come out as the same bytes. The others had gaps between their tables, something other than zeros in them, bytes after the last table, or the tables in another order. None of that means anything, so it isn't kept.

What comes after the tables isn't kept either. Later tools put blocks there that they call BSPX.

Version 29 has 16 bits for most numbers, and some levels need more. Writing one of those fails and names the table, and leaves it to the caller to pick BSP2. Only BSP2 has fractions in the bounds of nodes and leaves. In the other two formats they grow to the next whole number.
