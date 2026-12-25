# words

Reads text as Quake's engines do, a word or a number at a time. The VM, the server and the console here share it.

```text
words.next("map \"the end\"", mut at)    // map, then the end, then nothing
words.atof("12 monsters")              // 12.0
```

| File | |
|---|---|
| [split.blood](split.blood) | Words, quoted strings and marks, without the comments |
| [numbers.blood](numbers.blood) | C's `atof`, which finds a number at the start of anything |

The console, a program's `tokenize` and the entities of a level split text by rules of their own, which are in [console](../console/line.blood), [qcvm](../qcvm/text/tokens.blood) and [qcserver](../qcserver/world/entities.blood).
