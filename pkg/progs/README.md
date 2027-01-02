# progs

The `progs.dat` format, which holds a compiled QuakeC program. The compiler, the VM and the server share it.

```text
let program = progs.Program.from_bytes(bytes)?      // every number in it is checked
let names = progs.Names.new(program)
program.list_function(names, f, show)?              // lines such as "      1  MUL_F      $30=6.0, $31=7.0, parm0"

let file = progs.Writer.new()
file.push_statement(..)
file.into_bytes()?                                  // a progs.dat
```

`Opcode` says what each instruction is called, what it does and what its operands mean. `into_bytes` fails if a number is too big for the program's version.

It reads two versions, and writes both:

- Version 6, which Quake's own compiler writes. Hexen II's opcodes come in the same version. HexenC gives some calls the numbers that Quake's have, though they pass their first two arguments themselves, so a program with any such call counts as Hexen II's, as in FTEQW.
- Version 7, FTEQW's, with the opcodes that it added. `into_bytes` gives each operand 16 bits if that's enough for all of them, and 32 if not. The unofficial patch 1.15 for Hexen II has a version 7 of its own, with version 6's header and 32 bits for each operand, and that's read too. It counts as version 6 in all else. A compressed file is refused, and so are the three opcodes that FTEQW names but never finished.
