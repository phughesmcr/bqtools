# quakec

QuakeC: reads it, checks it and writes it. The compiler and the translators share it.

```text
let file = quakec.parse("defs.qc", source)?     // one file's syntax tree

let project = quakec.Project.new()              // or a whole program, whose files share macros
project.add<E>(progs_src) { path => read(path)? }?
let files = project.files

let problems = quakec.check(files)              // names and types, in progs.src order
let problems = quakec.check(files, quakec.QCC)  // the same, as strictly as id's compiler
let text = file.to_source()                     // parses to the same tree again
```

| File | |
|---|---|
| [syntax.blood](syntax.blood) | The syntax tree |
| [types.blood](types.blood) | The types in it |
| [lex.blood](lex.blood) | Splits source into tokens, `$frame` lines among them |
| [preprocess.blood](preprocess.blood) | The lines that start with `#`, such as `#define` |
| [frames.blood](frames.blood) | Numbers what `$frame` lines name |
| [macro.blood](macro.blood) | What a `#define` makes a name stand for |
| [condition.blood](condition.blood) | What an `#if` asks |
| [parse.blood](parse.blood), [parse/statement.blood](parse/statement.blood), [parse/expression.blood](parse/expression.blood), [parse/class.blood](parse/class.blood), [parse/accessor.blood](parse/accessor.blood) | Build the tree |
| [parse/care.blood](parse/care.blood) | Goes on after a mistake, for an editor |
| [check.blood](check.blood), [check/statement.blood](check/statement.blood), [check/expression.blood](check/expression.blood) | Check names and types |
| [check/advice.blood](check/advice.blood) | Finds what's allowed and seldom meant |
| [index.blood](index.blood) | Where each name is declared, defined and used, for an editor |
| [warning.blood](warning.blood) | Which warnings there are, and which of them a program wants |
| [dialect.blood](dialect.blood) | How the QuakeC of `fteqcc` differs from that of `qcc` |
| [standing.blood](standing.blood) | What becomes of a function that's given another body |
| [class.blood](class.blood) | What a `class` has, and what it takes from the one before it |
| [accessor.blood](accessor.blood) | What an `accessor` says of reading and setting parts of its type |
| [scope.blood](scope.blood) | What a name means, for the checker and the compiler |
| [print.blood](print.blood) | Writes a tree back as QuakeC |
| [project.blood](project.blood) | Reads a program's files, from its `progs.src` on |
| [draft.blood](draft.blood) | Reads them ahead on every core, before it's known what in them counts |
| [entry.blood](entry.blood) | The functions that an engine calls |
| [number.blood](number.blood) | Reads and writes numbers |
| [diagnostic.blood](diagnostic.blood) | What's wrong, and where |

It takes the language of id's compiler, `qcc`, with its quirks: `&` binds like `*`, `a = b && c` is
`(a = b) && c`, and a call with no arguments isn't counted. It also takes
[most of what `fteqcc` added](../../apps/bqcc/README.md#what-it-takes-of-later-quakec), and
[HexenC](../../apps/bqcc/README.md#hexen-ii).
The package never reads a file itself: whoever adds one to a `Project` says how. For a program of many files,
`look_ahead`, `open` and `parse_in_parallel` do on every core what `add` does on one, and the trees are the same.

An editor has files that are wrong while they're typed. After `go_on`, a project leaves out what it can't read and lists that in
`mistakes`, and `index` gives the places of every name besides what `check` finds.
