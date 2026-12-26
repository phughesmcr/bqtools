# words

Reads text as Quake's engines do, a word or a number at a time. Nearly everything here that reads text shares it: the VM, the server, the console, and the tools for levels, WADs and PAKs.

```text
words.next("map \"the end\"", mut at)    // map, then the end, then nothing
words.atof("12 monsters")              // 12.0
words.lower("*Water1")                 // *water1, for names that count as the same with capitals
```

| File | |
|---|---|
| [split.blood](split.blood) | Words, quoted strings and marks, without the comments. Also makes capitals small |
| [numbers.blood](numbers.blood) | C's `atof`, which finds a number at the start of anything |
| [wildcards.blood](wildcards.blood) | Patterns such as `maps/*.bsp` |
| [info.blood](info.blood) | Names with a value for each, as in `\name\Ranger\team\red` |
| [printable.blood](printable.blood) | Text that's safe to show in a terminal |

The console, a program's `tokenize` and the entities of a level split text by rules of their own, which are in [console](../console/line.blood), [qcvm](../qcvm/text/tokens.blood) and [bsp](../bsp/entities.blood).
