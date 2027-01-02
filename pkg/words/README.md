# words

Reads text as Quake's engines do, a word or a number at a time, and has what else many packages do with text.

```text
words.next("map \"the end\"", mut at)    // map, then the end, then nothing
words.atof("12 monsters")              // 12.0
words.double_at("8 -16.5 24", mut at)  // 8.0, then -16.5, then 24.0
words.atoi("0x10")                     // 16
words.lower("*Water1")                 // *water1, for names that count as the same with capitals
words.letters(b"^1Quad")               // four letters, each with its red tint
words.without_colours(b"^1Quad")       // Quad
```

Reading:

- **[split.blood](split.blood)** takes a text apart into words, as the engines' own files are read, or into pieces of a size.
- **[strings.blood](strings.blood)** reads and writes strings in quotes as consoles and programs have them, with quotes and new lines inside.
- **[numbers.blood](numbers.blood)** has C's `atof` and `strtod`, and `atoi` as id wrote it: with hexadecimal numbers, and letters for their codes.
- **[truncated.blood](truncated.blood)** makes whole numbers of floats as the engines do, also of those that don't fit.
- **[info.blood](info.blood)** has an `Info`, the names and values that players and servers say about themselves: `\name\Ranger\team\red`. Its text leaves out what a backslash would break.
- **[wildcards.blood](wildcards.blood)** tells whether a name fits a pattern such as `maps/*.bsp`, and **[names.blood](names.blood)** whether a file can have a name on every system.

Letters:

- **[letters.blood](letters.blood)** reads what players type in UTF-8, beside the bytes of the game's own font. It also has the plain letters that come nearest, for engines that know no others.
- **[colours.blood](colours.blood)** knows the marks in a text that colour what follows, such as `^1` and `^x0f8`, and the links and characters that are written with a `^` too. A `Letter` says which picture of the font it is and how it looks.
- **[printable.blood](printable.blood)** keeps what a stranger wrote from doing anything to a terminal.

For messages to people, **[amounts.blood](amounts.blood)** counts things in words, and **[nearest.blood](nearest.blood)** finds what somebody meant who mistyped a name.

For tests, **[damage.blood](damage.blood)** damages a file or a message as a bad disk or a broken sender could, and `names_that_meet` in [testing](testing/names_tests.blood) has names that all land in the same place of a table.

The bytes can come from strangers. Whatever is in them, and wherever a caller starts to read, no reader here traps.

The console, a program's `tokenize` and the entities of a level split text by rules of their own, which are in [console](../console/line.blood), [qcvm](../qcvm/text/tokens.blood) and [bsp](../bsp/entities.blood).
