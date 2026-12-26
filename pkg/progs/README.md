# progs

The `progs.dat` format, which holds a compiled QuakeC program. The compiler, the VM and the server here share it.

```text
let program = progs.Program.from_bytes(bytes)?      // every number in it is checked
let names = progs.Names.new(program)
program.show_statement(names, 1)                    // "      1  MUL_F      $30=6.0, $31=7.0, parm0"

let file = progs.Writer.new()
file.push_statement(..)
file.finish()                                       // a progs.dat
```

| File | |
|---|---|
| [program.blood](program.blood) | What a program is: statements, functions, definitions, globals and text |
| [op.blood](op.blood) | Every opcode: its name, and how it reads each operand |
| [opcode.blood](opcode.blood) | The opcodes by name, for code that writes programs |
| [load.blood](load.blood) | Reads a file and checks all of it, so that a VM needn't |
| [write.blood](write.blood) | Writes a file |
| [lines.blood](lines.blood) | Reads and writes `progs.lno`, which says which line of the source each statement comes from |
| [listing.blood](listing.blood) | Shows a program's code, for `bqcvm dis` |
| [testing/](testing/assembler_tests.blood) | An assembler and two small programs, for tests here and in the packages that use this one |

It reads and writes two versions:

- Version 6, which is what Quake's own compiler writes. Hexen II's opcodes come in the same version. Its compiler, HexenC, gives calls the numbers that Quake's have, though they pass their first two arguments themselves. As in FTEQW, a program with any such call is taken for one of its.
- Version 7, FTEQW's, with the opcodes that it added. It reads the form with 32 bits for each operand too, as long as every operand fits in 16. A compressed file is refused, and so are the three opcodes that FTEQW names but never finished.
