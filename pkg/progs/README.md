# progs

The `progs.dat` format, which holds a compiled QuakeC program. The compiler, the VM and the server share it.

```text
let program = progs.Program.from_bytes(bytes)?      // every number in it is checked
let names = progs.Names.new(program)
program.list_function(names, f, show)?              // lines such as "      1  MUL_F      $30=6.0, $31=7.0, parm0"

let file = progs.Writer.new()
file.push_statement(..)
file.finish()                                       // a progs.dat
```

It reads and writes two versions:

- Version 6, which Quake's own compiler writes. Hexen II's opcodes come in the same version. HexenC gives some calls the numbers that Quake's have, though they pass their first two arguments themselves, so a program with any such call counts as Hexen II's, as in FTEQW.
- Version 7, FTEQW's, with the opcodes that it added. The form with 32 bits for each operand is read too, as long as every operand fits in 16. A compressed file is refused, and so are the three opcodes that FTEQW names but never finished.
