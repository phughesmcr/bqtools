# quakec

Reads QuakeC, checks it and writes it. The compiler and the translators share it.

```text
let file = quakec.parse("defs.qc", source)?     // one file's syntax tree

let project = quakec.Project.new()              // or a whole program, whose files share macros
project.add<E>(progs_src) { path => read(path)? }?
let files = project.files

let problems = quakec.check(files)              // names and types, in progs.src order
let problems = quakec.check(files, quakec.QCC)  // the same, as strictly as id's compiler
let text = file.to_source()                     // parses to the same tree again, if nothing is included
```

It takes the language of id's compiler, `qcc`, with its quirks: `&` binds like `*`, `a = b && c` is `(a = b) && c`, and a call with no arguments isn't counted. A `Dialect` with `cpriority` has operators bind as in C. It also takes [most of what `fteqcc` added](../../docs/reference/quakec.md), and [HexenC](../../docs/reference/quakec-hexen-ii.md).

`to_source` writes the text of an included file in the place of its `#include`. One file of a `Project` can so become the text of several, and it parses to one tree.

It never reads a file itself: the caller hands them to a `Project`. For a program of many files, `look_ahead`, `open` and `parse_in_parallel` do on every core what `add` does on one, and the trees are the same.

`engine.blood` has the engine's side of a program, as id's `defs.qc` declares it: `system_names` gives the globals and fields, and `builtins` the functions. Both translators go by it.

An editor has files that are wrong while they're typed. After `go_on`, a project leaves out what it can't read and lists that in `mistakes`, and `index` gives the places of every name besides what `check` finds.
