# words

Reads text as Quake's engines do, a word or a number at a time.

```text
words.next("map \"the end\"", mut at)    // map, then the end, then nothing
words.atof("12 monsters")              // 12.0
words.lower("*Water1")                 // *water1, for names that count as the same with capitals
words.letters(b"^1Quad")               // four letters, each with its red tint
words.without_colours(b"^1Quad")       // Quad
```

[strings.blood](strings.blood) reads and writes strings in quotes as consoles and programs have them, with quotes and new lines inside.

[letters.blood](letters.blood) reads what players type in UTF-8, beside the bytes of the game's own font. It also has the plain letters that come nearest, for engines that know no others.

[truncated.blood](truncated.blood) makes whole numbers of floats as the engines do, also of those that don't fit.

[colours.blood](colours.blood) knows the marks in a text that colour what follows, such as `^1` and `^x0f8`, and the links and characters that are written with a `^` too. A `Letter` says which picture of the font it is and how it looks.

The console, a program's `tokenize` and the entities of a level split text by rules of their own, which are in [console](../console/line.blood), [qcvm](../qcvm/text/tokens.blood) and [bsp](../bsp/entities.blood).
