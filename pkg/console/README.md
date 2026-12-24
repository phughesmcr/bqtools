# console

Commands, settings and aliases as Quake's engines have them. It holds what waits to be run and splits it into lines, and its callers run them: the server here knows `map` and `sv_gravity`, and the client knows what its keys do.

```text
script.add("skill 2; map e1m1\n")       // from the console, a file or a program
let line = Line.from_text(script.next()?)
line.verb                               // skill
settings.set("skill", line.value(1))
settings.number("skill")                // 2.0
```

| File | |
|---|---|
| [script.blood](script.blood) | Text that waits, a line at a time, with `wait` and what aliases and files insert |
| [line.blood](line.blood) | A line's words, without its quotes and comments |
| [alias.blood](alias.blood) | Names that stand for commands, and who made them |
| [settings.blood](settings.blood) | Console variables: a text, and the number in it |

It follows FTEQW, without `if`, `$setting` in a line, aliases in braces or with `%1`, and strings that start with `\"`.
