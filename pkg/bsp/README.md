# bsp

The format of Quake's levels. The server, the client and tools that make levels can share it. It takes bytes and gives bytes, and never touches a file.

```text
let file = bsp.File.from_bytes(bytes)?      // borrows the bytes, and checks where the tables are
file.models()?                              // checks and reads one table
file.table(.Visibility)                     // a table's bytes, without a copy
```

| File | |
|---|---|
| [file.blood](file.blood) | The header: a level's format, and where its 15 tables are |
| [tables.blood](tables.blood) | What each table holds, the same for every format |
| [read.blood](read.blood) | Reads the tables, and checks every number that names an entry of another one |
| [testing/](testing/sample_tests.blood) | A small level for the tests |

It reads version 29, which is what Quake's own tools write, and both kinds of BSP2: `BSP2` and the older `2PSB`. Levels for Half-Life, Hexen II and Quake 64 have formats of their own, which it doesn't know.

A damaged file is refused, whatever is in it. FTEQW is less strict in one way: here a node's children have to come after it, and there nobody checks. That rules out trees that go round in circles, so nobody has to look out for them later. Compilers number the parents first, so real levels pass.
