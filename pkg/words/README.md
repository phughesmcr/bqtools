# words

Reads text as Quake's engines do, a word or a number at a time. The console, the VM and the server here share it.

```text
words.split("say \"hi there\" // quietly")     // say, hi there
words.next(line, mut at)                       // the next word, if there is one
words.atof("12 monsters")                      // 12.0
```

| File | |
|---|---|
| [split.blood](split.blood) | Words, quoted strings and marks, without the comments |
| [numbers.blood](numbers.blood) | C's `atof`, which finds a number at the start of anything |

A program's `tokenize` and the entities of a level split text by rules of their own, which are in [qcvm](../qcvm/text/tokens.blood) and [qcserver](../qcserver/world/entities.blood).
